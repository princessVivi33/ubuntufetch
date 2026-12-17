#!/usr/bin/env bash
# uwuntufetch.sh — LOOP-UWU-EDITION :3 :D :* uwu
# Keine Modi. Nur Genuss. Und -loop für Endlos-UwU.

LOOP=0
LOOP_DELAY=2.5
for arg in "$@"; do
    case "$arg" in
        -loop|--loop) LOOP=1 ;;
        -h|--help)
            cat <<EOF
uwuntufetch.sh [OPTIONS]
  -loop, --loop   Endlosschleife – uwu für immer :3
  -h, --help      diese Hilfe :D

Keine weiteren Schalter. Ganz oder gar nicht.
EOF
            exit 0 ;;
    esac
done

reset='\e[0m'
bold='\e[1m'
dim='\e[2m'
italic='\e[3m'

rainbow=(
    '\e[38;5;196m' '\e[38;5;202m' '\e[38;5;208m' '\e[38;5;214m'
    '\e[38;5;220m' '\e[38;5;226m' '\e[38;5;154m' '\e[38;5;118m'
    '\e[38;5;46m'  '\e[38;5;42m'  '\e[38;5;51m'  '\e[38;5;39m'
    '\e[38;5;27m'  '\e[38;5;21m'  '\e[38;5;57m'  '\e[38;5;93m'
    '\e[38;5;129m' '\e[38;5;165m' '\e[38;5;201m' '\e[38;5;197m'
)

glyphs=(
    '✦' '✧' '✿' '★' '♦' '♥' '✵' '✸' '✹' '✺' '❀' '❁' '♡' '♫' '♪'
    '✩' '✪' '✫' '✬' '❃' '❉' '❊' '❋' ':3' ':D' ':*' 'uwu' 'owo'
    'OwO' 'UwU' '^w^' '>w<' '♡' '❣' '✞' '✟' '✠' '✡' '✢' '✣' '✤'
)

kaomoji=(
    'uwu' ':3' ':D' ':*' 'owo' 'nya~' '^w^' '(◕‿◕)' '≧▽≦' 'UwU' 'ewe'
    ':3 :3' '(｡◕‿◕｡)' '(≧◡≦)' '(✿◠‿◠)' '(◕ᴗ◕✿)' '(„ᵕᴗᵕ„)' '(*^▽^*)'
    '(^・ω・^ )' '(´｡• ᵕ •｡`)' '(๑˃ᴗ˂)ﻭ' '(⁄ ⁄>⁄ ▽ ⁄<⁄ ⁄)' 'UwU~'
    'ฅ^•ﻌ•^ฅ' '(=^･ω･^=)' 'ᶘ ᵒᴥᵒᶅ' 'ʕ•ᴥ•ʔ' '₍˄·͈༝·͈˄*₎◞ ̑̑' ':3 :* uwu'
    '(◍•ᴗ•◍)' '(｡♥‿♥｡)' '(◕‿◕✿)' '(◡‿◡✿)' '(◕ᴗ◕✿)' '(っ˘ω˘ς )'
    '(*≧ω≦)' '(≧ω≦)' '(≧◡◡≦)' '(◕ω◕)' '(^◡^)' '(^ω^)' '(◕ᴗ◕)'
    'nya :3' 'nya~ :*' 'uwu :3' 'uwu :D' 'owo :3' 'OwO :D' 'UwU :*'
)

quotes=(
    'uwu~ :3'
    'nyaa, system ist am glühen :D'
    'alles brennt, aber mit stil :*'
    'qoscore ist eine stimmung uwu'
    'rambling in 256 colors :3'
    'touch grass, aber später :D'
    'viel uwu, wenig schlaf :*'
    'mehr :3 pro sekunde als jeder kernel :D'
    'uwu-overdrive aktiviert, bitte anschnallen :*'
    'dieser prompt wurde von :3 zertifiziert'
    'packet loss? nein danke, nur packet uwu'
    'bbr ist ein lebensstil, uwu ist eine religion'
    'sudo make me a sandwich uwu :3'
    'ram ist nur ein vorschlag, :3 ist gesetz'
    'ich habe 99 probleme und uwu ist keins davon :D'
    'kaomoji sind die neue high availability :*'
    'wer hier :3 liest, hat den qos-score verdient uwu'
    'tcp handshake? eher tcp uwu-shake :3'
    'dieses terminal ist ein safe space für :D'
    'mehr :3 als bytes im buffer :*'
    'uwu ist kein bug, uwu ist ein feature :3'
    'bitte nicht füttern, uwu läuft schon :D'
)

info_col='\e[38;5;255m'
neon_orange='\e[38;5;202m'
neon_purple='\e[38;5;129m'
neon_pink='\e[38;5;213m'

# Timing (bewusst gemütlich)
TYPE_DELAY=0.012
ROW_DELAY=0.18
SECTION_DELAY=0.9
ANIM_DELAY=0.08
KAOMOJI_DELAY=0.35

has_cmd() { command -v "$1" &>/dev/null; }
trim() { echo -n "$1" | sed -e 's/^[[:space:]]*//' -e 's/[[:space:]]*$//'; }
read_sys() {
    local f="$1" val=""
    [[ -r "$f" ]] && val="$(< "$f")"
    trim "$val"
}

rtext() {
    local str="$*" i ch out=""
    for ((i = 0; i < ${#str}; i++)); do
        ch="${str:i:1}"
        if [[ "$ch" == " " ]]; then
            out+=" "
        else
            out+="${rainbow[i % ${#rainbow[@]}]}${ch}"
        fi
    done
    printf '%b%b' "$out" "$reset"
}

gbar() {
    local perc="${1%\%}" width="${2:-20}" filled i out=""
    [[ "$perc" =~ ^[0-9]+$ ]] || perc=0
    (( perc > 100 )) && perc=100
    filled=$((perc * width / 100))
    for ((i = 0; i < filled; i++)); do
        out+="${rainbow[(i * ${#rainbow[@]} / width) % ${#rainbow[@]}]}█"
    done
    for ((i = filled; i < width; i++)); do
        out+='\e[38;5;238m░'
    done
    printf '%b%b' "$out" "$reset"
}

type_line() {
    local text="$1" color="$2" i
    for ((i = 0; i <= ${#text}; i++)); do
        printf '\r%b%s' "$color" "${text:0:i}"
        sleep "$TYPE_DELAY"
    done
    printf '%b\n' "$reset"
}

slow_row() {
    local key="$1" value="$2"
    local color="${rainbow[row_i % ${#rainbow[@]}]}"
    local full="$value" i
    for ((i = 0; i <= ${#full}; i++)); do
        printf '\r%b%b%-${col_width}s%b %b▸%b %s%b%s' \
            "$color" "$bold" "$key" "$reset" "$dim" "$reset" "$info_col" "${full:0:i}" "$reset"
        sleep 0.006
    done
    printf '\n'
    sleep "$ROW_DELAY"
    ((row_i++))
}

intro_animation() {
    local f
    local frames=('⠋' '⠙' '⠹' '⠸' '⠼' '⠴' '⠦' '⠧' '⠇' '⠏')
    tput civis 2>/dev/null
    for ((f = 0; f < 24; f++)); do
        printf '\r%s  %s' "$(rtext 'BOOTING UWU-OVERDRIVE :3 :D')" "${frames[f % 10]}"
        sleep 0.07
    done
    printf '\r%100s\r' ''
    tput cnorm 2>/dev/null
}

finish_animation() {
    local i
    for ((i = 0; i <= 100; i += 2)); do
        printf '\r%s %3d%% %s %s' \
            "$(rtext 'UWU-SYSTEM-CHECK')" "$i" \
            "$(gbar "$i" 16)" \
            "${kaomoji[RANDOM % ${#kaomoji[@]}]}"
        sleep 0.05
    done
    printf '\n'
}

deco_line() {
    local out="" i
    for ((i = 0; i < 30; i++)); do
        out+="${rainbow[RANDOM % ${#rainbow[@]}]} ${glyphs[RANDOM % ${#glyphs[@]}]}"
    done
    printf '%b%b\n' "$out" "$reset"
    sleep 0.25
}

kaomoji_rain() {
    local out="" i count=8
    for ((i = 0; i < count; i++)); do
        out+="${rainbow[RANDOM % ${#rainbow[@]}]}${kaomoji[RANDOM % ${#kaomoji[@]}]} "
    done
    printf '%b%b\n' "$out" "$reset"
    sleep "$KAOMOJI_DELAY"
}

logo=(
    '██╗   ██╗██╗    ██╗██╗   ██╗'
    '██║   ██║██║    ██║██║   ██║'
    '██║   ██║██║ █╗ ██║██║   ██║'
    '██║   ██║██║███╗██║██║   ██║'
    '╚██████╔╝╚███╔███╔╝╚██████╔╝'
    ' ╚═════╝  ╚══╝╚══╝  ╚═════╝ '
)

print_logo() {
    local shift="$1" line idx ch out
    for line in "${logo[@]}"; do
        out=""
        for ((idx = 0; idx < ${#line}; idx++)); do
            ch="${line:idx:1}"
            if [[ "$ch" == " " ]]; then
                out+=" "
            else
                out+="${rainbow[((idx + shift) % ${#rainbow[@]})]}${ch}"
            fi
        done
        printf '%b%b\n' "$out" "$reset"
    done
}

logo_animation() {
    local f frames=18
    tput civis 2>/dev/null
    for ((f = 0; f < frames; f++)); do
        print_logo "$f"
        (( f < frames - 1 )) && printf '\e[6A'
        sleep "$ANIM_DELAY"
    done
    tput cnorm 2>/dev/null
}

# ── Info-Sammler ──────────────────────────────────────────────────────────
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
    d="$((s/86400))"; h="$(((s%86400)/3600))"; m="$(((s%3600)/60))"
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
    de="${de#X-}"; de="${de#*:}"; de="${de#ubuntu:}"
}
get_wm() {
    if [[ -n "$XDG_CURRENT_DESKTOP" ]] && [[ "$XDG_SESSION_TYPE" = wayland ]]; then
        wm="$(echo "$XDG_CURRENT_DESKTOP" | tr '[:upper:]' '[:lower:]')"
    elif has_cmd xprop && [[ -n "$DISPLAY" ]]; then
        wm="$(xprop -root -notype _NET_SUPPORTING_WM_CHECK 2>/dev/null | awk -F'"' '{print $2}')"
    fi
    wm="${wm#ubuntu:}"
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
    if [[ -d /sys/class/thermal/thermal_zone0 ]]; then
        temp_raw="$(cat /sys/class/thermal/thermal_zone0/temp 2>/dev/null)"
        if [[ -n "$temp_raw" ]]; then
            temp_c="$((temp_raw / 1000))"
            [[ "$temp_c" -gt 0 ]] && cpu_temp="[${temp_c}°C]"
        fi
    fi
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
    cpu="$cpu_model (${cores})${cpu_temp:+ ${cpu_temp}}${speed:+ @ $speed}"
}
get_cpu_cores() {
    core_bars="n/a"
    if [[ -r /proc/stat ]]; then
        mapfile -t ct0 < <(awk '/^cpu[0-9]+ / {t=0; for(i=2;i<=9;i++) t+=$i; print t}' /proc/stat)
        mapfile -t ci0 < <(awk '/^cpu[0-9]+ / {print $5+$6}' /proc/stat)
        sleep 0.1
        mapfile -t ct1 < <(awk '/^cpu[0-9]+ / {t=0; for(i=2;i<=9;i++) t+=$i; print t}' /proc/stat)
        mapfile -t ci1 < <(awk '/^cpu[0-9]+ / {print $5+$6}' /proc/stat)
        levels=('▁' '▂' '▃' '▄' '▅' '▆' '▇' '█')
        core_bars=""
        for i in "${!ct0[@]}"; do
            dt="$((ct1[i] - ct0[i]))"; di="$((ci1[i] - ci0[i]))"
            pct=0
            (( dt > 0 )) && pct="$(((dt - di) * 100 / dt))"
            (( pct < 0 )) && pct=0
            (( pct > 100 )) && pct=100
            lvl=$((pct * 7 / 100))
            core_bars+="${rainbow[lvl]}${levels[lvl]}"
        done
        core_bars+="$reset"
        core_bars="$(printf '%b' "$core_bars")"
    fi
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
        *gnome*)   de_version="$(gnome-shell --version 2>/dev/null)" ;;
        *kde*|*plasma*) de_version="$(plasmashell --version 2>/dev/null)" ;;
        *xfce*)    de_version="$(xfce4-session --version 2>/dev/null | awk 'NR==1 {print $NF}')" ;;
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
get_net_flow() {
    net_flow="n/a"
    local rx_path="/sys/class/net/$iface/statistics/rx_bytes"
    local tx_path="/sys/class/net/$iface/statistics/tx_bytes"
    if [[ -r "$rx_path" && -r "$tx_path" ]]; then
        rx1="$(< "$rx_path")"; tx1="$(< "$tx_path")"
        sleep 0.2
        rx2="$(< "$rx_path")"; tx2="$(< "$tx_path")"
        net_flow="RX $(((rx2 - rx1) / 2048))KiB/s  TX $(((tx2 - tx1) / 2048))KiB/s"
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
    snaps="n/a"; flatpaks="n/a"
    if has_cmd snap; then
        snaps="$(timeout 3 snap list 2>/dev/null | tail -n +2 | wc -l)"
    fi
    if has_cmd flatpak; then
        flatpaks="$(timeout 3 flatpak list 2>/dev/null | wc -l)"
    fi
}
get_versions() {
    python_ver="n/a"; gcc_ver="n/a"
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
get_qos() {
    q_iface="$iface"
    [[ -z "$q_iface" ]] && q_iface="$(ip route 2>/dev/null | awk '/default/ {print $5; exit}')"
    qdisc="n/a"; classes="0"; filters="0"
    if has_cmd tc && [[ -n "$q_iface" ]]; then
        qdisc="$(tc qdisc show dev "$q_iface" 2>/dev/null | awk 'NR==1 {print $2}')"
        classes="$(tc class show dev "$q_iface" 2>/dev/null | wc -l)"
        filters="$(tc filter show dev "$q_iface" 2>/dev/null | wc -l)"
    fi
    [[ -z "$qdisc" ]] && qdisc="n/a"
    congestion="$(read_sys /proc/sys/net/ipv4/tcp_congestion_control)"
    [[ -z "$congestion" ]] && congestion="n/a"
    ecn="$(read_sys /proc/sys/net/ipv4/tcp_ecn)"
    [[ -z "$ecn" ]] && ecn="n/a"
    qlen="n/a"
    if has_cmd ip && [[ -n "$q_iface" ]]; then
        qlen="$(ip -s link show "$q_iface" 2>/dev/null | awk 'NR==1 {for(i=1;i<=NF;i++) if($i=="qlen") {print $(i+1); exit}}')"
    fi
    [[ -z "$qlen" ]] && qlen="n/a"
    link_speed="n/a"
    if has_cmd ethtool && [[ -n "$q_iface" ]]; then
        link_speed="$(ethtool "$q_iface" 2>/dev/null | awk -F': ' '/Speed:/ {print $2; exit}')"
        duplex="$(ethtool "$q_iface" 2>/dev/null | awk -F': ' '/Duplex:/ {print $2; exit}')"
        [[ -n "$duplex" ]] && link_speed+=" $duplex"
    fi
    [[ -z "$link_speed" ]] && link_speed="n/a"
    rtt="n/a"; jitter="n/a"
    if has_cmd ping && [[ -n "$gateway" && "$gateway" != "n/a" ]]; then
        stats="$(timeout 3 ping -q -c 3 "$gateway" 2>/dev/null | awk -F'/' '/^rtt / {print $5" "$7}')"
        if [[ -n "$stats" ]]; then
            read -r rtt jitter <<< "$stats"
            jitter="${jitter% ms}"
        fi
    fi
    qos_score=0
    case "$qdisc" in
        cake|fq_codel|fq|codel) qos_score=$((qos_score + 40)) ;;
    esac
    [[ "$congestion" = bbr ]] && qos_score=$((qos_score + 30))
    [[ "$ecn" = 1 ]] && qos_score=$((qos_score + 15))
    [[ "$rtt" != n/a ]] && qos_score=$((qos_score + 15))
    (( qos_score == 0 )) && qos_score=5
    if (( qos_score >= 80 )); then
        qos_verdict='GÖTTLICH :3'
    elif (( qos_score >= 50 )); then
        qos_verdict='SOLIDE uwu'
    else
        qos_verdict='VOLL WILD :D'
    fi
}
get_uwu_metrics() {
    uwu_score=$((RANDOM % 41 + 60))
    uwu_mood="${kaomoji[RANDOM % ${#kaomoji[@]}]}"
    kaomoji_count="${#kaomoji[@]}"
    glyph_count="${#glyphs[@]}"
    quote_count="${#quotes[@]}"
    uwu_rating='MAXIMAL :3 :D :* uwu'
}

col_width=16
row_i=0

row() {
    slow_row "$1" "$2"
}

section() {
    local line="" i
    for ((i = 0; i < 42; i++)); do line+='─'; done
    printf '\n'
    sleep "$SECTION_DELAY"
    printf '%b %b%b%b %b\n' \
        "$(rtext "◆ $1 ◆")" "$dim" "$line" "$reset" \
        "${kaomoji[RANDOM % ${#kaomoji[@]}]}"
    sleep 0.35
}

run_once() {
    row_i=0

    get_distro; get_host; get_kernel; get_uptime; get_packages
    get_shell; get_resolution; get_de; get_wm; get_theme; get_icons; get_term
    get_cpu; get_cpu_cores; get_gpu; get_memory; get_disk; get_local_ip
    get_user; get_arch; get_system_info; get_de_version; get_swap; get_load
    get_locale_info; get_net_extra; get_net_flow; get_battery; get_services
    get_extra_packages; get_versions; get_opengl; get_virtualization
    get_updates; get_qos; get_uwu_metrics

    intro_animation
    printf '\n'
    sleep 0.4
    type_line 'UWUNTUFETCH // LOOP-UWU-EDITION :3 :*' "${bold}${neon_orange}"
    sleep 0.3
    type_line 'knallbunt · durchgedreht · uwu-zertifiziert · ganz oder gar nicht :3' "${italic}${neon_purple}"
    sleep 0.4
    kaomoji_rain
    deco_line
    printf '\n'
    sleep 0.3
    logo_animation
    printf '\n'
    sleep 0.3
    kaomoji_rain
    kaomoji_rain
    sleep 0.5

    section 'IDENTITY // VIBES'
    row 'OS' "$distro"
    row 'Host' "$hostname"
    row 'User' "$user"
    row 'Arch' "$arch"
    row 'Model' "$model"
    row 'Motherboard' "$motherboard"
    row 'BIOS' "$bios"
    row 'Uptime' "$uptime"
    row 'Load' "$load"
    row 'Processes' "$processes"
    row 'Virtualization' "$virtualization"

    section 'KERNEL // DESKTOP'
    row 'Kernel' "$kernel"
    row 'DE' "$de"
    row 'DE Version' "$de_version"
    row 'WM' "$wm"
    row 'Theme' "$theme"
    row 'Icons' "$icons"
    row 'Terminal' "$term"
    row 'Resolution' "$resolution"
    row 'OpenGL' "$opengl"
    row 'Locale' "$locale_info"
    row 'Timezone' "$tz"

    section 'HARDWARE // SAFT'
    row 'CPU' "$cpu"
    row 'Core Sparkline' "$core_bars"
    row 'GPU' "$gpu"
    row 'Memory' "$memory $(gbar "$mem_perc" 18)"
    row 'Swap' "$swap"
    row 'Disk (/)' "$disk $(gbar "$disk_perc" 18)"
    row 'Battery' "$battery"

    section 'NETZWERK // QoS OVERDRIVE'
    row 'Local IP' "$ip_addr"
    row 'Gateway' "$gateway"
    row 'MAC' "$mac"
    row 'DNS' "$dns"
    row 'WiFi' "$ssid"
    row 'Live Flow' "$net_flow"
    row 'Link' "$link_speed"
    row 'TX Queue' "$qlen"
    row 'QDisc' "$qdisc"
    row 'TC Classes' "$classes"
    row 'TC Filters' "$filters"
    row 'Congestion' "$congestion"
    row 'ECN' "$ecn"
    row 'Gateway RTT' "${rtt}ms (jitter ${jitter}ms)"
    row 'QoS Score' "${qos_score}% ${qos_verdict} $(gbar "$qos_score" 18)"

    section 'PAKETE // CHAOS'
    row 'Packages' "$packages"
    row 'Snaps' "$snaps"
    row 'Flatpaks' "$flatpaks"
    row 'Updates' "$updates"
    row 'Shell' "$shell"
    row 'Python' "$python_ver"
    row 'GCC' "$gcc_ver"
    row 'Failed Units' "$failed"

    section 'UWU // METRICS :3'
    row 'UwU Score' "${uwu_score}% $(gbar "$uwu_score" 18) ${kaomoji[RANDOM % ${#kaomoji[@]}]}"
    row 'Mood' "$uwu_mood"
    row 'Kaomoji Pool' "$kaomoji_count"
    row 'Glyph Pool' "$glyph_count"
    row 'Quote Pool' "$quote_count"
    row 'Cuteness' "$uwu_rating"

    sleep 0.6
    finish_animation
    sleep 0.4
    printf '\n%s\n' "$(rtext "✧ generated $(date '+%Y-%m-%d %H:%M:%S') ✧ ${quotes[RANDOM % ${#quotes[@]}]} ✧ $(kaomoji[RANDOM % ${#kaomoji[@]}]) ✧")"
    sleep 0.5
    kaomoji_rain
    kaomoji_rain
    sleep 0.4
    printf '\n%s\n' "$(rtext 'uwu out :3 :*')"
}

if (( LOOP )); then
    cycle=0
    while true; do
        ((cycle++))
        printf '\n'
        printf '%s\n' "$(rtext "═══════════════════════════════════════════════")"
        printf '%s\n' "$(rtext "  LOOP #${cycle}  ✧  uwu forever :3 :D :*  ✧")"
        printf '%s\n' "$(rtext "═══════════════════════════════════════════════")"
        printf '\n'
        run_once
        sleep "$LOOP_DELAY"
    done
else
    run_once
fi
