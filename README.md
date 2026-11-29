# CJ7xGAMING MLBB Performance Booster

**Module ID:** `cj7_mlbb_booster`  
**Version:** 1.1.1 (versionCode 3)  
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
| Thermal | Monitors SoC/GPU/battery temperatures and thermal service status. Degrades tuning when warm/hot. Never writes thermal nodes or disables throttling. |
| Network | Monitors Wi-Fi/mobile interfaces, default route and link changes. No DNS, proxy, carrier or routing changes. Server-side latency is not claimed or affected. |
| Game detection | Polls `/proc/<pid>/cmdline` for exact MLBB package names, so truncated `comm` names are handled. Activates on game start and restores on exit, including abnormal termination. |
| Profiles | `balanced` (default), `performance`, `extreme`, `battery`. Thermal guard can temporarily downgrade the effective profile. |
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

---

## 5. Installation

1. Flash/install `CJ7xGAMING-MLBB-Booster.zip` from Magisk → Modules → Install from storage (or the equivalent in KernelSU / APatch).
2. The installer prints a hardware compatibility report. ARM64 and Android 10+ are required.
3. Reboot.
4. Verify:

```sh
su -c cj7-mlbb status
```

The command must print `[OK] ROOT ACCESS`, `[OK] ARM64 ARCHITECTURE` and the detected engines. Unsupported hardware is reported as `[SKIP] ... NOT SUPPORTED` rather than invented.

---

## 6. Usage

Tuning activates automatically when MLBB starts and is restored when MLBB stops. No game files are touched.

### Termux commands

```sh
su -c cj7-mlbb status
su -c cj7-mlbb enable
su -c cj7-mlbb disable
su -c cj7-mlbb profile balanced
su -c cj7-mlbb profile performance
su -c cj7-mlbb profile extreme
su -c cj7-mlbb profile battery
su -c cj7-mlbb restore
su -c cj7-mlbb logs
su -c cj7-mlbb busybox
su -c 'cj7-mlbb busybox uname -a'
su -c 'cj7-busybox ls -l /data/adb'
su -c cj7-mlbb selftest
su -c cj7-selftest
```

`cj7-mlbb` is available in the root shell PATH through the systemless wrapper installed at `/system/bin/cj7-mlbb`.

- `status` — full diagnostics, no changes made.
- `enable` / `disable` — control automatic detection; `disable` also restores everything.
- `profile ...` — saved immediately; applied at once if the game is running.
- `restore` — rolls back current tuning but keeps the enabled/disabled state.
- `logs` — last 80 lines of the diagnostic log.
- `busybox` — runs the bundled static ARM64 BusyBox on demand. Add any applet and its arguments, e.g. `su -c 'cj7-mlbb busybox du -sh /data/adb'`.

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
- Magisk/KernelSU/APatch do not load `classes.dex` automatically. It is invoked on demand by the systemless launcher `/system/bin/cj7-selftest`, which uses Android `app_process -Djava.class.path=... com.cj7xgaming.mlbb.SelfTest`. `su -c cj7-mlbb selftest` uses the same launcher.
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
| `cj7-mlbb: not found` | Use `su -c cj7-mlbb ...`; verify `/system/bin/cj7-mlbb` exists after reboot. |
| `[FAIL] ROOT ACCESS` | Grant root to Termux and run inside `su`. |
| `[SKIP] GPU DETECTION` | Kernel has no GPU devfreq node; GPU tuning is intentionally not performed. |
| `[SKIP] DISPLAY REFRESH RATE` | Display service does not expose rates; no fake unlock is attempted. |
| Game not detected | Check `pm path com.mobile.legends`; some regions use `com.mobilelegends.mi` (both are supported). |
| Device gets warm | Thermal guard automatically downgrades extreme → performance → balanced → battery. Do not disable OEM thermal protection. |
| Settings did not restore | Run `su -c cj7-mlbb restore`, then check `su -c cj7-mlbb logs`. |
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
│   └── restore.sh
├── bin/cj7-mlbb
├── bin/busybox                 # genuine static ARM64 BusyBox 1.36.1
├── classes.dex                 # real compiled Java integrity self-test
├── LICENSE-BusyBox.txt         # GPLv2 + upstream attribution
├── source/com/cj7xgaming/mlbb/SelfTest.java
├── system/bin/cj7-mlbb
├── system/bin/cj7-busybox      # optional BusyBox launcher (systemless)
├── system/bin/cj7-selftest     # app_process launcher for classes.dex
├── logs/README.txt
└── README.md
```

---

## 12. Uninstallation

1. Recommended first: `su -c cj7-mlbb disable` (restores values immediately).
2. Magisk → Modules → CJ7xGAMING MLBB Performance Booster → Remove → Reboot.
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
  - ZIP: `https://raw.githubusercontent.com/Hafiezanarman/CJ7xGAMING-MLBB-Booster/main/CJ7xGAMING-MLBB-Booster.zip`
  - Changelog: the `## 14. Changelog` section of this README.
- **Publishing is required:** upload both `update.json` and the flashable ZIP to branch `main` (or edit those URLs to your own host). The repository currently contains only `LICENSE` and `README.md`, so the URLs return 404 until the files are published. A 404 simply means no update notification; it does not affect installation or tuning.
- For each future release, bump `version`/`versionCode` in both `module.prop` and `update.json`, then replace the ZIP at `zipUrl`.
- The repository URL was verified live on 29 Nov 2026: GitHub returns HTTP 200 and branch `main` exists at commit `1628ae8`.

---

## 14. Changelog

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
fully restored on exit.
- `GPU_FLOOR_PERFORMANCE=55` plus `GPU_BOOST_EXTRA=10` raises the GPU floor further; EXTREME uses `GPU_FLOOR_EXTREME=70` instead. Adreno `gpuclk_min_freq` is boosted as well when that documented node exists.
- `min_refresh_rate` is paired with `peak_refresh_rate` so supported high refresh rates stick better on firmware that honours both keys. PERFORMANCE caps the request at 120 Hz; EXTREME uses `FPS_EXTREME_CAP=144`. Neither profile requests a rate that the display service does not advertise.

All of these remain reversible, respect OEM ceilings, and are rolled back when the game exits, the device heats up, the module is disabled, or the module is uninstalled. Thermal guard degrades EXTREME → PERFORMANCE when warm, and directly to BATTERY when hot.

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
| `cj7-mlbb: not found` | Use `su -c cj7-mlbb ...`; verify `/system/bin/cj7-mlbb` exists after reboot. |
| `[FAIL] ROOT ACCESS` | Grant root to Termux and run inside `su`. |
| `[SKIP] GPU DETECTION` | Kernel has no GPU devfreq node; GPU tuning is intentionally not performed. |
| `[SKIP] DISPLAY REFRESH RATE` | Display service does not expose rates; no fake unlock is attempted. |
| Game not detected | Check `pm path com.mobile.legends`; some regions use `com.mobilelegends.mi` (both are supported). |
| Device gets warm | Thermal guard automatically downgrades extreme → performance → balanced → battery. Do not disable OEM thermal protection. |
| Settings did not restore | Run `su -c cj7-mlbb restore`, then check `su -c cj7-mlbb logs`. |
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
│   └── restore.sh
├── bin/cj7-mlbb
├── bin/busybox                 # genuine static ARM64 BusyBox 1.36.1
├── classes.dex                 # real compiled Java integrity self-test
├── LICENSE-BusyBox.txt         # GPLv2 + upstream attribution
├── source/com/cj7xgaming/mlbb/SelfTest.java
├── system/bin/cj7-mlbb
├── system/bin/cj7-busybox      # optional BusyBox launcher (systemless)
├── system/bin/cj7-selftest     # app_process launcher for classes.dex
├── logs/README.txt
└── README.md
```

---

## 12. Uninstallation

1. Recommended first: `su -c cj7-mlbb disable` (restores values immediately).
2. Magisk → Modules → CJ7xGAMING MLBB Performance Booster → Remove → Reboot.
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
  - ZIP: `https://raw.githubusercontent.com/Hafiezanarman/CJ7xGAMING-MLBB-Booster/main/CJ7xGAMING-MLBB-Booster.zip`
  - Changelog: the `## 14. Changelog` section of this README.
- **Publishing is required:** upload both `update.json` and the flashable ZIP to branch `main` (or edit those URLs to your own host). The repository currently contains only `LICENSE` and `README.md`, so the URLs return 404 until the files are published. A 404 simply means no update notification; it does not affect installation or tuning.
- For each future release, bump `version`/`versionCode` in both `module.prop` and `update.json`, then replace the ZIP at `zipUrl`.
- The repository URL was verified live on 29 Nov 2026: GitHub returns HTTP 200 and branch `main` exists at commit `1628ae8`.

---

## 14. Changelog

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
fully restored on exit.
- `GPU_FLOOR_PERFORMANCE=55` plus `GPU_BOOST_EXTRA=10` raises the GPU floor further; EXTREME uses `GPU_FLOOR_EXTREME=70` instead. Adreno `gpuclk_min_freq` is boosted as well when that documented node exists.
- `min_refresh_rate` is paired with `peak_refresh_rate` so supported high refresh rates stick better on firmware that honours both keys. PERFORMANCE caps the request at 120 Hz; EXTREME uses `FPS_EXTREME_CAP=144`. Neither profile requests a rate that the display service does not advertise.

All of these remain reversible, respect OEM ceilings, and are rolled back when the game exits, the device heats up, the module is disabled, or the module is uninstalled. Thermal guard degrades EXTREME → PERFORMANCE when warm, and directly to BATTERY when hot.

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
| `cj7-mlbb: not found` | Use `su -c cj7-mlbb ...`; verify `/system/bin/cj7-mlbb` exists after reboot. |
| `[FAIL] ROOT ACCESS` | Grant root to Termux and run inside `su`. |
| `[SKIP] GPU DETECTION` | Kernel has no GPU devfreq node; GPU tuning is intentionally not performed. |
| `[SKIP] DISPLAY REFRESH RATE` | Display service does not expose rates; no fake unlock is attempted. |
| Game not detected | Check `pm path com.mobile.legends`; some regions use `com.mobilelegends.mi` (both are supported). |
| Device gets warm | Thermal guard automatically downgrades extreme → performance → balanced → battery. Do not disable OEM thermal protection. |
| Settings did not restore | Run `su -c cj7-mlbb restore`, then check `su -c cj7-mlbb logs`. |
| Bootloop after other modules | Boot into safe mode, disable conflicting tuning modules, then re-enable this one. |
| No logs | Check that the module directory is writable; fallback logs are in `/data/adb/cj7_mlbb_booster/logs/`. |

---

## 11. Module structure

```
CJ7xGAMING-MLBB-Booster/
├── META-INF/com/google/android/{update-binary,updater-script}
├── module.prop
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
│   └── restore.sh
├── bin/cj7-mlbb
├── bin/busybox                 # genuine static ARM64 BusyBox 1.36.1
├── classes.dex                 # real compiled Java integrity self-test
├── LICENSE-BusyBox.txt         # GPLv2 + upstream attribution
├── source/com/cj7xgaming/mlbb/SelfTest.java
├── system/bin/cj7-mlbb
├── system/bin/cj7-busybox      # optional BusyBox launcher (systemless)
├── system/bin/cj7-selftest     # app_process launcher for classes.dex
├── logs/README.txt
└── README.md
```

---

## 12. Uninstallation

1. Recommended first: `su -c cj7-mlbb disable` (restores values immediately).
2. Magisk → Modules → CJ7xGAMING MLBB Performance Booster → Remove → Reboot.
3. The module `uninstall.sh` restores backed-up values, stops the daemon and removes `/data/adb/cj7_mlbb_booster`.

Manual removal of the state directory is safe only after the module has been removed.

---

## 13. Repository and updates

- Source repository: https://github.com/Hafiezanarman/CJ7xGAMING-MLBB-Booster.git
- Web page: https://github.com/Hafiezanarman/CJ7xGAMING-MLBB-Booster
- Clone locally: `git clone https://github.com/Hafiezanarman/CJ7xGAMING-MLBB-Booster.git`
- `module.prop` exposes this URL in the standard `support` field, so root managers can show it as the module's support link. `cj7-mlbb status` prints it as `[OK] REPOSITORY: ...` and the installer prints `Source : ...`.
- **No `updateJson` is configured.** The repository currently publishes only its LICENSE (no module files and no update manifest), so a real auto-update URL does not exist yet. Updates are installed manually by flashing a newer ZIP. Adding a guessed JSON URL would create a broken update check.
- The URL was verified live on 29 Nov 2026: GitHub returns HTTP 200, branch `main` exists at commit `1628ae8`.

---

## 14. Changelog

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
hen the game exits, the device heats up, the module is disabled, or the module is uninstalled.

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
| `cj7-mlbb: not found` | Use `su -c cj7-mlbb ...`; verify `/system/bin/cj7-mlbb` exists after reboot. |
| `[FAIL] ROOT ACCESS` | Grant root to Termux and run inside `su`. |
| `[SKIP] GPU DETECTION` | Kernel has no GPU devfreq node; GPU tuning is intentionally not performed. |
| `[SKIP] DISPLAY REFRESH RATE` | Display service does not expose rates; no fake unlock is attempted. |
| Game not detected | Check `pm path com.mobile.legends`; some regions use `com.mobilelegends.mi` (both are supported). |
| Device gets warm | Thermal guard automatically downgrades performance → balanced → battery. Do not disable OEM thermal protection. |
| Settings did not restore | Run `su -c cj7-mlbb restore`, then check `su -c cj7-mlbb logs`. |
| Bootloop after other modules | Boot into safe mode, disable conflicting tuning modules, then re-enable this one. |
| No logs | Check that the module directory is writable; fallback logs are in `/data/adb/cj7_mlbb_booster/logs/`. |

---

## 11. Module structure

```
CJ7xGAMING-MLBB-Booster/
├── META-INF/com/google/android/{update-binary,updater-script}
├── module.prop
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
│   └── restore.sh
├── bin/cj7-mlbb
├── bin/busybox                 # genuine static ARM64 BusyBox 1.36.1
├── classes.dex                 # real compiled Java integrity self-test
├── LICENSE-BusyBox.txt         # GPLv2 + upstream attribution
├── source/com/cj7xgaming/mlbb/SelfTest.java
├── system/bin/cj7-mlbb
├── system/bin/cj7-busybox      # optional BusyBox launcher (systemless)
├── system/bin/cj7-selftest     # app_process launcher for classes.dex
├── logs/README.txt
└── README.md
```

---

## 12. Uninstallation

1. Recommended first: `su -c cj7-mlbb disable` (restores values immediately).
2. Magisk → Modules → CJ7xGAMING MLBB Performance Booster → Remove → Reboot.
3. The module `uninstall.sh` restores backed-up values, stops the daemon and removes `/data/adb/cj7_mlbb_booster`.

Manual removal of the state directory is safe only after the module has been removed.

---

## 13. Repository and updates

- Source repository: https://github.com/Hafiezanarman/CJ7xGAMING-MLBB-Booster.git
- Web page: https://github.com/Hafiezanarman/CJ7xGAMING-MLBB-Booster
- Clone locally: `git clone https://github.com/Hafiezanarman/CJ7xGAMING-MLBB-Booster.git`
- `module.prop` exposes this URL in the standard `support` field, so root managers can show it as the module's support link. `cj7-mlbb status` prints it as `[OK] REPOSITORY: ...` and the installer prints `Source : ...`.
- **No `updateJson` is configured.** The repository currently publishes only its LICENSE (no module files and no update manifest), so a real auto-update URL does not exist yet. Updates are installed manually by flashing a newer ZIP. Adding a guessed JSON URL would create a broken update check.
- The URL was verified live on 29 Nov 2026: GitHub returns HTTP 200, branch `main` exists at commit `1628ae8`.

---

## 14. Disclaimer

This module is provided as-is. It does not guarantee any specific FPS number, latency improvement or game behaviour. Results depend on device firmware, kernel, thermal conditions and the game itself. Use at your own risk and in accordance with the game's terms of service.

**Author: CJ7 — Developer: CJ7xGAMING**
