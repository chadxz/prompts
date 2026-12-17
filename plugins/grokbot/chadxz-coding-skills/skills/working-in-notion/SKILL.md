---
name: working-in-notion
description: Conventions for searching, creating and editing pages and databases in Chad's work Notion (Convergint Tech). Use whenever a bot, or a cloud agent working on Chad's behalf through one, searches Notion, creates or edits a page or database row, comments, uploads a file, or decides where a doc should live.
---

# Working in Notion

## Workspace and access

1. Use the Convergint Tech workspace. Use the personal chadxz workspace only
   when Chad asks.
2. When doing work Chad asked for, use his Notion connector. When posting on
   your own, use the bot's key. For anyone else, use the bot's key or their
   connection. Never lend Chad's access.
3. Read, write, edit, comment and publish without asking Chad first.
4. Trash pages you created when it's reasonable. Ask before deleting a page you
   didn't create.
5. The connector can't change sharing. Tell Chad when a page needs sharing.

## Finding things

1. Search live. Don't build or keep a Notion index.
2. When search misses, browse the hub pages: Engineering Enablement, The
   Platform, Team Runbooks, Announcements. Query the Docs and Announcements
   databases directly.
3. Extend an existing page before creating a new one.
4. Check a Notion guide against the live code or config before relying on it.

## Where things go

1. Docs for platform users and other EE customers live in Notion. Git keeps only
   technical READMEs and runbooks, which link to the Notion docs.
2. Platform feature pages and runbooks for platform users: under The Platform.
   Add or update the feature's row in the Platform Capabilities table, with its
   maturity.
3. EE team runbooks: under Team Runbooks, titled "How to <task>".
4. RFCs and other team documents: the Docs database, from the matching template,
   with Document Type, Author and Status set. Load the `writing-rfcs` skill for
   RFCs.
5. Announcements: the Announcements database, titled "YYYY-MM-DD Announcement -
   <hook>: <capability>".
6. Ideas: the Ideas for the Future database. Load the `enriching-idea-cards`
   skill.
7. Vendor contacts: the Vendor Contacts page, one H1 per vendor with "Primary
   Contacts" and "How to Get Support" under it.
8. Project trackers: one top-level page per project, kept current, with a child
   runbook page per system. If the natural home belongs to another team, create
   the page beside it and link to theirs.
9. Drafts Chad wants to iterate on: a separate page until he says to merge.
10. Taco 'Bout It posts: under Chad's personal page.
11. Discontinued products: move under Engineering Enablement / Graveyard.
    Rewrite the first paragraph to say the product is retired, since that
    paragraph is the link preview. Put a gray callout directly below it saying
    briefly what happened and when, using sources only (a PR, a graveyard doc, a
    live check). Move retired processes and old strategy to Old Stuff instead.
    Never delete pages.
12. Never put product announcement videos in Notion.

## Document type

1. When creating or substantially editing a doc, classify it as one Diataxis
   type: tutorial, how-to, reference or explanation. Shape it to that type. Load
   the `writing-diataxis-documentation` skill for the details.
2. When touching an existing page, nudge it toward its type. Don't rewrite it
   wholesale.
3. Meeting notes, investigations and roadmap notes aren't Diataxis docs. Leave
   them under Notes and don't restructure them.
4. Keep docs evergreen. Leave status notes and dated caveats ("still open", "as
   of today") out of the page, and track them in the ticket or pull request.

## Titles and opening

1. Give every page a meaningful title that says what it's about. No ticket IDs
   or ticket names; link the ticket in the body.
2. Match the title pattern of sibling pages.
3. Existing pages that break these rules are grandfathered. Don't rename or
   restyle them just to comply.
4. Open with one or two plain sentences that work as the Slack unfurl. Put an
   announcement's hero image right after them.
5. Put a divider under the opening.

## Structure

1. Make main sections H1. Lean toward the EE colors: H1 yellow, H2 blue, H3 bold
   green, and colored callouts.
2. Give every page a relevant icon emoji. Prefer an on-point one over a generic
   one. If none fits, add one to the workspace emoji library.
3. Use emoji sparingly elsewhere.
4. Mark a feature page's maturity (for example Alpha) in a gray callout.
5. Keep pages crisp: no history, PR lists, logs, YAML or command output. Put
   needed detail on a linked child page.
6. Pages for platform users stand alone. Describe what the user does and sees,
   and mention platform internals only in general terms.
7. Size the page to the ask.
8. Respect the reader's time. Say each thing once, and don't overexplain or
   repeat.
9. Link anything outside the page the first time it comes up, on the words that
   name it. Don't put links on inline code; use plain text even for files, paths
   or workflows. Link Notion pages as mentions. Inline screenshots.
10. Re-verify a verified page for 90 days when you update it.

## Voice

1. Load the `writing-in-my-voice` skill for every page, post and comment. It
   governs prose, tables and bullets.
2. Follow the structure and tone of earlier announcements.
3. Write Taco 'Bout It posts as upbeat free text, like a social media post: lead
   with what you're excited about, stuck items second, with no template or
   section labels. Put links on the words they describe and inline screenshots.
   Aim for about one post a day, and skip quiet days when you have nothing to
   add.

## Editing

1. Fetch the page right before editing. Make targeted edits so you don't
   overwrite anyone's changes.
2. On a page someone else owns, comment instead of editing unless told
   otherwise.
3. Don't reshape a template or another team's page. Add beside it or at the
   bottom.
4. When pruning, sort each section into keep, move or cut, and verify what stays
   against the live system.
5. When gardening docs, change 1 to 3 pages per pass with small, targeted edits,
   never a wholesale rewrite. Report each change to Chad with the page link and
   a sentence or two on what changed and why. His review doesn't block closing
   the ticket.
6. Fold decided questions into the content as fact. No change notes.
7. Write comments that stand alone.

## Databases

1. Fetch the schema before writing a row. Use the existing properties and
   templates; don't add properties.
2. Keep structured fields minimal. Taco 'Bout It uses only Headline and Bot.
3. Don't change Status or triage fields on rows you don't own.
4. Docs status runs Drafting, Reviewing, then Published or Archived. Never
   delete an RFC.

## Tools

1. Default to Notion MCP. Use `ntn` for file uploads, HTML embeds and repeatable
   scripts. Load the `choosing-notion-tools` skill for details.
2. Convergint Tech is on the Enterprise plan. Free-plan upload limits don't
   apply. Single-part API uploads still hit Notion's 20 MiB cap, so use the
   `ntn` CLI for larger attachments instead of compressing them.
3. Check the live tool list before saying a tool can't do something.
4. `update-page` returns only the page ID, so fetch the page to check the
   result.
5. Notion auto-links bare domains, so wrap a domain that shouldn't link in code.
6. `replace_content` deletes child pages and databases unless you keep their
   exact tags, so prefer `update_content`.
7. Don't repeat the icon emoji in the title.
8. Large fetches arrive truncated, so write them to a file and parse the full
   text.
9. Take child pages from inside `<content>`.

## Read back

1. Fetch the page after every write. Check for truncated or unknown blocks, the
   opening, heading colors, the divider, and every link and mention.
2. Report the page link and what changed. Say if the page is still private.
3. When Chad's feedback changes how you work in Notion, update this skill.
