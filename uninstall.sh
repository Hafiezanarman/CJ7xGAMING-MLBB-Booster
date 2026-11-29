#!/system/bin/sh
# Uninstall hook: restore everything, stop the daemon, remove runtime state.

if [ -n "${MODPATH:-}" ] && [ -f "$MODPATH/module.prop" ]; then
    MODDIR="$MODPATH"
else
    MODDIR=$(CDPATH= cd "$(dirname "$0")" 2>/dev/null && pwd -P)
fi
export MODDIR

command -v ui_print >/dev/null 2>&1 || ui_print() { printf '%s\n' "$*"; }

if [ -f "$MODDIR/common/functions.sh" ]; then
    . "$MODDIR/common/functions.sh"
    [ -n "${CJ7_RESTORE_LOADED:-}" ] || { . "$MODDIR/common/restore.sh"; CJ7_RESTORE_LOADED=1; }
    init_state 2>/dev/null
    restore_all 2>/dev/null
    stop_daemon 2>/dev/null
    rm -rf "$STATE_DIR" 2>/dev/null
    ui_print "- CJ7xGAMING booster: saved values restored, state removed"
else
    ui_print "! CJ7xGAMING booster: module files missing, nothing to restore"
fi
exit 0
