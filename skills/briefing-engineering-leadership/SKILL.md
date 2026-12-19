---
name: briefing-engineering-leadership
description: >-
  Creates a manager-facing weekly engineering outcomes brief as a one-page PDF
  after a research-informed interview. Use when Chad asks for an outcomes
  brief, leadership brief, executive summary report, or update for his boss
  covering his personal impact, his team's outcomes, and engineering-wide
  signals. Do not use for weekly activity reports, activity digests,
  source-by-source summaries, organization-wide week-in-review reports, or
  requests to summarize supplied text without creating a report.
---

# Engineering leadership brief

Do not request or run peer review for this workflow, including through the
`reviewing-complex-work` skill.

Use the `writing-in-my-voice` skill for Chad's prose and the `pdf:pdf` skill for
PDF creation, rendering, and verification.

A request to build an executive summary report means producing the PDF, even
when it follows an activity report. Do not substitute an inline text summary.
Reuse relevant research already gathered for the same reporting window, then
fill gaps in team outcomes, attribution, and engineering-wide context.

1. Lock the requested reporting window.
2. Research relevant GitHub, Linear, Slack, Notion, and Datadog activity, plus
   Chad's Codex, Claude, and Cursor sessions, for that window. Read
   `references/agent-session-evidence.md` before using session evidence. Check
   all three archives and record gaps. Reuse a current activity report's session
   snapshot when its window and coverage match, then fill any gaps. Identify
   evidence-backed candidates for:
   - what Chad personally accomplished and why it matters
   - what his team accomplished and why it matters
   - topics, trends, or highlights worth surfacing from across engineering

   Use sessions primarily to corroborate completed work and Chad's role in it.
   Also consider significant topics he explored that haven't become completed
   work. Label those as exploration, proposals, or open questions; don't count
   them as outcomes. Exclude the current report's own compilation sessions.

   Read the earlier briefs Chad shared in his direct messages with his manager.
   Note what they already covered before selecting this week's stories.
3. After the research, ask Chad up to six concise questions in one batch. Base
   every question on observed activity and use it to resolve a meaningful gap in
   attribution, impact, significance, or sensitivity. Do not ask for facts the
   research already established.
4. Stop and wait for Chad's answers. Do not draft, format, or render the report
   before he responds or explicitly declines to answer.
   - Treat his answers as authoritative context for his role, impact, and
     editorial priorities. Omit topics he rejects and resolved issues he says
     aren't worth surfacing. Don't carry stale risks into the final brief.
   - If he asks for replacement topics, research and propose specific
     alternatives. Ask only about meaningful remaining gaps; don't restart the
     interview or force an unrelated story into the brief.
5. Select and attribute the stories before writing:
   - Put each story in the single section where it best belongs. Do not repeat
     one outcome in both Chad's outcomes and an engineering signal.
   - Don't repeat an item from an earlier brief. Drop it, or reframe it as
     genuinely new progress, such as moving from staging last week to production
     this week.
   - Credit the project leader and implementers by name. Distinguish Chad's role
     precisely, such as leading a cutover, steering a design, sponsoring work,
     or contributing implementation.
   - Mention Chad's AI bots only generally, as bots doing specific tasks. Don't
     name them individually.
   - Explain the consequence of technical steering: choosing supported upstream
     capabilities, investing in a maintainable deployment path, or avoiding a
     one-off workaround. Credit an accepted upstream contribution to its
     contributor and distinguish acceptance from adopting the eventual release.
   - Use evidence-backed status language. Say work is complete when it is
     complete, and do not soften it to "moved forward." Do not imply completion
     when material work remains.
   - Distinguish pre-release failures from disruption to application teams.
     Checks can correctly stop a release while the process still needs work to
     become easier to maintain. State verified impact without inventing an
     incident. Keep shipped checks separate from draft simplification work.
   - Separate this week's announcements from earlier implementation or adoption.
     Application feedback shaping a shared platform capability can be an
     engineering signal without claiming the earlier delivery happened now.
   - Organize around outcomes rather than tools or activity counts. State why
     each included item matters.
   - Use session evidence to clarify decisions, implementation, and attribution.
     Verify completion against concrete artifacts or successful action results.
     An agent's final claim, a closed chat, or a test pass alone doesn't prove
     that a change merged or deployed. Pull every figure from a live query in
     this run, not from an earlier draft or an agent's summary. Deduplicate work
     across agents.
   - Put significant exploratory topics in Engineering signals when they matter
     to the reader, with explicit unfinished status. A completed research
     artifact can be an outcome; the capability it proposes remains a proposal.
   - Do not add a "no decision needed" or similar filler callout. If there is no
     request for leadership, omit the callout entirely.
6. Write the brief in exactly three sections: My outcomes, Team outcomes, and
   Engineering signals. Do not prefix these headings with numbers such as 01,
   02, or 03.
   - Spell out vendor tool acronyms and internal shorthand, or describe the tool
     plainly by what it does. The reader may not know Oracle BICC, Oracle
     Integration Cloud (OIC), FSM, SCM, or AKS. Standard technical terms and
     their acronyms are fine, such as SFTP, CVE, WAF, MCP, DNS, P1/P2, SEV-0,
     and PR.
   - Keep every sentence about the item it sits under. Cut tangential add-ons,
     such as an alert-noise aside on an unrelated incident-routing item.
   - Name the feature or product in every story (for example PR notifier,
     authentication gate, Actions Values Sync, iQuote, or Platform Operations
     app), so a reader knows what it's about without clicking a link.
   - Keep the text minimal: a short headline plus one or two short sentences per
     story. Cut background, mechanism, and secondary detail; the learn-more link
     carries it. Drop the weakest stories before the page overflows rather than
     shrinking type or squeezing spacing.
   - Include exactly three stat tiles below the hero and above the three
     sections. In a tile that names something shipped, the name of what shipped
     (such as "PR notifier") is the biggest, boldest text, with a small upper
     label and a short description. Use a big number only in a tile that's
     genuinely a count, and only when that count earns a tile. Link each tile to
     its source. Keep the stories organized around outcomes.
   - Label scope clearly: Chad-authored merged PRs, examples shipped, duplicate
     checks retired, or team contributions accepted upstream. Avoid presenting
     team totals as Chad's personal work or activity counts as measured impact.
   - Label organization-wide cost figures as global or org-wide (for example,
     "global monthly AI spend") in every stat label, heading, and sentence that
     shows them, so readers don't take them as Chad's personal spend. Keep
     Chad's own numbers, like his merged PRs, labeled as his.
   - Apply the reporting window's timezone boundaries and record a snapshot
     cutoff for a partial week. Note when merged PRs include work opened before
     the week. An issue's current completed state is not proof it completed
     during the window; require transition evidence for completion counts.
7. Link the strongest available context directly from each relevant story or
   headline:
   - Add visible inline hyperlinks throughout the body, not only on headings or
     in the footer. Link meaningful phrases to the specific implementation,
     examples, draft PRs, capability guides, contributions, or follow-up work
     they describe. Use a restrained link color and underline for
     discoverability.
   - Prefer durable, audience-accessible sources such as pull requests, current
     capability documentation, announcements, demos, live prototypes, and
     dashboards.
   - Keep private session IDs and transcript excerpts in the research record.
     Use an accessible artifact for the PDF link. Paraphrase session-only
     exploration and state its status without exposing private transcripts.
   - Link a Slack or Teams conversation when the conversation itself is material
     and the intended reader can access it. Prefer a durable source when one
     covers the same evidence.
   - Give every story at least one clickable learn-more link to its PR, ticket,
     RFC, or Notion page, either inline or as a short labeled link at the end of
     its body. Cutting text never removes a story's link.
   - Keep a compact evidence footer with short, human-readable link labels.
     Verify that every PDF link annotation resolves to the intended URL.
8. Include representative iconic images by default to add personality and
   reinforce the work or attribution:
   - Open the page with a full-width hero image that matches this week's
     headline, with the week's headline set over it in live text. Use a fresh
     hero every week; never reuse an earlier week's hero for a different
     headline. Before generating one, ask the bot that owns the headline story
     whether it has a fitting image or an idea for one, and use its
     safe-to-share asset when it has one. Prefer an existing approved asset for
     the headline's project (for example its app or announcement art) when one
     exists and has no baked-in text; otherwise generate one, using the owning
     bot's idea if it gave one, with no text, letters, or logos in the image.
     When there are several options, confirm with Chad or the owning bot which
     art to use; the newest version isn't always the one to pick. Crop it so the
     subject stays clear of the headline, and put a dark gradient behind the
     text so it reads.
   - Give each story a big work-specific icon or an accurate contributor
     portrait (about 25pt square, in its own column to the left of the headline
     and body) when one fits. A product's icon matches the icon it actually uses
     live, such as its Slack app icon.
   - Give every platform feature story that feature's official icon: its app or
     Slack app icon, its favicon or logo in ee-monorepo, or its Notion page icon
     (for example the authentication gate's custom emoji). Never use a generic
     emoji or clip-art stand-in for a platform feature. If you can't find an
     official icon, say so and ask Chad or the owning bot; don't make one up.
     Vendor products keep their official vendor logos. Omit the visual only when
     it would mislead, add clutter, or compete with the one-page reading
     hierarchy.
   - Prefer the capability's actual Notion page icon when available, including
     the Static Sites icon. Fetch the page's icon metadata and download its
     source asset; refresh expiring file URLs when necessary.
   - Use real Slack profile pictures for named contributors. Resolve each
     person's identity before retrieving the photo. For a shared feedback or
     collaboration story, use overlapping circular portraits, such as Chad and
     Juan Pinilla, with a narrow page-colored border and clear face crops.
   - Never generate a person's likeness. If a verified portrait is unavailable,
     use an accurate user-provided or previously approved image, or a
     work-specific icon.
   - Use recognizable product icons for branded technologies. Prefer official
     assets or the product's maintained repository. Use the Datadog logo for a
     Datadog contribution story; preserve its colors and aspect ratio.
   - Use a construction emoji (🚧) for migration groundwork such as iQuote 1.0
     and a green checkbox emoji (✅) for release checks. Render native color
     emoji or use faithful emoji assets that survive PDF export; don't replace
     them with generic line drawings. Apply these choices when the matching
     story is present, without inserting those projects into unrelated weeks.
   - When Chad provides a prior brief, inspect it for visual continuity without
     copying its layout mechanically.
9. Apply these layout rules:
   - Produce a readable, letter-sized PDF of exactly one page. Remove
     lower-value content instead of shrinking or muting one item's typography.
   - Keep typography uniform across peer items, including dense maintenance or
     component-upgrade details.
   - Give the stat tiles visible space below the hero, and render each upper
     label in a darker shade of the tile color instead of gray.
   - Lay each story out as a two-column row: the big icon or portrait on the
     left, top-aligned with the headline, and the headline and body stacked to
     its right with aligned left edges.
   - Keep the evidence footer when omitting an empty leadership callout.
10. Render and inspect the final page. Verify exact pagination, spacing,
    typography, the hero crop and headline legibility, portrait crops, brand
    icons, alignment, and link annotations before delivering it. Check every
    expected inline link as well as the headline, statistics, and footer links.
    Wrapped linked phrases may create multiple annotations; verify their
    destinations and coverage, not just the annotation count. Confirm the three
    section headings have no number labels.
