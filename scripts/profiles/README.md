# Kernel Profile System — SM8350 (Lahaina)

This directory contains runtime tuning profiles for the Wisnu kernel.
Profiles are applied via `kernel-profile-switcher.sh` — **no kernel recompile needed**.

## Profiles

| Profile | Goal | CPU Max | GPU Max | Thermal Trip |
|---|---|---|---|---|
| `battery` | Maximize SOT, reduce heat | 1.4 GHz | 180 MHz | 75°C |
| `performance` | Maximum throughput | 2.84 GHz | 840 MHz | 90°C |

## Usage

```sh
# Switch to battery saver
/data/local/tmp/kernel-profile-switcher.sh battery

# Switch to performance
/data/local/tmp/kernel-profile-switcher.sh performance
```

## Android App Integration

The companion app (`KernelProfileManager`) calls this script via root shell:
```java
Runtime.getRuntime().exec(new String[]{"su", "-c", "/data/local/tmp/kernel-profile-switcher.sh " + profile});
```

## Sysfs Nodes Modified

- `/sys/devices/system/cpu/cpu*/cpufreq/` — CPU governor & frequency limits
- `/sys/class/kgsl/kgsl-3d0/devfreq/` — GPU frequency & governor
- `/sys/module/msm_thermal/parameters/` — Thermal thresholds
- `/sys/block/*/queue/` — I/O scheduler & read-ahead
- `/proc/sys/vm/` — Virtual memory tuning
- `/proc/sys/kernel/sched_boost` — Qualcomm scheduler boost
