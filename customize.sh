#!/system/bin/sh
# =============================================================================
# CJ7xGAMING MLBB Performance Booster - official Magisk-style installer
# Works with Magisk, KernelSU, KernelSU Next and APatch module installers.
# All real work is done here; update-binary is the standard official stub.
# =============================================================================

if [ -n "${MODPATH:-}" ] && [ -d "$MODPATH" ]; then
    :
else
    MODPATH=$(CDPATH= cd "$(dirname "$0")" 2>/dev/null && pwd -P)
fi
export MODPATH

command -v ui_print >/dev/null 2>&1 || ui_print() { printf '%s\n' "$*"; }
command -v abort >/dev/null 2>&1 || abort() { printf '! %s\n' "$*"; exit 1; }

# ANSI colors only when attached to a real terminal; Magisk app gets plain text.
if [ -t 1 ]; then
    C_R='\033[31m'; C_S='\033[37m'; C_D='\033[0m'; C_K='\033[40m'
else
    C_R=''; C_S=''; C_D=''; C_K=''
fi

ui_print "${C_K}${C_R}================================================${C_D}"
ui_print "${C_K}${C_S}       CJ7-MLBB-PERFORMANCE${C_D}"
ui_print "${C_K}${C_R}       MLBB ROOT PERFORMANCE${C_D}"
ui_print "${C_K}${C_S}------------------------------------------------${C_D}"
ui_print "${C_K}${C_S} Developer : CJ7xGAMING${C_D}"
ui_print "${C_K}${C_S} Author    : CJ7${C_D}"
ui_print "${C_K}${C_S} Version   : 1.1.7 (versionCode 9)${C_D}"
ui_print "${C_K}${C_S} Target    : Mobile Legends: Bang Bang${C_D}"
ui_print "${C_K}${C_S} Theme     : Neon Dark Purple WebUI${C_D}"
ui_print "${C_K}${C_R}================================================${C_D}"
ui_print " "

if [ ! -f "$MODPATH/common/functions.sh" ]; then
    abort "Module files are incomplete (common/functions.sh missing)"
fi
MODDIR="$MODPATH"
export MODDIR
. "$MODPATH/common/functions.sh"

ui_print " Source : $CJ7_REPO_URL"
ui_print " "

ui_print "- [1/6] Architecture check"
if is_arm64; then
    ui_print "  [OK] ARM64 detected"
else
    abort "  [FAIL] ARM64 device required, installation aborted"
fi

ui_print "- [2/6] Android version check"
_sdk=$(android_sdk)
if is_number "$_sdk" && [ "$_sdk" -ge 29 ] 2>/dev/null; then
    ui_print "  [OK] Android SDK $_sdk supported range (10-17)"
    if [ "$_sdk" -gt 37 ] 2>/dev/null; then
        ui_print "  [WARN] Newer SDK than tested range; tuning is detection-based and safe"
    fi
else
    abort "  [FAIL] Android 10 (SDK 29) or newer required"
fi

ui_print "- [3/6] Root environment check"
_env=$(root_environment)
case "$_env" in
    unknown) ui_print "  [WARN] Unknown root solution; module scripts are still compatible" ;;
    *)       ui_print "  [OK] $_env" ;;
esac

ui_print "- [4/6] Hardware node discovery"
_cpu_nodes=0
for _d in /sys/devices/system/cpu/cpu[0-9]*/cpufreq; do [ -d "$_d" ] && _cpu_nodes=$((_cpu_nodes + 1)); done
_gpu_nodes=0
for _d in /sys/class/devfreq/*; do
    case "${_d##*/}" in *gpu*|*mali*|*kgsl*|*adreno*) [ -d "$_d" ] && _gpu_nodes=$((_gpu_nodes + 1)) ;; esac
done
ui_print "  [OK] CPU cpufreq clusters: $_cpu_nodes"
if [ "$_gpu_nodes" -gt 0 ]; then
    ui_print "  [OK] GPU devfreq nodes: $_gpu_nodes"
else
    ui_print "  [SKIP] GPU devfreq: NOT SUPPORTED (detection only)"
fi

ui_print "- [5/6] MLBB package check"
_installed=""
for _pkg in com.mobile.legends com.mobilelegends.mi; do
    if command -v pm >/dev/null 2>&1; then
        [ -n "$(pm path "$_pkg" 2>/dev/null)" ] && _installed="$_installed $_pkg"
    fi
done
if [ -n "$_installed" ]; then
    ui_print "  [OK] Detected:${_installed}"
else
    ui_print "  [SKIP] MLBB not installed yet; detection will run at game start"
fi

ui_print "- [6/6] Installing module files"
# Set directories and files separately. A blanket "chmod -R 0644" would strip
# the execute bit from webroot/ and source/, which can break WebUI traversal.
find "$MODPATH" -type d -exec chmod 0755 {} + 2>/dev/null
find "$MODPATH" -type f -exec chmod 0644 {} + 2>/dev/null
for _dir in "$MODPATH" "$MODPATH/META-INF" "$MODPATH/META-INF/com" "$MODPATH/META-INF/com/google" \
            "$MODPATH/META-INF/com/google/android" "$MODPATH/common" "$MODPATH/bin" \
            "$MODPATH/system" "$MODPATH/system/bin" "$MODPATH/logs"; do
    chmod 0755 "$_dir" 2>/dev/null
done

chmod 0755 "$MODPATH/common"/*.sh 2>/dev/null
chmod 0755 "$MODPATH/bin/cj7-mlbb" 2>/dev/null
chmod 0755 "$MODPATH/bin/busybox" 2>/dev/null
chmod 0755 "$MODPATH/webui.sh" 2>/dev/null
chmod 0755 "$MODPATH/system/bin/cj7-mlbb" 2>/dev/null
chmod 0755 "$MODPATH/system/bin/cj7-busybox" 2>/dev/null
chmod 0755 "$MODPATH/system/bin/cj7-selftest" 2>/dev/null
chmod 0755 "$MODPATH/service.sh" "$MODPATH/post-fs-data.sh" "$MODPATH/uninstall.sh" "$MODPATH/customize.sh" 2>/dev/null
chmod 0755 "$MODPATH/META-INF/com/google/android/update-binary" 2>/dev/null
chmod 0644 "$MODPATH/module.prop" "$MODPATH/system.prop" "$MODPATH/README.md" 2>/dev/null
chmod 0644 "$MODPATH/LICENSE-BusyBox.txt" "$MODPATH/classes.dex" 2>/dev/null
chmod 0644 "$MODPATH/META-INF/com/google/android/updater-script" 2>/dev/null
mkdir -p "$MODPATH/logs" 2>/dev/null
chmod 0755 "$MODPATH/logs" 2>/dev/null

# Bundled BusyBox is optional: verify it really runs on this ARM64 device.
# If it cannot run, the module continues to use the system's own shell tools.
if [ -x "$MODPATH/bin/busybox" ]; then
    _bbver=$("$MODPATH/bin/busybox" --help 2>/dev/null | head -n 1)
    case "$_bbver" in
        BusyBox*) ui_print "  [OK] Bundled BusyBox: $_bbver (ARM64 static)" ;;
        *)        ui_print "  [WARN] Bundled BusyBox could not run; system tools remain in use" ;;
    esac
else
    ui_print "  [WARN] Bundled BusyBox missing; system tools remain in use"
fi
ui_print "  [OK] BusyBox license included: LICENSE-BusyBox.txt (GPLv2)"

# Compiled Java DEX: real integrity self-test, invoked on demand via app_process.
if [ -s "$MODPATH/classes.dex" ]; then
    ui_print "  [OK] classes.dex: DEX integrity self-test included"
else
    ui_print "  [WARN] classes.dex missing; self-test unavailable"
fi
if [ -f "$MODPATH/source/com/cj7xgaming/mlbb/SelfTest.java" ]; then
    ui_print "  [OK] Java source included for audit"
fi

# WebUI command bridge: allowlisted actions only, used by webroot/app.js.
if [ -f "$MODPATH/webui.sh" ] && [ -f "$MODPATH/webroot/app.js" ]; then
    ui_print "  [OK] WebUI live command bridge included"
else
    ui_print "  [WARN] WebUI command bridge missing; WebUI stays read-only"
fi
if [ -f "$MODPATH/common/performance_profiles.sh" ] && grep -q 'auto)' "$MODPATH/common/performance_profiles.sh" 2>/dev/null; then
    ui_print "  [OK] AUTO profile + thermal guard included"
else
    ui_print "  [WARN] AUTO profile files missing"
fi
if [ -f "$MODPATH/common/extreme_engine.sh" ] && grep -q 'EXTREME_ENGINE' "$MODPATH/common/extreme_engine.sh" 2>/dev/null; then
    ui_print "  [OK] EXTREME performance engine included"
else
    ui_print "  [WARN] EXTREME performance engine missing"
fi

# Preserve user configuration across reinstalls.
mkdir -p /data/adb/cj7_mlbb_booster/state /data/adb/cj7_mlbb_booster/backup /data/adb/cj7_mlbb_booster/logs 2>/dev/null
if [ ! -f /data/adb/cj7_mlbb_booster/config ]; then
    cat > /data/adb/cj7_mlbb_booster/config <<'EOF'
# CJ7xGAMING MLBB Performance Booster configuration
# Edit with a root text editor; changes apply on next game start/reboot.
POLL_INTERVAL=2
MONITOR_INTERVAL=10
MAX_LOG_LINES=600
LOG_ENABLED=1

# 0 = follow system display policy. Any other value must be advertised
# by the firmware (see "cj7-mlbb status") or it will be ignored.
FPS_TARGET=0

# AUTO profile: MLBB picks a base profile at game start from thermal level.
# Values must be one of: balanced | performance | extreme | battery.
AUTO_PROFILE_NORMAL=performance
AUTO_PROFILE_WARM=balanced
AUTO_PROFILE_HOT=battery

# Minimum-frequency floors, in percent of the kernel-reported range.
# CPU_FLOOR_BIG / CPU_FLOOR_BIG_EXTREME apply only to the fastest cluster in
# PERFORMANCE / EXTREME mode while the thermal guard reports nominal temperature.
CPU_FLOOR_BALANCED=15
CPU_FLOOR_PERFORMANCE=30
CPU_FLOOR_BIG=45
CPU_FLOOR_EXTREME=40
CPU_FLOOR_BIG_EXTREME=60
GPU_FLOOR_BALANCED=20
GPU_FLOOR_PERFORMANCE=55
GPU_FLOOR_EXTREME=70

# Extra boost (percentage points) added on top of the floors above when
# PERFORMANCE or EXTREME mode is active and the device is thermally nominal.
CPU_BOOST_EXTRA=10
GPU_BOOST_EXTRA=10

# Kernel sched_boost, enabled only in PERFORMANCE/EXTREME while thermally nominal.
SCHED_BOOST=1

# Game thread nice values (range -5..0; 0 = no priority change).
NICE_BALANCED=-1
NICE_PERFORMANCE=-3
NICE_EXTREME=-5

# EXTREME requests the highest refresh rate advertised by the firmware, up to
# this cap. No rate is ever requested unless the display service reports it.
FPS_EXTREME_CAP=144

# EXTREME engine: a separate layer that activates only when the effective
# profile is extreme, MLBB is running, thermal level is 0 and battery is not
# below EXTREME_ENGINE_MIN_BATTERY. Floors are percentages of the kernel-
# reported range; OEM maximum frequencies are never raised.
# Toggle with: su -c 'cj7-mlbb extreme on' / 'cj7-mlbb extreme off'
EXTREME_ENGINE=1
EXTREME_ENGINE_CPU_FLOOR=80
EXTREME_ENGINE_BIG_FLOOR=90
EXTREME_ENGINE_GPU_FLOOR=90
EXTREME_ENGINE_RENDER_NICE=-7
EXTREME_ENGINE_MIN_BATTERY=25

# Thermal guard thresholds in degrees Celsius (never disables throttling).
TEMP_BATTERY_WARM=41
TEMP_BATTERY_HOT=44
TEMP_SOC_WARM=65
TEMP_SOC_HOT=75
MEM_WARN_MB=350
EOF
    chmod 0644 /data/adb/cj7_mlbb_booster/config 2>/dev/null
    ui_print "  [OK] Default configuration created"
else
    ui_print "  [OK] Existing configuration preserved"
    # Add newly introduced keys without overwriting the user's own values.
    for _newkey in CPU_BOOST_EXTRA=10 GPU_BOOST_EXTRA=10 SCHED_BOOST=1 \
                   NICE_BALANCED=-1 NICE_PERFORMANCE=-3 \
                   CPU_FLOOR_EXTREME=40 CPU_FLOOR_BIG_EXTREME=60 \
                   GPU_FLOOR_EXTREME=70 NICE_EXTREME=-5 FPS_EXTREME_CAP=144 \
                   AUTO_PROFILE_NORMAL=performance AUTO_PROFILE_WARM=balanced \
                   AUTO_PROFILE_HOT=battery EXTREME_ENGINE=1 \
                   EXTREME_ENGINE_CPU_FLOOR=80 EXTREME_ENGINE_BIG_FLOOR=90 \
                   EXTREME_ENGINE_GPU_FLOOR=90 EXTREME_ENGINE_RENDER_NICE=-7 \
                   EXTREME_ENGINE_MIN_BATTERY=25; do
        _kn=${_newkey%%=*}
        grep -q "^$_kn=" /data/adb/cj7_mlbb_booster/config 2>/dev/null || printf '%s\n' "$_newkey" >> /data/adb/cj7_mlbb_booster/config
    done
    ui_print "  [OK] New boost keys synced into existing config"
fi

ui_print " "
ui_print "${C_K}${C_R}INSTALL COMPLETE - reboot, then: su -c 'cj7-mlbb status'${C_D}"
ui_print " "
