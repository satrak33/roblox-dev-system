"""Offline tests for the analytics skill. No key or Studio connection needed."""

import csv
import io
import json
import os
import sys
import tempfile
import unittest
from datetime import date
from pathlib import Path
from unittest.mock import Mock, patch

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / ".bb/skills/roblox-analytics"))
import collect as api

TODAY = date(2026, 8, 31)
LAST = TODAY - api.DAY
DAU = "DailyActiveUsers"


class Analytics(unittest.TestCase):
    def setUp(self):
        folder = tempfile.TemporaryDirectory()
        self.addCleanup(folder.cleanup)
        self.root = Path(folder.name)
        self.output = api.Export(self.root, TODAY - 56 * api.DAY, LAST, TODAY)
        self.client = api.Client("123", "fake-key")

    def test_only_analytics_key_and_process_override(self):
        env = self.root / ".env"
        with patch.dict(os.environ, {}, clear=True):
            env.write_text("ROBLOX_UNIVERSE_ID=123\nROBLOX_LOCALIZATION_API_KEY=private\n")
            with self.assertRaisesRegex(ValueError, "ANALYTICS"):
                api.credentials(env)
            env.write_text("ROBLOX_UNIVERSE_ID=123\nROBLOX_ANALYTICS_API_KEY='abc=='\n", encoding="utf-8-sig")
            self.assertEqual(api.credentials(env), ("123", "abc=="))
            os.environ["ROBLOX_ANALYTICS_API_KEY"] = "override"
            self.assertEqual(api.credentials(env), ("123", "override"))
            os.environ["ROBLOX_UNIVERSE_ID"] = "../2"
            with self.assertRaises(ValueError):
                api.credentials(env)

    @patch.dict(os.environ, {}, clear=True)
    @patch("collect.Client.query")
    @patch("collect.shutil.which", return_value="bb")
    @patch("collect.subprocess.run")
    def test_secure_form_batches_missing_fields_and_checks_before_export(self, run, which, query):
        def fill(command, **kwargs):
            self.assertEqual(command[:5], ["bb", "secret", "request", api.UNIVERSE, api.KEY])
            self.assertEqual(command[5:7], ["--write-env", ".env"])
            self.assertEqual(kwargs["cwd"], self.root)
            self.assertNotIn("fake-key", str(command))
            self.assertNotIn("private", str(command))
            (self.root / ".env").write_text(f'{api.UNIVERSE}="123"\n{api.KEY}="fake-key"\n')
            return Mock(returncode=0)

        (self.root / ".env").write_text("ROBLOX_LOCALIZATION_API_KEY=private\n")
        run.side_effect = fill
        query.return_value = {"response": {"values": []}}
        with patch.object(api, "ROOT", self.root), patch.object(sys, "argv", ["collect", "--bb", "--check-access"]):
            self.assertEqual(api.main(), 0)
        run.assert_called_once()
        query.assert_called_once()
        self.assertEqual(query.call_args.args[1]["metric"], DAU)
        self.assertFalse((self.root / "analytics").exists())

    @patch.dict(os.environ, {api.UNIVERSE: "123", api.KEY: "fake-key"})
    @patch("collect.Client.query")
    @patch("collect.request_credentials")
    def test_rejected_key_rechecked_once_and_network_errors_never_prompt(self, request, query):
        with patch.object(api, "ROOT", self.root):
            (self.root / ".env").write_text(f"{api.KEY}=new-key\n")
            query.side_effect = [api.QueryError("HTTP 401"), {"response": {}}]
            universe, client = api.check_access(TODAY, True)
            request.assert_called_once_with([api.KEY])
            self.assertEqual((universe, client.headers["x-api-key"]), ("123", "new-key"))
            self.assertEqual(query.call_args.args[1]["startTime"], "2026-08-30T00:00:00Z")
            request.reset_mock()
            query.side_effect = api.QueryError("HTTP 403")
            with self.assertRaisesRegex(api.QueryError, "403"):
                api.check_access(TODAY, True)
            request.assert_called_once_with([api.KEY])
            request.reset_mock()
            for error in ("HTTP 429", "Network failure", "HTTP 500", "HTTP 400"):
                query.side_effect = api.QueryError(error)
                with self.assertRaises(api.QueryError):
                    api.check_access(TODAY, True)
            request.assert_not_called()

    @patch.dict(os.environ, {api.UNIVERSE: "123", api.KEY: ".ROBLOSECURITY=invalid"})
    @patch("collect.Client.query")
    @patch("collect.shutil.which", return_value="bb")
    @patch("collect.subprocess.run", return_value=Mock(returncode=1, stderr=b""))
    def test_cookie_rejected_and_cancel_stops_before_network(self, run, which, query):
        with patch.object(api, "ROOT", self.root):
            with self.assertRaises(api.MissingCredentials):
                api.check_access(TODAY, False)
            run.assert_not_called()
            with self.assertRaisesRegex(api.QueryError, "cancelled"):
                api.check_access(TODAY, True)
            self.assertFalse((self.root / "analytics").exists())
        run.assert_called_once()
        self.assertEqual(run.call_args.args[0][3:5], [api.KEY, "--write-env"])
        run.return_value.stderr = b"UV_HANDLE_CLOSING"
        with self.assertRaisesRegex(api.QueryError, "CLI crashed"):
            api.request_credentials([api.KEY])
        query.assert_not_called()

    @patch("collect.time.sleep")
    @patch("collect.http.client.HTTPSConnection")
    def test_retry_then_poll(self, connect, sleep):
        path = "v1/universes/123/operations/metrics/abc-1"
        results = [Mock(status=429), Mock(status=202), Mock(status=200)]
        results[0].getheader.return_value = "3"
        results[1].read.return_value = json.dumps({"done": False, "path": path})
        results[2].read.return_value = '{"done":true,"response":{"values":[]}}'
        conn = connect.return_value
        conn.getresponse.side_effect = results
        self.assertEqual(self.client.query("metrics", {})["response"]["values"], [])
        sleep.assert_any_call(3)
        self.assertEqual(conn.request.call_args.args[:2], ("GET", api.QUERY + path))
        self.assertEqual(conn.request.call_args_list[0].args[1], "/analytics-query-api/v1/universes/123/metrics")

    def test_reject_foreign_poll_and_api_errors(self):
        for error in [{"done": False, "path": "https://example.org/"},
                      {"done": True, "error": {"code": 2001, "message": "private"}}]:
            self.client.request = Mock(return_value=error)
            with self.assertRaises(api.QueryError) as exc:
                self.client.query("metrics", {})
            self.assertNotIn("private", str(exc.exception))
            self.client.request.assert_called_once()

    @patch("collect.http.client.HTTPSConnection")
    def test_auth_failure_stops_and_keeps_manifest(self, connect):
        conn = connect.return_value
        conn.getresponse.return_value.status = 403
        self.assertEqual(self.output.run(self.client, "123", api.catalog(), [], False), 1)
        conn.request.assert_called_once()
        manifest = (self.root / "manifest.json").read_text()
        self.assertNotIn("fake-key", manifest)
        self.assertEqual(json.loads(manifest)["aborted"], "HTTP 403")

    def test_catalog_and_filters(self):
        specs = api.catalog()
        self.assertEqual(len(specs), 220)
        self.assertEqual(len({s["category"] for s in specs.values()}), 20)

        def respond(endpoint, payload):
            if endpoint == "dimension-values":
                dim, = payload["dimensions"]
                return {"response": {"values": [{"dimension": dim, "values": [{"value": "Тест"}]}]}}
            if endpoint == "benchmarks":
                self.assertEqual(payload["endTime"], f"{LAST}T00:00:00Z")
                return {"result": {}}
            name = payload["metric"]
            self.assertEqual(payload["endTime"], f"{TODAY}T00:00:00Z")
            if name == "ClientFpsAvg":
                self.assertEqual(payload["startTime"], "2026-08-04T00:00:00Z")
            for dimension in payload.get("breakdown", []):
                self.assertIn(dimension, specs[name]["breakdowns"].split())
            if name == "FunnelUserChurnRate":
                self.assertEqual(payload["breakdown"], ["FunnelStep"])
                self.assertEqual(payload["granularity"], "None")
                self.assertEqual(payload["filter"][0]["values"], ["Тест"])
            if name == "CustomEventCount":
                self.assertEqual(payload["filter"][0]["dimension"], "CustomEventName")
            return {"response": {"values": [{"dataPoints": [{"time": "2026-08-28T00:00:00Z", "value": 4}]}]}}

        self.client.query = respond
        self.assertEqual(self.output.run(self.client, "123", specs, ["Platform"], True), 0)
        self.assertEqual({r["request"]["metric"] for r in self.output.log if r["endpoint"] == "metrics"}, specs.keys())
        self.assertEqual(sum(r["endpoint"] == "dimension-values" for r in self.output.log), 3)
        self.assertIn("220 из 220", (self.root / "report.md").read_text(encoding="utf-8"))

    def test_report_handles_partial_data_and_ignores_segments(self):
        points = [{"time": f"{LAST - n * api.DAY}T00:00:00Z", "value": 120 if n < 7 else 100}
                  for n in range(14)]
        self.client.query = Mock(side_effect=[
            {"response": {"values": [{"dataPoints": points}]}},
            api.QueryError("HTTP 400"),
            {"response": {"values": [{"dataPoints": [{"time": points[0]["time"], "value": 0,
                                                       "stringValues": ["Привет"]}]}]}},
            *[{"response": {}} for _ in range(3)],
        ])
        self.assertEqual(self.output.run(self.client, "123", {DAU: api.catalog()[DAU]}, [], False), 1)
        report = (self.root / "report.md").read_text(encoding="utf-8")
        self.assertIn("+20.0%", report)
        self.assertIn("HTTP 400", report)
        with (self.root / "points.csv").open(encoding="utf-8-sig", newline="") as file:
            row = list(csv.DictReader(file))[-1]
        self.assertEqual(row["value"], "")
        self.assertEqual(json.loads(row["text_json"]), ["Привет"])

    def test_separate_funnel_versions_and_nonconsecutive_steps(self):
        def respond(endpoint, payload):
            if endpoint == "dimension-values":
                return {"response": {"values": [{"dimension": "FunnelName", "values": [
                    {"value": "Intro_v1"}, {"value": "Intro_v2"}]}]}}
            name = payload["filter"][0]["values"][0]
            ids = ["1", "2"] if name == "Intro_v1" else ["1", "3"]
            if payload["metric"] == "FunnelUserChurnRate":
                self.assertEqual(payload["filter"][1]["values"], ids)
            return {"response": {"values": [
                {"breakdowns": [{"dimension": "FunnelStep", "value": step, "displayValue": "=Test"}],
                 "dataPoints": [{"time": "2026-08-01T00:00:00Z", "value": value}]}
                for step, value in zip(ids, [100, 65])
            ]}}

        self.client.query = respond
        selected = {m: s for m, s in api.catalog().items() if s["category"] == "Funnels"}
        self.assertEqual(self.output.run(self.client, "123", selected, [], False), 0)
        with (self.root / "funnels.csv").open(encoding="utf-8-sig", newline="") as file:
            rows = list(csv.DictReader(file))
        self.assertEqual(len(rows), 40)
        self.assertEqual({r["funnel"] for r in rows}, {"Intro_v1", "Intro_v2"})
        self.assertEqual({r["metric"] for r in rows}, selected.keys())
        self.assertEqual(rows[0]["step_name"], "'=Test")
        report = (self.root / "report.md").read_text(encoding="utf-8")
        self.assertIn("35.0%", report)
        self.assertIn("Intro_v2 — нет сопоставимых", report)

    def test_gaps_projections_and_maturity(self):
        self.output.categories = {DAU: "Engagement"}
        self.output.writer = csv.writer(io.StringIO())
        request = {"metric": DAU, "granularity": "OneDay"}
        for status in ("Projected", "NotStatisticallySignificant"):
            point = {"time": f"{LAST}T00:00:00Z", "value": 5, "status": status}
            self.output.write_series("metrics", request, {"dataPoints": [point]}, "1.json")
            self.assertIsNone(self.output.daily[DAU][LAST])
        points = {LAST - n * api.DAY: 0 for n in range(21)}
        self.assertEqual(api.weekly("ForwardD7Retention", points, LAST, TODAY), (LAST - 7 * api.DAY, 0, 0, None))
        del points[LAST - 10 * api.DAY]
        self.assertIsNone(api.weekly(DAU, points, LAST, TODAY))


if __name__ == "__main__":
    unittest.main()
