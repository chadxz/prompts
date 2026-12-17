# Visual craft reference for Excalidraw diagrams

Use these archetypes, tokens, and storytelling devices as starting points when
translating a grounded system into Excalidraw scene JSON. Adapt, combine, or
drop any element here whenever a different choice makes the system clearer for
the reader.

## Starting topology archetypes

Choose the topology that reflects how the system actually works before placing
any box. Combine archetypes (for example, wrapping a control/data plane split
inside a security perimeter, or adding a bottom cross-cutting band for
observability or CI) or invent a custom layout when the subject calls for it.

| Archetype                                    | Best fit                                                               | Structural pattern                                                                       | Ways to adapt                                                                                      |
| -------------------------------------------- | ---------------------------------------------------------------------- | ---------------------------------------------------------------------------------------- | -------------------------------------------------------------------------------------------------- |
| Left-to-right pipeline                       | Request lifecycles, ETL/data flows, CI/CD delivery stages              | Ordered stages flowing left to right with clean vertical gutters                         | Add a horizontal bottom band for cross-cutting observability or reconciliation loops when relevant |
| Control / identity / data plane split        | Platform services, auth flows, Kubernetes operators, mesh routing      | Separate horizontal bands for control/identity decisions and runtime data traffic        | Use dashed arrows for control/config pulls and a heavier solid hot path for runtime traffic        |
| Security perimeter / trust-boundary topology | Network isolation, ingress gates, zero-trust, cross-cluster access     | Nested or adjacent dashed red trust zones separating untrusted, edge, and internal tiers | Add explicit red dashed `X` blocked paths and compact outcome cards when enforcement is the point  |
| Hub-and-spoke / cellular                     | Brokers, registries, Temporal orchestrators, multi-cluster fleets      | Central hub or registry with symmetric spokes or repeatable environment cells            | Show one detailed cell plus a compact repeating-cell indicator to stay within the node budget      |
| Read / write path split                      | CQRS, cache-aside, async projections, ingestion vs. query APIs         | Two parallel horizontal lanes diverging from callers into write and read stores          | Highlight the write hot path in solid blue and the async projection in dashed neutral              |
| Layered stack / C4 zoom                      | Platform tiers, abstraction layers, System Context vs. Container pairs | Stacked horizontal tiers or two companion views (Context overview + Container zoom)      | Split into two diagrams instead of shrinking text when one view exceeds 15 primary nodes           |

## Aesthetic default and opt-in crisp variant

| Property     | Default (hand-drawn Excalidraw)          | Explicit opt-in crisp variant                                                     |
| ------------ | ---------------------------------------- | --------------------------------------------------------------------------------- |
| `roughness`  | `1`                                      | `0`                                                                               |
| `fontFamily` | Excalifont (bundled locally)             | Clean sans-serif (for example Helvetica or Nunito)                                |
| When to use  | Every diagram unless requested otherwise | Only when the user explicitly asks for a crisp, architectural, or non-sketch look |

Keep `roundness: null` on multi-segment orthogonal arrows in both variants so
connectors stay locked to 90-degree elbows inside gutters.

## 8px spatial grid and card anatomy

Snap coordinates, dimensions, and gaps to multiples of 8px so cards and zones
align cleanly without visual jitter.

| Token                             | Baseline value | Notes                                                                     |
| --------------------------------- | -------------- | ------------------------------------------------------------------------- |
| Base grid unit                    | 8px            | Align card positions, sizes, and elbow waypoints to this grid             |
| Card internal padding             | 16px           | Keeps icon, title, and subtitle clear of the 1px border                   |
| Inter-card and inter-zone gutters | 32px           | Gives orthogonal arrows and edge labels room without colliding with cards |
| Zone container padding            | 24px           | Keeps inner cards separated from zone headers and borders                 |
| Export canvas padding             | 40px           | Within the 32px to 48px export range so outer borders and labels breathe  |
| Open whitespace target            | 30% to 40%     | Leave open canvas space; split the diagram instead of tightening gutters  |

### Card anatomy

Give primary component cards a consistent, scannable layout:

1. **Vendor SVG icon.** Official vector icon embedded in `files` with preserved
   aspect ratio (typically 24px to 32px square), placed top-left or left-aligned
   inside the 16px padding.
2. **Component title.** 14px semibold text naming the actual service, workload,
   or resource.
3. **Tech or role subtitle.** 11px muted text naming the runtime, technology, or
   role (for example `AKS pod / Go API` or `Azure Blob registry`).
4. **Card frame.** Clean white (`#ffffff`) or very light neutral fill with a 1px
   neutral solid border.

## Typography scale

Keep text legible at 100% zoom and in embedded Markdown, ADRs, and PRs. Never
shrink fonts below 11px to squeeze more boxes onto one canvas.

| Element                       | Size | Weight / style                     | Purpose                                                     |
| ----------------------------- | ---- | ---------------------------------- | ----------------------------------------------------------- |
| Story title                   | 24px | Bold, dark neutral (`#1e293b`)     | States what the diagram proves or explains                  |
| Scope subtitle                | 13px | Regular, muted (`#475569`)         | One-line scope, environment, or boundary context            |
| Zone header                   | 14px | Semibold, darker zone tone         | Names the architectural tier, plane, or trust zone          |
| Node title                    | 14px | Semibold, dark neutral (`#1e293b`) | Names the grounded component                                |
| Tech subtitle and edge labels | 11px | Regular, muted (`#475569`)         | Runtime/role details and active-verb + protocol edge labels |

## Semantic strokes and restrained zone surfaces

Use color to encode meaning and always pair it with stroke style or labels so
the diagram stays readable in grayscale and for colorblind readers. Replace
decorative rainbow pastel columns with restrained neutral and semantic tints.

| Role                       | Stroke width (px) | Stroke style | Suggested color                  | When to use                                                    |
| -------------------------- | ----------------- | ------------ | -------------------------------- | -------------------------------------------------------------- |
| Primary hot path           | `2.5`             | `solid`      | Blue (`#1d4ed8` or `#2563eb`)    | Main user request, write path, or central data flow            |
| Secondary flow             | `1.5`             | `solid`      | Slate (`#475569`)                | Supporting synchronous calls, fallback paths, or reads         |
| Async / control-plane flow | `1.5`             | `dashed`     | Slate (`#475569` or `#64748b`)   | Events, queues, reconciliation loops, config/OIDC pulls        |
| Trust / security boundary  | `2`               | `dashed`     | Red (`#dc2626`)                  | Security perimeters, network isolation, and denied (`X`) paths |
| Card border                | `1`               | `solid`      | Neutral (`#cbd5e1` or `#94a3b8`) | Default component card outline                                 |

### Zone surfaces

- Default structural zones: soft neutral gray fill (`#f8fafc` or `#f1f5f9`) with
  a subtle darker neutral border (`#cbd5e1`) and dark header text (`#1e293b`).
- Semantic emphasis zones (use sparingly): low-saturation cool blue tint
  (`#eff6ff` fill, `#93c5fd` border) for the primary platform or active scope,
  or a light red tint (`#fef2f2` fill, `#dc2626` 2px dashed border) for a
  security boundary or denied zone.
- Keep fills light enough that dark text, brand-colored SVG icons, and routed
  arrows maintain high contrast on a white export background.

## Optional storytelling devices and inline legend

Apply these devices when they clarify the message, and skip them when a simpler
canvas tells the story better:

- **Circled numbered step badges (`1`, `2`, `3`, ...).** Add small filled
  circles beside arrows when sequence order matters (auth handshakes, request
  pipelines, failover sequences). Skip them for static structural maps.
- **Explicit blocked paths.** Draw a 2px red dashed arrow ending in a clear red
  `X` marker with a short reason label (for example `Denied: default-deny`) when
  proving that a path is blocked.
- **Compact outcome or decision cards.** Place a small semantic summary card
  (for example, green allow outcome vs. red deny outcome, or branch conditions)
  when branching logic or security enforcement is the diagram's core takeaway.
- **Compact single-row inline legend.** Tuck a single horizontal key row into
  the bottom-right corner whenever two or more line styles or trust boundaries
  need decoding (for example showing primary solid blue, async dashed slate, and
  trust boundary dashed red). Omit the legend when one flow style is
  self-evident, and keep attribution badges and decorative chrome off the
  canvas.
