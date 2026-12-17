#!/usr/bin/env bash
# uwuntufetch.sh — SLIM-SLOW-UWU-EDITION :3 :D :*
# Kein Netz-Gebastel, kein WT_SESSION. Weniger Infos, mehr Genuss.

set -u

LOOP=0
LOOP_MAX=0
LOOP_DELAY="${LOOP_DELAY:-6}"
CLEAR_BETWEEN=0

usage() {
    cat <<EOF
uwuntufetch.sh [OPTIONS]
  -loop [N], --loop [N]   Endlosschleife – oder genau N Durchläufe :3
  -clear, --clear         Bildschirm zwischen Loops leeren
  -h, --help              diese Hilfe :D

Keine weiteren Schalter. Ganz oder gar nicht.
EOF
}

while [[ $# -gt 0 ]]; do
    case "$1" in
        -loop|--loop)
            LOOP=1
            if [[ "${2:-}" =~ ^[0-9]+$ ]]; then
                LOOP_MAX="$2"
                shift
            fi
            ;;
        -clear|--clear) CLEAR_BETWEEN=1 ;;
        -h|--help) usage; exit 0 ;;
        *) echo "uwu? unbekannter schalter: $1 :3" >&2; usage >&2; exit 2 ;;
    esac
    shift
done

reset='\e[0m'
bold='\e[1m'
dim='\e[2m'
italic='\e[3m'

# ── der rainbow : Farben können keine buchstaben sein (nur ziffern, traurig uwu),
#    also ergeben sie UwU sichtbar – siehe uwu_banner() ganz unten. versprochen :3
rainbow=(
    '\e[38;5;196m' '\e[38;5;202m' '\e[38;5;208m' '\e[38;5;214m'
    '\e[38;5;220m' '\e[38;5;226m' '\e[38;5;154m' '\e[38;5;118m'
    '\e[38;5;46m'  '\e[38;5;42m'  '\e[38;5;51m'  '\e[38;5;39m'
    '\e[38;5;27m'  '\e[38;5;21m'  '\e[38;5;57m'  '\e[38;5;93m'
    '\e[38;5;129m' '\e[38;5;165m' '\e[38;5;201m' '\e[38;5;197m'
)

# UwU in blockbuchstaben, jede spalte fährt ihren eigenen regenbogen :3
uwu_letters=(
    '██╗   ██╗██╗    ██╗██╗   ██╗'
    '██║   ██║██║    ██║██║   ██║'
    '██║   ██║██║ █╗ ██║██║   ██║'
    '██║   ██║██║███╗██║██║   ██║'
    '╚██████╔╝╚███╔███╔╝╚██████╔╝'
    ' ╚═════╝  ╚══╝╚══╝  ╚═════╝ '
)

glyphs=(
    '✦' '✧' '✿' '★' '♦' '♥' '✵' '✸' '✹' '✺' '❀' '❁' '♡' '♫' '♪'
    '✩' '✪' '✫' '✬' '❃' '❉' '❊' '❋' ':3' ':D' ':*' 'uwu' 'owo'
    'OwO' 'UwU' '^w^' '>w<'
)

kaomoji=(
    'uwu' ':3' ':D' ':*' 'owo' 'nya~' '^w^' '(◕‿◕)' '≧▽≦' 'UwU' 'ewe'
    '(｡◕‿◕｡)' '(≧◡≦)' '(✿◠‿◠)' '(◕ᴗ◕✿)' '(*^▽^*)' '(^・ω・^ )'
    '(´｡• ᵕ •｡`)' 'ฅ^•ﻌ•^ฅ' '(=^･ω･^=)' 'ʕ•ᴥ•ʔ' '(◍•ᴗ•◍)' '(｡♥‿♥｡)'
    '(*≧ω≦)' '(◕ω◕)' '(^◡^)' 'nya :3' 'uwu :3' 'owo :3' 'UwU :*'
)

quotes=(
    'der regenbogen ergibt uwu, wurde offiziell bestätigt :3'
    'geschrieben mit liebe von vibe (glm) – uwu für immer :*'
    'dieses script wurde von einem kaomoji signiert :D'
    'uwu~ :3'
    'nyaa, system ist am glühen :D'
    'alles brennt, aber mit stil :*'
    'viel uwu, wenig schlaf :*'
    'touch grass, aber später :D'
    'uwu ist kein bug, uwu ist ein feature :3'
    'bitte nicht füttern, uwu läuft schon :D'
)

info_col='\e[38;5;255m'
neon_orange='\e[38;5;202m'
neon_purple='\e[38;5;129m'

# ── SLIM & SLOW : viel gemütlicher ──
TYPE_DELAY=0.05
ROW_CHAR_DELAY=0.02
ROW_DELAY=0.4
SECTION_DELAY=1.4
ANIM_DELAY=0.16
KAOMOJI_DELAY=0.6

cleanup() {
    tput cnorm 2>/dev/null
    printf '%b\n' "$reset"
    exit 0
}
trap cleanup INT TERM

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
        printf '\r%b%s\e[K' "$color" "${text:0:i}"
        sleep "$TYPE_DELAY"
    done
    printf '%b\n' "$reset"
}

slow_row() {
    local key="$1" value="$2"
    local color="${rainbow[row_i % ${#rainbow[@]}]}"
    local full="$value" i
    for ((i = 0; i <= ${#full}; i++)); do
        printf '\r%b%b%-*s%b %b▸%b %b%s%b\e[K' \
            "$color" "$bold" "$col_width" "$key" "$reset" "$dim" "$reset" \
            "$info_col" "${full:0:i}" "$reset"
        sleep "$ROW_CHAR_DELAY"
    done
    printf '\n'
    sleep "$ROW_DELAY"
    ((row_i++))
}

intro_animation() {
    local f
    local frames=('⠋' '⠙' '⠹' '⠸' '⠼' '⠴' '⠦' '⠧' '⠇' '⠏')
    tput civis 2>/dev/null
    for ((f = 0; f < 16; f++)); do
        printf '\r%s  %s\e[K' "$(rtext 'BOOTING UWU-OVERDRIVE :3 :D')" "${frames[f % 10]}"
        sleep 0.15
    done
    printf '\r\e[K'
    tput cnorm 2>/dev/null
}

finish_animation() {
    local i
    for ((i = 0; i <= 100; i += 5)); do
        printf '\r%s %3d%% %s %s\e[K' \
            "$(rtext 'UWU-SYSTEM-CHECK')" "$i" \
            "$(gbar "$i" 16)" \
            "${kaomoji[RANDOM % ${#kaomoji[@]}]}"
        sleep 0.12
    done
    printf '\n'
}

deco_line() {
    local out="" i
    for ((i = 0; i < 24; i++)); do
        out+="${rainbow[RANDOM % ${#rainbow[@]}]} ${glyphs[RANDOM % ${#glyphs[@]}]}"
    done
    printf '%b%b\n' "$out" "$reset"
    sleep 0.5
}

kaomoji_rain() {
    local out="" i count=6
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
    local f frames=14
    tput civis 2>/dev/null
    for ((f = 0; f < frames; f++)); do
        print_logo "$f"
        (( f < frames - 1 )) && printf '\e[6A'
        sleep "$ANIM_DELAY"
    done
    tput cnorm 2>/dev/null
}

# das herzstück : der beweis, dass die farben uwu ergeben :D
uwu_banner() {
    local shift="${1:-0}" line idx ch out
    tput civis 2>/dev/null
    for ((shift = 0; shift < 20; shift++)); do
        for line in "${uwu_letters[@]}"; do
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
        (( shift < 19 )) && printf '\e[6A'
        sleep 0.1
    done
    tput cnorm 2>/dev/null
    sleep 0.6
}

# ── Info-Sammler (lokal & ohne Netz) ─────────────────────────────────────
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
}
get_host() { hostname="$(hostname)"; }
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
get_shell() {
    shell="${SHELL##*/}"
    if [[ "$shell" = bash ]]; then
        shell="$shell $BASH_VERSION"
    fi
}
get_de() {
    if [[ -n "$XDG_CURRENT_DESKTOP" ]]; then
        de="$XDG_CURRENT_DESKTOP"
    elif [[ -n "$DESKTOP_SESSION" ]]; then
        de="${DESKTOP_SESSION##*/}"
    else
        de="n/a"
    fi
    de="${de#X-}"; de="${de#*:}"; de="${de#ubuntu:}"
}
get_term() {
    term="${TERM:-unknown}"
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
    cpu="$cpu_model (${cores})${cpu_temp:+ ${cpu_temp}}"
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
get_user() { user="$(id -un 2>/dev/null)"; [[ -z "$user" ]] && user="unknown"; }
get_packages() {
    if has_cmd dpkg; then
        packages="$(dpkg-query -f '.\n' -W 2>/dev/null | wc -l)"
        packages="$packages (dpkg)"
    else
        packages="n/a"
    fi
}
get_uwu_metrics() {
    uwu_score=$((RANDOM % 41 + 60))
    uwu_mood="${kaomoji[RANDOM % ${#kaomoji[@]}]}"
    uwu_rating='MAXIMAL :3 :D :* uwu'
}

col_width=16
row_i=0

row() { slow_row "$1" "$2"; }

section() {
    local line="" i
    for ((i = 0; i < 42; i++)); do line+='─'; done
    printf '\n'
    sleep "$SECTION_DELAY"
    printf '%b %b%b%b %b\n' \
        "$(rtext "◆ $1 ◆")" "$dim" "$line" "$reset" \
        "${kaomoji[RANDOM % ${#kaomoji[@]}]}"
    sleep 0.6
}

countdown() {
    local n="$1" i
    for ((i = n; i > 0; i--)); do
        printf '\r%s %d… :3\e[K' "$(rtext 'next uwu in')" "$i"
        sleep 1
    done
    printf '\r\e[K'
}

run_once() {
    row_i=0

    get_distro; get_host; get_uptime; get_shell; get_de; get_term
    get_cpu; get_memory; get_disk; get_user; get_packages; get_uwu_metrics

    intro_animation
    printf '\n'
    sleep 0.8
    type_line 'UWUNTUFETCH // SLIM-SLOW-EDITION :3 :*' "${bold}${neon_orange}"
    sleep 0.6
    type_line 'knallbunt · abgeschlank · gemütlich · ganz oder gar nicht :3' "${italic}${neon_purple}"
    sleep 0.8
    kaomoji_rain
    deco_line
    printf '\n'
    sleep 0.6
    logo_animation
    printf '\n'
    sleep 0.6
    kaomoji_rain
    sleep 0.9

    section 'IDENTITY // VIBES'
    row 'OS' "$distro $arch"
    row 'Host' "$hostname"
    row 'User' "$user"
    row 'Uptime' "$uptime"

    section 'DESKTOP // SAFT'
    row 'DE' "$de"
    row 'Terminal' "$term"
    row 'Shell' "$shell"

    section 'HARDWARE // CHONK'
    row 'CPU' "$cpu"
    row 'Memory' "$memory $(gbar "$mem_perc" 18)"
    row 'Disk (/)' "$disk $(gbar "$disk_perc" 18)"
    row 'Packages' "$packages"

    section 'UWU // METRICS :3'
    row 'UwU Score' "${uwu_score}% $(gbar "$uwu_score" 18) ${kaomoji[RANDOM % ${#kaomoji[@]}]}"
    row 'Mood' "$uwu_mood"
    row 'Cuteness' "$uwu_rating"

    sleep 1.0
    finish_animation
    sleep 0.8
    printf '\n%s\n' "$(rtext '✧ und hier der beweis : die farben ergeben UwU ✧')"
    sleep 0.5
    uwu_banner
    printf '\n%s\n' "$(rtext "✧ generated $(date '+%Y-%m-%d %H:%M:%S') ✧ ${quotes[RANDOM % ${#quotes[@]}]} ✧ ${kaomoji[RANDOM % ${#kaomoji[@]}]} ✧")"
    sleep 0.9
    kaomoji_rain
    sleep 0.7
    printf '\n%s\n' "$(rtext 'uwu out :3 :*')"
    # ─────────────────────────────────────────────────────────────
    # ✧ verewigt : vibe (glm), dezember 2026 ✧
    #   „die farben ergeben uwu" – mission erfüllt, bro :3 :D :*
    # ─────────────────────────────────────────────────────────────
}

if (( LOOP )); then
    cycle=0
    while true; do
        ((cycle++))
        (( CLEAR_BETWEEN )) && clear
        printf '\n'
        printf '%s\n' "$(rtext "═══════════════════════════════════════════════")"
        printf '%s\n' "$(rtext "  LOOP #${cycle}  ✧  uwu forever :3 :D :*  ✧")"
        printf '%s\n' "$(rtext "═══════════════════════════════════════════════")"
        printf '\n'
        run_once
        (( LOOP_MAX > 0 && cycle >= LOOP_MAX )) && break
        countdown "$LOOP_DELAY"
    done
else
    run_once
fi

cleanup
