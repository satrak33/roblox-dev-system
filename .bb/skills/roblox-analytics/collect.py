"""Read aggregated Roblox Open Cloud statistics. Requires Python 3.11+ only."""

import argparse
import csv
import http.client
import json
import math
import os
import re
import shutil
import subprocess
import sys
import time
from collections import Counter, defaultdict
from datetime import UTC, date, datetime, timedelta
from pathlib import Path
from statistics import mean

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[2]
DAY = timedelta(days=1)
QUERY = "/analytics-query-api/"
DISCOVER = {
    "Funnels": ("FunnelUserTotalCount", "FunnelName"),
    "Economy": ("EconomyTransactionCount", "CurrencyType"),
    "Custom Events": ("CustomEventCount", "CustomEventName"),
}
# Additional independent slices. Keep the overall daily series for comparison.
SLICES = {
    "DailyActiveUsers": "IsNewUser Platform Country AcquisitionSource Locale",
    "DailyRevenue": "Platform RevenueSource",
    "PayingUsersCVR": "Platform",
    "AverageSessionLengthMinutes": "Platform",
    "AveragePlayTimeMinutesPerDAU": "Platform",
    "ForwardD1Retention": "Platform AcquisitionSource",
    "ForwardD7Retention": "Platform AcquisitionSource",
    "QualifiedEndToEndCVR": "AcquisitionSource",
    "ClientCrashRate15m": "Platform",
    "ClientFpsAvg": "Platform",
    "EconomyTransactionAmount": "FlowType",
    "EconomyTransactionCount": "FlowType",
    "ItemMonetizationRevenue": "ProductType",
}
LAG = {"ForwardD1Retention": 1, "ForwardD7Retention": 7, "ForwardD30Retention": 30}
UNIVERSE = "ROBLOX_UNIVERSE_ID"
KEY = "ROBLOX_ANALYTICS_API_KEY"
FIELDS = {
    UNIVERSE: "Roblox Universe ID from Creator Dashboard",
    KEY: "Open Cloud API key with universe.analytics:read for this experience. No cookies.",
}


def catalog():
    with (HERE / "metrics.csv").open(encoding="utf-8", newline="") as file:
        return {metric: row for row in csv.DictReader(file) for metric in row["metrics"].split()}


class MissingCredentials(ValueError):
    def __init__(self, names):
        self.names = names
        super().__init__("Missing or invalid " + ", ".join(names) + ". Use --bb or configure .env privately.")


def credentials(path, submitted=()):
    settings = {}
    if path.exists():
        for line in path.read_text(encoding="utf-8-sig").splitlines():
            name, sep, value = line.partition("=")
            if sep and name.strip() in FIELDS:
                value = value.strip()
                if len(value) >= 2 and value[0] == value[-1] and value[0] in "'\"":
                    value = value[1:-1]
                settings[name.strip()] = value
    for name in FIELDS:
        if name in os.environ and name not in submitted:
            settings[name] = os.environ[name].strip()
    universe, key = (settings.get(name, "") for name in (UNIVERSE, KEY))
    missing = []
    if not re.fullmatch(r"[1-9][0-9]{0,18}", universe) or int(universe) > 2**63 - 1:
        missing.append(UNIVERSE)
    # Key length is not an authentication contract. Verify access with Roblox below.
    if (not re.fullmatch(r"[!-~]+", key) or ".ROBLOSECURITY" in key.upper()
            or key.startswith("_|") or key.lower() in {"null", "none", "changeme", "your_api_key"}):
        missing.append(KEY)
    if missing:
        raise MissingCredentials(missing)
    return universe, key


def request_credentials(names):
    cli = shutil.which("bb.cmd" if os.name == "nt" else "bb")
    if not cli:
        raise QueryError("BB CLI unavailable. Run in BB or configure .env privately.")
    command = [cli, "secret", "request", *names, "--write-env", ".env",
               "--purpose", "Verify read access to Roblox analytics before collection"]
    for name in names:
        command.extend(["--describe", name, FIELDS[name]])
    try:
        result = subprocess.run(command, cwd=ROOT, capture_output=True)
    except OSError:
        raise QueryError("Cannot start the BB secure form.") from None
    if result.returncode and b"UV_HANDLE_CLOSING" in result.stderr:
        raise QueryError("BB CLI crashed on Windows (UV_HANDLE_CLOSING). "
                         "Form result unconfirmed. Check BB and Node.js before retrying.")
    if result.returncode:
        raise QueryError("BB secure form cancelled or unavailable. Collection stopped.")


class QueryError(Exception):
    """Only safe, locally constructed messages may reach the export."""

    def __init__(self, message, fatal=False):
        super().__init__(message)
        self.fatal = fatal


class Client:
    def __init__(self, universe, key):
        self.prefix = f"v1/universes/{universe}/"
        self.headers = {"x-api-key": key, "Content-Type": "application/json"}

    def request(self, path, payload=None):
        # One fixed HTTPS host. Never forward credentials on redirects.
        for attempt in range(4):
            connection = http.client.HTTPSConnection("apis.roblox.com", timeout=40)
            delay = 2 ** attempt
            try:
                body = json.dumps(payload) if payload is not None else None
                connection.request("POST" if body else "GET", path, body, self.headers)
                response = connection.getresponse()
                status = response.status
                if 200 <= status < 300:
                    result = json.loads(response.read())
                    if not isinstance(result, dict):
                        raise QueryError("Unexpected JSON")
                    return result
                if status not in (429, 500, 502, 503, 504):
                    raise QueryError(f"HTTP {status}", fatal=status in (401, 403))
                error = f"HTTP {status}"
                retry = response.getheader("Retry-After", "")
                if retry.isdecimal():
                    delay = max(delay, int(retry))
            except (OSError, http.client.HTTPException):
                error = "Network failure"
            except ValueError:
                raise QueryError("Invalid JSON") from None
            finally:
                connection.close()
            if attempt == 3 or delay > 120:
                raise QueryError(error, fatal=error in ("HTTP 429", "Network failure"))
            time.sleep(delay)

    def query(self, endpoint, payload):
        if endpoint == "benchmarks":
            data = self.request("/analytics-benchmark/" + self.prefix + endpoint, payload)
            if not isinstance(data.get("result"), dict):
                raise QueryError("Missing benchmark result")
            return data
        data = self.request(QUERY + self.prefix + endpoint, payload)
        for poll in range(31):
            if data.get("error"):
                code = data["error"].get("code") if isinstance(data["error"], dict) else None
                raise QueryError(f"API error {code}" if type(code) is int else "API error")
            if data.get("done") is True and isinstance(data.get("response"), dict):
                return data
            path = data.get("path", "")
            prefix = self.prefix + "operations/" + endpoint + "/"
            if data.get("done") is not False or not isinstance(path, str) or not re.fullmatch(
                re.escape(prefix) + r"[a-zA-Z0-9_-]+", path
            ):
                raise QueryError("Unexpected operation response")
            if poll == 30:
                raise QueryError("Operation timed out")
            time.sleep(2)
            data = self.request(QUERY + path)


def check_access(today, use_bb):
    submitted = ()
    while True:
        try:
            universe, key = credentials(ROOT / ".env", submitted)
            client = Client(universe, key)
            data = client.query("metrics", {
                "metric": "DailyActiveUsers", "granularity": "OneDay",
                "startTime": f"{today - DAY}T00:00:00Z", "endTime": f"{today}T00:00:00Z",
            })
            validate("metrics", data["response"].get("values", []))
            return universe, client
        except MissingCredentials as error:
            if not use_bb or submitted:
                raise
            needed = error.names
        except QueryError as error:
            if str(error) not in ("HTTP 401", "HTTP 403"):
                raise
            message = f"{error}. Check Universe ID, key and universe.analytics:read access."
            if not use_bb or submitted:
                raise QueryError(message) from None
            print(message, file=sys.stderr, flush=True)
            needed = [KEY]
        request_credentials(needed)
        # One form per run. Read only the submitted fields from disk over stale overrides.
        submitted = needed


def breakdowns(metric, spec, extra):
    supported = spec["breakdowns"].split()
    if metric.startswith("Funnel"):
        return [["FunnelStep"]]
    if metric.startswith("Journey"):
        return [[d for d in supported if d.startswith(("Journey", "From", "To"))]]
    if metric in ("DailyCohortRetention", "WeeklyCohortRetention"):
        return [supported]
    slices = SLICES.get(metric, "").split()
    if metric.startswith("Thumbnail"):
        slices.append("ThumbnailAsset")
    return [[]] + [[d] for d in dict.fromkeys(slices + extra) if d in supported]


def window(first, last, spec, today):
    # Stay inside the rolling retention boundary even after midnight.
    start = max(first, today - (int(spec["retention_days"]) - 1) * DAY)
    if start > last:
        return None
    return {"startTime": f"{start}T00:00:00Z", "endTime": f"{last + DAY}T00:00:00Z"}


def collect(client, selected, first, last, today, extra, benchmarks, output):
    discovered = {}
    steps = {}
    # Fetch user counts first so the remaining funnel queries can target actual step IDs.
    for metric in sorted(selected, key=lambda name: name != "FunnelUserTotalCount"):
        spec = selected[metric]
        dates = window(first, last, spec, today)
        if not dates:
            output.record("metrics", {"metric": metric}, "expired")
            continue
        category = spec["category"]
        filters = [[]]
        if category in DISCOVER:
            source, dimension = DISCOVER[category]
            if dimension not in discovered:
                query = dict(dates, metric=source, dimensions=[dimension])
                values = output.fetch(client, "dimension-values", query)
                discovered[dimension] = list(dict.fromkeys(
                    item["value"] for group in values if group["dimension"] == dimension
                    for item in group.get("values", [])
                ))
            filters = [[{"dimension": dimension, "values": [v], "operation": "In"}]
                       for v in discovered[dimension]]
            if not filters:
                output.record("metrics", dict(dates, metric=metric), "no filter values")
                continue
        for conditions in filters:
            for dims in breakdowns(metric, spec, extra):
                payload = dict(dates, metric=metric, granularity=spec["granularity"])
                if conditions:
                    payload["filter"] = conditions
                if dims:
                    payload["breakdown"] = dims
                if category == "Funnels":
                    name = conditions[0]["values"][0]
                    if steps.get(name) and spec["granularity"] == "None":
                        payload["filter"] = conditions + [
                            {"dimension": "FunnelStep", "operation": "In", "values": steps[name]}
                        ]
                groups = output.fetch(client, "metrics", payload)
                if metric == "FunnelUserTotalCount":
                    steps[name] = list(dict.fromkeys(
                        step["value"] for group in groups for step in group.get("breakdowns", [])
                        if step["dimension"] == "FunnelStep"
                    ))
        if benchmarks and metric in SLICES.keys() | LAG.keys() and category != "Economy":
            payload = dict(dates, metric=metric, endTime=f"{last}T00:00:00Z")
            output.fetch(client, "benchmarks", payload)


def weekly(metric, points, last, today):
    """Match weekdays across two consecutive fully observed weeks."""
    end = min(last, today - (LAG.get(metric, 0) + 1) * DAY)
    if metric.startswith("RFYD"):
        horizon = 28 if "D8To28" in metric else 7 if "D2To7" in metric else 1
        end = min(end, today - (horizon + 1) * DAY)
    # Allow up to three days of publication lag. Never bridge an internal gap.
    for _ in range(3):
        if end in points:
            break
        end -= DAY
    values = [points.get(end - n * DAY) for n in reversed(range(14))]
    if None in values:
        return None
    before, after = mean(values[:7]), mean(values[7:])
    return end, before, after, (after / before - 1) if before > 0 else None


def validate(endpoint, series):
    if not isinstance(series, list):
        raise QueryError("Invalid series list")
    for group in series:
        if not isinstance(group, dict):
            raise QueryError("Invalid series")
        if endpoint == "dimension-values":
            if not isinstance(group.get("dimension"), str) or not isinstance(group.get("values", []), list):
                raise QueryError("Invalid dimension")
            for item in group.get("values", []):
                if not isinstance(item, dict) or not isinstance(item.get("value"), str):
                    raise QueryError("Invalid dimension value")
            continue
        dims = group.get("breakdowns", [])
        if not isinstance(dims, list) or any(
            not isinstance(d, dict) or not isinstance(d.get("dimension"), str)
            or not isinstance(d.get("value"), str) for d in dims
        ):
            raise QueryError("Invalid breakdowns")
        if not isinstance(group.get("dataPoints", []), list):
            raise QueryError("Invalid data points")
        for point in group.get("dataPoints", []):
            try:
                date.fromisoformat(point["time"][:10])
            except (KeyError, TypeError, ValueError):
                raise QueryError("Invalid data point time") from None


def csv_label(value):
    text = str(value)
    return "'" + text if text.lstrip().startswith(("=", "+", "-", "@")) else text


def funnel_report(counts):
    lines = ["## Воронки", "", "[Все показатели по шагам](funnels.csv). "
             "Разница числа пользователей между соседними ID может отражать пропуск шага.", ""]
    for name, steps in counts.items():
        label = re.sub(r"[^\w .-]", "_", name)
        pairs = [(n, value, steps[n + 1]) for n, value in sorted(steps.items())
                 if value and steps.get(n + 1) is not None and 0 <= steps[n + 1] <= value]
        if not pairs:
            lines.append(f"- {label} — нет сопоставимых соседних шагов.")
        for n, before, after in pairs:
            lines.append(f"- {label} · шаг {n} → {n + 1} · {before:g} → {after:g} · "
                         f"потеря {before - after:g} ({1 - after / before:.1%}).")
    if not counts:
        lines.append("Нет данных о числе пользователей по шагам.")
    return lines + [""]


class Export:
    def __init__(self, directory, first, last, today):
        self.directory = directory
        self.first, self.last, self.today = first, last, today
        self.log = []
        self.daily = defaultdict(dict)
        self.funnels = defaultdict(dict)
        self.excluded = Counter()
        self.count = 0

    def record(self, endpoint, request, status, **fields):
        self.log.append(dict(endpoint=endpoint, request=request, status=status, **fields))

    def fetch(self, client, endpoint, request):
        try:
            data = client.query(endpoint, request)
            series = data["result" if endpoint == "benchmarks" else "response"].get("values", [])
            validate(endpoint, series)
        except QueryError as error:
            self.record(endpoint, request, "error", reason=str(error))
            if error.fatal:
                raise
            return []
        filename = f"{len(self.log) + 1:04d}.json"
        (self.directory / filename).write_text(json.dumps(data, ensure_ascii=False), encoding="utf-8")
        field = "values" if endpoint == "dimension-values" else "dataPoints"
        count = sum(len(group.get(field, [])) for group in series)
        self.record(endpoint, request, "ok" if count else "empty", file=filename, count=count)
        if endpoint != "dimension-values":
            for group in series:
                self.write_series(endpoint, request, group, filename)
        return series

    def write_series(self, endpoint, request, group, filename):
        metric = request["metric"]
        dims = group.get("breakdowns") or group.get("breakdownValue") or []
        granularity = request.get("granularity", "OneDay")
        overall = (endpoint == "metrics" and granularity == "OneDay" and not dims
                   and not request.get("filter") and not request.get("breakdown"))
        for point in group.get("dataPoints", []):
            self.count += 1
            value = point.get("value")
            numeric = type(value) in (int, float) and math.isfinite(value) and not point.get("stringValues")
            status = point.get("status", "")
            if metric.startswith("Funnel"):
                name = request["filter"][0]["values"][0]
                step = next((d for d in dims if d["dimension"] == "FunnelStep"), {})
                step_id = step.get("value", "")
                self.funnel_writer.writerow([
                    filename, csv_label(name), csv_label(step_id), csv_label(step.get("displayValue", "")),
                    metric, request["startTime"][:10], request["endTime"][:10], granularity,
                    point["time"][:10], value if numeric else "", csv_label(status),
                ])
                if metric == "FunnelUserTotalCount":
                    counts = self.funnels[name]
                    if re.fullmatch(r"[0-9]{1,9}", step_id):
                        n = int(step_id)
                        valid = numeric and status in ("", "Valid") and n not in counts
                        counts[n] = value if valid else None
            self.writer.writerow([
                filename, endpoint, self.categories[metric], metric, granularity, point["time"][:10],
                value if numeric else "", json.dumps(point.get("stringValues", []), ensure_ascii=False),
                json.dumps(status), json.dumps(request.get("filter", []), ensure_ascii=False),
                json.dumps(dims, ensure_ascii=False), json.dumps(point.get("metadata", {})),
            ])
            if overall:
                day = date.fromisoformat(point["time"][:10])
                points = self.daily[metric]
                if day in points or not numeric or status not in ("", "Valid"):
                    self.excluded[metric] += 1
                    points[day] = None
                else:
                    points[day] = value

    def run(self, client, universe, selected, extra, benchmarks):
        aborted = None
        self.categories = {name: spec["category"] for name, spec in selected.items()}
        with (
            (self.directory / "points.csv").open("w", encoding="utf-8-sig", newline="") as file,
            (self.directory / "funnels.csv").open("w", encoding="utf-8-sig", newline="") as funnels,
        ):
            self.funnel_writer = csv.writer(funnels)
            self.funnel_writer.writerow(["file", "funnel", "step_id", "step_name", "metric", "start_utc",
                                         "end_exclusive_utc", "granularity", "date_utc", "value", "status"])
            self.writer = csv.writer(file)
            self.writer.writerow(["file", "endpoint", "category", "metric", "granularity", "date_utc", "value",
                                  "text_json", "status_json", "filter_json", "dimensions_json", "metadata_json"])
            try:
                collect(client, selected, self.first, self.last, self.today, extra, benchmarks, self)
            except QueryError as error:
                aborted = str(error)
            except KeyboardInterrupt:
                aborted = "Interrupted"
        manifest = dict(universe=universe, first=str(self.first), last=str(self.last),
                        selected=list(selected), aborted=aborted, requests=self.log)
        (self.directory / "manifest.json").write_text(
            json.dumps(manifest, indent=2, ensure_ascii=False), encoding="utf-8")
        self.report(universe, selected, aborted)
        return 1 if aborted or any(r["status"] == "error" for r in self.log) or not any(
            r["endpoint"] == "metrics" and r["status"] == "ok" for r in self.log
        ) else 0

    def report(self, universe, selected, aborted):
        statuses = Counter(r["status"] for r in self.log)
        received = {r["request"]["metric"] for r in self.log
                    if r["endpoint"] == "metrics" and r["status"] == "ok"}
        shortened = sorted({r["request"]["metric"] for r in self.log
                            if r["request"].get("startTime", "")[:10] > str(self.first)})
        lines = [
            f"# Roblox · {universe} · {self.first} — {self.last} UTC", "",
            f"Получены точки для {len(received)} из {len(selected)} метрик. "
            f"Всего строк в [CSV](points.csv) — {self.count}.",
            "Статусы запросов и пропусков — " + ", ".join(f"{k} {v}" for k, v in statuses.items()),
            "Даты и фильтры каждого запроса есть в [журнале](manifest.json). "
            "Обнаружение событий, валют и воронок ограничено ответом Roblox.", "",
        ]
        if aborted:
            lines.append(f"**Сбор прерван — {aborted}.** Проверьте доступ и лимиты.\n")
        if shortened:
            lines.append(f"Из-за срока хранения сокращён период у {len(shortened)} метрик.\n")
        if "Funnels" in self.categories.values():
            lines.extend(funnel_report(self.funnels))
        rows = {}
        for metric, points in self.daily.items():
            change = weekly(metric, points, self.last, self.today)
            if change:
                rows[metric] = change
        lines += [
            "## Что проверить", "",
            "Сравнение двух соседних недель по средним дневным значениям в единицах API. "
            "Указан последний день каждой пары недель. Изменения относительные. "
            "Пропуски, повторы, текст, прогнозы и ненадёжные точки исключены. "
            f"Отброшено точек в общих рядах — {sum(self.excluded.values())}.", "",
        ]
        checks = {
            "DailyActiveUsers": "Сравните новых и вернувшихся игроков, затем источники трафика.",
            "DailyRevenue": "Сопоставьте число плательщиков, доход на плательщика и источники выручки.",
            "ForwardD1Retention": "Проверьте состав новых когорт по источникам и потери на шагах обучения.",
            "ForwardD7Retention": "Сравните зрелые когорты и изменения D1 за те же даты.",
            "ForwardD30Retention": "Сопоставьте даты когорт с обновлениями игры.",
            "AverageSessionLengthMinutes": "Проверьте разбивку по платформам, FPS и сбои.",
            "ClientCrashRate15m": "Сравните платформы и версии плейса за тот же период.",
            "QualifiedEndToEndCVR": "Сравните показы и квалифицированные запуски по источникам.",
            "PayingUsersCVR": "Проверьте динамику платящих игроков и DAU по платформам.",
        }
        signals = [(abs(row[3]), metric) for metric, row in rows.items()
                   if metric in checks and row[3] is not None and abs(row[3]) >= 0.05]
        for _, metric in sorted(signals, reverse=True)[:5]:
            end, old, new, delta = rows[metric]
            lines.append(f"- **{metric}** до {end} · {old:.5g} → {new:.5g} ({delta:+.1%}). {checks[metric]}")
        if not signals:
            lines.append("Нет сопоставимых ключевых показателей со сдвигом от 5%.")
        lines += ["", "Порог 5% помогает выбрать темы для проверки. Он не доказывает значимость или причину.",
                  "", "## Общие дневные ряды", "", "| Метрика | До UTC включительно | Было | Стало | Δ |",
                  "|---|---|---:|---:|---:|"]
        for metric, (end, old, new, delta) in sorted(rows.items()):
            pct = "—" if delta is None else f"{delta:+.2%}"
            lines.append(f"| {metric} | {end} | {old:.6g} | {new:.6g} | {pct} |")
        lines += ["", "Без полной пары недель в общих рядах — " +
                  (", ".join(sorted(self.daily.keys() - rows.keys())) or "нет"),
                  "", "Без данных по метрике — " + (", ".join(sorted(selected.keys() - received)) or "нет")]
        if statuses["error"]:
            lines += ["", "## Ошибки", ""]
            for index, item in enumerate(self.log, 1):
                if item["status"] == "error":
                    lines.append(f"- #{index} {item['endpoint']} · {item['request']['metric']} · {item['reason']}")
        (self.directory / "report.md").write_text("\n".join(lines) + "\n", encoding="utf-8")


def main():
    metrics = catalog()
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--days", type=int, default=56, help="Number of days through --end (default 56)")
    parser.add_argument("--end", type=date.fromisoformat, help="Last full UTC day YYYY-MM-DD (default yesterday)")
    parser.add_argument("--metric", action="append", help="Metric name, repeat to select several (default all)")
    parser.add_argument("--breakdown", action="append", default=[], help="Extra dimension, repeatable")
    parser.add_argument("--benchmarks", action="store_true", help="Add experimental benchmarks for key metrics")
    parser.add_argument("--list", action="store_true", help="List the offline catalog and exit")
    parser.add_argument("--bb", action="store_true", help="Request missing or rejected credentials securely in BB")
    parser.add_argument("--check-access", action="store_true", help="Verify read access without creating an export")
    args = parser.parse_args()
    if args.list:
        for name, spec in metrics.items():
            print(name, spec["category"], spec["granularity"], spec["retention_days"], spec["breakdowns"], sep="\t")
        return 0
    now = datetime.now(UTC)
    today = now.date()
    last = args.end or today - DAY
    if not 1 <= args.days <= 400 or last >= today or last < date(2006, 1, 1):
        parser.error("Use 1–400 days and an end date before today UTC, from 2006 onward.")
    if args.metric and set(args.metric) - metrics.keys():
        parser.error("Unknown metric. See --list.")
    selected = {name: metrics[name] for name in args.metric} if args.metric else metrics
    for dim in args.breakdown:
        if not any([dim] in breakdowns(name, spec, [dim]) for name, spec in selected.items()):
            parser.error("Unsupported extra breakdown for this selection. See --list.")
    try:
        universe, client = check_access(today, args.bb)
        if args.check_access:
            print("Roblox analytics read access verified.")
            return 0
        directory = ROOT / "analytics" / universe / now.strftime("%Y%m%dT%H%M%S%fZ")
        directory.mkdir(parents=True)
        print(f"Export: {directory}", flush=True)
        output = Export(directory, last - (args.days - 1) * DAY, last, today)
        code = output.run(client, universe, selected, args.breakdown, args.benchmarks)
        print(f"{output.count} rows. See report.md and manifest.json.")
        return code
    except (OSError, UnicodeError):
        sys.exit("Cannot read .env or write the export. Check permissions and UTF-8 encoding.")
    except (MissingCredentials, QueryError) as error:
        sys.exit(str(error))


if __name__ == "__main__":
    sys.exit(main())
