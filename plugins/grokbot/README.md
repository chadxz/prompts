# Chad's bot setup

> [!NOTE]
> These plugins are preliminary. The names, the split between plugins, and the
> skills in each will change as we learn how the bots use them.

These Cursor plugins organize the skills for my Grok Bot team: the bots that
orchestrate my work, and the Cursor cloud agents they launch to do the coding.
The repository root's `.cursor-plugin/marketplace.json` lists all three, so the
whole repository imports as one team marketplace, named `chads-bot-setup`
(Chad's bot setup).

## Not team tooling

These are my personal bot plugins, not team-approved tooling. Every plugin is
Default Off, so nothing installs for anyone automatically, and the `chadxz-`
prefix on each name marks it as mine. If you're a teammate browsing the team
marketplace, don't install them. They encode my voice, my Linear board habits,
and my bots' routing rules, and they change without notice.

## Which plugin is for whom

| Plugin                   | Install on                                         |
| ------------------------ | -------------------------------------------------- |
| `chadxz-coding-skills`   | Every bot, and the Cursor cloud agents bots launch |
| `chadxz-bot-skills`      | Every bot, including team bots in Slack            |
| `chadxz-personal-skills` | My personal bots only, never team bots             |

Each skill lives in exactly one plugin.

`chadxz-coding-skills` holds the writing and building skills anyone doing the
work needs, bot or cloud agent: creating commits, creating pull requests,
marking bot pull requests with their marker and label, writing in my voice,
writing RFCs, writing Diataxis documentation, creating diagrams, building user
interfaces, working in Notion, and choosing Notion tools. It's the only plugin a
cloud agent should see. It also holds `loading-chadxz-skills`, which every cloud
agent brief calls first: on a cloud agent, the plugin skill files only appear on
disk after a skill is invoked with a slash command. These skills are written for
cloud VMs, and the parts that only work on my Mac are conditional.

`chadxz-bot-skills` holds the orchestration skills every bot shares: tracking
work in Linear, weighing requests before agreeing, using Codex for browser work
on my Mac, escalating Azure privileges, shepherding pull requests, routing PR
review requests to Slack, managing Convergint employee access, onboarding
repositories to Actions Values Sync, creating skills, enriching idea cards, and
the checklist every brief to a cloud agent has to carry. Team bots in Slack can
only see plugin skills and their own team skills, so anything they need has to
live here or in `chadxz-coding-skills`.

`chadxz-personal-skills` holds skills that only make sense for my personal bots:
building complex features, briefing engineering leadership, reporting work
activity, making product announcement videos, creating DATABASICS expense
reports, and running bot retrospectives. Add it only to personal bots.

### Cloud agents and bots share one plugin set

A hosted cloud agent loads the plugins installed for my Cursor account and my
team ([Customize Cursor][customize]), and so does Grok Bot: the bots' box lists
the same plugin IDs the cloud agents report. Cursor doesn't document a way to
pick plugins per cloud agent, environment, or repository. Installation modes and
marketplace access apply to whole people or groups ([Plugins][plugins]), and the
bots and their cloud agents all run as me. So uninstalling `chadxz-bot-skills`
or `chadxz-personal-skills` from my account probably removes them from the bots
too. Until there's a supported way to split them, their descriptions say they're
for bots, so a cloud agent can skip them.

[customize]: https://cursor.com/docs/customize-cursor#what-each-surface-reads-from-your-home-folder
[plugins]: https://cursor.com/docs/plugins#plugin-installation-modes

## Importing the marketplace

1. In the Cursor dashboard, open **Plugins & MCPs**.
2. Under **Team Marketplaces**, click **Add Marketplace**, choose **Import from
   Repo**, and paste `https://github.com/chadxz/prompts`.
3. Review the three plugins and add them with **Add to Marketplace**.
4. Set each plugin's installation mode to **Default Off**. Bots get plugins
   added one at a time, so nothing should install automatically. The mode is a
   dashboard setting; `marketplace.json` has no field for it.
5. Under **Marketplace Settings**, set **Marketplace Access**, turn on **Enable
   Auto Refresh**, and save. Auto Refresh needs the Cursor GitHub App installed
   on this repository. It re-indexes the tracked branch at most once every 10
   minutes after a push.

A running cloud agent keeps the plugin versions it started with. Start a new
agent to pick up an update.

## First step: a throwaway test

Before rolling anything out, add `chadxz-bot-skills` to one team bot, Samwise,
and start a Slack turn with it. Confirm the `chadxz-bot-skills` skills show up
in that turn. If they don't, fix the import before adding plugins to any other
bot.

## Changing a plugin skill

Bots can't edit plugin skills in place. To change one, commit the change
straight to `main` in this repository, with no pull request or ticket. Auto
Refresh picks up the push, and bots and cloud agents get it on their next start.
Change only the copies under `plugins/grokbot/`, not their counterparts in the
top-level `skills/` folder.

Before pushing, run Cursor's plugin template validator from the repository root:

```bash
curl -fsSL -o /tmp/validate-template.mjs \
  https://raw.githubusercontent.com/cursor/plugin-template/main/scripts/validate-template.mjs
node /tmp/validate-template.mjs
```

Every `SKILL.md` needs YAML frontmatter with a `name` equal to its folder name
and a `description`. The description decides when an agent loads the skill, so
keep it specific about when to use it.
