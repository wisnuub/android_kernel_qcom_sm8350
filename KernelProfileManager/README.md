# KernelProfileManager

A minimal Android app to switch between **Battery** and **Performance** kernel profiles on SM8350 (Lahaina) devices at runtime.

## Requirements

- Rooted device (Magisk or KernelSU)
- Kernel compiled from this repo (`feature/battery-thermal-opt` branch)
- `kernel-profile-switcher.sh` pushed to `/data/local/tmp/`

## Setup

1. Push the switcher script to your device:
```bash
adb push scripts/kernel-profile-switcher.sh /data/local/tmp/
adb shell chmod +x /data/local/tmp/kernel-profile-switcher.sh
```

2. Build and install the app:
```bash
cd KernelProfileManager
./gradlew assembleRelease
adb install app/build/outputs/apk/release/app-release.apk
```

## Profiles

| | Battery | Performance |
|---|---|---|
| CPU Max (Prime) | 1.4 GHz | 2.8 GHz |
| GPU Max | 180 MHz | 840 MHz |
| Thermal Trip | 75°C | 90°C |
| I/O Scheduler | mq-deadline | none |
| Swappiness | 70 | 30 |
| CPU Boost | Off | On |

## Architecture

```
App (Java) → su shell → kernel-profile-switcher.sh → sysfs nodes
```

No kernel recompile is needed when changing profile values — everything is tuned via sysfs at runtime.
