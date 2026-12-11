---
name: onboarding-a-repository-to-actions-values-sync
description: >-
  Use when a Convergint repository needs onboarding to Actions Values Sync
  (AVS): adding its first .github/actions-values.yaml, moving a hand-set or
  org-level GitHub Actions secret into a team's 1Password vault, fixing an
  expired secret by putting it under AVS, or rotating a credential into a
  "<Team> - GitHub Actions" vault. Gives the order of PRs, the before-merge
  checks and the gotchas so onboarding works the first time.
---

# Onboarding a repository to Actions Values Sync

Actions Values Sync (AVS) publishes GitHub Actions secrets and variables from a
repository's `.github/actions-values.yaml`, reading secrets from the owning
team's 1Password vault. The docs under [Sources](#sources) are the contract;
this skill covers the order and what goes wrong.

## Order

1. Inventory (no changes).
2. CODEOWNERS PR. Merge it.
3. Manifest PR. Open it any time after step 2.
4. 1Password items. They only have to exist before the manifest PR merges.
5. Merge the manifest PR, confirm the sync, and hand off.

Do every repository that shares the secret together.

## Gotchas

- CODEOWNERS must already be on the default branch. Manifest approval reads it
  from the manifest PR's base.
- AVS approval needs a CODEOWNERS owner with write access to that repository.
  Membership in the vault's team doesn't matter; the vault comes from the team
  registry assignment.
- A parent GitHub team doesn't get its child teams' repository grants. Check the
  team's write access on this repository (`gh api repos/<owner>/<repo>/teams` or
  ee-monorepo's `infrastructure/github/teams.tf`).
- Before pushing to an approved PR, check the repository's ruleset for
  `dismiss_stale_reviews_on_push`. If it's on, any push drops the approval and
  needs a new one. Separately, a push that changes the manifest makes AVS ignore
  earlier approvals.
- Unresolved review conversations block a merge. Name every workflow job up
  front so the Datadog IaC "anonymous definition" comment never comes up.
- A cloud agent's GitHub App token gets 403 listing a repository's Actions
  secrets and variables. Ask someone with admin access to read Settings.
- GitHub actions run as whoever pinged the bot. An approval typed in Slack by
  someone whose Slack isn't linked to a Cursor account can't authorize a merge;
  get the go-ahead from a linked person or a GitHub approval.
- When you opened a PR and it's approved and green, merge it yourself right
  away. Don't stall or ask.
- Merging the first manifest makes the default branch PR-only for everyone, with
  no bypass.
- `azure/login` `creds:` needs the whole JSON in one 1Password field. Never
  print, paste or commit a secret value.

## 1. Inventory

- Before proposing anything in ee-monorepo's [organization config][org-config],
  find every consumer: search the org for `secrets.NAME` and `vars.NAME`, and
  check each consumer's team in the [team registry assignment][assignment].
- If only one team's repositories use it, declare it in each repository's
  manifest. A repository secret beats an org secret of the same name, so
  workflows don't change. Org config is only for values several teams share.
- Get every existing variable's literal value, from Settings or from workflow
  references plus recent run logs.

## 2. CODEOWNERS PR

One line, below any broader pattern such as `*`:

```text
/.github/actions-values.yaml @convergint/<team-slug>
```

Use the smallest team with write access on this repository.

## 3. Manifest PR

`.github/actions-values.yaml`:

```yaml
# yaml-language-server: $schema=https://releases.platform.convergint.tech/actions-values-sync/vX.Y.Z/schemas/manifest/schema.json
# Team guide: https://app.notion.com/p/4095f445bd3181d69ea8f3a1557fdcba
# Sync Status: https://actions-values-sync.convergint.tech
version: 1
repository:
  variables:
    SOME_SETTING: literal-value
  secrets:
    SECRET_NAME: op://<Team> - GitHub Actions/<item>/<field>
environments:
```

- Keep the three header comments in that order, with the `yaml-language-server`
  line first.
- Always write the `repository` (with `variables` and `secrets`) and
  `environments` keys so readers see what's available. Leave an unused one as a
  bare key, never `{}`. A bare key is null, and the schema allows null.

`.github/workflows/validate-actions-values.yml`, as in the team guide's step 4,
with a named job:

```yaml
jobs:
  validate:
    name: Validate manifest
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@<sha> # vX.Y.Z
      - uses: convergint/ee-monorepo/.github/actions/validate-actions-values@<release-sha> # actions-values-sync/vX.Y.Z
```

- Pin both files to the newest `actions-values-sync/` tag from
  `gh release list -R convergint/ee-monorepo`; get the SHA with
  `gh api repos/convergint/ee-monorepo/commits/<tag> --jq .sha`.
- Declare every variable and the secret being fixed. Other secrets can follow in
  later PRs; list them in the PR body.
- Leave out `prune` and `dependabot` unless needed. Declaring `dependabot`, even
  empty, makes the sync manage the repository's Dependabot secrets.
- Check nothing pushes straight to the default branch (workflows with
  `contents: write`, release bots, recent history).
- The PR body lists the 1Password items (vault, item, field) that must exist
  before merge, says a code owner other than the author must approve, and says
  the old org secret is removed separately.

## 4. 1Password items

- Vault `<Team> - GitHub Actions`, reference `op://<vault>/<item>/<field>`, a
  regular field, not an attachment. Check the item doesn't already exist.
- Mint a new credential straight into the item without printing it: pipe the
  issuer through `jq` into `op item create` with a template on stdin (for
  example `az ad app credential reset --append`). Add a notes field naming the
  source and an `expires` date field.
- Verify with `op read "op://..." | jq keys` and a real test sign-in.
- Get admin roles for minting through PIM with ee-monorepo's
  [`pim-activate`][pim] on the owner's Mac, only when the owner asks. Delete
  stale credentials on the source only when the owner asks.

## Before merging the manifest PR

- [ ] CODEOWNERS entry is on the default branch.
- [ ] Every referenced 1Password item exists and verifies.
- [ ] `Validate manifest` passes and the branch is current.
- [ ] `Actions Values Sync / manifest approval` is green.
- [ ] No unresolved conversations.

## 5. After merge

1. Confirm with the AVS MCP `get_repository` that every declared name is
   `synced`. It also lists hand-set values the manifest doesn't manage yet;
   report those as follow-ups.
2. Rerun the workflow that was failing.
3. Give the owning team rights to rotate the source credential (for example,
   owners on the Entra service principal).
4. Nothing in AVS deletes the old org secret. An org owner deletes it once every
   repository runs on its repo secret.
5. Hand off to the team: the [team guide][guide], the [AVS README][readme], the
   status page <https://actions-values-sync.convergint.tech> (Convergint
   sign-in), the MCP server <https://actions-values-sync.convergint.tech/mcp>,
   and that rotating next time is just updating the 1Password item.

## Sources

- [Team guide: GitHub Actions Secrets with 1Password][guide]
- [AVS README][readme]: Manifest, Pruning, Vaults, Organization config, Manifest
  approval, MCP server
- [AVS AGENTS.md][agents]
- [AVS MCP agent skill][avs-skill]

[guide]: https://app.notion.com/p/4095f445bd3181d69ea8f3a1557fdcba
[readme]: https://github.com/convergint/ee-monorepo/blob/main/apps/actions-values-sync/README.md
[agents]: https://github.com/convergint/ee-monorepo/blob/main/apps/actions-values-sync/AGENTS.md
[avs-skill]: https://github.com/convergint/ee-monorepo/blob/main/apps/actions-values-sync/skills/actions-values-sync/SKILL.md
[org-config]: https://github.com/convergint/ee-monorepo/blob/main/apps/actions-values-sync/README.md#organization-config
[assignment]: https://github.com/convergint/ee-monorepo/blob/main/libraries/platform-team-registry/assignment/github-repositories.json
[pim]: https://github.com/convergint/ee-monorepo/blob/main/tools/pim-activate/README.md
