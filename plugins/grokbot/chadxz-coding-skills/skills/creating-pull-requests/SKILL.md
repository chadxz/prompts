---
name: creating-pull-requests
description: >-
  Creates single or stacked pull requests, opened ready for review by default,
  using Chad's commit template, PR conventions, and writing voice. Use when
  asked to create, open, write, format, or publish a pull request, including
  GitHub alert callouts, GitHub native stacked pull requests, or a commit and PR
  together, including in Cursor cloud agent runs.
---

# Creating Pull Requests

Create and publish either a single pull request or a stack of them. Open every
newly created pull request ready for review. Use a draft only when the user or
brief explicitly asks for one.

Exception: don't open a pull request for `chadxz/prompts`; commit changes
straight to `main` with no PR and no ticket.

The PR title and body show up under Chad's GitHub account, so write them in
Chad's first person and never name Chad in the third person.

The `creating-commits` skill owns the message content contract, commit
mechanics, staging, voice, and ticket handling. Read it before drafting and
apply the PR overrides below.

## Workflow

1. If the work spans several dependent PRs, use the stacked pull request
   workflow below instead. When a consumer PR needs a separate shared-library
   fix, stack it on the fix PR or keep it in draft until the fix merges, main is
   merged in, and staging is re-verified.
2. If currently on the default branch, create a new branch before committing,
   following the environment's branch naming rules.
3. At the publication boundary, re-read this skill and the `creating-commits`
   skill if the conversation was compacted or the task was redirected after
   either skill was read.
4. Check the implementation's scope as described below. Draft the complete,
   unwrapped PR body and check it against the publication checklist.
5. Create the commit from that prepared title and body through the
   `creating-commits` skill, hard-wrapping only the commit body.
6. Push the branch.
7. Open the PR with the prepared title and body, plus the
   `<!-- opened-by-bot: <name> -->` line from the brief on its own line in the
   PR body (it stays out of the commit message). In a Cursor cloud agent run,
   use the run's pull request tool and open it ready for review. Elsewhere, use
   `gh pr create --title <title> --body <body>`, never `--fill`. Pass `--draft`
   only when the user or brief explicitly asks for a draft.
8. Apply the labels from the brief, such as `bot:<name>`, plus
   `requires-review-by-chad` on ADR pull requests (see below and the
   `marking-bot-pull-requests` skill).
9. If this PR we opened must wait before merging on a prior PR's deploy or
   production verification, an infrastructure apply, a secret or permission, a
   date, or another prerequisite, post an unresolved `HOLD` inline review thread
   on a changed file line right away (see "Holding a PR from merging" below).
10. Read the live PR with
    `gh pr view <url> --json isDraft,title,body,labels,url` and compare it with
    the requested draft state, prepared title, body, labels, and publication
    checklist before reporting success.
11. When you work from a brief, watch the PR for as long as it says, usually
    until CI is green on your push, then end the run with a report that links
    the PR. Fix what comes up while you watch, including merge conflicts. Before
    you merge or report the work as done, run the real path live, as the
    `shepherding-pull-requests` skill's "Test the real path before merging or
    saying done" rule says. Never merge it yourself unless explicitly asked.
    Never ask people or teams for review in Slack or by @-mentioning them on the
    PR; the bot that launched you routes review requests. When you ask Cursor
    Bugbot (`bugbot run`) or Codex (`@codex review`) to review again, fix every
    open finding in one batch, push once, wait for CI to pass, then ask once.
    Don't ask while a review is pending or CI is running, or more often than
    every 30 minutes, and don't ask again for a commit that only fixes nits or
    touches nothing a reviewer flagged. ADR and docs-only PRs get a single pass.

## ADR Pull Requests

Major features and architectural decisions get documented as an ADR
(architecture decision record). This applies to any PR whose sole or primary
deliverable is an ADR or the documentation of a major feature or architectural
decision.

- Write the ADR itself with the `writing-adrs` skill.
- Keep the PR standalone: ADR content only. Don't bundle the implementation of
  that decision into it; implementation goes in a separate PR. If that PR is
  opened before the ADR merges, stack it on the ADR PR with `gh stack`, with the
  ADR at the bottom of the stack.
- ADRs are team decisions, so don't attribute them. Leave out decided-by,
  approved-by, and deciders lines, and never credit a person or team with the
  decision ("Chad decided", "per Chad"). The template's date field holds the
  date, so the status line is just the status, with no repeated date and no
  attribution.
  - Bad: "Status: Accepted. Decided by Chad on 2026-11-16."
  - Good: "Status: Accepted"
- Add the `requires-review-by-chad` label in addition to any `bot:<label>`. If
  the repository doesn't have it yet, adding it through the PR labels API
  creates it, the same as bot labels.
- Leave it unmerged until Chad posts LGTM, even with green checks and other
  approvals. Your watch ends when the PR is ready for Chad's LGTM.
- Exception: an editorial fix to an existing ADR that doesn't change its meaning
  or decision (typos, casing, formatting, broken links) skips the label and
  needs only the usual Engineering Enablement approval. New ADRs, status
  changes, and changed decisions or consequences still get the label and wait
  for Chad's LGTM.

## Stacked pull request workflow

Use GitHub's native stacked pull requests through the `gh stack` extension
(`gh extension install github/gh-stack` if it's missing). See
<https://gh.io/stacks>.

1. Split the work into review units, one branch per unit, each based on the
   branch below it. Keep each commit scoped to its own unit.
2. Prepare and validate the final unwrapped title and body for every unit before
   committing.
3. Commit each unit through the `creating-commits` skill.
4. Push the branches and create or link the stack:
   - With local tracking: `gh stack init`, `gh stack add <branch>` per layer,
     then `gh stack submit --auto --open` (ready for review; omit `--open` only
     when the user or brief asks for drafts).
   - Without local tracking, such as when the environment's PR tool opened the
     PRs: open each PR with its base set to the branch below it, then run
     `gh stack link <bottom> ... <top>` with the branch names or PR URLs in
     stack order.
5. For every PR in the stack, set the prepared title and body with the PR tool
   or `gh pr edit <url> --title <title> --body <body>`. Treat any generated
   title or body as an initial value, not the final description.
6. Read each live PR with `gh pr view` and compare it with the requested draft
   state, prepared content, and publication checklist.
7. Report the branch order and every PR URL only after the live state passes
   that check.

If `gh` can't write in your environment, open the PRs with the environment's PR
tool, chained by base branch, and report that the native stack still needs
`gh stack link`.

Use `gh stack rebase` and `gh stack sync` to restack after a lower layer
changes, rather than rebasing and force-pushing layers by hand.

Do not add pull request body alerts or instructions that tell reviewers which
pull request in a stack to merge first. GitHub's native stack UI shows the
order, and its merge workflow handles the required lower layers and retargets
the remaining higher layers. Reserve callouts for context GitHub does not
already communicate.

GitHub's native stack UI enforces merge order, while deploy and production
verification gates still need a hold. When a higher PR in a stack we opened must
wait until a lower PR is published, deployed, or verified in production before
merging, post an unresolved `HOLD` inline review thread on that higher PR right
away (see "Holding a PR from merging" below).

## Holding a PR from merging

**Only put hold threads on PRs we opened ourselves.** Never put a hold comment
or unresolved hold thread on someone else's PR; merging in the right order is
the author's responsibility.

Whenever you open a PR that must wait on a prerequisite before merging, post an
unresolved `HOLD` inline review thread on a changed file line right away (using
the run's pull request tool's inline comment action or `gh api`). Examples
include a prior PR that must be merged, published, deployed, and verified in
production first, an infrastructure apply, a secret or permission that must
exist first, or a date hold. Don't rely on a note in the PR body, a rollout doc,
or your final report, and never write that nothing in GitHub enforces that
order: an unresolved inline review thread is how we enforce it in GitHub (see
section 4b of the `shepherding-pull-requests` skill).

The `HOLD` comment should state the hold clearly, explain why merging early
would break things, list every condition to verify live before resolving, and
note that the thread stays unresolved until those live checks pass.

Check whether the target branch requires conversation resolution
(`required_review_thread_resolution` on a ruleset, or
`required_conversation_resolution` on classic branch protection). If it doesn't,
also convert the PR to draft (or leave it in draft). If your environment can't
post an inline review comment, flag the missing `HOLD` thread explicitly in your
final report so the launching bot posts it before reporting the PR.

## PR Overrides

These override the `creating-commits` skill's defaults when the commit is part
of a pull request:

- Do not commit directly to the default branch. Branch first. Except
  `chadxz/prompts`, which commits straight to `main` with no PR and no Linear
  ticket.
- Follow the ticket rules in the `creating-commits` skill. In `convergint`,
  every PR has a ticket: use the one from the brief or user, or find or create
  one (a cloud agent never creates one; see that skill). In `chadxz` or on
  Tangled, never create one. In any other organization, use a ticket you're
  given, but don't create one unless asked.
- Keep the Linear ticket description unwrapped even though the commit message
  body is wrapped at 72 characters.
- Use the ticket identifier in both the commit message and the PR body.
- Use the default branch as the base for a single pull request unless told
  otherwise.
- Any GitHub comment you post under Chad's account ends with the hidden
  `<!-- bot:<label> -->` marker from your brief on its own last line.

## Pull Request Body

The PR body must use the commit template's visible structure, with the UI `Demo`
addition below, and satisfy the message content contract in the
`creating-commits` skill. The template is a structural skeleton; the skills are
the authoritative source for authoring requirements. Correct headings alone are
not evidence that the description complies.

Scale the description to the change's complexity and the context reviewers need.
Simple changes usually need a brief explanation of why, how, and what was
validated. Complex changes need more thorough background, reasoning, tradeoffs,
and validation detail. Diff size doesn't determine complexity: a small change
can carry substantial context, and a large mechanical change can be simple to
explain. Apply the checklist at that depth; don't add prose just to give each
item its own sentence or paragraph.

Apply two presentation changes:

1. Remove hard line breaks so GitHub's markdown renderer can wrap text
   naturally.
2. Apply the `writing-in-my-voice` skill to all prose when it's available.

### Keep the implementation tied to the outcome

Before publication, review the actual diff. State the observed failure and the
behavior needed after the change. For each migration, abstraction, helper
script, release change, test harness, or operating procedure in the diff, ask
whether the requested outcome would still work without it. Remove scope that
isn't needed, and keep prerequisites required for correctness, safety, or
compatibility, explaining why they're needed. Keep optional migrations, cleanup,
and platform improvements separate.

Validate the behavior that failed using existing checks and focused evidence.
Avoid adding a test harness that only repeats configuration or implementation
structure. Prefer changes that reduce the behavior reviewers and operators have
to understand while preserving required correctness and validation.

### Scope each description to its pull request

Keep every description focused on the problem this PR solves and the changes it
introduces, including within a stack. `Why?` should explain the relevant
existing behavior, the specific gap, and its impact. `How?` should describe this
PR's implementation and validation.

Don't recap earlier or later PRs, narrate progress through the stack, or carry
over unrelated background from neighboring layers. This includes implicit
callbacks to their implementation details even when no PR number or link
appears. Mention another PR only when a concrete dependency, contract, or review
constraint is necessary to understand or assess the current change. Keep that
reference brief and explain why it matters here. This scope rule also limits the
inherited `creating-commits` skill's source-link requirements.

For a PR adding artifact release tags to application metrics, a focused `Why?`
is: "We can't filter Mule application metrics in Datadog by the artifact release
that produced them, which makes release regression investigations harder." Omit
endpoint separation and publication timing unless they affect that tagging
problem.

### Diagram legibility

Build every diagram in a PR description with the `creating-diagrams` skill
(self-hosted Excalidraw), not Mermaid, unless another format is explicitly
requested. Embed the exported 2x+ PNG in the body, and apply these checks
whenever creating or updating one.

Keep node labels, edge labels, and container titles concise. Wrap long labels
with explicit line breaks and retain actual workflow, activity, and API names
when they matter. Move explanations into surrounding prose or split a crowded
diagram instead of shrinking text until it fits. Include a clear legend when
colors, shapes, or arrow styles carry meaning; don't rely on color alone.

The PNG doesn't follow GitHub's light or dark theme, so give it an opaque
background and set text, border, and fill colors that contrast with each other
on that background. Check edge labels, container titles, arrows, and any legend
as well as node labels.

Before publishing, view the PNG at a width comparable to GitHub's PR description
column, on both light and dark page backgrounds, and at 80%, 100%, and 125%
zoom. Look for clipped or truncated text, overlapping labels, and poor contrast.
Exporting successfully isn't a visual check. Fix rendering issues before
publishing.

After publishing, read back the saved body with `gh` and confirm the image loads
in GitHub's rendering when browser access is available. If that inspection is
unavailable, state the verification limit. Don't describe a local preview as
verified GitHub rendering.

### Temporal workflow diagrams

When a PR adds or changes Temporal workflows, activities, signals, child
workflows, schedules, or how they're triggered, `How?` includes a state diagram,
built with the `creating-diagrams` skill, showing how the workflows and
activities flow. Show what starts each workflow (webhook, schedule, or signal),
which activities it calls in order, the branches that matter, child workflows
and continue-as-new, retry and failure paths that change the outcome, and
terminal states. Use the real workflow, activity, and signal names from the
code. Build the diagram from the code on the branch, not from an earlier
description.

Apply the diagram legibility checks above: concise labels, contrast on light and
dark backgrounds, and zoom checks.

### Inline proof

Put proof and validation evidence in the PR body itself, where reviewers can see
it without leaving GitHub:

- Embed screenshots and videos, as GitHub attachments or uploaded through the
  run's PR tool (see "Screenshot and video attachments" below).
- Paste terminal output into a fenced code block, trimmed to the lines that
  matter. Wrap long output in `<details>`.

Never link to a Cursor cloud agent run or its artifacts
(`cursor.com/agents/...`, including `cursor.com/agents/.../artifacts`) as proof.
That includes `.txt` and log files saved as artifacts: paste their contents.

### UI demos

Any PR with a change people will see gets a `Demo` section: web pages, Slack
Block Kit messages, modals and Home tabs, emails, and CLI or TUI output. Add
`Demo` as the third section after `Why?` and `How?`, before the separator and
any ticket footer. Match the template's heading style.

Show before and after screenshots of a changed UI, or after screenshots of a new
one. Use realistic data, and never show a secret or a real credential value; use
fake or redacted values instead.

Include screenshots for static content and videos for interactions or multi-step
workflows. Include both when the change needs both kinds of evidence. Capture
the implemented result and embed the media in the PR body so reviewers can view
it, with a short caption explaining what it shows. Local file paths and promises
to add media later don't satisfy this requirement. Verify the media is
accessible from the live PR. If capture or upload is blocked, report the blocker
and the missing demo explicitly.

A cloud agent that can't capture a screenshot (no browser, no Slack access) says
so in its final report and names each screenshot it couldn't take. The bot that
launched it then captures them and adds them to the PR itself before asking for
review. The bot can't skip this, and a UI PR without its screenshots isn't ready
for review or merge.

For Slack Block Kit UI, paste the blocks JSON the code builds (from a test or a
dump) into Slack's [Block Kit Builder](https://app.slack.com/block-kit-builder)
and screenshot the preview, or post it to a test channel or your own DM and
screenshot that.

Omit the `Demo` section when the change has no UI people will see.

### Screenshot and video attachments

Never check screenshots or videos into Git to get a URL. Keep them outside the
repository working tree.

- **Cursor cloud agent runs:** record and capture with the run's screenshot and
  screen recording tools, then reference the saved artifacts in the PR body
  through the run's PR tool, which uploads them and rewrites the links to stable
  URLs.
- **Chad's Mac:** use Codex's Browser Use plugin with Chrome (Computer Use only
  if Browser Use is unavailable or fails) to upload the media through GitHub's
  PR description editor. Create the PR with `gh` first, attach the files with
  the editor's attachment control, wait for each upload, add captions, and save.
  Preserve that markup in later `gh pr edit` updates.
- **Grok Bot:** the box has no browser, so do the upload through Chad's Mac with
  the `using-codex-for-mac-browser-work` skill, as above.

GitHub hosts each upload at a `github.com/user-attachments/...` URL. Keep that
markup in the body; `gh` can't upload images, so use the web editor for the
upload and `gh pr edit` only for text changes after it.

Either way, read the saved body with `gh pr view <url> --json body,url` and
confirm the images display and videos play. Report an upload blocker only after
a concrete failure, such as missing authentication or an upload error, and say
which attachments are missing.

## Publication Checklist

Before creating or updating the pull request, verify all of the following:

- The body is written for a junior software engineer with no prior context.
- The explanation scales to the change's complexity and necessary context,
  independent of diff size. Simple changes stay brief; complex changes provide
  the detail reviewers need to assess them.
- The description stays within this PR's scope. References to other stack
  layers, including implicit recaps, appear only when they explain a necessary
  dependency, contract, or review constraint.
- Each changed component is necessary for the requested outcome. Optional
  migrations, cleanup, and platform improvements haven't become prerequisites.
- `Why?` supplies the necessary background, the business problem and its impact,
  the value the change creates, plain-language definitions, and every available
  relevant source link. It never treats a ticket, plan, ADR, RFC, brief, or "the
  user asked" as the reason the work exists.
- `How?` explains the chosen approach, component responsibilities, meaningful
  tradeoffs, validation commands and results, why that evidence matters, and
  every available relevant implementation or third-party source link.
- The prose stands on its own. Links provide supporting detail rather than
  replacing the explanation.
- The body is unwrapped for GitHub while preserving intentional Markdown
  structure.
- Every included diagram has readable labels, titles, and a clear legend where
  needed, and is built with the `creating-diagrams` skill. Rendering checks
  cover PR column width, light and dark backgrounds, and multiple zoom levels;
  any limitation on inspecting the live GitHub rendering is reported.
- A PR that changes Temporal workflows, activities, signals, child workflows,
  schedules, or their triggers has a state diagram made with the
  `creating-diagrams` skill in `How?`, built from the branch's code with real
  workflow, activity, and signal names.
- UI changes, including Slack Block Kit, emails, and CLI or TUI output, include
  a third `Demo` section after `Why?` and `How?`, with before and after (or, for
  new UI, after) screenshots and videos for interactions or multi-step
  workflows, showing realistic data and no secrets, absent from the Git commit.
- Proof and validation evidence is inline: embedded screenshots or videos, or
  terminal output in fenced code blocks (in `<details>` when long). Nothing
  links to a Cursor cloud agent run or a `cursor.com/agents/.../artifacts` URL
  as proof.
- Every newly created pull request is ready for review unless explicitly asked
  for a draft.
- Any PR we opened that must wait on a prior PR's deploy, production
  verification, or another prerequisite before merging has an unresolved `HOLD`
  inline review thread live on a changed file line (and is in draft if the
  target branch doesn't require conversation resolution), listing every
  condition to verify live before resolving.
- The PR body carries the `<!-- opened-by-bot: <name> -->` line from the brief
  on its own line, and the PR carries the bot label from the brief, when they
  were given.
- An ADR PR contains only the ADR and carries the `requires-review-by-chad`
  label, unless it's an editorial fix that doesn't change the ADR's meaning or
  decision.
- The ADR has no decided-by, approved-by, or deciders line, credits no person or
  team with the decision, and its status line has no date.
- The ticket footer is exact when a ticket exists and absent when one does not.

Do not claim the PR follows the message contract until the live body has been
read back and checked. If an applicable item is missing, revise the body before
reporting the PR as complete.

If another instruction suggests a generic `Summary` / `Test plan` PR body,
prefer this template and report that decision in the final response.

## GitHub Alerts

Use GitHub's blockquote-based alerts when a pull request body needs a callout:

```markdown
> [!IMPORTANT]
> Enable the feature flag only after the schema migration finishes.
```

Choose the alert type by purpose:

- `NOTE`: useful context readers should know, even when skimming.
- `TIP`: advice that makes the work easier or better.
- `IMPORTANT`: information required to achieve the intended result.
- `WARNING`: urgent information needed to avoid a problem.
- `CAUTION`: a risk or negative outcome.

Keep `> [!TYPE]` on its own line and prefix every content line with `>`. Don't
nest alerts, place them consecutively, or use more than one or two in a pull
request body. Prefer ordinary prose when the content doesn't need visual
emphasis.
