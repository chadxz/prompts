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
  and Simple Icons), keeps layouts clean and legend-free, exports local 2x+
  PNGs with bundled Excalifont fonts, and keeps a live exploration log.
---

# Creating diagrams

Use self-hosted Excalidraw by default for every kind of diagram, including
diagrams that go into Markdown files, PR descriptions, and ADRs, unless another
format is explicitly requested. Build each diagram locally from grounded
evidence, with official vector vendor icons, clean left-to-right zoning, and
high-resolution local PNG exports. Keep every step offline from Excalidraw's
cloud services so internal designs never leave the local machine.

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
- Don't use curved multi-segment arrows. Long curved connectors bulge into zone
  headers and cards. Use orthogonal 90-degree elbows with `roundness: null`.
- Omit legends, icon-pack attribution badges, and solid/dashed key pills unless
  explicitly requested.
- Don't skip visual inspection of the exported PNG, and don't backfill the
  exploration log at the end. Append to the log after each milestone.

## Workflow

1. Create the timestamped markdown exploration log next to the diagram output.
2. Self-host and verify `excalidraw-mcp` locally over stdio with zero cloud
   calls.
3. Fetch and embed developer-familiar vector SVG icons into the scene.
4. Ground every node and flow in real code or docs and build the zoned scene.
5. Render and export at 2x+ PNG locally over `127.0.0.1` with bundled Excalifont
   assets and a CDP network audit.
6. Visually inspect the PNG, fix layout defects, and finalize the log.

## 1. Start the real-time exploration log

Before installing tools or writing scene JSON, create a timestamped markdown log
alongside the diagram artifacts (for example,
`<diagram-name>-exploration-log.md`). Append a new entry after each milestone
instead of summarizing everything at the end:

1. Self-hosting and zero-cloud verification (`excalidraw-mcp` build, stdio
   handshake, and confirmed avoidance of `export_to_excalidraw`).
2. Local install, font asset path, and export server configuration.
3. Icon pack selection and inventory of fetched and embedded SVGs.
4. Grounded components, zones, and directed flows, noting the source files or
   docs inspected.
5. Export settings (scale, padding, background, dimensions) and CDP network
   audit results.
6. Errors encountered, layout adjustments, and each visual QA pass.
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

## 4. Construct the architecture diagram

Ground every component, boundary, and directed flow in real source code,
infrastructure manifests, or authoritative docs. Don't guess services, queues,
or request paths.

Structure the canvas cleanly:

- Flow left-to-right across 4 to 5 pastel-shaded zones representing major
  architectural stages (for example: clients and edge, ingress and routing, core
  services, data and state, and external integrations).
- Add a horizontal bottom band for cross-cutting concerns such as observability,
  CI/CD delivery, or reconciliation loops.
- Pair low-saturation pastel zone fills with darker matching borders and dark
  text so cards and arrows stay readable inside each zone.
- Distinguish flow types with stroke style:
  - Solid arrows (`"strokeStyle": "solid"`) for primary request, write, or event
    flows.
  - Dashed arrows (`"strokeStyle": "dashed"`) for upstream reference feeds,
    config pulls, or read-only syncs.
- Route multi-segment arrows with orthogonal 90-degree elbows: set
  `"roundness": null` and compute explicit horizontal and vertical waypoints in
  `points` so long connectors travel cleanly along gutters instead of curving
  into zone headers or component cards.
- Strip legends and diagram chrome: omit legend boxes, icon-pack attribution
  badges, and solid/dashed key pills unless explicitly requested. Let zone
  titles, vendor icons, clear node labels, and concise arrow labels carry the
  meaning.

Validate the scene through `create_view` (or your local generator checks) and
log the grounded sources, zones, components, and flows in the exploration log.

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
   - `exportPadding` (for example `32` to `48` px) so outer zone borders and
     edge labels have margin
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

## 6. Visually inspect and finalize

Open and inspect the exported PNG before delivering it. Treat visual QA as
mandatory; clean JSON generation doesn't prove legible layout.

Check the rendered image for:

- Clipped, overflowing, or awkwardly wrapped text in cards, zone headers, or
  arrow labels.
- Arrows colliding with text, icons, or unrelated cards.
- Missing, distorted, or low-contrast vector icons.
- Misaligned zone columns, cramped gutters, or unbalanced spacing in the bottom
  band.
- Unrequested legends, attribution badges, or chrome.

Fix every defect in the scene source, re-export at 2x+, re-verify the CDP
network audit, and re-inspect the PNG until clean. Append each QA pass and fix
to the exploration log, then close with a final summary listing the exact paths
of the `.excalidraw` source, exported `.png`, and exploration log.
