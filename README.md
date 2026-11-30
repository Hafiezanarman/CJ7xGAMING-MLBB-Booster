# CJ7-MLBB-PERFORMANCE

**Display name:** `CJ7-MLBB-PERFORMANCE`  
**Module ID:** `cj7_mlbb_booster`  
**Version:** 1.2.3 (versionCode 15)  
**Author:** CJ7  
**Developer:** CJ7xGAMING  
**Target game:** Mobile Legends: Bang Bang (`com.mobile.legends`, `com.mobilelegends.mi`)  
**Repository:** https://github.com/Hafiezanarman/CJ7xGAMING-MLBB-Booster.git

---

## 1. Introduction

A root-based, detection-driven performance module for Mobile Legends: Bang Bang. It applies only settings that the running kernel, GPU driver and display firmware actually expose. Every value it changes is backed up first and restored when the game exits, when the module is disabled, on reboot and on uninstall.

Design priority: **real hardware compatibility, stable frame pacing and thermal safety over unrealistic performance claims.**

This module does not modify MLBB memory or game files, does not bypass anti-cheat, does not inject GPU drivers, does not replace vendor libraries, does not disable thermal throttling, and does not weaken Android security.

---

## 2. Features

| Engine | What it really does |
|---|---|
| CPU | Detects clusters, cores, available governors, hardware frequency limits, schedutil, uclamp and EAS. Applies only whitelisted governors and kernel-advertised frequencies. Never raises the OEM frequency ceiling. Applies a modest, reversible `nice` value to game threads. In PERFORMANCE mode the fastest cluster gets a higher floor and a `performance` governor **only while thermally nominal**. |
| GPU | Detects Mali/Adreno through devfreq nodes, available governors and frequency lists. Preserves OEM adaptive governors (e.g. `msm-adreno-tz`). Adds Adreno `gpuclk_min_freq` boosting where exposed. Max clocks are never raised; vendor libraries are never touched. |
| FPS / display | Reads supported refresh rates from the display service. Requests a rate only when the firmware advertises it (60/90/120 Hz where actually supported), and pairs `peak_refresh_rate` with `min_refresh_rate` where available. No fake FPS unlocks. |
| Touch | Detects touch interfaces. Because Android has no universal documented latency node, it writes nothing by default. Device-specific, user-documented nodes can be enabled through an allowlist. Firmware is never modified. |
| RAM | Monitors `MemAvailable`, PSI memory pressure and ZRAM. Keeps Android LMKD intact: no cache cleaning, no app kills, no ZRAM changes. |
| Thermal | Monitors SoC/GPU/battery temperatures and thermal service status. Degrades tuning when warm/hot. Never writes thermal nodes or disables throttling. The WebUI shows live level/temperatures and the effective profile. |
| Network | Monitors Wi-Fi/mobile interfaces, default route and link changes. No DNS, proxy, carrier or routing changes. Server-side latency is not claimed or affected. |
| Game detection | Polls `/proc/<pid>/cmdline` for exact MLBB package names, so truncated `comm` names are handled. Activates on game start and restores on exit, including abnormal termination. |
| WebUI | Neon dark purple WebUI with live command execution through the root manager bridge (KernelSU, KSU-Next, APatch, WebUI X). The exec layer accepts synchronous, callback-style (2 or 3 arguments) and Promise-returning bridges, and normalizes `errno`/`code`/`exitCode` plus object, string and error payloads. `webui.sh` uses the bridge directly when it is root and automatically goes through `su` when the manager executes WebUI commands as the app user. Only allowlisted actions are accepted; no arbitrary shell text from the page is evaluated. Falls back to copy-to-shell when no bridge exists. |
| Profiles | `auto` (default), `balanced`, `performance`, `extreme`, `battery`. `auto` picks a safe base profile at game start from the current thermal level; thermal guard can then temporarily downgrade the effective profile. |
| EXTREME engine | A separate opt-in layer above the EXTREME profile. It raises CPU/GPU minimum frequencies inside kernel-reported ranges, adds a modest extra `nice` priority to render threads, and runs only while EXTREME is effective, MLBB is active, temperature is nominal and battery is sufficient. Fully backed up and restored. |
| Safety | Path validation, writable-node checks, backup-before-write, idempotent restore, stale-state rollback at boot, log rotation. |

---

## 3. Supported Android versions

- Android 10 (SDK 29) through Android 17 (SDK 37).
- ARM64 (`arm64-v8a`) devices only. Installation aborts on non-ARM64 hardware.
- Devices without cpufreq/devfreq nodes still install and run in detection-only mode for those engines.

---

## 4. Supported root environments

- Magisk (module installer, magic mount)
- KernelSU
- KernelSU Next
- APatch

The module uses standard `module.prop`, `customize.sh`, `service.sh`, `post-fs-data.sh`, `uninstall.sh`, `system.prop` and a `META-INF/com/google/android/` installer stub, so it installs through each root solution's official module installer.

Live WebUI command execution requires a manager that exposes the KernelSU-compatible `ksu.exec` bridge (KernelSU, KSU-Next, APatch, WebUI X, KsuWebUIStandalone). Stock Magisk manager has no WebUI bridge, so use the Termux commands there; installation and tuning are unaffected.

---

## 5. Installation

1. Flash/install the versioned file `CJ7xGAMING-MLBB-Booster-v1.2.3.zip` from Magisk → Modules → Install from storage (or the equivalent in KernelSU / APatch). Do **not** install an older generic `CJ7xGAMING-MLBB-Booster.zip`; the remote generic ZIP was stale at 1.1.2 when this release was prepared.
2. The installer prints a hardware compatibility report. ARM64 and Android 10+ are required.
3. Reboot.
4. Verify:

```sh
su -c 'cj7-mlbb status'
```

The command must print `[OK] ROOT ACCESS`, `[OK] ARM64 ARCHITECTURE` and the detected engines. Unsupported hardware is reported as `[SKIP] ... NOT SUPPORTED` rather than invented.

---

## 6. Usage

Tuning activates automatically when MLBB starts and is restored when MLBB stops. No game files are touched.

### Termux commands

```sh
su -c 'cj7-mlbb status'
su -c 'cj7-mlbb thermal'
su -c 'cj7-mlbb target'
su -c 'cj7-mlbb launch'
su -c 'cj7-mlbb extreme status'
su -c 'cj7-mlbb extreme on'
su -c 'cj7-mlbb extreme off'
su -c 'cj7-mlbb enable'
su -c 'cj7-mlbb disable'
su -c 'cj7-mlbb profile balanced'
su -c 'cj7-mlbb profile performance'
su -c 'cj7-mlbb profile extreme'
su -c 'cj7-mlbb profile battery'
su -c 'cj7-mlbb profile auto'
su -c 'cj7-mlbb restore'
su -c 'cj7-mlbb logs'
su -c 'cj7-mlbb busybox'
su -c 'cj7-mlbb busybox uname -a'
su -c 'cj7-busybox ls -l /data/adb'
su -c 'cj7-mlbb selftest'
su -c 'cj7-selftest'
```

`cj7-mlbb` is available in the root shell PATH through the systemless wrapper installed at `/system/bin/cj7-mlbb`.

- `status` — full diagnostics, no changes made.
- `thermal` — current thermal level, temperatures, auto base and effective profile.
- `target` — target MLBB app, installed packages and running pids.
- `launch` — launch the installed supported MLBB package via root; refuses if MLBB is not installed.
- `extreme {on|off|status}` — control and inspect the separate EXTREME engine. It remains dormant until the effective profile is `extreme`.
- `enable` / `disable` — control automatic detection; `disable` also restores everything.
- `profile ...` — saved immediately; applied at once if the game is running. `auto` selects the base profile from temperature.
- `restore` — rolls back current tuning but keeps the enabled/disabled state.
- `logs` — last 80 lines of the diagnostic log.
- `busybox` — runs the bundled static ARM64 BusyBox on demand. Add any applet and its arguments, e.g. `su -c 'cj7-mlbb busybox du -sh /data/adb'`.

### WebUI (live commands)

Open the module WebUI from KernelSU, KernelSU-Next, APatch, WebUI X or another manager exposing the KernelSU-compatible `ksu.exec` bridge. Profile buttons and quick commands are executed immediately through `/data/adb/modules/cj7_mlbb_booster/webui.sh`.

- The bridge accepts only `status`, `thermal`, `target`, `launch`, `extreme <on|off|status>`, `enable`, `disable`, `restore`, `logs`, `selftest`, `version`, `help` and `profile <auto|balanced|performance|extreme|battery>`. There is no WebUI button for the engine toggle; use the CLI or add your own allowlisted call if desired.
- It never evaluates arbitrary text from the page, so a UI label or injected script cannot become a shell command.
- Command output is shown in the WebUI. Without an exec bridge, the exact `su -c 'cj7-mlbb ...'` command is shown so it can be copied into a root shell.
- Diagnostics (`status`), thermal state (`thermal`) and target app state (`target`) refresh automatically on open when the bridge is available. The Thermal card shows level, SoC/GPU/battery temperatures, saved profile and effective profile. The Target App card shows the MLBB icon, supported packages, installed/running state, **Check target** and **Launch MLBB** buttons.

### Bundled BusyBox (ARM64)

- Binary: `bin/busybox` inside the module, installed at `/data/adb/modules/cj7_mlbb_booster/bin/busybox`.
- Version: **BusyBox v1.36.1**, genuine static **ARM64 / AARCH64** build (ELF64, `EM_AARCH64`) from the Ubuntu `busybox-static` arm64 package. Its SHA-256 is `52151e7f322f926b64049cdaa1410dc3ea6485525e0624b05813791c219ae933`.
- Root-shell launcher: `/system/bin/cj7-busybox` (systemless), so `su -c 'cj7-busybox <applet>'` works. You can also use `su -c 'cj7-mlbb busybox <applet>'`.
- It is an **on-demand utility only**: the module does not add it to `PATH`, does not create or replace system applets/symlinks, and no tuning engine depends on it. Devices without a working bundled binary simply report `[SKIP] BUSYBOX` and keep using their own shell tools.
- License: `LICENSE-BusyBox.txt` contains the upstream attribution and the full GNU GPL v2 text (BusyBox is GPL-2.0).

### DEX self-test (`classes.dex`)

- `classes.dex` is a **real compiled Java class**, not a placeholder: `com.cj7xgaming.mlbb.SelfTest`, built with `javac` and R8/D8 (`dex\n039`, 5,216 bytes). Its readable source is shipped at `source/com/cj7xgaming/mlbb/SelfTest.java` for audit.
- What it actually does: reads `module.prop`, checks that `id=cj7_mlbb_booster`, verifies that `bin/cj7-mlbb`, `bin/busybox` and `system/bin/cj7-busybox` exist and are executable, computes the **SHA-256 of the bundled BusyBox** and compares it with the expected value. It prints `[OK]`/`[FAIL]` lines and exits non-zero on any failure.
- It **only reads** files. It contains no game logic, no memory editing, no anti-cheat interaction and no writes.
- Magisk/KernelSU/APatch do not load `classes.dex` automatically. It is invoked on demand by the systemless launcher `/system/bin/cj7-selftest`, which uses Android `app_process -Djava.class.path=... com.cj7xgaming.mlbb.SelfTest`. `su -c 'cj7-mlbb selftest'` uses the same launcher.
- Devices without `app_process` report a clear error; the rest of the module is completely independent of the DEX. `cj7-mlbb status` reports `[OK] SELFTEST DEX: bundled classes.dex (5216 bytes, Java integrity check)`.

---

## 7. Configuration

Runtime state lives in `/data/adb/cj7_mlbb_booster/`:

| Path | Purpose |
|---|---|
| `config` | User-editable tuning thresholds (created on install, preserved on reinstall) |
| `state/` | Enabled flag, profile, active flag, thermal level, lock/PID files |
| `backup/sysfs.txt` | Original sysfs values, one per line |
| `backup/settings.txt` | Original Android settings values |
| `backup/nice.txt` | Original thread nice values |
| `touch_allowlist` | Optional, user-supplied documented touch nodes |
| `logs/booster.log` | Fallback log location |
| `/data/adb/modules/cj7_mlbb_booster/logs/booster.log` | Primary log location |

### Auto profile (default)

`profile auto` is the default for fresh installs. At MLBB start the daemon reads the current thermal level and picks a base profile from `config`:

```text
AUTO_PROFILE_NORMAL=performance   # level 0 / normal
AUTO_PROFILE_WARM=balanced        # level 1 / warm
AUTO_PROFILE_HOT=battery          # level 2 / hot
```

Each value must be one of `balanced`, `performance`, `extreme`, `battery`. The existing thermal guard then still applies its normal degradation while the game runs, so an auto-selected `performance` base becomes `balanced` or `battery` as the device heats up. Use `su -c 'cj7-mlbb thermal'` or the WebUI Thermal card to see the saved, base and effective profiles.

### Touch allowlist (optional)

Android has no universal safe touch-latency sysfs node. If your device documentation explicitly identifies one, create:

```
/data/adb/cj7_mlbb_booster/touch_allowlist
```

with lines in this format:

```
/sys/path/to/documented_node|balanced_value|performance_value|battery_value|extreme_value
```

The fifth `extreme_value` field is optional: when omitted, EXTREME reuses the `performance_value`. Only absolute `/sys/...` paths that exist and are writable are used. Each write is backed up and restored. Without this file, the touch engine performs detection only and writes nothing.

---

### Extra performance boost (PERFORMANCE and EXTREME profiles)

- `CPU_FLOOR_BIG=45` raises the minimum frequency of the detected fastest CPU cluster more than the other clusters (`CPU_FLOOR_PERFORMANCE=30`). In a thermally nominal state, `CPU_BOOST_EXTRA=10` percentage points are added on top of that big-cluster floor.
- EXTREME adds `CPU_FLOOR_EXTREME=40` for every cluster and `CPU_FLOOR_BIG_EXTREME=60` for the fastest cluster, plus the same nominal-temperature `CPU_BOOST_EXTRA`. It is intended for short gaming sessions.
- When the thermal guard reports a nominal temperature, the big cluster may switch to the standard `performance` governor; if the device becomes warm, the governor returns to `schedutil` automatically.
- `SCHED_BOOST=1` toggles the kernel's documented `sched_boost` knob for PERFORMANCE and EXTREME only while the device is cool. It is backed up and restored like every other value, and removed as soon as the device warms up. Devices without that node report `[SKIP]`.
- Game threads get `NICE_PERFORMANCE=-3` and `NICE_EXTREME=-5` (balanced `-1`), still normal non-real-time priorities and fully restored on exit.
- `GPU_FLOOR_PERFORMANCE=55` plus `GPU_BOOST_EXTRA=10` raises the GPU floor further; EXTREME uses `GPU_FLOOR_EXTREME=70` instead. Adreno `gpuclk_min_freq` is boosted as well when that documented node exists.
- `min_refresh_rate` is paired with `peak_refresh_rate` so supported high refresh rates stick better on firmware that honours both keys. PERFORMANCE caps the request at 120 Hz; EXTREME uses `FPS_EXTREME_CAP=144`. Neither profile requests a rate that the display service does not advertise.

All of these remain reversible, respect OEM ceilings, and are rolled back when the game exits, the device heats up, the module is disabled, or the module is uninstalled. Thermal guard degrades EXTREME → PERFORMANCE when warm, and directly to BATTERY when hot.

### EXTREME engine (separate layer)

The EXTREME engine is a new file, `common/extreme_engine.sh`, and is deliberately separate from the EXTREME profile. Enable it with `su -c 'cj7-mlbb extreme on'`, then select `su -c 'cj7-mlbb profile extreme'`. It activates automatically when MLBB starts, and goes dormant again if the effective profile changes, the device warms up, or the game exits.

```text
EXTREME_ENGINE=1
EXTREME_ENGINE_CPU_FLOOR=80      # non-big clusters, % of kernel range
EXTREME_ENGINE_BIG_FLOOR=90      # fastest cluster, % of kernel range
EXTREME_ENGINE_GPU_FLOOR=90      # GPU min frequency, % of kernel range
EXTREME_ENGINE_RENDER_NICE=-7    # only recognized render threads
EXTREME_ENGINE_MIN_BATTERY=25    # engine stays off below this charge
```

It raises only `scaling_min_freq`, `min_freq` and Adreno `gpuclk_min_freq`; `scaling_max_freq` and `max_freq` are read-only here, so the OEM ceiling is never raised. Frequencies are chosen from `scaling_available_frequencies` / `available_frequencies`. Every write is backed up in `backup/sysfs.txt`, and render-thread `nice` changes are backed up in `backup/nice.txt`. It never writes thermal nodes, disables throttling, uses wakelocks, injects libraries, or touches game/anti-cheat memory. `su -c 'cj7-mlbb status'` and `su -c 'cj7-mlbb extreme status'` report whether it is active and why it is dormant.

---

## 8. Compatibility information

- Governor and frequency writes use only values read from `scaling_available_governors`, `scaling_available_frequencies`, `available_governors` and `available_frequencies`.
- CPU/GPU maximum frequencies are never increased above the values present when tuning starts.
- `scaling_max_freq` and `max_freq` are never written.
- Thermal, fingerprint, lockdown and other security nodes are never written.
- Display changes use `settings put system peak_refresh_rate` only for rates present in `dumpsys display`. OEMs may still ignore the request.
- Game thread priority uses `renice` (falls back to a logged skip if unavailable).
- KernelSU Next and APatch module formats are handled by the same scripts; no root-solution-specific binaries are used.

**No 120 FPS promise:** 120 Hz is requested only when the device firmware and display panel advertise 120 Hz and the game itself supports high frame rates on that device.

---

## 9. Safety information

- Backup before write is mandatory in every engine.
- All sysfs paths are checked for `/sys/` prefix, existence and writability.
- Rollback runs on game exit, process change, module disable, uninstall, and at both boot stages if a previous session left tuning applied.
- No aggressive cache cleaning, no killing of system apps, no ZRAM disabling.
- No DNS, proxy, carrier or firewall changes.
- No modification of MLBB files, memory or anti-cheat behaviour.
- Logs are capped and rotated to avoid filling storage.

Rooting and systemless modification always carry risk. Use only on a device you own, keep backups, and test one profile at a time.

---

## 10. Troubleshooting

| Problem | Action |
|---|---|
| `cj7-mlbb: not found` | Use `su -c 'cj7-mlbb ...'`; verify `/system/bin/cj7-mlbb` exists after reboot. |
| `[FAIL] ROOT ACCESS` | Grant root to Termux and run inside `su`. |
| `[SKIP] GPU DETECTION` | Kernel has no GPU devfreq node; GPU tuning is intentionally not performed. |
| `[SKIP] DISPLAY REFRESH RATE` | Display service does not expose rates; no fake unlock is attempted. |
| Game not detected | Check `pm path com.mobile.legends`; some regions use `com.mobilelegends.mi` (both are supported). |
| Device gets warm | Thermal guard automatically downgrades extreme → performance → balanced → battery. Do not disable OEM thermal protection. |
| Settings did not restore | Run `su -c 'cj7-mlbb restore'`, then check `su -c 'cj7-mlbb logs'`. |
| Bootloop after other modules | Boot into safe mode, disable conflicting tuning modules, then re-enable this one. |
| No logs | Check that the module directory is writable; fallback logs are in `/data/adb/cj7_mlbb_booster/logs/`. |

---

## 11. Module structure

```
CJ7xGAMING-MLBB-Booster/
├── META-INF/com/google/android/{update-binary,updater-script}
├── module.prop
├── update.json                 # remote update manifest for Magisk update notifications
├── customize.sh
├── service.sh
├── post-fs-data.sh
├── uninstall.sh
├── system.prop
├── common/
│   ├── functions.sh
│   ├── cpu_engine.sh
│   ├── gpu_engine.sh
│   ├── fps_engine.sh
│   ├── touch_engine.sh
│   ├── ram_engine.sh
│   ├── thermal_guard.sh
│   ├── network_engine.sh
│   ├── game_detector.sh
│   ├── performance_profiles.sh
│   ├── extreme_engine.sh           # separate gated EXTREME performance layer
│   └── restore.sh
├── bin/cj7-mlbb
├── bin/busybox                 # genuine static ARM64 BusyBox 1.36.1
├── webui.sh                    # allowlisted WebUI command bridge
├── classes.dex                 # real compiled Java integrity self-test
├── LICENSE-BusyBox.txt         # GPLv2 + upstream attribution
├── source/com/cj7xgaming/mlbb/SelfTest.java
├── system/bin/cj7-mlbb
├── system/bin/cj7-busybox      # optional BusyBox launcher (systemless)
├── system/bin/cj7-selftest     # app_process launcher for classes.dex
├── webroot/                    # neon dark purple WebUI with live command execution
│   ├── index.html
│   ├── style.css
│   ├── app.js
│   └── mlbb-icon.svg           # bundled neon MLBB-inspired header icon
├── logs/README.txt
└── README.md
```

---

## 12. Uninstallation

1. Recommended first: `su -c 'cj7-mlbb disable'` (restores values immediately).
2. Magisk → Modules → CJ7-MLBB-PERFORMANCE → Remove → Reboot.
3. The module `uninstall.sh` restores backed-up values, stops the daemon and removes `/data/adb/cj7_mlbb_booster`.

Manual removal of the state directory is safe only after the module has been removed.

---

## 13. Repository and updates

- Source repository: https://github.com/Hafiezanarman/CJ7xGAMING-MLBB-Booster.git
- Web page: https://github.com/Hafiezanarman/CJ7xGAMING-MLBB-Booster
- Clone locally: `git clone https://github.com/Hafiezanarman/CJ7xGAMING-MLBB-Booster.git`
- `module.prop` exposes this URL in the standard `support` field, so root managers can show it as the module's support link. `cj7-mlbb status` prints it as `[OK] REPOSITORY: ...` and the installer prints `Source : ...`.
- `module.prop` now includes the standard `updateJson` field. The manifest is `update.json` in this module folder. Magisk (and managers that honour the same field) compare `versionCode` with the installed module and show an update notification when the remote version is newer.
- The manifest points to:
  - JSON: `https://raw.githubusercontent.com/Hafiezanarman/CJ7xGAMING-MLBB-Booster/main/update.json`
  - ZIP: `https://raw.githubusercontent.com/Hafiezanarman/CJ7xGAMING-MLBB-Booster/main/CJ7xGAMING-MLBB-Booster-v1.2.3.zip`
  - Changelog: `https://github.com/Hafiezanarman/CJ7xGAMING-MLBB-Booster/blob/main/README.md#14-changelog`
- **Publishing:** upload `update.json` **and** a ZIP whose internal version matches it. The local release bundle for this build is `CJ7xGAMING-MLBB-Booster-v1.2.3.zip`. Do not reuse the generic remote ZIP: on 30 Nov 2026 it was verified to still contain 1.1.2 / `versionCode 4` while the remote JSON advertised 1.1.3 / 5, which can make an “update” install an older module. A stale JSON only disables the update notification; a mismatched ZIP is the real danger.
- For each future release, bump `version`/`versionCode` in `module.prop`, `update.json`, `common/functions.sh`, `system.prop`, the installer banner, the CLI banner and the WebUI version label, publish a new versioned ZIP, and set `zipUrl` to that exact file.
- The repository URL and remote JSON were verified live on 30 Nov 2026. The remote generic ZIP was also checked and found stale; until it is republished, install the versioned local bundle instead of using the manager’s update button.

---

## 14. Changelog

### 1.2.3 (versionCode 15)

- Refreshed the WebUI into a more premium dark-glass control deck: refined typography, gradient icon frame, section numbering, accent-tinted profile cards, command preview bar, thermal meter, and a dedicated console window.
- All DOM IDs, `.profile[data-profile]`, `.q[data-action]`, `.status.ok|busy|error|info` hooks, and `warm`/`hot` thermal classes are preserved, so the bridge logic and allowlisted execution are unchanged.
- Bumped every displayed version to `1.2.3` (`versionCode 15`) and updated `zipUrl` to the v1.2.3 bundle.

### 1.2.2 (versionCode 14)

- Fixed the real Magisk/KernelSU WebUI failure `Error invoking exec: Java exception was raised during method invocation`. Native `ksu.exec`/`Axeron.exec` Java interfaces require real `String` arguments; the page now calls `exec(command, '{}', callbackName)` (with a 2-argument fallback) instead of passing function objects.
- Generic JavaScript bridges that accept `exec(cmd, options, cb)` or `exec(cmd, cb)` remain supported through an optional `cj7Bridge`/`cj7Exec` object.
- Bumped every displayed version to `1.2.2` (`versionCode 14`) and updated `zipUrl` to the v1.2.2 bundle.

### 1.2.1 (versionCode 13)

- Magisk stock without a root WebUI exec API now opens in a clearly labelled **Mode manual** instead of an error-styled state. This is expected behaviour, not a module failure: commands remain available to copy into a root shell.
- Added a dedicated `info` status style so compatibility mode is visually distinct from real failures.
- Bumped every displayed version to `1.2.1` (`versionCode 13`) and updated `zipUrl` to the v1.2.1 bundle.

### 1.2.0 (versionCode 12)

- Fixed native `ksu.exec`/`Axeron.exec` callback bridges that require a callback **name string**: the registered callback now stringifies to its global name while remaining directly callable, so both native and function-style bridges work with one invocation.
- `status` and `target` now refresh thermal state before reporting the effective profile, so WebUI auto-refresh no longer shows stale `performance` while the device is hot.
- `daemon_pid_valid()` now only accepts a real `cj7-mlbb ... daemon` cmdline, preventing a reused PID from suppressing daemon startup or causing `stop_daemon` to signal an unrelated CLI process.
- Source guards no longer mark a dependency as loaded when `source` fails; `restore.sh` sets its own loaded flag only after a successful load.
- Log rotation now tolerates `wc -l` padding, and daemon PID files are normalized before validation.
- CPU/GPU frequency pickers and the EXTREME GPU baseline now choose the lowest advertised frequency instead of relying on kernel list order.
- `enable` verifies state/daemon startup and rolls back when it fails; `launch` falls back from `monkey` to `am` when the former is present but restricted.
- Installer config migration now inserts a missing trailing newline before appending new keys, preserving a user's `EXTREME_ENGINE=0` setting.
- Bumped every displayed version to `1.2.0` (`versionCode 12`) and updated `zipUrl` to the v1.2.0 bundle.

### 1.1.9 (versionCode 11)

- Fixed WebUI status errors caused by managers whose exec bridge runs as the app user instead of root. `webui.sh` now detects `id -u`, uses the bridge directly when it is root, and otherwise invokes the allowlisted CLI through `su -c`.
- The CLI is now called with `sh` instead of relying on its executable bit or shebang, so WebUI commands work even if module files are mounted without exec permission.
- Added a clear WebUI hint when output contains `[FAIL] ROOT ACCESS`, explaining that the manager bridge needs root or the command must be copied into a root shell.
- The allowlist and injection checks are unchanged; the su fallback only receives already-validated actions and arguments.
- Bumped every displayed version to `1.1.9` (`versionCode 11`) and updated `zipUrl` to the v1.1.9 bundle.

### 1.1.8 (versionCode 10)

- Reworked the WebUI exec layer so live commands work with synchronous bridges, callback bridges using `exec(cmd, options, cb)` or `exec(cmd, cb)`, and Promise-returning bridges. A single invocation supports multiple callback signatures, so no command is executed twice.
- Callback payloads are now normalized from `(code, stdout, stderr)`, `(null, stdout, stderr)`, `(stdout, stderr)` and single result objects/`Error` values. `errno`, `code`, `exitCode`, `stdout`, `output`, `data`, `stderr` and `error` are all understood.
- Added defensive DOM/event guards, promise rejection handling and a 12-second callback timeout so one failed or slow command cannot crash the page or break the auto-refresh chain.
- Profile command output now updates the Thermal profile/effective fields immediately, and the WebUI greeting uses the new `CJ7-MLBB-PERFORMANCE` name.
- Bumped every displayed version to `1.1.8` (`versionCode 10`) and updated `zipUrl` to the v1.1.8 bundle.

### 1.1.7 (versionCode 9)

- Changed the root-manager display name to `CJ7-MLBB-PERFORMANCE`. The module ID (`cj7_mlbb_booster`), install folder, CLI name and config/state paths are unchanged, so an update over v1.1.6 preserves settings.
- Bumped every displayed version to `1.1.7` (`versionCode 9`) and updated the CLI, installer, WebUI and `zipUrl` to the v1.1.7 bundle.

### 1.1.6 (versionCode 8)

- Added a separate EXTREME performance engine in `common/extreme_engine.sh`, gated by effective profile `extreme`, active MLBB, nominal thermal level and sufficient battery.
- The engine raises CPU/GPU minimum frequencies only inside kernel-reported ranges and never writes OEM maximum frequency nodes. It also gives recognized render threads a modest extra `nice` priority.
- Added `EXTREME_ENGINE`, `EXTREME_ENGINE_CPU_FLOOR`, `EXTREME_ENGINE_BIG_FLOOR`, `EXTREME_ENGINE_GPU_FLOOR`, `EXTREME_ENGINE_RENDER_NICE` and `EXTREME_ENGINE_MIN_BATTERY` config keys, synced into existing configs without overwriting user values.
- Added `cj7-mlbb extreme {on|off|status}` and an allowlisted WebUI `extreme` bridge action; `status` now reports engine state and the reason when it is dormant.
- Engine writes go through the existing backup engine, and its state is cleared on game exit, disable, restore and boot.
- Bumped every displayed version to `1.1.6` (`versionCode 8`) and updated `zipUrl` to the v1.1.6 bundle.

### 1.1.5 (versionCode 7)

- Added `profile auto` as the default for fresh installs: MLBB picks a safe base profile at game start from the current thermal level (`performance` normal, `balanced` warm, `battery` hot, all configurable).
- Added `AUTO_PROFILE_NORMAL`, `AUTO_PROFILE_WARM` and `AUTO_PROFILE_HOT` config keys, synced into existing configs without overwriting user values.
- Game activation now refreshes thermal state before choosing the AUTO base; the daemon still re-applies tuning when the effective profile changes.
- Added `cj7-mlbb thermal` and an allowlisted WebUI `thermal` action with a persistent Thermal card showing level, SoC/GPU/battery temperatures, saved profile, base and effective profile.
- WebUI now has an Auto profile button and refreshes thermal state automatically on open.
- Added a bundled neon MLBB-inspired SVG icon to the WebUI header (no external asset download).
- Added a Target App card with MLBB icon, supported packages, installed/running status, allowlisted `target` and `launch` actions, and a `cj7-mlbb launch` root command.
- Bumped every displayed version to `1.1.5` (`versionCode 7`) and updated `zipUrl` to the v1.1.5 bundle.

### 1.1.4 (versionCode 6)

- Replaced the installer metadata with the standard Magisk `update-binary`/`#MAGISK` updater stub and fixed installer permissions so `webroot/` and `source/` remain traversable.
- Fixed `proc_nice()` and `restore_nice()` integer validation; early boot now restores sysfs/nice in `post-fs-data.sh` and leaves display settings backed up for the late `service.sh` pass.
- Fixed MLBB detection to match exact `/proc/<pid>/cmdline` package tokens, with a safe truncated-`comm` fallback.
- Fixed gfxinfo janky-frame parsing so `JANKY frames: 123 (2.3%)` is read as `123`, not `12323`.
- Fixed CLI exit codes: invalid profiles and failed commands now return non-zero instead of always `0`.
- Fixed WebUI result normalization for bridges that return a JSON string, so status/output is not displayed as raw JSON.
- Bumped every displayed version to `1.1.4` (`versionCode 6`) and pointed `zipUrl` at a versioned ZIP name to avoid stale generic files.

### 1.1.3 (versionCode 5)

- WebUI buttons and quick commands now execute immediately through the root manager bridge (`ksu.exec` / MMRL WebUI X) instead of only copying a command.
- Added `webui.sh`, an allowlisted backend for `status`, `enable`, `disable`, `restore`, `logs`, `selftest`, `version`, `help` and `profile <name>`. Arbitrary shell text from the page is never evaluated.
- Added automatic `status` refresh when WebUI opens, execution status output, toast feedback where supported, and copy-to-shell fallback when no bridge exists.
- Synced all displayed version strings to `1.1.3` (`versionCode 5`) and updated `update.json`.

### 1.1.2 (versionCode 4)

- Added `webroot/` WebUI with a neon dark purple background for KSU/Magisk module managers that support module WebUI.
- Included quick profile/command panel (status, enable/disable, restore, logs, selftest) with copy-to-shell and optional KSU exec API support.
- Bumped module version to `1.1.2` (`versionCode=4`) and updated update manifest.

### 1.1.1 (versionCode 3)

- Added standard Magisk `updateJson` support via `module.prop` and a new `update.json` manifest, so users can receive update notifications when a newer `versionCode` is published.
- Documented the publishing requirement for the JSON and ZIP URLs.

### 1.1.0 (versionCode 2)

- Added the `extreme` profile: higher CPU/GPU floors, `NICE_EXTREME=-5`, optional higher refresh-rate cap, and an optional fifth value in the touch allowlist.
- EXTREME degrades to PERFORMANCE when warm and BATTERY when hot; all values remain backed up and restored.
- Added new config keys (`CPU_FLOOR_EXTREME`, `CPU_FLOOR_BIG_EXTREME`, `GPU_FLOOR_EXTREME`, `NICE_EXTREME`, `FPS_EXTREME_CAP`) and clamped all floor percentages to 0–100.
- Existing user configs are updated with the new keys without overwriting saved values.

### 1.0.0 (versionCode 1)

- Initial release with `balanced`, `performance` and `battery` profiles.

---

## 15. Disclaimer

This module is provided as-is. It does not guarantee any specific FPS number, latency improvement or game behaviour. Results depend on device firmware, kernel, thermal conditions and the game itself. Use at your own risk and in accordance with the game's terms of service.

**Author: CJ7 — Developer: CJ7xGAMING**
