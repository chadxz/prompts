---
name: using-codex-for-mac-browser-work
description: >-
  Use when a task needs a browser or a GUI app on Chad's Mac (machine
  484f84c2-f218-4443-bb08-3778e593f230), such as a site with no connector or an
  app you can't drive with commands.
---

# Using Codex for browser work on Chad's Mac

- Run UI work on the Mac through Codex: `codex exec --yolo`. Never use Grok
  Bot's built-in computer use on the Mac (Chad, Nov 17, 2026). It keeps popping
  the browser up while it enables JavaScript from AppleScript.
- For browser tasks, tell Codex to use Browser Use (its `@browser-use` plugin,
  which drives Chad's Chrome through the ChatGPT extension), not Computer Use
  (Chad, Dec 2, 2026). Browser Use works in its own background tab group, so
  parallel runs don't fight over one screen, mouse, and keyboard.
- Have Codex fall back to macOS Computer Use only when Browser Use fails (for
  example "The browser access host is unavailable") or the task needs an app
  that isn't a browser. Put it in the prompt: "Use @browser-use in Chrome. If
  it's unavailable, use Computer Use instead."
- As of Dec 2, 2026, `codex exec` can't reach Browser Use because of a Codex CLI
  bug ([openai/codex#62143](https://github.com/openai/codex/issues/62143)), so
  runs land on the fallback. Keep asking for Browser Use first so runs switch
  over once a Codex update fixes it.
- This doesn't change your own box browser. Use that as usual.

## Admin consoles are your job

- A step in a vendor's web console (Claude Console, Azure portal, Datadog,
  GitHub settings, and so on) with no API or CLI is browser work. Chad is logged
  in on the Mac, so "needs an admin" means do it through Codex on the Mac. Don't
  hand it to a person.
- If the Mac is offline, add the step to the list you finish when the Mac is
  back, the same way you would a Mac-only command. Say "waiting on the Mac," not
  "needs a human."
- Ask Chad only when the console blocks Codex: a 2FA prompt, a locked 1Password,
  or a role Chad doesn't have. Say which one it was.
