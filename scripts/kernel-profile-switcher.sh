#!/system/bin/sh
# =============================================================
# Kernel Profile Switcher for SM8350 (Lahaina)
# Profiles: battery | performance
# Usage: kernel-profile-switcher.sh [battery|performance]
# =============================================================

PROFILE=${1:-battery}

apply_battery() {
    echo "[*] Applying BATTERY profile..."

    # --- CPU Governor ---
    for cpu in /sys/devices/system/cpu/cpu*/cpufreq; do
        echo "schedutil" > "$cpu/scaling_governor" 2>/dev/null
    done

    # Schedutil rate-limit (higher = less aggressive freq bumps)
    for gov in /sys/devices/system/cpu/cpu*/cpufreq/schedutil; do
        echo 2000 > "$gov/up_rate_limit_us" 2>/dev/null
        echo 500  > "$gov/down_rate_limit_us" 2>/dev/null
    done

    # --- CPU Frequency Limits ---
    # Prime core (cpu7) - cap at mid freq
    echo 1497600 > /sys/devices/system/cpu/cpu7/cpufreq/scaling_max_freq 2>/dev/null
    # Gold cores (cpu4-6) - cap at mid freq
    for cpu in 4 5 6; do
        echo 1497600 > /sys/devices/system/cpu/cpu${cpu}/cpufreq/scaling_max_freq 2>/dev/null
    done

    # --- Disable CPU Boost ---
    echo 0 > /sys/module/cpu_boost/parameters/input_boost_enabled 2>/dev/null
    echo 0 > /proc/sys/kernel/sched_boost 2>/dev/null

    # --- GPU Governor ---
    echo "msm-adreno-tz" > /sys/class/kgsl/kgsl-3d0/devfreq/governor 2>/dev/null
    echo 180000000 > /sys/class/kgsl/kgsl-3d0/devfreq/max_freq 2>/dev/null
    echo 0 > /sys/class/kgsl/kgsl-3d0/force_clk_on 2>/dev/null
    echo 64 > /sys/class/kgsl/kgsl-3d0/idle_timer 2>/dev/null

    # --- Thermal Throttling (Aggressive) ---
    echo 1 > /sys/module/msm_thermal/parameters/enabled 2>/dev/null
    # Restrict CPU on temp >75C
    echo 75 > /sys/module/msm_thermal/parameters/temp_threshold 2>/dev/null
    echo 65 > /sys/module/msm_thermal/parameters/core_limit_temp_degC 2>/dev/null

    # --- I/O Scheduler ---
    for block in /sys/block/sd*/queue /sys/block/mmcblk*/queue; do
        echo "mq-deadline" > "$block/scheduler" 2>/dev/null
        echo 0 > "$block/add_random" 2>/dev/null
        echo 128 > "$block/read_ahead_kb" 2>/dev/null
    done

    # --- VM / Memory ---
    echo 70  > /proc/sys/vm/swappiness
    echo 10  > /proc/sys/vm/dirty_ratio
    echo 5   > /proc/sys/vm/dirty_background_ratio
    echo 500 > /proc/sys/vm/dirty_writeback_centisecs

    # --- Network Power Save ---
    echo 1 > /sys/module/wlan/parameters/con_mode 2>/dev/null

    echo "[✓] BATTERY profile applied."
}

apply_performance() {
    echo "[*] Applying PERFORMANCE profile..."

    # --- CPU Governor ---
    for cpu in /sys/devices/system/cpu/cpu*/cpufreq; do
        echo "schedutil" > "$cpu/scaling_governor" 2>/dev/null
    done

    # Schedutil rate-limit (lower = faster freq response)
    for gov in /sys/devices/system/cpu/cpu*/cpufreq/schedutil; do
        echo 500  > "$gov/up_rate_limit_us" 2>/dev/null
        echo 2000 > "$gov/down_rate_limit_us" 2>/dev/null
    done

    # --- CPU Frequency Limits (Restore max) ---
    echo 2841600 > /sys/devices/system/cpu/cpu7/cpufreq/scaling_max_freq 2>/dev/null
    for cpu in 4 5 6; do
        echo 2419200 > /sys/devices/system/cpu/cpu${cpu}/cpufreq/scaling_max_freq 2>/dev/null
    done

    # --- Enable CPU Boost ---
    echo 1 > /sys/module/cpu_boost/parameters/input_boost_enabled 2>/dev/null
    echo 1 > /proc/sys/kernel/sched_boost 2>/dev/null

    # --- GPU Governor ---
    echo "msm-adreno-tz" > /sys/class/kgsl/kgsl-3d0/devfreq/governor 2>/dev/null
    echo 840000000 > /sys/class/kgsl/kgsl-3d0/devfreq/max_freq 2>/dev/null
    echo 1 > /sys/class/kgsl/kgsl-3d0/force_clk_on 2>/dev/null
    echo 80 > /sys/class/kgsl/kgsl-3d0/idle_timer 2>/dev/null

    # --- Thermal Throttling (Relaxed) ---
    echo 1 > /sys/module/msm_thermal/parameters/enabled 2>/dev/null
    echo 90 > /sys/module/msm_thermal/parameters/temp_threshold 2>/dev/null
    echo 80 > /sys/module/msm_thermal/parameters/core_limit_temp_degC 2>/dev/null

    # --- I/O Scheduler ---
    for block in /sys/block/sd*/queue /sys/block/mmcblk*/queue; do
        echo "none" > "$block/scheduler" 2>/dev/null
        echo 0 > "$block/add_random" 2>/dev/null
        echo 512 > "$block/read_ahead_kb" 2>/dev/null
    done

    # --- VM / Memory ---
    echo 30  > /proc/sys/vm/swappiness
    echo 20  > /proc/sys/vm/dirty_ratio
    echo 10  > /proc/sys/vm/dirty_background_ratio
    echo 150 > /proc/sys/vm/dirty_writeback_centisecs

    echo "[✓] PERFORMANCE profile applied."
}

case "$PROFILE" in
    battery)     apply_battery     ;;
    performance) apply_performance ;;
    *)
        echo "Usage: $0 [battery|performance]"
        exit 1
        ;;
esac
