---
name: creating-pull-requests
description:
  Creates draft single pull requests or publishes existing wt-stack Stacks
  with new pull requests left in draft, using Chad's commit template, PR
  conventions, and writing voice. Use when the user asks to create, open,
  write, format, or publish a pull request, including GitHub alert callouts,
  stacked pull requests, or a commit and PR together.
user-invocable: true
---

# Creating Pull Requests

Create and publish either a single pull request or an existing Stack. Leave
every newly created pull request in draft unless the user explicitly asks to
open it ready for review.

The `creating-commits` skill owns the message content contract, commit
mechanics, staging, voice, and the `linctl` ticket commands. Read it before
drafting and apply the PR overrides below.

## Workflow

1. When `wt-stack` is available, run `wt-stack --json status`.
2. If the current branch belongs to a Stack, use the stacked pull request
   workflow below and stop the single pull request workflow.
3. If currently on `main`, create a new branch before committing. Choose a
   sensible branch name based on the work.
4. At the publication boundary, re-read this skill and the `creating-commits`
   skill if the conversation was compacted or the user redirected the task after
   either skill was read.
5. Check the implementation's scope as described below. Draft the complete,
   unwrapped PR body and check it against the publication checklist.
6. Create the commit from that prepared title and body through the
   `creating-commits` skill, hard-wrapping only the commit body.
7. Push the branch.
8. Open the PR with `gh pr create --draft --title` and `--body`. Do not use
   `--fill`. Omit `--draft` only when the user explicitly asks to open the PR
   ready for review.
9. Read the live PR with `gh pr view <url> --json isDraft,title,body,url` and
   compare it with the requested draft state, prepared title, body, and
   publication checklist before reporting success.

## Stacked pull request workflow

Read and follow the `managing-stacked-changes` skill before publishing a Stack.

1. At the publication boundary, re-read this skill, the `creating-commits`
   skill, and the `managing-stacked-changes` skill if the conversation was
   compacted or the user redirected the task after any of them was read.
2. Prepare and validate the final unwrapped title and body for every unpublished
   review unit before committing or syncing.
3. Use the `creating-commits` skill for any uncommitted review unit, deriving
   its message from the prepared PR title and body.
4. Unless the user explicitly asks to open the Stack ready for review, run the
   dry-run and synchronization sequence from the `managing-stacked-changes`
   skill with `--draft`. Omit `--draft` only for that explicit override.
5. Run `wt-stack --json --stack <name> status` and collect every pull request
   URL.
6. For every newly created pull request, always run
   `gh pr edit <url> --title <title> --body <body>` with the prepared unwrapped
   content. Treat the commit-derived body as an initial value, not the final PR
   description. Apply requested labels and reviewers through the corresponding
   `gh pr edit` options.
7. Read each live PR with `gh pr view <url> --json isDraft,title,body,url` and
   compare it with the requested draft state, prepared content, and publication
   checklist.
8. Report the Stack name, branch order, and every pull request URL only after
   the live state and descriptions pass that check.

Do not run `gh pr create`, push branches individually, or set pull request bases
manually for Stack-owned branches. `wt-stack` owns those operations and keeps
the remote Stack consistent.

Do not add pull request body alerts or instructions that tell reviewers which
pull request in a Stack to merge first. GitHub's native Stack UI shows the
order, and its merge workflow handles the required lower layers and retargets
the remaining higher layers. Reserve callouts for context GitHub does not
already communicate.

## PR Overrides

These override the `creating-commits` skill's defaults when the commit is part
of a pull request:

- Do not commit directly to `main`. Branch first. Except `chadxz/prompts`, which
  commits straight to `main` with no PR and no Linear ticket.
- If no ticket number was provided, create a Linear ticket by default using the
  ticket creation steps in the `creating-commits` skill, unless the repository
  is a personal repository under `github.com/chadxz/` or hosted on Tangled.
- Keep the Linear ticket description unwrapped even though the commit message
  body is wrapped at 72 characters. Preserve all intentional Markdown structure
  and let Linear wrap prose in the UI.
- Use the ticket identifier in both the commit message and the PR body.
- Use `main` as the base for a single pull request unless the user says
  otherwise. `wt-stack` owns the bases within a Stack.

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
2. Apply the `writing-in-my-voice` skill to all prose.

### Keep the implementation tied to the outcome

Before publication, review the actual diff using the scope guidance in the
`using-git-worktrees` skill. Each changed component must be needed for the
requested behavior or its safety and compatibility. Remove unnecessary
implementation scope before polishing the description, and keep optional
migrations, cleanup, and platform improvements separate.

Validate the behavior that failed using existing checks and focused evidence.
Avoid adding a test harness that only repeats configuration or implementation
structure. Prefer changes that reduce the behavior reviewers and operators have
to understand while preserving required correctness and validation.

### Scope each description to its pull request

Keep every description focused on the problem this PR solves and the changes it
introduces, including within a Stack. `Why?` should explain the relevant
existing behavior, the specific gap, and its impact. `How?` should describe this
PR's implementation and validation.

Don't recap earlier or later PRs, narrate progress through the Stack, or carry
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

Apply these checks whenever creating or updating a diagram in a PR description.

For Mermaid flowcharts, default to SVG text labels to avoid browser-specific
clipping of HTML labels, including in Safari at non-default zoom. Put this
frontmatter before the diagram definition; keep the nested setting for Mermaid
versions that use the older configuration:

```yaml
---
config:
  htmlLabels: false
  flowchart:
    htmlLabels: false
---
```

Keep node labels, edge labels, and container titles concise. Wrap long labels
with explicit line breaks and retain actual workflow, activity, and API names
when they matter. Move explanations into surrounding prose or split a crowded
diagram instead of shrinking text until it fits. Include a clear legend when
colors, shapes, or arrow styles carry meaning; don't rely on color alone.

Let GitHub select the light or dark theme. When assigning a custom fill, set the
text and border colors explicitly and check their contrast together. For
example, a pale blue box can use `fill:#e8f1ff,stroke:#3567aa,color:#172b3a`. A
custom light fill with inherited light text becomes unreadable in dark mode.
Check edge labels, container titles, arrows, and the legend as well as node
labels.

Before publishing, render every diagram in both light and dark themes at a width
comparable to GitHub's PR description column. Check at 80%, 100%, and 125% zoom
for clipped or truncated text, overlapping labels, and poor contrast. Parsing
successfully isn't a visual check. Fix rendering issues before publishing.

After publishing, read back the saved body with `gh` and inspect GitHub's
rendered diagrams when browser access is available. If that inspection is
unavailable, use local previews in both themes and state the verification limit.
Don't describe a local preview as verified GitHub rendering.

### UI demos

For changes that include frontend work, or any other change people will see
(Slack Block Kit messages and modals, emails, CLI or TUI output), add `Demo` as
the third section after `Why?` and `How?`, before the separator and any ticket
footer. Match the template's heading style. Show before and after screenshots of
changed UI, or after screenshots of new UI, with realistic data and no secrets
or real credential values. For Slack Block Kit, screenshot the blocks JSON in
Slack's [Block Kit Builder](https://app.slack.com/block-kit-builder).

Include screenshots for static content and videos for interactions or multi-step
workflows. Include both when the change needs both kinds of evidence. Capture
the implemented result and embed or link the media in the PR body so reviewers
can view it, with a short caption explaining what it shows. Local file paths and
promises to add media later don't satisfy this requirement. Verify the media is
accessible from the live PR. If capture or upload is blocked, report the blocker
and the missing demo explicitly.

Omit the `Demo` section when the change has no UI people will see.

### Screenshot and video attachments

Use Codex's Browser Use plugin with Chrome to upload screenshots and videos
through GitHub's PR description editor. Fall back to Computer Use only when
Browser Use is unavailable or fails. Use `gh` for PR metadata, creation, and
text edits; attachment uploads require the browser UI. The preference for `gh`
when working with GitHub doesn't exclude this upload step. Don't treat `gh`
lacking attachment uploads as a blocker or a reason to omit demo media.

1. Keep the captured media outside the repository working tree. Create the draft
   PR with `gh` first if it doesn't exist yet.
2. Open the PR in Chrome through Browser Use, edit its description, and use the
   editor's attachment control to select the local screenshots and videos.
   Follow the browser tool's instructions for file selection.
3. Wait for each upload to finish. Keep GitHub's generated attachment links or
   embed markup in the `Demo` section, add short captions, and save the body.
4. Read the saved body with `gh pr view <url> --json body,url` and check the
   rendered description in Chrome to confirm the images display and videos play.
   Preserve that markup in later `gh pr edit` updates; don't overwrite it with
   the earlier body that lacked attachments.

Do not check these artifacts into Git. Keep PR screenshots and videos outside
the repository working tree, and never stage or commit them to obtain a URL.
Report an upload blocker only when both Browser Use and Computer Use are
unavailable or the browser workflow encounters a concrete failure, such as
missing authentication or an upload error. State what failed and which
attachments are missing. A `gh` limitation alone isn't an upload attempt.

## Publication Checklist

Before creating or updating the pull request, verify all of the following:

- The body is written for a junior software engineer with no prior context.
- The explanation scales to the change's complexity and necessary context,
  independent of diff size. Simple changes stay brief; complex changes provide
  the detail reviewers need to assess them.
- The description stays within this PR's scope. References to other Stack
  layers, including implicit recaps, appear only when they explain a necessary
  dependency, contract, or review constraint.
- Each changed component is necessary for the requested outcome. Optional
  migrations, cleanup, and platform improvements haven't become prerequisites.
- `Why?` supplies the necessary background, the business problem and its impact,
  the value the change creates, plain-language definitions, and every available
  relevant source link. It never treats a ticket, plan, ADR, RFC, or "the user
  asked" as the reason the work exists.
- `How?` explains the chosen approach, component responsibilities, meaningful
  tradeoffs, validation commands and results, why that evidence matters, and
  every available relevant implementation or third-party source link.
- The prose stands on its own. Links provide supporting detail rather than
  replacing the explanation.
- The body is unwrapped for GitHub while preserving intentional Markdown
  structure.
- Every included diagram has readable labels, titles, and a clear legend where
  needed. Mermaid flowcharts use SVG text labels by default. Rendering checks
  cover PR column width, light and dark themes, and multiple zoom levels; any
  limitation on inspecting the live GitHub rendering is reported.
- UI changes, including Slack Block Kit, emails, and CLI or TUI output, include
  a third `Demo` section after `Why?` and `How?`, with accessible screenshots
  for static content and videos for interactions or multi-step workflows.
- PR screenshots and videos are uploaded through Browser Use with Chrome,
  accessible from the live description, and absent from the Git commit. A `gh`
  attachment limitation hasn't been used to skip the upload workflow.
- Every newly created pull request is in draft unless the user explicitly asked
  to open it ready for review.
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
