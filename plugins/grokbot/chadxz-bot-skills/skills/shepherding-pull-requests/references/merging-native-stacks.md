# Merging a native GitHub stack

Read this before merging any PR in a native GitHub stack (one created with
`gh stack`).

## Check what kind of stack it is

A native GitHub stack is one GitHub knows about. A PR whose base is just another
PR's branch (a plain stacked branch) is not one: merge-async on its top PR only
merges it into the branch below, not into the default branch. Merge plain stacks
bottom-up into the default branch with the normal merge.

## Merge from as far up as is ready

Find the highest PR whose own PR and every PR below it are all ready (section 5
of the skill applied to each), and merge-async that one. It merges everything
below it in one step, which is faster than merging bottom-up. Never merge an
upper PR if any PR below it isn't ready.

## Who can make the call

GitHub rejects `gh pr merge` and the plain merge endpoint for PRs in a native
stack. The GitHub connector and cloud agents can't run merge-async either, so
don't hand a stacked merge to any of them. Run it with a `gh` CLI that's logged
in as the owner's account, on your own computer or the owner's machine. Check
`gh auth status` first; if your own computer is logged in, use it and don't wait
on the owner's machine.

## The call

Use a merge method the repo allows (see step 6 of the skill's section 5). Pass
it as `merge_method`, along with `merge_action=direct_merge`, the expected head
`sha`, and `bypass_rules=false`:

```sh
gh api -X PUT repos/{owner}/{repo}/pulls/{top}/merge-async \
  -f merge_method=merge -f merge_action=direct_merge \
  -f sha={top head sha} -F bypass_rules=false
```

It returns `"status":"pending"` and a `uuid`. Poll
`gh api repos/{owner}/{repo}/pulls/{top}/merge-async/{uuid}` every few seconds
until it reads `"status":"merged"` with the merge commit `sha`. Then run
`gh pr view` on every PR in the stack and confirm each one reads MERGED with
that commit before you report the merge.
