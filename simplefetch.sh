#!/usr/bin/env bash
# simplefetch.sh — plain static system info

set -u

usage() {
    cat <<EOF
simplefetch.sh [OPTIONS]
  -h, --help    show this help
EOF
}

while [[ $# -gt 0 ]]; do
    case "$1" in
        -h|--help) usage; exit 0 ;;
        *) echo "unknown option: $1" >&2; usage >&2; exit 2 ;;
    esac
    shift
done

has_cmd() { command -v "$1" &>/dev/null; }
trim() { echo -n "$1" | sed -e 's/^[[:space:]]*//' -e 's/[[:space:]]*$//'; }

# ── collectors ──────────────────────────────────────────────────────────────

get_user_host() {
    user="$(id -un 2>/dev/null || echo unknown)"
    hostname="$(hostname 2>/dev/null || echo unknown)"
}

get_os() {
    if has_cmd lsb_release; then
        os="$(lsb_release -ds 2>/dev/null)"
    elif [[ -f /etc/os-release ]]; then
        # shellcheck disable=SC1091
        source /etc/os-release
        os="${PRETTY_NAME:-$NAME}"
    else
        os="$(uname -s)"
    fi
    os="$(trim "$os")"
}

get_kernel() {
    kernel="$(uname -r 2>/dev/null || echo n/a)"
}

get_arch() {
    arch="$(uname -m 2>/dev/null || echo n/a)"
}

get_uptime() {
    if [[ -f /proc/uptime ]]; then
        s=$(cut -d. -f1 /proc/uptime)
    else
        boot="$(date -d"$(uptime -s)" +%s 2>/dev/null || echo 0)"
        now="$(date +%s)"
        s="$((now - boot))"
    fi
    d="$((s / 86400))"
    h="$(((s % 86400) / 3600))"
    m="$(((s % 3600) / 60))"
    uptime=""
    ((d > 0)) && uptime+="${d}d "
    ((h > 0)) && uptime+="${h}h "
    ((m > 0)) && uptime+="${m}m"
    [[ -z "$uptime" ]] && uptime="${s}s"
}

get_load() {
    if [[ -f /proc/loadavg ]]; then
        read -r l1 l5 l15 rest < /proc/loadavg
        procs="$(ps -e --no-headers 2>/dev/null | wc -l)"
        load="${l1} ${l5} ${l15} (${procs} procs)"
    else
        load="n/a"
    fi
}

get_packages() {
    if has_cmd dpkg; then
        packages="$(dpkg-query -f '.\n' -W 2>/dev/null | wc -l)"
        packages="${packages} (dpkg)"
    elif has_cmd rpm; then
        packages="$(rpm -qa 2>/dev/null | wc -l)"
        packages="${packages} (rpm)"
    elif has_cmd pacman; then
        packages="$(pacman -Q 2>/dev/null | wc -l)"
        packages="${packages} (pacman)"
    else
        packages="n/a"
    fi
}

get_de() {
    if [[ -n "${XDG_CURRENT_DESKTOP:-}" ]]; then
        de="$XDG_CURRENT_DESKTOP"
    elif [[ -n "${DESKTOP_SESSION:-}" ]]; then
        de="${DESKTOP_SESSION##*/}"
    else
        de="n/a"
    fi
    de="${de#X-}"
    de="${de#*:}"
    de="${de#ubuntu:}"
}

get_wm() {
    wm="n/a"
    if [[ -n "${XDG_SESSION_TYPE:-}" ]] && [[ "${XDG_SESSION_TYPE}" == "wayland" ]]; then
        if pgrep -x mutter &>/dev/null; then
            wm="Mutter"
        elif pgrep -x kwin_wayland &>/dev/null; then
            wm="KWin"
        elif pgrep -x sway &>/dev/null; then
            wm="Sway"
        fi
    else
        if has_cmd xprop; then
            wm="$(xprop -root _NET_WM_NAME 2>/dev/null | cut -d\" -f2)"
            [[ -z "$wm" ]] && wm="$(xprop -root WM_NAME 2>/dev/null | cut -d\" -f2)"
        fi
        [[ -z "${wm:-}" ]] && wm="n/a"
    fi
}

get_theme() {
    theme="n/a"
    icons="n/a"
    if has_cmd gsettings; then
        theme="$(gsettings get org.gnome.desktop.interface gtk-theme 2>/dev/null | tr -d "'")"
        icons="$(gsettings get org.gnome.desktop.interface icon-theme 2>/dev/null | tr -d "'")"
        [[ -z "$theme" ]] && theme="n/a"
        [[ -z "$icons" ]] && icons="n/a"
    fi
}

get_term() {
    term="${TERM:-unknown}"
    [[ -z "$term" ]] && term="unknown"
}

get_resolution() {
    resolution="n/a"
    if has_cmd xrandr; then
        resolution="$(xrandr --current 2>/dev/null | awk '/\*/ {print $1; exit}')"
        [[ -z "$resolution" ]] && resolution="primary"
    elif [[ -n "${WAYLAND_DISPLAY:-}" ]]; then
        resolution="primary"
    fi
}

get_locale() {
    locale="${LANG:-n/a}"
}

get_timezone() {
    if [[ -f /etc/timezone ]]; then
        timezone="$(cat /etc/timezone)"
    elif has_cmd timedatectl; then
        timezone="$(timedatectl show -p Timezone --value 2>/dev/null)"
    else
        timezone="$(date +%Z 2>/dev/null || echo n/a)"
    fi
    [[ -z "$timezone" ]] && timezone="n/a"
}

get_cpu() {
    cpu_model="$(lscpu 2>/dev/null | awk -F': +' '/Model name/ {print $2; exit}')"
    [[ -z "$cpu_model" ]] && cpu_model="$(grep -m1 'model name' /proc/cpuinfo 2>/dev/null | cut -d: -f2-)"
    cpu_model="$(trim "$cpu_model")"
    cores="$(nproc 2>/dev/null)"
    [[ -z "$cores" ]] && cores="$(grep -c '^processor' /proc/cpuinfo 2>/dev/null)"
    cpu_temp=""
    if [[ -r /sys/class/thermal/thermal_zone0/temp ]]; then
        temp_raw="$(cat /sys/class/thermal/thermal_zone0/temp 2>/dev/null)"
        if [[ -n "$temp_raw" ]]; then
            temp_c="$((temp_raw / 1000))"
            ((temp_c > 0)) && cpu_temp=" ${temp_c}°C"
        fi
    fi
    cpu="${cpu_model} (${cores})${cpu_temp}"
}

get_gpu() {
    gpu="n/a"
    if has_cmd lspci; then
        gpu="$(lspci 2>/dev/null | grep -iE 'vga|3d|display' | head -1 | cut -d: -f3-)"
        gpu="$(trim "$gpu")"
        [[ -z "$gpu" ]] && gpu="n/a"
    fi
}

get_memory() {
    mem_total_kb="$(grep '^MemTotal:' /proc/meminfo | awk '{print $2}')"
    mem_avail_kb="$(grep '^MemAvailable:' /proc/meminfo | awk '{print $2}')"
    if [[ -n "$mem_avail_kb" ]]; then
        mem_used_kb="$((mem_total_kb - mem_avail_kb))"
    else
        mem_free_kb="$(grep '^MemFree:' /proc/meminfo | awk '{print $2}')"
        buffers="$(grep '^Buffers:' /proc/meminfo | awk '{print $2}')"
        cached="$(grep '^Cached:' /proc/meminfo | awk '{print $2}')"
        sreclaim="$(grep '^SReclaimable:' /proc/meminfo | awk '{print $2}')"
        mem_used_kb="$((mem_total_kb - mem_free_kb - buffers - cached - sreclaim))"
    fi
    mem_total="$((mem_total_kb / 1024))"
    mem_used="$((mem_used_kb / 1024))"
    mem_perc=$((mem_used * 100 / mem_total))
    memory="${mem_used}MiB / ${mem_total}MiB (${mem_perc}%)"
}

get_swap() {
    swap_total_kb="$(grep '^SwapTotal:' /proc/meminfo | awk '{print $2}')"
    swap_free_kb="$(grep '^SwapFree:' /proc/meminfo | awk '{print $2}')"
    if [[ -z "$swap_total_kb" || "$swap_total_kb" -eq 0 ]]; then
        swap="0MiB / 0MiB"
    else
        swap_used_kb="$((swap_total_kb - swap_free_kb))"
        swap_total="$((swap_total_kb / 1024))"
        swap_used="$((swap_used_kb / 1024))"
        swap="${swap_used}MiB / ${swap_total}MiB"
    fi
}

get_disk() {
    disk_used="$(df -h / 2>/dev/null | awk 'NR==2 {print $3}')"
    disk_total="$(df -h / 2>/dev/null | awk 'NR==2 {print $2}')"
    disk_perc_raw="$(df -h / 2>/dev/null | awk 'NR==2 {print $5}')"
    disk_perc="${disk_perc_raw%%%}"
    [[ -z "$disk_used" ]] && disk_used="?"
    [[ -z "$disk_total" ]] && disk_total="?"
    [[ -z "$disk_perc" ]] && disk_perc="0"
    disk="${disk_used} / ${disk_total} (${disk_perc}%)"
}

get_battery() {
    battery="n/a"
    bat_path=""
    for d in /sys/class/power_supply/BAT*; do
        [[ -d "$d" ]] && bat_path="$d" && break
    done
    if [[ -n "$bat_path" ]]; then
        cap="$(cat "$bat_path/capacity" 2>/dev/null)"
        status="$(cat "$bat_path/status" 2>/dev/null | tr '[:upper:]' '[:lower:]')"
        if [[ -n "$cap" ]]; then
            battery="${cap}% (${status:-unknown})"
        fi
    fi
}

# simple text bar: filled █ empty ░  width 14
bar() {
    local perc="${1%\%}" width=14 filled i out=""
    [[ "$perc" =~ ^[0-9]+$ ]] || perc=0
    ((perc > 100)) && perc=100
    filled=$((perc * width / 100))
    for ((i = 0; i < filled; i++)); do out+="█"; done
    for ((i = filled; i < width; i++)); do out+="░"; done
    printf '%s' "$out"
}

# ── gather ──────────────────────────────────────────────────────────────────

get_user_host
get_os
get_kernel
get_arch
get_uptime
get_load
get_packages
get_de
get_wm
get_theme
get_term
get_resolution
get_locale
get_timezone
get_cpu
get_gpu
get_memory
get_swap
get_disk
get_battery

# ── display ─────────────────────────────────────────────────────────────────

col=14

printf '%s@%s\n' "$user" "$hostname"
printf '──────────────────────────────────────────────\n'
printf '● SYSTEM\n'
printf '%-*s %s\n' "$col" "OS"       "$os"
printf '%-*s %s\n' "$col" "Kernel"   "$kernel"
printf '%-*s %s\n' "$col" "Arch"     "$arch"
printf '%-*s %s\n' "$col" "Uptime"   "$uptime"
printf '%-*s %s\n' "$col" "Load"     "$load"
printf '%-*s %s\n' "$col" "Packages" "$packages"
printf '● DESKTOP\n'
printf '%-*s %s\n' "$col" "DE"         "$de"
printf '%-*s %s\n' "$col" "WM"         "$wm"
printf '%-*s %s\n' "$col" "Theme"      "$theme"
printf '%-*s %s\n' "$col" "Icons"      "$icons"
printf '%-*s %s\n' "$col" "Terminal"   "$term"
printf '%-*s %s\n' "$col" "Resolution" "$resolution"
printf '%-*s %s\n' "$col" "Locale"     "$locale"
printf '%-*s %s\n' "$col" "Timezone"   "$timezone"
printf '● HARDWARE\n'
printf '%-*s %s\n' "$col" "CPU"     "$cpu"
printf '%-*s %s\n' "$col" "GPU"     "$gpu"
printf '%-*s %s %s\n' "$col" "Memory" "$memory" "$(bar "$mem_perc")"
printf '%-*s %s\n' "$col" "Swap"    "$swap"
printf '%-*s %s %s\n' "$col" "Disk (/)" "$disk" "$(bar "$disk_perc")"
printf '%-*s %s\n' "$col" "Battery" "$battery"
printf '\n'
printf '░▒▓█ simplefetch █▓▒░\n'
