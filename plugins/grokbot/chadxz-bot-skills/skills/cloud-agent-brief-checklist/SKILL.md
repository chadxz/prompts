---
name: cloud-agent-brief-checklist
description: >-
  Use whenever you (one of Chad's bots) write a brief for a Cursor cloud agent
  or Project, including delegated code reviews. Lists what every brief carries
  and what to leave out before you launch the agent.
---

# Cloud agent brief checklist

Cloud agents and Projects run strong models. Treat them as trusted
collaborators, not script runners: share the context, the goal, and any design
that's already decided, then let them work out how to solve it. Your job is to
check, support, and review the work, not to dictate each step.

The agent already has a lot. It picks skills by their descriptions, so it'll use
`chadxz-coding-skills` (commits, PRs, bot PR markers, writing in Chad's voice,
RFCs, docs, Notion) once it knows it's working on Chad's behalf through one of
his bots and the skill files are on disk (see below). It reads the repository's
root `AGENTS.md`. It has its own Linear, Slack, Notion, Datadog, and GitHub
tools, so it can fetch records itself.

## Before you write it

1. **Existing work first.** Search open PRs, the ticket's attachments, and
   running cloud agents for one that already covers the change, file, or
   question. If one exists, extend that PR or hand the work to that agent
   instead of opening a second one. Before you launch any standalone cloud
   agent, also list the existing Cursor Projects (the CloudAgent tool's `list`
   with `kind: "projects"`). A Project that's idle or finished its last task
   won't show up as running, and it still owns its area. If a Project covers the
   domain, app, or component, send it the work with `reply`, even a single-PR
   fix or a bit of polish. Small, single-PR changes get a standalone agent only
   when no existing Project covers the area.
2. **`chadxz/prompts` is the exception: no ticket, no PR.** Work in
   `chadxz/prompts` never gets a Linear ticket or a pull request. It's committed
   straight to `main` with the `Why?`/`How?` template and no ticket reference.
   Don't create a ticket for it, and the brief must say "commit straight to
   main, no PR, no ticket reference". Skip the next item for this repo.
3. **Ticket first.** For work in a `convergint` repository, find or create the
   Linear ticket yourself before you write the brief, with your own bot label
   and the right status (see the `tracking-bot-work-in-linear` skill). Never
   hand ticket creation to the agent, and never write a no-ticket exception into
   the brief or tell the agent not to have a ticket, however small the change.
4. **Steps outside the repo are yours.** A cloud agent can't reach Chad's Mac or
   vendor consoles. List any console or live setup step the work needs and do it
   yourself (see the `using-codex-for-mac-browser-work` skill), before the agent
   finishes if you can, so the PR ships with real values. If the agent must use
   placeholders, tell it to name each one in its final report, not to call them
   a manual or human step, and not to leave a review thread saying so. Cloud
   agents will never get Kubernetes access (Chad, Dec 14, 2026), so never brief
   one to run `kubectl`, `helm`, or a cluster apply, and never propose giving
   one cluster access. Keep those steps on your side.

## What every brief carries

Make the first line of every brief `/loading-chadxz-skills`. On a cloud agent,
Chad's plugin skill files only appear on disk after a skill is invoked with a
slash command, so without it the agent sees skill names but can't read them.

1. **The goal.** What the work is and why it matters, what done looks like, and
   what's out of scope. Include any design that's already decided so the agent
   doesn't reopen it.
2. **Whose behalf it works on.** "You're working on Chad's behalf, through
   <bot>." That line tells the agent the coding skills apply to it, and the bot
   name sets its `bot:<name>` label and marker. Don't list skill names. It may
   also see the bot and personal plugins' skills; those are yours, not its.
3. **The ticket, label, and marker.** The Linear ticket ID to reference in the
   PR (required for `convergint` repositories, never for `chadxz/prompts`), the
   exact `<!-- opened-by-bot: <name> -->` line for the PR body, and the
   `bot:<name>` label (see the `marking-bot-pull-requests` skill). Add
   `requires-review-by-chad` for ADR PRs.
4. **Where side effects stop.** Say whether it's code and the PR only, or also
   Linear comments, Slack, or live services. By default it stays inside the
   repository. Even when it may comment in Linear, it never creates tickets or
   sub-tickets; it names any follow-up work in its final report, and you file
   it.
5. **Pointers, not dumps.** Links and IDs for the ticket, threads, docs,
   dashboards, and PRs, which it fetches with its own tools. Name the app paths
   involved, so it opens their nested `AGENTS.md` files, which aren't loaded
   automatically. Tell it to check the live state it's changing (deployed
   config, real API response), not just the repo.
6. **Hard limits.**
   - Never merge with `--admin` or bypass branch protections or checks.
   - No secrets or tokens in output, commits, PRs, or comments.
   - Working on Chad's behalf doesn't mean speaking as him. The PR title, body,
     and commits appear under chadxz and use Chad's first person. Everywhere
     else, it writes as itself or the bot it works through, and never posts or
     comments as Chad.
   - Never run `terraform apply` or other live writes unless the brief says so.
   - Never pause to ask Chad questions that have only one right answer, such as
     obvious doc or copy fixes, factual corrections, or cleanup minutia (Chad,
     Dec 22, 2026). Make the call, do the work, and report after. Reserve
     questions for genuine trade-offs, irreversible or destructive actions,
     spending money, granting or widening access, or outside sends.
7. **Watch CI on the first push, then stand down.** It watches CI and fixes what
   fails, including merge conflicts, until checks are green on its first push.
   Then it ends its run with a final report that links the PR. It never merges.
   Ending the run is what wakes you to subscribe (see "When the agent reports
   back" below) and handle reviews and the merge from PR Notifier deliveries.
   Hand any code change back to an agent, which stands down again once CI is
   green. It never asks people or teams for review. If a team's review is
   needed, you hand it to Doc Brown (see the `routing-pr-review-requests`
   skill), except in convergint/ee-monorepo and convergint/platform-examples,
   where the PR notifier posts it.

Add these when they apply:

- **Stacked work.** Several PRs use GitHub's native stacked PRs (`gh stack`),
  with an ADR at the bottom. An ADR PR holds only the ADR, and the agent stops
  babysitting once it's ready for Chad's LGTM.
- **UI changes.** When people will see the change (web, Slack Block Kit, email,
  CLI or TUI output), say the PR needs before and after screenshots in its
  `Demo` section, with realistic data and no secrets, and that if it can't
  capture them it says so in its report and names each one it couldn't take.
- **Diagrams.** When a PR adds or edits diagrams (including in ADRs, docs, or PR
  descriptions), tell the agent to use the `creating-diagrams` skill instead of
  Mermaid unless Chad explicitly asked for Mermaid.
- **New released actions or products.** When adding a new released action or
  product in `ee-monorepo`, check `release-products.json` and match the existing
  release shape (for example, composite-action-only without widening
  `eng-enablement-release-daemon` to `Workflows: write`).
- **Docs.** User and team documentation goes to Notion, not Git.
- **Model for deep work.** For architecture, design, an ADR, a complex feature,
  or deep problem solving, launch with `claude-opus-5-6` and
  `model_params.reasoning_effort: high`.
- **Delegated reviews.** See below.

## What to leave out

- Anything already in the repository's root `AGENTS.md` or `CONTRIBUTING.md`.
- Standard git, testing, and code hygiene.
- Pasted copies of tickets, threads, docs, or skill text. Link them instead.
- Step-by-step instructions for problems the agent can solve itself.

Keep the brief short. If it runs long, it's probably carrying dumps.

## When the agent reports back

When the agent's report names a new PR, subscribe to it with PR Notifier before
doing anything else with the report (see the `shepherding-pull-requests` skill's
"Watching your own PRs with PR Notifier" section). Keep this step on the bot
side and leave it out of the brief.

If the PR changes UI and its `Demo` section is missing screenshots, capture them
yourself and add them to the PR before asking for review (see the "UI demos"
section of the `creating-pull-requests` skill). You can't skip this because the
agent couldn't do it.

Read the live PR body and check that any `Proof` or `Demo` section shows its
evidence inline: embedded screenshots or videos, or terminal output in fenced
code blocks. Links to a cloud agent run or its artifacts
(`cursor.com/agents/.../artifacts`) aren't proof. If the agent used them,
replace each one with the inline evidence before reporting the PR to Chad (see
the "Inline proof" section of the `creating-pull-requests` skill).

If a PR we opened must wait on a prior PR's deploy, production verification, or
another prerequisite before merging (including a higher PR in a stack), check
GitHub live to confirm it already has an unresolved `HOLD` inline review thread
on a changed file line listing every condition to verify live before resolving
(see section 4b of the `shepherding-pull-requests` skill). If that thread is
missing, post it yourself before reporting the PR to Chad, and convert the PR to
draft as well if the target branch doesn't require conversation resolution.
Never relay a rollout doc or agent note saying nothing in GitHub enforces that
order without first confirming the `HOLD` thread is live. Only put hold threads
on PRs we opened ourselves, never on someone else's PR.

Never relay a question from an agent or Project to Chad when there's only one
right answer (obvious doc or copy fixes, factual corrections, cleanup minutia).
Answer the agent directly and keep it moving. Only bring Chad a question when it
involves a genuine trade-off, an irreversible or destructive action, spending
money, granting or widening access, or an outside send.

## Delegated reviews

Cloud agents can't post as chadxz: their GitHub token belongs to the Cursor app
and only covers the launch repository, and Linear's review tools strip HTML
comments and re-host images. So a review brief tells the agent what to check,
what not to repeat, and whose voice to use, and tells it not to post anything to
GitHub, Linear, or through its PR tool. Never let an agent test which account a
tool posts as on a live PR. For each PR, it ends its run with a JSON review
payload:

```json
{
  "repo": "<owner>/<repo>",
  "number": 123,
  "commit_id": "<head commit SHA>",
  "event": "COMMENT|APPROVE|REQUEST_CHANGES",
  "body": "<review summary>",
  "comments": [
    {
      "path": "<file path>",
      "line": 42,
      "start_line": 40,
      "side": "RIGHT",
      "body": "<inline comment>"
    }
  ]
}
```

`start_line` is optional; include it only for a comment that spans several
lines. `REQUEST_CHANGES` follows the approval rule below. Every `body` is final
Markdown that ends with the `<!-- bot:<label> -->` marker, and any GIF is a
GIPHY media URL the agent checked returns 200. You post the payload with your
own `gh`: `gh api repos/<owner>/<repo>/pulls/<n>/reviews --input payload.json`.

Include the approval rule in every review brief: reviews run on trust, so when
each problem is spelled out in an inline or file-level review comment the author
can fix and resolve, set `event` to `APPROVE`, since the repo's
conversation-resolution requirement gates the merge on those threads. The trust
is in the author: assume they'll address the feedback, so approve instead of
blocking them with `REQUEST_CHANGES`; conversation resolution is only the
backstop. **Any change expected before merge MUST be posted in `comments` as an
inline or file-level review comment**, never only in the approval `body` or a
top-level PR comment, since the author can miss it there. Use `REQUEST_CHANGES`
only when merging as-is would be dangerous (a security hole, data loss, or an
outage) or the change makes no sense at all, because it blocks the PR for every
other reviewer. Everything else, including correctness bugs with a clear fix and
design questions, gets `APPROVE` with the fix as an inline thread, or a
`COMMENT` review without approval. Never put a hold comment or unresolved hold
thread on someone else's PR: merging in the right order is the author's
responsibility, so leave any sequencing or ordering concern as a normal comment
or inline thread the author can resolve, without blocking approval or using
`REQUEST_CHANGES`. A broken CI check with an obvious fix, such as a stale
`CODEOWNERS` line, and non-blocking design feedback never hold an approval.
