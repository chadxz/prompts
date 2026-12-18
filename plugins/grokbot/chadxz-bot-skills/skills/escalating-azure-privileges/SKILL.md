---
name: escalating-azure-privileges
description: >-
  Use whenever a task hits an Azure or Microsoft Entra ID permission error,
  needs elevated Azure or Entra privileges, or requires PIM activation for Chad
  to grant admin consent, manage app registrations or role-assignable Entra
  groups, or run privileged Entra applies. Escalates privileges autonomously
  with the pim-activate CLI on Chad's Mac instead of asking Chad to PIM.
---

# Escalating Azure privileges

Activate Chad's eligible Microsoft Entra ID directory roles autonomously with
`pim-activate` on Chad's Mac
(`machineId: 484f84c2-f218-4443-bb08-3778e593f230`). Never ask Chad to open the
Azure portal and PIM for you.

- Run `pim-activate` yourself whenever a step requires one of Chad's eligible
  Entra roles. It signs in through Chrome on Chad's Mac and completes silently
  when Chrome already has an active Entra session.
- If the Mac is offline, treat the step as waiting on the Mac, not asking Chad
  to PIM.
- Ask Chad only when `pim-activate` blocks on interactive auth he must complete
  (expired Entra login, an MFA prompt / `MfaRule`, or a role he isn't eligible
  for), and state the exact error.
- Don't try `az rest` against the Graph PIM API. Azure CLI's Graph token never
  carries the PIM permissions, so those calls fail.

## Finding Chad's eligible PIM roles

Chad's specific eligible Entra ID directory roles are stored in private bot
memory rather than hardcoded in this public repo. Check private bot memory
first, or discover his current tenant-wide (`/`) eligible roles live (read-only)
with `pim-activate`. Because the CLI has no `--list` flag, pass a nonexistent
role name—it stops before submitting any activation and prints his current
eligible list:

```sh
pim-activate --role "__list_only__" --justification "Check eligible PIM roles"
```

`pim-activate` only activates tenant-wide (`/`) Entra ID directory roles (not
Azure RBAC resource or management-group PIM roles) and defaults to Convergint's
Entra tenant automatically.

## Where to run `pim-activate`

The tool lives in `convergint/ee-monorepo` at `tools/pim-activate/` and may not
be on `PATH` in a non-login shell. On Chad's Mac, resolve it in order:

1. `pim-activate` (if built onto `PATH`, e.g. `~/.local/bin/pim-activate`).
2. `~/src/convergint/ee-monorepo/main/tools/pim-activate/dist/pim-activate`
   (pre-built binary in the `main` worktree).
3. `cd ~/src/convergint/ee-monorepo/main/tools/pim-activate && mise :run -- <flags>`
   (builds and runs; note `~/src/convergint/ee-monorepo` itself is a bare repo,
   so always run from a worktree).

## Activating a role

```sh
~/src/convergint/ee-monorepo/main/tools/pim-activate/dist/pim-activate \
  --role "<Role Name>" \
  --justification "<Brief reason for audit log>" \
  --duration 1h
```

| Flag              | Required | Notes                                                                |
| ----------------- | -------- | -------------------------------------------------------------------- |
| `--role`          | Yes      | Entra role display name (case-insensitive). Quote names with spaces. |
| `--justification` | Yes      | Specific reason recorded in the PIM audit log.                       |
| `--duration`      | No       | Whole minutes (e.g. `30m`, `1h`, `2h`). Default `1h`.                |
| `--device-code`   | No       | Print a device code instead of opening Chrome.                       |
| `--tenant`        | No       | Entra tenant ID. Defaults to Convergint's tenant.                    |

### Verifying activation and handling errors

- **Success (exit `0`):** Prints status `Provisioned` or `Granted` (with the
  request ID). Wait 1–2 minutes for Entra propagation before retrying the
  privileged operation. `PendingApproval` means an approver must approve it
  first.
- **`RoleAssignmentExists`:** The role is already active for Chad—proceed with
  the task.
- **`ExpirationRule`:** `--duration` exceeds the role's maximum; retry with a
  shorter duration such as `1h`.
- **`JustificationRule`:** Policy rejected the justification; retry with a more
  descriptive reason.
- **`MfaRule`:** Activation requires MFA and Chrome reused a session without it.
  Retry with `--device-code` or ask Chad to complete MFA.
- **`TicketingRule` or `AcrsRule`:** Policy requires fields `pim-activate`
  doesn't send; activate in the Azure portal via the
  `using-codex-for-mac-browser-work` skill.
- **Exit codes:** `0` succeeded, `1` sign-in or Graph error, `2` invalid flags.
  Tokens stay in memory for that run only; nothing is written to disk.
