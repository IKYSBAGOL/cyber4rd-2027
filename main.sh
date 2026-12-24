#!/bin/bash
# CYBER4RD 2027 — launcher
# dev: IkyssOffc | https://t.me/ikyssoffc

# ---------- palette ----------
if command -v tput >/dev/null 2>&1 && [ -n "$TERM" ]; then
    C_RESET=$(tput sgr0)
    C_RED=$(tput setaf 196 2>/dev/null || tput setaf 1)
    C_CYAN=$(tput setaf 51 2>/dev/null || tput setaf 6)
    C_MAG=$(tput setaf 201 2>/dev/null || tput setaf 5)
    C_GRN=$(tput setaf 46 2>/dev/null || tput setaf 2)
    C_YEL=$(tput setaf 226 2>/dev/null || tput setaf 3)
    C_WHT=$(tput setaf 255 2>/dev/null || tput setaf 7)
    C_DIM=$(tput setaf 240 2>/dev/null || tput setaf 8)
    C_BOLD=$(tput bold)
else
    C_RESET=""; C_RED=""; C_CYAN=""; C_MAG=""; C_GRN=""
    C_YEL=""; C_WHT=""; C_DIM=""; C_BOLD=""
fi

# restore cursor + clean exit on any signal
cleanup() {
    printf "\033[?25h\033[0m\n"
    exit 0
}
trap cleanup INT TERM EXIT
printf "\033[?25l"  # hide cursor

# ---------- matrix rain ----------
matrix_rain() {
    local dur=$1
    local cols rows
    cols=$(tput cols 2>/dev/null || echo 60)
    rows=$(tput lines 2>/dev/null || echo 24)
    local chars="01アイウエオカキクケコサシスセソタチツテトナニヌネノ"
    local end=$(( $(date +%s%N)/1000000 + dur ))
    clear
    printf "\033[?25l"
    while [ $(( $(date +%s%N)/1000000 )) -lt $end ]; do
        local x=$(( RANDOM % cols + 1 ))
        local y=$(( RANDOM % rows + 1 ))
        local ch=${chars:$(( RANDOM % ${#chars} )):1}
        local r=$(( RANDOM % 100 ))
        if [ $r -lt 10 ]; then
            printf "\033[%d;%dH${C_WHT}%s${C_RESET}" "$y" "$x" "$ch"
        elif [ $r -lt 40 ]; then
            printf "\033[%d;%dH${C_GRN}%s${C_RESET}" "$y" "$x" "$ch"
        else
            printf "\033[%d;%dH${C_DIM}%s${C_RESET}" "$y" "$x" "$ch"
        fi
    done
    clear
    printf "\033[?25h"
}

# ---------- banner ----------
banner() {
    clear
    echo
    echo "  ${C_RED}${C_BOLD} ██████╗██╗   ██╗██████╗ ███████╗██████╗ ${C_RESET}"
    echo "  ${C_RED}${C_BOLD}██╔════╝╚██╗ ██╔╝██╔══██╗██╔════╝██╔══██╗${C_RESET}"
    echo "  ${C_CYAN}${C_BOLD}██║      ╚████╔╝ ██████╔╝█████╗  ██████╔╝${C_RESET}"
    echo "  ${C_CYAN}${C_BOLD}██║       ╚██╔╝  ██╔══██╗██╔══╝  ██╔══██╗${C_RESET}"
    echo "  ${C_MAG}${C_BOLD}╚██████╗   ██║   ██████╔╝███████╗██║  ██║${C_RESET}"
    echo "  ${C_MAG}${C_BOLD} ╚═════╝   ╚═╝   ╚═════╝ ╚══════╝╚═╝  ╚═╝${C_RESET}"
    echo
    echo "  ${C_YEL}${C_BOLD}            ▸ CYBER4RD 2027 ◂${C_RESET}"
    echo "  ${C_WHT}        ── WA ENGINE ▸ by IkyssOffc ──${C_RESET}"
    echo "  ${C_CYAN}             t.me/ikyssoffc${C_RESET}"
    echo
}

# ---------- spinner ----------
spinner_run() {
    local label="$1"; shift
    local frames=("⠋" "⠙" "⠹" "⠸" "⠼" "⠴" "⠦" "⠧" "⠇" "⠏")
    local i=0
    local pid
    "$@" >/dev/null 2>&1 &
    pid=$!
    while kill -0 $pid 2>/dev/null; do
        printf "\r  ${C_CYAN}%s${C_RESET} ${C_WHT}%s${C_RESET} " "${frames[$i]}" "$label"
        i=$(( (i+1) % ${#frames[@]} ))
        sleep 0.08
    done
    wait $pid 2>/dev/null
    printf "\r  ${C_GRN}✔${C_RESET} ${C_WHT}%s${C_RESET}  \n" "$label"
}

# ---------- progress bar ----------
progress() {
    local label="$1"
    local total=24
    printf "  ${C_CYAN}%s${C_RESET}\n  " "$label"
    for ((i=0; i<=total; i++)); do
        local pct=$(( i * 100 / total ))
        local fill=$i
        local empty=$(( total - i ))
        printf "\r  ${C_MAG}[${C_RESET}"
        for ((j=0; j<fill; j++)); do printf "${C_GRN}█${C_RESET}"; done
        for ((j=0; j<empty; j++)); do printf "${C_DIM}░${C_RESET}"; done
        printf "${C_MAG}]${C_RESET} ${C_WHT}%3d%%${C_RESET}" "$pct"
        sleep 0.03
    done
    echo
}

# ============ RUN ============
matrix_rain 1500
banner
echo "  ${C_DIM}──────────────────────────────────────────────────${C_RESET}"
echo

if [ -f hook.txt ]; then
    spinner_run "Cek dependensi (pip install -q -r hook.txt)" pip install -q -r hook.txt
else
    printf "  ${C_YEL}⚠${C_RESET} ${C_WHT}hook.txt tidak ada — skip dependensi${C_RESET}\n"
fi

progress "Booting engine"
echo
echo "  ${C_GRN}${C_BOLD}▸ ENGINE READY${C_RESET}  ${C_CYAN}▸ LAUNCHING CYBER4RD 2027${C_RESET}"
echo
sleep 0.4

# restore cursor + exec python
printf "\033[?25h"
trap - INT TERM EXIT
exec python scBan_Spam.py