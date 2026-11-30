#!/system/bin/sh
# =============================================================================
# CJ7xGAMING MLBB Performance Booster - WebUI command bridge
# -----------------------------------------------------------------------------
# Called by webroot/app.js through the root manager WebUI exec API
# (ksu.exec / MMRL WebUI X). Only the actions listed below are accepted; the
# page never sends arbitrary shell text. All tuning logic stays in bin/cj7-mlbb.
# =============================================================================

MODDIR="/data/adb/modules/cj7_mlbb_booster"
if [ ! -f "$MODDIR/bin/cj7-mlbb" ]; then
    _here=$(CDPATH= cd "$(dirname "$0")" 2>/dev/null && pwd -P)
    if [ -f "$_here/bin/cj7-mlbb" ]; then
        MODDIR="$_here"
    elif [ -f "$_here/../bin/cj7-mlbb" ]; then
        MODDIR=$(CDPATH= cd "$_here/.." 2>/dev/null && pwd -P)
    fi
fi
CLI="$MODDIR/bin/cj7-mlbb"

fail() {
    printf '[FAIL] WEBUI: %s\n' "$*"
    exit 1
}

[ -f "$CLI" ] || fail "module files missing at $MODDIR"
chmod 0755 "$CLI" 2>/dev/null
[ -x "$CLI" ] || fail "control interface is not executable: $CLI"

_action="$1"
[ -n "$_action" ] || fail "no action supplied"
shift 2>/dev/null

case "$_action" in
    status|thermal|target|launch|enable|disable|restore|logs|selftest|version|help)
        [ "$#" -eq 0 ] || fail "too many arguments for $_action"
        exec "$CLI" "$_action"
        ;;
    extreme)
        [ "$#" -eq 1 ] || fail "extreme requires exactly one argument"
        case "$1" in
            on|off|status) exec "$CLI" extreme "$1" ;;
            *) fail "unknown extreme option ($1)" ;;
        esac
        ;;
    profile)
        [ "$#" -eq 1 ] || fail "profile requires exactly one argument"
        case "$1" in
            auto|balanced|performance|extreme|battery) exec "$CLI" profile "$1" ;;
            *) fail "unknown profile ($1)" ;;
        esac
        ;;
    *)
        fail "unknown action ($_action)"
        ;;
esac
