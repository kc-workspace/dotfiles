# Workflow

How an epic or a story of this repository is built with agents in Orca: one orchestrator, a
developer worker, an independent tester worker, and the owner, who approves before anything
merges. Any Orca agent session can be the orchestrator: load the `orchestration` skill
(`orca skills get orchestration`) and follow this file. The rules every worker follows are in
[AGENTS.md](../AGENTS.md); this file only adds how the work moves between agents.

## Roles

- **Owner**: gives the epic, makes product decisions (scope, naming, behavior, trade-offs), tests
  the result and approves the merge. The only one who can allow a worker's permission prompt.
- **Orchestrator**: clarifies the request, briefs and starts the workers, runs the loop, opens the
  pull request and reports. Reads files and git state to brief well and check reports, and does
  nothing else:
  - never edits tracked files, runs the suites to produce results or commits, even for a small
    follow-up: a tweak goes to the developer worker
  - never uses in-process subagents (the Agent / Task tool) for developer or tester work: the
    owner watches and steers workers in Orca, and subagents do not show up there
  - never guesses a product decision: asks the owner, with a recommendation
- **Developer worker**: implements in the epic's worktree, adds tests, updates the docs of what it
  changed, runs the checks and commits (signed, conventional commit message) without pushing.
- **Tester worker**: a new worker in the same worktree, never a follow-up of the developer, so the
  review stays independent. Gets the acceptance criteria, not the developer's conclusions. Tries to
  break the change, fixes nothing, leaves the worktree clean.

## Flow

The loop is always developer, then tester, then owner. Nothing reaches the owner before the tester
passes it, and every later change (the owner's comments included) goes around the loop again.

1. **Clarify.** Check the facts first (code, `docs/REDESIGN.md`, CI config), then ask the owner
   what is theirs to decide, with a recommendation.
2. **Developer.** `worker-start` creates the epic's worktree from `origin/main` and the worker in
   one step. Pass the base there: Orca cannot change a worktree's base later. Do not create
   checkouts by hand (`git worktree add`, `orca worktree create`).

   ```shell
   orca orchestration worker-start --environment local --worktree new-child --repo <repo> \
     --name <short-name> --base-branch origin/main --agent claude \
     --spec-file <file> --item <n>
   ```

3. **Tester.** A new worker in the same worktree (`--worktree <selector>`). It runs both suites
   and `mise run linters` on the host and the source suite in the alpine, ubuntu and debian
   sandbox containers, tries bad input, the flag off and the host guard, mutates new test code, and
   runs the commands the docs give. It reports each defect with steps to reproduce it.
4. **Fix loop.** Send defects to the developer with `orca orchestration send --to
   dispatch:<dispatch_id>`, with the scope of the fix ("fix it in the template, do not weaken the
   check"). Then the same tester checks again, with a full regression. Repeat until it passes or a
   defect needs the owner.
5. **Report.** Ask the owner to test and approve: see [Reports](#reports).
6. **Owner comments.** Back to step 4: developer, same tester, report again.
7. **Owner approves.** Push the branch and open the pull request into `main`. Mergify merges the
   owner's pull requests once the required checks `lite` and `full` pass, so opening it is merging
   it: open it only after approval, or as a draft to hold it. Watch it
   (`orca automations watch-pr`) until it merges, then report the merge and close the item.

## Working with workers

- Link every worker to the epic's item with `--item`.
- Write specs and message bodies to files and pass `--spec-file` / `--body-file`. After starting a
  worker, end the turn: Orca wakes the orchestrator. Never poll.
- A worker asks with `orca orchestration ask`. Answer with `orca orchestration reply --id
  <message_id>` when the spec or the owner's decisions settle it. Otherwise ask the owner on the
  item, with a recommendation, and tell the worker to wait:
  `orca orchestration send --to dispatch:<dispatch_id> --thread-id <message_id> --subject 'Asking
  the owner'`.
- A permission prompt of a worker is the owner's to allow. The orchestrator may deny one with
  `orca orchestration deny` and a reason.
- The repository has no `orca.yaml` and no Orca setup hooks, so `worker-start` needs no `--setup`.
  If one is added, pass `--setup run` or ask the owner to approve its commands.
- An `orca` command that fails with `runtime_access_denied` was blocked by the shell sandbox:
  rerun that one command outside it.

## Every worker spec

Point at files instead of retyping them. Each spec holds:

- The goal, the acceptance criteria, what the owner already decided, and what the worker may edit
  (the developer: the epic's files, then a commit; the tester: nothing tracked).
- Read first: `AGENTS.md`, `README.md`, `CONTRIBUTING.md`, `docs/REDESIGN.md`, `docs/SANDBOX.md`.
  They hold the sandbox rules, the host guard, the feature flag model and the test and lint
  commands.
- This flow is the "owner asks" that `AGENTS.md` requires before a commit. Never push.
- Docker and `mise run sandbox:*` need the shell sandbox off for those commands only (it blocks
  the docker socket); so may a commit when the worktree's git directory is read-only there.
  Everything else stays sandboxed.
- Other sessions may run sandbox containers: check `docker ps` first, never reuse, change or stop
  a container you did not start, and stop by target (`mise run sandbox:stop` alone stops all).
- Look versions and documentation up instead of trusting memory.
- If a login or a signature fails, stop and report. Never commit unsigned.
- `worker_done`: `succeeded` when the work ran to the end, even with failing tests or defects (list
  them); `failed` only when it could not finish (no access, broken environment, login or
  signature failure).
- Anything the spec does not settle: `orca orchestration ask` with the options and a
  recommendation, then wait.

## Reports

- Lead with what the owner gets: what changes on the machine, what they see and do. Then where to
  check: the branch or pull request, the Orca workspace, and the exact commands to test with. No
  history of rounds and no commit-by-commit list.
- Separate what the tester verified from what it did not (macOS has no sandbox container; a GitHub
  workflow cannot run locally). A worker's report is a claim until the tester has checked it.
- Say when a test fails or a step was skipped, with the output.
- Report at the points that matter: questions before starting, the tester's verdict, anything that
  changes the plan. Decisions left for the owner go on the item, with a recommendation.
