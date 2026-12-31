---
name: using-codex-for-mac-browser-work
description: >-
  Use when a task needs a browser or a GUI app on Chad's Mac (machine
  484f84c2-f218-4443-bb08-3778e593f230), such as a site with no connector or an
  app you can't drive with commands. Browser tasks go through `claude-browser`
  (Claude Code driving Chad's Chrome in its own tabs) first, and Codex only as
  the fallback.
---

# Browser and GUI work on Chad's Mac

## Browser tasks: use `claude-browser` first

- Run browser tasks on the Mac with `claude-browser "<task>"` (installed at
  `~/.local/bin/claude-browser`; source in `scripts/claude-browser`). It runs
  Claude Code with Claude in Chrome, which opens its own tabs in Chad's signed-in
  Chrome and never touches the screen, mouse or keyboard. Several bots can run
  at once without colliding (Dec 31, 2026: two parallel runs finished in 14
  seconds, each in its own tab).
- It prints the final answer and exits. Give it a self-contained prompt with the
  URL, exact values, what not to change, and what to report back. It already
  tells Claude to work only in tabs it opened and to close them when done.
- Long tasks can take minutes, so run it in the background and wait for it the
  way you'd wait on any long Mac command.
- Don't call `claude -p --chrome` yourself. Headless `-p` mode quietly ignores
  `--chrome`; the wrapper works around that with stream-json input.
- If it prints `BROWSER_UNAVAILABLE`, or `claude auth status` doesn't show
  `"authMethod": "claude.ai"`, Chad's claude.ai login on the Mac has expired.
  Chrome mode doesn't work with the Console API sign-in. Ask Chad to run
  `claude auth login`, and use the Codex fallback below in the meantime.

## Fallback: Codex

- Use Codex only when `claude-browser` is unavailable or the task needs an app
  that isn't a browser: `codex exec --yolo`. Never use Grok Bot's built-in
  computer use on the Mac (Chad, Nov 17, 2026). It keeps popping the browser up
  while it enables JavaScript from AppleScript.
- `codex exec` can't reach Browser Use because of a Codex CLI bug
  ([openai/codex#62143](https://github.com/openai/codex/issues/62143)), so
  Codex runs land on macOS Computer Use, which drives Chad's real screen, mouse
  and keyboard. Two of those at once fight over the cursor, so only run one
  Codex UI task at a time. Still put "Use @browser-use in Chrome. If it's
  unavailable, use Computer Use instead." in the prompt so it switches over once
  Codex fixes the bug.
- This doesn't change your own box browser. Use that as usual, and prefer it for
  sites that don't need Chad's Mac session (a vault login works there).

## Admin consoles are your job

- A step in a vendor's web console (Claude Console, Azure portal, Datadog,
  GitHub settings, and so on) with no API or CLI is browser work. Chad is logged
  in on the Mac, so "needs an admin" means do it through `claude-browser` on the
  Mac. Don't hand it to a person.
- If the Mac is offline, add the step to the list you finish when the Mac is
  back, the same way you would a Mac-only command. Say "waiting on the Mac," not
  "needs a human."
- Ask Chad only when the console blocks you: a 2FA prompt, a locked 1Password,
  an expired claude.ai login, or a role Chad doesn't have. Say which one it was.
