---
name: poll-pr-actions
description: >-
  Polls GitHub Actions checks on a Pull Request on a recurring timer until all
  checks pass or are deemed unresolvable, automatically re-running suspected
  flakes, fixing and pushing PR code issues in an isolated worktree, and
  reporting concise status updates in chat. Use when the user asks to poll,
  watch, or monitor GitHub Actions / CI checks on a PR.
---

# Poll PR GitHub Actions

Monitors a GitHub Pull Request's checks on a timer until every check has either
passed (or been skipped) or been deemed **unresolvable**.

## Defaults (Overridable by User Prompt)

*   **Poll interval**: 20 minutes (1200 seconds), unless otherwise specified.
*   **Flake retry cap**: `3` consecutive failed runs of the same check before
    deeming it **unresolvable**.
*   **AutoFix retry cap**: `3` consecutive fix commits for the same failure
    before deeming it **unresolvable**.
*   **Code failure handling**: `AutoFix` (diagnose, fix, verify locally, commit,
    push, and continue polling).
*   **Reporting**: Concise chat message on each poll (`ChatOnly`), timestamped
    in Eastern Time (`TZ=America/New_York`).

## Procedure

### 1. Identify the Target PR

*   If the user specified a PR number, URL, or `@`-mentioned PR, use that PR and
    its `owner/repo`.
*   Otherwise, detect the PR for the current git branch:
    ```bash
    gh pr view --json number,url,headRefName
    ```
    If no PR is found for the current branch, stop and ask the user which PR to
    poll.

### 2. Poll Current Status and Timestamp

Fetch the current Eastern Time and the PR's check statuses in one command:

```bash
TZ=America/New_York date '+%a %b %-d, %Y %I:%M:%S %p %Z' && gh pr checks <PR_NUMBER> --repo <OWNER/REPO>
```

> **Note on exit codes**: `gh pr checks` returns exit code `0` when all checks
> pass, `8` when one or more checks are still pending, and `1` when one or more
> checks have failed. Treat exit codes `0`, `1`, and `8` as normal status
> results (not command errors).

### 3. Triage Failed Checks

For each check that has failed (and has not already been deemed **unresolvable**
in an earlier poll), inspect its failure logs to determine the cause:

```bash
gh run view <RUN_ID> --repo <OWNER/REPO> --log-failed
```

Classify each failure into one of three categories:

#### A. Suspected Flake (transient infra/network/timeout/unrelated flaky test)

1.  Increment that check's **consecutive flake failure count**.
2.  If the count is **less than 3**:
    *   Re-run only the failed jobs:
        ```bash
        gh run rerun <RUN_ID> --repo <OWNER/REPO> --failed
        ```
        (If `--failed` is unsupported for that run, fall back to
        `gh run rerun <RUN_ID> --repo <OWNER/REPO>`.)
    *   Continue polling.
3.  If the count reaches **3 consecutive failed runs**:
    *   Deem the check **unresolvable** and stop retrying it.

#### B. Problem With Code Changed in the PR (compile, lint, format, docgen, or PR-caused test failure)

1.  Check that check's **AutoFix attempt count**.
2.  If **3 consecutive AutoFix commits** have already been pushed for the same
    failure without resolving it:
    *   Deem the check **unresolvable** and stop pushing further fixes.
3.  Otherwise, increment the AutoFix attempt count and apply the fix:
    *   Find where the PR's head branch (`headRefName`) is checked out using
        `git worktree list`.
    *   If the PR branch is already checked out in the current directory or an
        existing worktree, work in that directory.
    *   If the PR branch is **not** checked out anywhere locally, create a new
        git worktree for it (e.g.,
        `git fetch origin <BRANCH> && git worktree add <WORKTREE_PATH> <BRANCH>`)
        so the user's current checkout is never modified or switched.
    *   Diagnose and fix the issue, following any repository instructions (such
        as `AGENTS.md`, formatting, docgen, and relevant local tests).
    *   Commit and push the fix to the PR branch.
    *   Reset consecutive **flake** failure counts for checks that will re-run
        on the new commit, and continue polling.

#### C. Non-Actions or External Check Failure

*   If a failing check cannot be re-run automatically and is not a PR code
    issue (e.g., `cla/google`, external security/policy scanners), deem it
    **unresolvable** immediately and report the reason.

### 4. Decide Whether to Stop or Schedule the Next Poll

*   **Stop polling** when **every** check on the PR has either:
    *   **Passed** (or been skipped/neutral), OR
    *   Been deemed **unresolvable** —
    and no checks are pending/in-progress and no re-runs or fix commits were
    just triggered.
*   **Continue polling** otherwise: schedule the next poll after the poll
    interval (default 20 minutes), carrying forward all state needed for the
    next poll:
    *   Skill reminder (`/poll-pr-actions`)
    *   PR number, `owner/repo`, and PR branch name
    *   Next poll number and poll interval
    *   Per-check consecutive flake failure counts
    *   Per-check AutoFix attempt counts
    *   Checks already deemed **unresolvable** (with brief reasons)
    *   Worktree path in use (if any)

### 5. Post a Concise Chat Update

On **every** poll, send a brief, scannable chat message with:

1.  **Header**: Poll number and current Eastern Time (e.g.,
    `**Poll #1** — **Fri Nov 27, 2026 04:20:19 PM EST**`).
2.  **Status**: Counts of passed, pending, failing, and unresolvable checks,
    with a link to the PR.
3.  **Details & Actions Taken**: Briefly list pending/failing checks, any flake
    re-runs triggered (with attempt `N/3`), any AutoFix commits pushed (with
    commit SHA and summary), and any checks newly deemed **unresolvable**.
4.  **Next Step**: Either when the next poll is scheduled (e.g.,
    `Next poll: Scheduled in 20 minutes.`) or a clear **Polling Stopped** final
    summary explaining whether all checks passed or which checks were deemed
    unresolvable.
