#!/usr/bin/env bash
# FinUp Part 17 — SMS + onboarding fixes
#  - Read AM/PM in bank SMS times (BOB "01:44:10 PM" was taken as 1:44 AM,
#    so newer AvlBal messages were treated as stale and ignored).
#  - Order SMS balances by phone-received time; pull-to-refresh on home always
#    takes the balance from the newest bank SMS.
#  - Editing an account only re-stamps balance time if the balance changed.
#  - "UPI"/"IMPS"/"NEFT"... are not sender names; no category rules learned for them.
#  - Onboarding: last 4 digits starts empty and is required (4 digits).
# The change is a patch in parts/17-sms-fixes/ so it survives `rm -rf app` in finup.sh.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")" && pwd)"
cd "$ROOT/app"
PATCH="$ROOT/parts/17-sms-fixes/sms-fixes.patch"
[ -f "$PATCH" ] || { echo "missing $PATCH"; exit 1; }
if ! patch -p1 --forward --dry-run < "$PATCH" >/dev/null; then
  echo "ERROR: Part 17 patch does not apply to generated app/"; patch -p1 --forward --dry-run < "$PATCH" || true; exit 1
fi
patch -p1 --forward < "$PATCH"
grep -q "isGenericParty" lib/sms/parser.dart || { echo "ERROR: parser patch missing"; exit 1; }
grep -q "forceBalance" lib/sms/sync.dart || { echo "ERROR: sync patch missing"; exit 1; }
echo "ok part 17 sms + onboarding fixes"
