---
name: creating-diagrams
description: >-
  Default tool for creating any kind of diagram: architecture, system, cloud,
  workflow, sequence, component, docs, slides, PR descriptions, and ADRs. Use
  whenever a diagram is requested or would help, even when the user doesn't
  name a tool, and use it instead of Mermaid or image generation unless another
  format is explicitly requested. Builds Excalidraw diagrams with a locally
  self-hosted excalidraw-mcp server and zero Excalidraw cloud dependency,
  embeds developer-familiar SVG icon packs (official Azure, AWS or Cloudscape,
  and Simple Icons), adapts layout, visual hierarchy, and storytelling craft to
  the information, exports local 2x+ PNGs with bundled Excalifont fonts, and
  keeps a live exploration log.
---

# Creating diagrams

Use self-hosted Excalidraw by default for every kind of diagram, including
diagrams that go into Markdown files, PR descriptions, and ADRs, unless another
format is explicitly requested. Build each diagram locally from grounded
evidence, with official vector vendor icons, Excalidraw's hand-drawn aesthetic
(`roughness: 1` and Excalifont) by default, and high-resolution local PNG
exports. Adapt the layout, visual devices, and density to the information being
presented so each diagram fits its system and audience instead of repeating one
rigid template. Keep every step offline from Excalidraw's cloud services so
internal designs never leave the local machine.

## Gotchas

- Never call `export_to_excalidraw` on `excalidraw-mcp`. That tool posts scene
  JSON to `json.excalidraw.com`. Keep generation, storage, and PNG export
  strictly local.
- Don't rely on sparse `.excalidrawlib` packs for architecture icons. They miss
  current cloud and SaaS services and mix visual styles. Embed full vector SVGs
  from official packs directly into the scene's `files` map.
- Don't let `@excalidraw/excalidraw` fetch Excalifont or static assets from a
  CDN during export. Set `window.EXCALIDRAW_ASSET_PATH` to a local `127.0.0.1`
  path and verify zero outbound calls with Chrome DevTools Protocol (CDP).
- Keep Excalidraw's hand-drawn roughness (`"roughness": 1`) and Excalifont as
  the default. Switch to a crisp (`"roughness": 0`, sans-serif) variant only
  when explicitly requested.
- Don't stamp every diagram into the same left-to-right pastel-column layout.
  Choose the topology and visual devices that best fit the information.
- Don't lump everything into one diagram. When several smaller diagrams make
  the point more clearly than one big one, split it up, with one diagram per
  idea, view, or question the reader has (Chad, Dec 28, 2026).
- Don't use curved multi-segment arrows or bidirectional arrows. Use
  unidirectional orthogonal 90-degree elbows (`"roundness": null`) routed in
  gutters with active-verb + protocol labels.
- Keep icon-pack attribution badges and decorative chrome off the canvas. Add a
  compact single-row inline legend in the bottom-right corner only when two or
  more line styles or trust boundaries need decoding.
- Keep internal project phase numbers ("Phase 3", "Phase 4"), sprint or
  milestone labels, and timeline shorthand off the canvas. Use plain
  architectural names and descriptions so the exported PNG stands on its own
  for readers outside the project.
- When a diagram goes into a repository, put its files under an `assets/` folder
  next to the document that uses it, such as `docs/adrs/assets/`, unless the
  repository already has an obvious place for images (Chad, Dec 17, 2026).
- Don't skip the 7-point visual QA gate on the exported PNG, and don't backfill
  the exploration log at the end. Append to the log after each milestone.

## Workflow

1. Create the timestamped markdown exploration log next to the diagram output.
2. Self-host and verify `excalidraw-mcp` locally over stdio with zero cloud
   calls.
3. Fetch and embed developer-familiar vector SVG icons into the scene.
4. Ground every node and flow in real code or docs, pick a topology matched to
   the information, and build the scene.
5. Render and export at 2x to 3x PNG locally over `127.0.0.1` with bundled
   Excalifont assets and a CDP network audit.
6. Run the 7-point visual QA gate on the exported PNG, fix layout defects, and
   finalize the log.

## 1. Start the real-time exploration log

Before installing tools or writing scene JSON, create a timestamped markdown log
alongside the diagram artifacts (for example,
`<diagram-name>-exploration-log.md`). Append a new entry after each milestone
instead of summarizing everything at the end:

1. Self-hosting and zero-cloud verification (`excalidraw-mcp` build, stdio
   handshake, and confirmed avoidance of `export_to_excalidraw`).
2. Local install, font asset path, and export server configuration.
3. Icon pack selection and inventory of fetched and embedded SVGs.
4. Grounded components, chosen layout topology, zones, and directed flows,
   noting the source files or docs inspected.
5. Export settings (scale, padding, background, dimensions) and CDP network
   audit results.
6. Errors encountered, layout adjustments, and each 7-point visual QA pass.
7. Final summary and list of generated artifacts (`.excalidraw`, `.png`, and
   exploration log).

Use a consistent timestamped format:

```markdown
## YYYY-MM-DD HH:MM UTC - Milestone title

- What changed, what commands ran, and what passed or failed.
```

## 2. Self-host excalidraw-mcp locally

Clone and build `excalidraw/excalidraw-mcp` in a local working directory outside
the target repository:

```bash
git clone https://github.com/excalidraw/excalidraw-mcp.git /tmp/excalidraw-mcp
cd /tmp/excalidraw-mcp
COREPACK_HOME=/tmp/corepack pnpm install && pnpm run build
```

Setting `COREPACK_HOME=/tmp/corepack` avoids permission errors on read-only or
sandboxed home directories.

Run the server locally over stdio:

```bash
node dist/index.js --stdio
```

Verify the local server over JSON-RPC stdio before authoring the full diagram:

1. Send `initialize` and confirm a valid protocol handshake.
2. Call `tools/list` and confirm the expected tools are registered.
3. Call `read_me` to load Excalidraw's element schema and constraints.
4. Call `create_view` with a small test payload to confirm local scene rendering
   works.

Never call `export_to_excalidraw`, which uploads scene data to
`json.excalidraw.com`.

When packaging `excalidraw-mcp` in a container for shared or repeatable use, run
the container with no outbound network egress (for example `--network=none`
locally, or a deny-all egress policy in Kubernetes) so any accidental cloud call
fails closed.

Record the build status, verified stdio methods, and zero-cloud check in the
exploration log.

## 3. Select and embed developer-familiar SVG icon packs

Use official, developer-recognized vector SVG icon packs matched to the stack
being diagrammed:

- Azure stacks: Official Microsoft Azure Architecture Icons (for example
  `benc-uk/icon-collection`, pulling `azure-icons` with a sparse git clone to
  avoid GitHub API rate limits).
- AWS stacks: Official AWS Architecture Icons or AWS Cloudscape icons.
- SaaS, developer tools, and monitoring brands: Simple Icons
  (`simple-icons/simple-icons`), styled with each vendor's official brand hex
  color (for example `#632CA6` for Datadog) by applying `fill` on the SVG.

Prefer sparse git clones over per-file GitHub API requests:

```bash
git clone --filter=blob:none --sparse --depth=1 \
  https://github.com/benc-uk/icon-collection.git /tmp/icon-collection
git -C /tmp/icon-collection sparse-checkout set azure-icons
```

Embed every icon directly into the `.excalidraw` scene so the file stays
self-contained with zero external image fetches:

1. Read the SVG file, apply the brand `fill` hex color if using a monochrome
   Simple Icon, and base64-encode the SVG markup.
2. Add an entry in the scene's `files` map under a deterministic `fileId`:

   ```json
   {
     "icon-datadog": {
       "id": "icon-datadog",
       "mimeType": "image/svg+xml",
       "dataURL": "data:image/svg+xml;base64,<encoded-svg>",
       "created": 1700000000000
     }
   }
   ```

3. Add an `image` element on the canvas referencing that `fileId` with
   `"status": "saved"` and explicit `width` and `height` preserving the icon's
   aspect ratio.

Log the selected icon packs and each embedded icon in the exploration log.

## 4. Design and construct the diagram

Ground every component, boundary, and directed flow in real source code,
infrastructure manifests, or authoritative docs. Don't guess services, queues,
or request paths.

### Adapt the design to the information

Treat the layout archetypes, visual tokens, numbered steps, outcome cards, and
legend guidelines below as adaptable starting points. Before placing any box,
decide what the reader needs to understand first, then adjust the layout and
visual devices to serve that specific system and audience. Combine archetypes,
invent a clearer structure, or leave out optional devices whenever doing so
makes the diagram easier to read. Avoid forcing unrelated systems into the same
cookie-cutter layout.

See [references/visual-craft.md](references/visual-craft.md) for the full
archetype matrix, exact spacing and stroke token tables, color palette, and
opt-in crisp variant values.

### Choose a topology matched to the information

Pick a starting structure that reflects the system's real boundaries and flows:

- **Left-to-right pipeline.** Ordered request, ETL, or delivery stages, with an
  optional bottom band for cross-cutting concerns such as observability or CI
  when it clarifies the picture.
- **Control, identity, and data plane split.** Separate bands for control or
  auth decisions versus runtime traffic.
- **Security perimeter and trust-boundary topology.** Nested or adjacent trust
  zones that highlight network edges, ingress gates, and blocked paths.
- **Hub-and-spoke or cellular.** A central broker, registry, or orchestrator
  surrounded by callers or repeatable cluster cells.
- **Read and write path split.** Parallel lanes for CQRS, cache-aside, or
  synchronous writes paired with asynchronous projections.
- **Layered stack or C4 zoom.** Stacked platform tiers, or two companion views
  (System Context plus Container zoom) when one view would crowd the canvas.

Combine these starting patterns or invent a different arrangement whenever the
information calls for it.

### Aesthetic default and cohesive visual baseline

- **Hand-drawn default.** Keep Excalidraw's hand-drawn look (`"roughness": 1`
  and Excalifont) as the default. Switch to a crisp variant (`"roughness": 0`
  and a clean sans-serif font) only when the user explicitly asks for it.
- **8px spatial grid.** Snap coordinates and spacing to an 8px grid: 16px card
  padding, 32px gutters between cards and zones, 24px zone padding, 40px export
  padding, and a 30% to 40% open whitespace target.
- **Card anatomy.** Give primary nodes a vendor SVG icon, a 14px semibold title,
  an 11px muted tech or role subtitle, and a 1px neutral solid card border.
- **Typography scale.** Use 24px for the story title, 13px for the one-line
  scope subtitle, 14px for zone headers and node titles, and 11px for muted tech
  subtitles and edge labels.
- **Semantic strokes.** Use 2.5px solid blue for the primary hot path, 1.5px
  solid neutral for secondary flows, 1.5px dashed for async or control-plane
  flows, 2px red dashed for trust or security boundaries, and 1px neutral solid
  for card borders.
- **Restrained zone surfaces.** Use soft neutral or semantic zone tints with
  darker matching borders and dark text so cards and arrows read clearly, rather
  than decorative rainbow pastel columns.

### Storytelling craft

Apply these techniques where they sharpen the diagram's takeaway:

- **Story-first title and scope subtitle.** Name what the diagram proves or
  explains in the 24px title, paired with a one-line 13px scope subtitle. Never
  use generic titles such as "System Architecture" or "Overview".
- **Self-contained titles and labels.** Name components, boundaries, and scope
  in plain architectural terms. Leave out internal project phase numbers
  ("Phase 3", "Phase 4"), sprint or milestone numbers, and timeline shorthand
  that won't make sense to a reader outside the project.
- **Unidirectional arrows only.** Never draw bidirectional arrows. If two
  components exchange traffic in both directions for different reasons, draw two
  separate directed arrows with distinct labels.
- **Active-verb and protocol edge labels.** State both the protocol or transport
  and the action (for example `HTTPS: validates JWT` or `gRPC: syncs config`).
  Never use vague verbs like `calls`, `uses`, or `connects to`.
- **Orthogonal 90-degree routing.** Set `"roundness": null` on multi-segment
  arrows and compute explicit horizontal and vertical waypoints in `points` so
  long connectors travel cleanly along 32px gutters instead of curving into zone
  headers or cards.
- **Optional flow and decision devices.** When they fit the story, add circled
  numbered step badges (`1`, `2`, `3`, ...) for sequential flows, explicit 2px
  red dashed blocked paths ending in an `X` marker for denied routes, or compact
  outcome and decision cards when security enforcement or branching behavior is
  the central point. Leave them out when they add clutter.

### Semantic color and legend rule

- Use color to encode meaning (primary hot path, trust boundary, denied path,
  neutral structure) and pair every color cue with a stroke style, shape, or
  text label for colorblind safety and grayscale readability.
- Keep icon-pack attribution badges, tool watermarks, and decorative chrome off
  the canvas.
- When the diagram uses two or more line styles or trust boundaries that need
  decoding, tuck a compact, single-row inline legend into the bottom-right
  corner. Omit the legend when a single flow style is self-evident without one.

### Split into multiple diagrams when it reads better

- Each diagram should make one point. If a single canvas is trying to explain
  two things, such as how requests flow and how identity is checked, or the
  steady state and the failure path, draw two diagrams.
- Splitting is a judgment call about clarity, not only about size. A diagram
  that fits the node budget below can still be clearer as two or three focused
  diagrams.
- Give each diagram its own story-first title so it stands alone, and keep
  shared components named and styled the same across the set so readers can
  follow them from one diagram to the next.

### Cognitive-load budget

- Aim for 10 to 15 primary nodes and 0 to 2 edge crossings per view.
- When a system is denser than that budget, split it into separate views (for
  example, a C4 System Context overview plus a focused Container view) instead
  of shrinking fonts below 11px or squeezing gutters.

Validate the scene through `create_view` (or your local generator checks) and
log the grounded sources, chosen topology, zones, components, and flows in the
exploration log.

## 5. Export at 2x+ resolution locally

Render the `.excalidraw` scene to a crisp high-DPI PNG locally using
`@excalidraw/excalidraw`'s `exportToCanvas()` driven by headless Chrome over
CDP:

1. Serve a minimal local export page and the bundled `@excalidraw/excalidraw`
   assets (including its local Excalifont font files) on `127.0.0.1`.
2. Set `window.EXCALIDRAW_ASSET_PATH` to that local `127.0.0.1` URL before
   loading Excalidraw so Excalifont loads locally with zero CDN requests.
3. Call `exportToCanvas()` with:
   - `elements` and `files` from the `.excalidraw` scene
   - `appState` configured for a white background (`exportBackground: true`,
     `viewBackgroundColor: "#ffffff"`)
   - `exportPadding` of `40` px (within `32` to `48` px) so outer zone borders
     and edge labels have margin
   - `scale: 2` (or `3` for slides or dense diagrams) via `exportScale` or
     canvas scaling so text and SVG icons render razor-sharp
4. Attach a CDP `Network.requestWillBeSent` listener before navigating headless
   Chrome to the local harness.
5. After writing the PNG, audit every recorded network request URL. Confirm
   every request targeted `127.0.0.1`, `localhost`, `data:`, or `blob:`. If any
   external domain appears, treat the export as failed, fix the asset path, and
   rerun.

Log the export scale, pixel dimensions, padding, and CDP network audit results
in the exploration log.

## 6. Run the 7-point visual QA gate and finalize

Open and inspect the exported PNG before delivering it. Treat visual QA as
mandatory; clean JSON generation doesn't prove legible layout.

Score the rendered image against all seven checks:

1. **5-second squint test.** Zoom out or blur your eyes; the story title,
   primary hot path, and major boundaries should stand out immediately without
   reading fine print.
2. **Standalone readability.** A reader opening only the PNG understands the
   scope, flow direction, and takeaway without reading the surrounding PR, ADR,
   or chat message. Titles, subtitles, zones, and labels use plain architectural
   names and don't refer to internal phase numbers ("Phase 4"), sprint or
   milestone numbers, or timeline shorthand.
3. **Node, crossing, and single-point audit.** Confirm the view stays near 10
   to 15 primary nodes and 0 to 2 edge crossings and makes one point. Split it
   into companion diagrams if it feels crowded or tangled, or if it's making
   more than one point.
4. **Arrow and label hygiene.** Every arrow is unidirectional, routes along
   orthogonal 90-degree gutters (`roundness: null`), carries an active-verb +
   protocol label, and stays clear of text, icons, and unrelated cards.
5. **Card and grid alignment.** Cards follow consistent anatomy (icon, 14px
   title, 11px subtitle), snap cleanly to the 8px grid, have unclipped text, and
   preserve 30% to 40% open whitespace.
6. **Semantic color and contrast.** Color encodes meaning paired with stroke
   style or labels for colorblind safety, stays high-contrast on light and dark
   hosts, includes a compact bottom-right single-row legend only when two or
   more line styles or trust boundaries need decoding, and contains zero
   attribution badges or decorative chrome.
7. **Zero-cloud and hi-DPI verification.** Confirm 2x to 3x export crispness,
   local Excalifont rendering (or the explicitly requested sans-serif variant),
   sharp vector SVG icons, and a clean CDP network audit with zero external
   requests.

Fix every defect in the scene source, re-export at 2x+, re-verify the CDP
network audit, and re-inspect the PNG until all seven checks pass. Append each
QA pass and fix to the exploration log, then close with a final summary listing
the exact paths of the `.excalidraw` source, exported `.png`, and exploration
log.
