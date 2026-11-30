#!/system/bin/sh
# Early boot safety pass. Restores any tuning that was active when the device
# rebooted and clears stale daemon locks. No tuning is applied this early.

MODDIR="/data/adb/modules/cj7_mlbb_booster"
[ -f "$MODDIR/module.prop" ] || MODDIR=$(CDPATH= cd "$(dirname "$0")" 2>/dev/null && pwd -P)
export MODDIR

if [ -f "$MODDIR/disable" ]; then
    exit 0
fi

. "$MODDIR/common/functions.sh"
[ -n "${CJ7_RESTORE_LOADED:-}" ] || { . "$MODDIR/common/restore.sh"; CJ7_RESTORE_LOADED=1; }

init_state
if is_applied; then
    warn "post-fs-data: rolling back sysfs/nice from previous session"
    restore_early
fi
write_state "$EXTREME_ENGINE_FILE" "inactive"
rm -f "$LOCK_FILE" "$DAEMON_PID_FILE" 2>/dev/null
exit 0
