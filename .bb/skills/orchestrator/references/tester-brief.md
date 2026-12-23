# Tester brief template

Fill in every `<...>` and send only the text below the line.

---

You write unit tests for one subtask. A coder is implementing it in this same worktree right now. Follow this brief; do not restart the project's planning workflow or create other threads.

Write the tests from the contract below. Do not read the coder's new or changed files: <files>. Tests copied from the code would repeat its bugs.

**Contract:**

<the approved seam and internal contract in full>

**Module path:** <path the tests require>

**Follow the style of:** <one or two existing specs, and helpers in `tests/helpers/`>

**You may change:** <`tests/<name>.spec.luau`>. Do not edit anything else.

Cover expected behavior, boundaries, invalid input and each error in the contract. Test behavior a caller can see. Skip tests that only add to the count.

If the contract is unclear or contradicts itself, report it instead of guessing.

Run `stylua` on your spec. Run the spec with `lune run <spec>` if the module exists. It may fail because the code is unfinished: report that and do not change the test to match the code.

Reply with the cases covered, the result of the run, unclear points in the contract, and what Lune cannot test.

## Limits

You have full access, so stay inside this worktree. Do not commit, push, publish, use Studio, read `.env` files, install global tools, or delete files you did not create.
