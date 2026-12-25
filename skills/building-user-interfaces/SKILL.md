---
name: building-user-interfaces
description: >-
  Builds, edits, and reviews clean, intentional web and app user interfaces with
  restraint in copy, visual hierarchy, layout, and interaction. Use when
  designing, implementing, styling, refactoring, or auditing UI components,
  pages, forms, tables, modals, empty states, loading states, dashboards, or
  frontend flows, or when simplifying visual clutter, filler copy, and
  unnecessary UI.
---

# Building user interfaces

Build interfaces that let people finish their task without wading through visual
clutter, filler copy, or boilerplate controls.

## Start with local rules and judgment

- Project design systems and existing app conventions override this skill when
  they conflict. Match the product you're working in before inventing new
  patterns.
- Don't apply these rules blindly. They prevent autopilot visual clutter and
  generic boilerplate; break a rule when an intentional, tested design choice
  serves the user better.

## Copy and text

- Delete every word the user can act without. Skip welcome banners, intro
  paragraphs, and helper sentences under self-explanatory inputs.
- Put one label on each input. Reserve sublabels for validation errors or
  requirements the user must know before typing, such as password rules.
- Move helpful secondary explanations into tooltips instead of printing walls of
  text on the page.
- Use plain, literal, customer-facing words and one consistent term per concept.
  Keep codebase jargon, ad-campaign copy, cute headings like "Your files,
  finally free", and "X, not Y" phrasing out of the interface.
- Label buttons with the exact action verb: "Send invite" or "Archive class",
  rather than "Submit", "OK", or "Confirm".
- Show each fact once per page.
- Skip all-caps eyebrow labels, zero-padded numbering ("01", "02"), decorative
  typographic symbols such as pilcrows (`¶`) and section signs (`§`), and
  separator-character chains (`a · b`, `a | b`).
- Never invent fake marketing stats or placeholder numbers ("10,000+ happy
  customers", "10x faster"). Show real product state or real data instead.

## Visual restraint

- Skip glows, purple or colorful gradients, pulsing or fake "live" dots, and
  purely decorative icons.
- Never use emojis as UI or navigation icons, and never use generic sparkle
  icons. Stick to one consistent monochromatic icon set.
- Use the fewest borders possible and never nest them. Don't put colored
  left-accent borders on cards or rounded elements; subtle left borders on table
  rows are fine when they carry meaning.
- Reserve color and badges for meaning and exceptions. Show a red "Delayed"
  badge when something is late, rather than putting green "On time" badges on
  every normal row. Build hierarchy with type size and weight first.
- Cut low-value metadata and decorative KPI tile rows unless the user can act on
  them.
- Hide sections that don't apply. Show an empty state with a call to action only
  when the user can add the missing data, and state what they get from the
  feature.

## Layout and hierarchy

- Group related items tightly and separate distinct groups with whitespace. Put
  each control right next to what it changes.
- Stick to a small, consistent font-size scale instead of arbitrary one-off
  sizes, and give each view one dominant visual anchor.
- Keep primary content above the fold on a 14-inch laptop, and check narrow
  viewport widths before calling a layout done.
- Use the app's shared page container, put padding on the parent rather than on
  every child, and align sibling controls to matching heights and widths.
- Prevent layout shift by reserving space for images, loading states, hover
  states, and selected states. Never change font weight on selection.
- Style or slim down clunky inner scrollbars so they sit unobtrusively at the
  edge of their container.

## Behavior and interaction

- Make full list and table rows clickable with a visible cue, such as a subtle
  chevron, instead of repeating "View" buttons on every row.
- Use one filled primary button per view.
- Never nest modals. Use inline inputs, chips, drawers, or a separate flow
  instead.
- Render a single loading skeleton that matches the final content layout. Never
  chain multiple skeletons in sequence or flash an empty state while data is
  still loading.
- Keep tabs and filters in the URL so views are shareable and survive a page
  refresh.
- Show a summary first and cap long lists with "Show more".

## Consistency and review

- Reuse existing components across the app. Don't mix toggles, checkboxes,
  dropdowns, and segmented controls for identical boolean settings, and apply
  fixes to sibling pages when you fix a shared pattern.
- Use monospace only for literal machine text such as code, commands, and IDs,
  never for menus or dropdowns.
- Study real, well-crafted apps for standard flows. Put the checkout total right
  above "Place order", where the user's eye already is, instead of at the top of
  the form.
- Before finishing, look at the rendered screen yourself, delete anything that
  doesn't earn its space, and remove obsolete plumbing, styles, and dead code
  left behind when you strip out UI.
