#!/usr/bin/env bash
# ============================================================
#  ubuntufetch – Vollständiges Systeminfo-Tool für Ubuntu
#  Basierend auf Neofetch, aber optimiert und Ubuntu-proofed
# ============================================================

# ---------- Farben & Formatierung (nur Ubuntu-Farben) ----------
reset='\e[0m'
bold='\e[1m'
title_col="${bold}\e[38;5;202m"      # Ubuntu-Orange
sub_col="${bold}\e[38;5;90m"        # Ubuntu-Lila
info_col="\e[38;5;255m"             # Weiß
colon_col="\e[38;5;244m"            # Dunkelgrau
bar_col_elapsed="\e[38;5;202m"      # Orange (falls verwendet)
bar_col_total="\e[38;5;240m"        # Dunkelgrau
c1="${bold}\e[38;5;202m"            # Orange für Logo
c2="${bold}\e[38;5;208m"            # Helleres Orange
c3="${bold}\e[38;5;90m"             # Lila
c4="${bold}\e[38;5;129m"            # Helleres Lila

# ---------- Hilfsfunktionen ----------
has_cmd() { command -v "$1" &>/dev/null; }
trim() { echo -n "$1" | sed -e 's/^[[:space:]]*//' -e 's/[[:space:]]*$//'; }
err() { echo -e "${bold}${info_col}⚠️  $*${reset}" >&2; }

read_sys() {
    local f="$1" val=""
    [[ -r "$f" ]] && val="$(< "$f")"
    trim "$val"
}

bar() {
    local perc="${1%\%}" width="${2:-10}" filled i out=""
    [[ "$perc" =~ ^[0-9]+$ ]] || { echo -n "n/a"; return; }
    (( perc > 100 )) && perc=100
    filled=$((perc * width / 100))
    out="$bar_col_elapsed"
    for ((i = 0; i < filled; i++)); do out+="█"; done
    out+="$bar_col_total"
    for ((i = filled; i < width; i++)); do out+="░"; done
    out+="$reset"
    echo -en "$out"
}

# ---------- Informationssammlung (wie Neofetch) ----------
get_distro() {
    if has_cmd lsb_release; then
        distro="$(lsb_release -ds 2>/dev/null)"
    elif [[ -f /etc/os-release ]]; then
        source /etc/os-release
        distro="$PRETTY_NAME"
    else
        distro="$(uname -s) $(uname -r)"
    fi
    arch="$(uname -m)"
    [[ "$arch" =~ (x86_64|i686|arm64) ]] && distro="$distro $arch"
}

get_host() { hostname="$(hostname)"; }

get_kernel() { kernel="$(uname -r)"; }

get_uptime() {
    if [[ -f /proc/uptime ]]; then
        s=$(cut -d. -f1 /proc/uptime)
    else
        boot="$(date -d"$(uptime -s)" +%s 2>/dev/null || echo 0)"
        now="$(date +%s)"
        s="$((now - boot))"
    fi
    d="$((s/86400))"
    h="$(((s%86400)/3600))"
    m="$(((s%3600)/60))"
    uptime=""
    ((d>0)) && uptime+="${d}d "
    ((h>0)) && uptime+="${h}h "
    ((m>0)) && uptime+="${m}m"
    [[ -z "$uptime" ]] && uptime="${s}s"
}

get_packages() {
    if has_cmd dpkg; then
        packages="$(dpkg-query -f '.\n' -W 2>/dev/null | wc -l)"
        packages="$packages (dpkg)"
    else
        packages="n/a"
    fi
}

get_shell() {
    shell="${SHELL##*/}"
    if [[ "$shell" = bash ]]; then
        shell="$shell $BASH_VERSION"
    elif has_cmd "$SHELL"; then
        ver="$("$SHELL" --version 2>/dev/null | head -1 | awk '{print $NF}')"
        [[ -n "$ver" ]] && shell="$shell $ver"
    fi
}

get_resolution() {
    if has_cmd xrandr && [[ -n "$DISPLAY" ]]; then
        resolution="$(xrandr --nograb --current | awk '/ connected .*[0-9]+x[0-9]+\+/ && !/primary/ {print $3; exit}')"
        [[ -z "$resolution" ]] && resolution="$(xrandr --nograb --current | awk '/ primary/ {print $4; exit}')"
        resolution="${resolution%%+*}"
    else
        resolution="n/a"
    fi
}

get_de() {
    if [[ -n "$XDG_CURRENT_DESKTOP" ]]; then
        de="$XDG_CURRENT_DESKTOP"
    elif [[ -n "$DESKTOP_SESSION" ]]; then
        de="${DESKTOP_SESSION##*/}"
    elif [[ -n "$GNOME_DESKTOP_SESSION_ID" ]]; then
        de="GNOME"
    elif [[ -n "$MATE_DESKTOP_SESSION_ID" ]]; then
        de="MATE"
    else
        de="n/a"
    fi
    de="${de#X-}"
    de="${de#*:}"
    de="${de#ubuntu:}"
}

get_wm() {
    if [[ -n "$XDG_CURRENT_DESKTOP" ]] && [[ "$XDG_SESSION_TYPE" = wayland ]]; then
        wm="$(echo "$XDG_CURRENT_DESKTOP" | tr '[:upper:]' '[:lower:]')"
    elif has_cmd xprop && [[ -n "$DISPLAY" ]]; then
        wm="$(xprop -root -notype _NET_SUPPORTING_WM_CHECK 2>/dev/null | awk -F'"' '{print $2}')"
    fi
    [[ -z "$wm" ]] && wm="n/a"
}

get_theme() {
    if has_cmd gsettings; then
        theme="$(gsettings get org.gnome.desktop.interface gtk-theme 2>/dev/null | tr -d "'")"
    elif has_cmd xfconf-query; then
        theme="$(xfconf-query -c xsettings -p /Net/ThemeName 2>/dev/null)"
    fi
    theme="${theme%@*}"
    [[ -z "$theme" ]] && theme="n/a"
}

get_icons() {
    if has_cmd gsettings; then
        icons="$(gsettings get org.gnome.desktop.interface icon-theme 2>/dev/null | tr -d "'")"
    elif has_cmd xfconf-query; then
        icons="$(xfconf-query -c xsettings -p /Net/IconThemeName 2>/dev/null)"
    fi
    icons="${icons%@*}"
    [[ -z "$icons" ]] && icons="n/a"
}

get_term() {
    term="${TERM_PROGRAM:-${TERM}}"
    [[ -n "$SSH_CONNECTION" ]] && term="$SSH_TTY"
    [[ -n "$WT_SESSION" ]] && term="Windows Terminal"
    [[ -z "$term" ]] && term="unknown"
}

get_cpu() {
    cpu_model="$(lscpu 2>/dev/null | awk -F': +' '/Model name/ {print $2; exit}')"
    [[ -z "$cpu_model" ]] && cpu_model="$(grep -m1 'model name' /proc/cpuinfo | cut -d: -f2-)"
    cores="$(nproc 2>/dev/null)"
    [[ -z "$cores" ]] && cores="$(grep -c '^processor' /proc/cpuinfo)"
    
    # CPU-Temperatur
    if [[ -d /sys/class/thermal/thermal_zone0 ]]; then
        temp_raw="$(cat /sys/class/thermal/thermal_zone0/temp 2>/dev/null)"
        if [[ -n "$temp_raw" ]]; then
            temp_c="$((temp_raw / 1000))"
            [[ "$temp_c" -gt 0 ]] && cpu_temp=" [${temp_c}°C]"
        fi
    fi
    
    # CPU-Takt
    speed_file="/sys/devices/system/cpu/cpu0/cpufreq/scaling_cur_freq"
    if [[ -f "$speed_file" ]]; then
        speed="$(($(< "$speed_file") / 1000))"
        if (( speed > 1000 )); then
            speed="$(awk "BEGIN {printf \"%.1f\", $speed/1000}")GHz"
        else
            speed="${speed}MHz"
        fi
    else
        speed=""
    fi
    
    cpu="$cpu_model (${cores})${cpu_temp:+ $cpu_temp}${speed:+ @ $speed}"
}

get_gpu() {
    gpu="$(lspci -mm | awk -F'"' '/"Display|"3D|"VGA/ {print $4 " " $6; exit}')"
    [[ -z "$gpu" ]] && gpu="n/a"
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
    mem_perc="$((mem_used * 100 / mem_total))"
    memory="${mem_used}MiB / ${mem_total}MiB (${mem_perc}%)"
}

get_disk() {
    disk_used="$(df -h / | awk 'NR==2 {print $3}')"
    disk_total="$(df -h / | awk 'NR==2 {print $2}')"
    disk_perc="$(df -h / | awk 'NR==2 {print $5}')"
    disk="${disk_used} / ${disk_total} (${disk_perc})"
}

get_local_ip() {
    iface="$(ip route | awk '/default/ {print $5; exit}')"
    if [[ -n "$iface" ]]; then
        ip_addr="$(ip -4 addr show "$iface" | awk '/inet / {print $2; exit}')"
        ip_addr="${ip_addr%/*}"
    fi
    [[ -z "$ip_addr" ]] && ip_addr="n/a"
}

get_user() {
    user="$(id -un 2>/dev/null)"
    [[ -z "$user" ]] && user="${USER:-unknown}"
    [[ -n "$SUDO_USER" ]] && user="$SUDO_USER (sudo)"
}

get_arch() { arch="$(uname -m)"; }

get_system_info() {
    model="$(read_sys /sys/class/dmi/id/product_name)"
    motherboard="$(read_sys /sys/class/dmi/id/board_name)"
    bios="$(read_sys /sys/class/dmi/id/bios_version)"
    [[ -z "$model" || "$model" = "To be filled by O.E.M." ]] && model="n/a"
    [[ -z "$motherboard" || "$motherboard" = "To be filled by O.E.M." ]] && motherboard="n/a"
    [[ -z "$bios" ]] && bios="n/a"
}

get_de_version() {
    de_version=""
    case "${de,,}" in
        *gnome*) de_version="$(gnome-shell --version 2>/dev/null)" ;;
        *kde*|*plasma*) de_version="$(plasmashell --version 2>/dev/null)" ;;
        *xfce*) de_version="$(xfce4-session --version 2>/dev/null | awk 'NR==1 {print $NF}')" ;;
        *cinnamon*) de_version="$(cinnamon --version 2>/dev/null)" ;;
    esac
    de_version="$(trim "$de_version")"
    [[ -z "$de_version" ]] && de_version="n/a"
}

get_swap() {
    swap_total="$(awk '/^SwapTotal:/ {print $2}' /proc/meminfo)"
    swap_free="$(awk '/^SwapFree:/ {print $2}' /proc/meminfo)"
    if (( swap_total > 0 )); then
        swap_used="$(((swap_total - swap_free) / 1024))"
        swap_total="$((swap_total / 1024))"
        swap="${swap_used}MiB / ${swap_total}MiB"
    else
        swap="n/a"
    fi
}

get_load() {
    load="$(awk '{print $1, $2, $3}' /proc/loadavg)"
    processes="$(awk '{print $4}' /proc/loadavg)"
    processes="${processes#*/}"
}

get_locale_info() {
    locale_info="${LC_ALL:-${LANG:-C}}"
    tz="$(timedatectl show -p Timezone --value 2>/dev/null)"
    [[ -z "$tz" ]] && tz="$(readlink -f /etc/localtime 2>/dev/null)"
    tz="${tz#/usr/share/zoneinfo/}"
    [[ -z "$tz" ]] && tz="n/a"
}

get_net_extra() {
    gateway="$(ip route 2>/dev/null | awk '/default/ {print $3; exit}')"
    [[ -z "$gateway" ]] && gateway="n/a"

    net_iface="$iface"
    [[ -z "$net_iface" ]] && net_iface="$(ip route 2>/dev/null | awk '/default/ {print $5; exit}')"
    mac="$(read_sys "/sys/class/net/$net_iface/address")"
    if [[ -z "$mac" || "$mac" = "00:00:00:00:00:00" ]]; then mac="n/a"; fi

    dns="$(awk '/^nameserver/ {printf "%s ", $2}' /etc/resolv.conf 2>/dev/null)"
    dns="$(trim "$dns")"
    [[ -z "$dns" ]] && dns="n/a"

    ssid="n/a"
    if has_cmd nmcli; then
        ssid="$(nmcli -t -f active,ssid dev wifi 2>/dev/null | awk -F: '/^yes/ {print $2; exit}')"
        [[ -n "$ssid" ]] && ssid="\"$ssid\""
    fi
}

get_battery() {
    battery="n/a"
    for f in /sys/class/power_supply/BAT*/capacity; do
        [[ -r "$f" ]] || continue
        cap="$(< "$f")"
        state="$(read_sys "${f%/*}/status")"
        battery="${cap}%"
        [[ -n "$state" ]] && battery+=" (${state,,})"
        break
    done
}

get_services() {
    failed="n/a"
    if has_cmd systemctl; then
        failed="$(systemctl --failed --no-legend --plain 2>/dev/null | wc -l)"
    fi
}

get_extra_packages() {
    snaps="n/a"
    flatpaks="n/a"
    if has_cmd snap; then
        snaps="$(timeout 3 snap list 2>/dev/null | tail -n +2 | wc -l)"
    fi
    if has_cmd flatpak; then
        flatpaks="$(timeout 3 flatpak list 2>/dev/null | wc -l)"
    fi
}

get_versions() {
    python_ver="n/a"
    gcc_ver="n/a"
    if has_cmd python3; then python_ver="$(python3 --version 2>&1 | awk '{print $2}')"; fi
    if has_cmd gcc; then gcc_ver="$(gcc --version 2>/dev/null | awk 'NR==1 {print $NF}')"; fi
}

get_opengl() {
    opengl="n/a"
    if has_cmd glxinfo && [[ -n "$DISPLAY" ]]; then
        opengl="$(glxinfo -B 2>/dev/null | awk -F': ' '/OpenGL renderer string/ {print $2; exit}')"
        [[ -z "$opengl" ]] && opengl="n/a"
    fi
}

get_virtualization() {
    virtualization="n/a"
    if has_cmd systemd-detect-virt; then
        virtualization="$(systemd-detect-virt 2>/dev/null)"
        [[ -z "$virtualization" ]] && virtualization="n/a"
    fi
}

get_updates() {
    updates="n/a"
    if has_cmd apt; then
        updates="$(timeout 5 apt list --upgradable 2>/dev/null | tail -n +2 | wc -l)"
    fi
}

# ---------- ASCII-Logo (Ubuntu) – hier kann später ein Logo in Ubuntu-Farben eingefügt werden ----------
# print_ascii() {
# }

# ---------- Hauptausgabe ----------
main() {
    # Alle Informationen sammeln
    get_distro
    get_host
    get_kernel
    get_uptime
    get_packages
    get_shell
    get_resolution
    get_de
    get_wm
    get_theme
    get_icons
    get_term
    get_cpu
    get_gpu
    get_memory
    get_disk
    get_local_ip
    get_user
    get_arch
    get_system_info
    get_de_version
    get_swap
    get_load
    get_locale_info
    get_net_extra
    get_battery
    get_services
    get_extra_packages
    get_versions
    get_opengl
    get_virtualization
    get_updates

    # Ausgabe
    echo -e "${title_col}${bold}$(hostname) System Information${reset}"
    echo -e "${sub_col}${bold}$distro${reset}\n"

    # ASCII-Logo (optional)
    # print_ascii

    # Info-Zeilen mit automatischem Alignment
    max_len=0
    declare -A info_lines
    info_lines=(
        ["OS"]="$distro"
        ["Host"]="$hostname"
        ["User"]="$user"
        ["Arch"]="$arch"
        ["Model"]="$model"
        ["Motherboard"]="$motherboard"
        ["BIOS"]="$bios"
        ["Kernel"]="$kernel"
        ["Uptime"]="$uptime"
        ["Load"]="$load"
        ["Processes"]="$processes"
        ["Virtualization"]="$virtualization"
        ["Packages"]="$packages"
        ["Snaps"]="$snaps"
        ["Flatpaks"]="$flatpaks"
        ["Updates"]="$updates"
        ["Shell"]="$shell"
        ["DE"]="$de"
        ["DE Version"]="$de_version"
        ["WM"]="$wm"
        ["Theme"]="$theme"
        ["Icons"]="$icons"
        ["Terminal"]="$term"
        ["Resolution"]="$resolution"
        ["OpenGL"]="$opengl"
        ["CPU"]="$cpu"
        ["GPU"]="$gpu"
        ["Memory"]="$memory $(bar "$mem_perc")"
        ["Swap"]="$swap"
        ["Disk (/)"]="$disk $(bar "$disk_perc")"
        ["Battery"]="$battery"
        ["Local IP"]="$ip_addr"
        ["Gateway"]="$gateway"
        ["MAC"]="$mac"
        ["DNS"]="$dns"
        ["WiFi"]="$ssid"
        ["Locale"]="$locale_info"
        ["Timezone"]="$tz"
        ["Failed Units"]="$failed"
        ["Python"]="$python_ver"
        ["GCC"]="$gcc_ver"
    )

    for key in "${!info_lines[@]}"; do
        len="${#key}"
        (( len > max_len )) && max_len="$len"
    done
    col_width="$((max_len + 2))"

    for key in "OS" "Host" "User" "Arch" "Model" "Motherboard" "BIOS" "Kernel" "Uptime" "Load" "Processes" "Virtualization" "Packages" "Snaps" "Flatpaks" "Updates" "Shell" "DE" "DE Version" "WM" "Theme" "Icons" "Terminal" "Resolution" "OpenGL" "CPU" "GPU" "Memory" "Swap" "Disk (/)" "Battery" "Local IP" "Gateway" "MAC" "DNS" "WiFi" "Locale" "Timezone" "Failed Units" "Python" "GCC"; do
        value="${info_lines[$key]}"
        value="$(trim "$value")"
        printf "${sub_col}%-${col_width}s${colon_col}:${info_col} %s${reset}\n" "$key" "$value"
    done

    echo -e "\n${bold}${info_col}Generated: $(date '+%Y-%m-%d %H:%M:%S')${reset}"
}

# ---------- Start ----------
main "$@"
