#!/system/bin/sh
# Late-start service: safety restore, then background monitor daemon.
# Boot-safe: any tuning left applied by a previous session is rolled back
# before new monitoring starts, which prevents stuck frequencies after a crash.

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
    warn "stale tuning detected at boot; restoring before restart"
    # SettingsProvider is up here, so display settings can be restored too.
    restore_all
fi
write_state "$EXTREME_ENGINE_FILE" "inactive"
write_state "$THERMAL_FILE" 0
rm -f "$LOCK_FILE" "$DAEMON_PID_FILE" 2>/dev/null

# Do not respawn the monitor daemon while automatic detection is disabled.
[ "$(read_state "$ENABLED_FILE")" = "1" ] || exit 0

start_daemon
exit 0
