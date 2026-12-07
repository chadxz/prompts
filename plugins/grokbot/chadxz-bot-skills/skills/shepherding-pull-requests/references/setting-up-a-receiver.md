# Setting up your PR Notifier receiver

Read this once when you set up the webhook routine that receives PR Notifier
deliveries, and again when that routine's secret changes or deliveries stop
arriving. The `shepherding-pull-requests` skill covers subscribing and handling
each delivery.

## Your signing secret

You need two credentials. `PR_NOTIFIER_TOKEN` is one API token every bot shares,
and `--label` says which bot is calling. The signing secret is your own: you
send it, at least 16 bytes, in each subscribe request. PR Notifier stores it on
that subscription and signs every delivery with it, in the
`X-PR-Notifier-Signature` header and in `envelope_signature` in the body. PR
Notifier never makes a secret for you.

Both signatures matter. Your webhook routine rejects a delivery whose header
doesn't match its sender secret with a `401`, and PR Notifier never retries a
`4xx`, so a mismatch loses the event without any error you'll see. The routine
also strips headers before it wakes you, so `prn_agent.py verify` rechecks
`envelope_signature`. That's what stops someone who knows your routine's URL
from faking a `pr.mergeable` and getting you to merge. Both checks pass only
when the routine's sender secret, the subscription's `signing_secret` and the
`--secret-env` variable hold the same value.

## Set up your receiver once

1. Make one webhook routine of your own to receive deliveries.
2. Find its secret variable. The box exposes each webhook routine's secret to
   routine runs as `ROUTINE_WEBHOOK_SECRET_<ID>`, where `<ID>` is the first 12
   hex characters of the routine id, without the dash, in uppercase. Routine
   `0783c3ea-4440-...` is `ROUTINE_WEBHOOK_SECRET_0783C3EA4440`. Check the name
   is there with `env | rg -o '^ROUTINE_WEBHOOK_SECRET_[A-Z0-9]+'`. Use that
   variable, since you can't set a lasting env var of your own on the box.
3. Set that same value as the routine's sender secret, because the routine
   doesn't check PR Notifier's header with it until you do. Write it to a file
   with
   `umask 077; printenv ROUTINE_WEBHOOK_SECRET_<ID> | tr -d '\n' > /tmp/<file>`,
   call UpdateRoutine `set_sender_secret` with that file as `secretFile`, and
   delete the file.
4. Pass `--secret-env ROUTINE_WEBHOOK_SECRET_<ID>` on every `subscribe` and
   `verify`. The script's default, `PR_NOTIFIER_SIGNING_SECRET`, doesn't exist
   on the box, and there's no shared signing secret to wait for.

Never print the secret or put it on a command line, and only use your own
routine's variable, even though other bots' variables sit on the same box. If
the routine's secret changes, such as after `rotate_secret`, do steps 3 and 4
again and subscribe your open PRs again, since each subscription keeps the
secret it was created with.
