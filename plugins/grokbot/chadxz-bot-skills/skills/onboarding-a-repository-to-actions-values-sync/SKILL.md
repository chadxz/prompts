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
team's 1Password vault. Onboarding takes two pull requests per repository, in
order, plus a 1Password item for each secret. Read the docs below for the
contract; this skill covers the order and what goes wrong.

## Order

1. Inventory (no changes).
2. CODEOWNERS PR. Merge it.
3. 1Password items for the secrets the manifest declares.
4. Manifest PR. A code owner who isn't the author approves; then merge.
5. Confirm the sync, then retire the old secret.

Do every repository that shares the secret, so they all switch together.

## Gotchas

- CODEOWNERS must already be on the default branch. Manifest approval reads it
  from the manifest PR's base, so an entry added in the same PR doesn't count.
- Merging the first manifest enrolls the repository: its default branch becomes
  pull-request-only for everyone, bots and admins included, with no bypass.
- A cloud agent's GitHub App token gets 403 listing a repository's Actions
  secrets and variables. Get the inventory from someone with admin access, or
  have the PR body ask a repository admin to confirm it. Don't guess.
- The manifest approval status fails if the default branch changed the manifest
  after the branch forked. Update the branch from the default branch. A push
  that changes the manifest makes earlier approvals stale.
- Unresolved review conversations block a merge. Resolve them, don't bypass.
- Merge authority comes from someone who can act on the repository (an approving
  code owner, or the owner who asked you to merge), not from an approval relayed
  from Slack by someone with no link to the PR.
- `azure/login` `creds:` needs the whole JSON (`clientId`, `clientSecret`,
  `subscriptionId`, `tenantId`) in one 1Password field.
- Never print, paste or commit a secret value. Manifest secrets are only `op://`
  references.

## 1. Inventory

- Find every workflow that reads the value: search `.github/` for `secrets.NAME`
  and `vars.NAME` across the org.
- Check which team owns each of those repositories in
  [`libraries/platform-team-registry/assignment/github-repositories.json`][assignment]
  in ee-monorepo. AVS manages only assigned repositories, and a repository's
  secrets can only reference its own teams' vaults.
- Note the current scope of an org secret (`all`, `private` or `selected`).
- List each repository's existing variables, secrets and environments, and the
  literal value of every variable (from Settings or from recent workflow run
  logs, which show variables unmasked).
- Decide the scope:
  - Only one team's repositories use an org secret: declare it per repository in
    each manifest. A repository secret takes precedence over an org secret with
    the same name, so workflows don't change, and the org secret can go once
    every repository syncs.
  - Several teams share it: it belongs in ee-monorepo's
    [organization config][org-config]. That's an Engineering Enablement change,
    not part of a repository onboarding.

## 2. CODEOWNERS PR

Add one line to `.github/CODEOWNERS` (or the CODEOWNERS file the repository
already uses, below any broader pattern such as `*`):

```text
/.github/actions-values.yaml @convergint/<team-slug>
```

- Pick a GitHub team with write access to the repository. Prefer the smallest
  team that should approve vault access, such as a child team over its parent.
  Check access in ee-monorepo's `infrastructure/github/teams.tf`.
- Keep the PR to that one line. Merge it before opening the manifest PR.

## 3. 1Password items

- Vault: `<Team> - GitHub Actions`, using the team name from the assignment (for
  example `Data and Analytics - GitHub Actions`). Reference shape:
  `op://<vault>/<item>/<field>`.
- Put each secret in a regular field, not a file attachment.
- Check the item doesn't already exist before creating one.
- When you mint a new credential, send it straight into the item without
  printing it: pipe the issuing command through `jq` into `op item create` with
  a template on stdin. For example, `az ad app credential reset --append` for an
  Entra app's client secret. Add a notes field naming the source, and an
  `expires` date field when the credential expires.
- Verify without reading the value: `op read "op://..." | jq keys` for JSON,
  then a real test sign-in with it.
- Admin roles for minting (for example Cloud Application Administrator on an
  Entra app) come from PIM with ee-monorepo's [`pim-activate`][pim] on the
  owner's Mac, and only when the owner asked for it.
- Delete stale or unknown credentials on the source app only when the owner
  asks, after checking nothing uses them.

## 4. Manifest PR

Add two files.

`.github/actions-values.yaml`:

```yaml
# yaml-language-server: $schema=https://releases.platform.convergint.tech/actions-values-sync/vX.Y.Z/schemas/manifest/schema.json
version: 1
repository:
  variables:
    SOME_SETTING: literal-value
  secrets:
    # What it is and which workflow uses it.
    SECRET_NAME: op://<Team> - GitHub Actions/<item>/<field>
```

`.github/workflows/validate-actions-values.yml`, with a named job, from the team
guide's step 4, pinned to the same release:

```yaml
jobs:
  validate:
    name: Validate manifest
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@<sha> # vX.Y.Z
      - uses: convergint/ee-monorepo/.github/actions/validate-actions-values@<release-sha> # actions-values-sync/vX.Y.Z
```

- Use the latest release: `gh release list -R convergint/ee-monorepo` and take
  the newest `actions-values-sync/` tag, then
  `gh api repos/convergint/ee-monorepo/commits/<tag> --jq .sha` for the pin. The
  schema comment and the action pin use the same version.
- Declare every existing repository and environment variable with its literal
  value. Declare the secret you're fixing. Other existing secrets can follow in
  later PRs, so a missing 1Password item doesn't block this one; list them in
  the PR body.
- Leave out `prune` and `dependabot` unless they're needed. Without `prune`,
  undeclared values stay. Never put a deploy or production credential under
  `dependabot`.
- Check nothing pushes straight to the default branch: workflows with
  `contents: write`, release bots, and recent default-branch history. Say what
  you checked in the PR body.

The PR body says, before merge:

- which 1Password items (vault, item, field) must exist;
- that a code owner other than the author, and other than anyone who pushed a
  manifest change on the branch, must approve, or AVS won't publish;
- that the old org secret is removed separately once every repository syncs;
- any inventory a repository admin still has to confirm.

## Before merging the manifest PR

- [ ] CODEOWNERS entry is on the default branch.
- [ ] Every referenced 1Password item and field exists and verifies.
- [ ] `Validate manifest` passes and the branch is current with the default
      branch.
- [ ] `Actions Values Sync / manifest approval` is green from a code owner who
      isn't the author.
- [ ] No unresolved review conversations.
- [ ] Nothing pushes straight to the default branch.

## 5. After merge

- About a minute after merge, the merge commit gets an `actions-values-sync`
  check. Confirm it passes, then confirm with the Actions Values Sync MCP tools:
  `get_repository` shows every name `synced`, and `find_name` shows where a name
  comes from and which repositories can use an org entry.
- Run the workflow that was failing, and confirm it signs in.
- Once every repository syncs its own copy, remove the old org secret or narrow
  its visibility. Removing an org secret takes an org admin, so ask the owner
  rather than doing it unasked.

## Sources

Link to these instead of copying them; they're the contract.

- [Team guide: GitHub Actions Secrets with 1Password][guide] (Notion)
- [AVS README][readme]: Manifest, Pruning, Vaults, Organization config, Manifest
  approval, MCP server
- [AVS AGENTS.md][agents]
- [AVS MCP agent skill][avs-skill], for questions about sync status

[guide]: https://app.notion.com/p/4095f445bd3181d69ea8f3a1557fdcba
[readme]: https://github.com/convergint/ee-monorepo/blob/main/apps/actions-values-sync/README.md
[agents]: https://github.com/convergint/ee-monorepo/blob/main/apps/actions-values-sync/AGENTS.md
[avs-skill]: https://github.com/convergint/ee-monorepo/blob/main/apps/actions-values-sync/skills/actions-values-sync/SKILL.md
[org-config]: https://github.com/convergint/ee-monorepo/blob/main/apps/actions-values-sync/README.md#organization-config
[assignment]: https://github.com/convergint/ee-monorepo/blob/main/libraries/platform-team-registry/assignment/github-repositories.json
[pim]: https://github.com/convergint/ee-monorepo/blob/main/tools/pim-activate/README.md
