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

cleanup() {
    printf "\033[?25h\033[0m\n"
    exit 0
}
trap cleanup INT TERM EXIT
printf "\033[?25l"

# ---------- safe log dir ----------
if [ -n "$TMPDIR" ] && [ -d "$TMPDIR" ]; then
    LOG_DIR="$TMPDIR"
elif [ -n "$PREFIX" ] && [ -d "$PREFIX/tmp" ]; then
    LOG_DIR="$PREFIX/tmp"
else
    LOG_DIR="$(pwd)/.logs"
    mkdir -p "$LOG_DIR"
fi
[ -w "$LOG_DIR" ] || { LOG_DIR="$(pwd)/.logs"; mkdir -p "$LOG_DIR"; }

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
    if [ $? -eq 0 ]; then
        printf "\r  ${C_GRN}✔${C_RESET} ${C_WHT}%s${C_RESET}  \n" "$label"
    else
        printf "\r  ${C_RED}✘${C_RESET} ${C_WHT}%s${C_RESET}  \n" "$label"
    fi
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

# ---------- auto install helpers ----------
ensure_pkg() {
    local cmd="$1"
    local pkg="$2"
    local label="${3:-$2}"
    if command -v "$cmd" >/dev/null 2>&1; then
        return 0
    fi
    if ! command -v pkg >/dev/null 2>&1; then
        printf "  ${C_YEL}⚠${C_RESET} ${C_WHT}pkg tidak ada — skip %s${C_RESET}\n" "$label"
        return 1
    fi
    printf "  ${C_CYAN}⬇${C_RESET} ${C_WHT}Install %s...${C_RESET}\n" "$label"
    if pkg install -y "$pkg" >"$LOG_DIR/c4rd_pkg.log" 2>&1; then
        printf "  ${C_GRN}✔${C_RESET} ${C_WHT}%s installed${C_RESET}\n" "$label"
        return 0
    else
        printf "  ${C_RED}✘${C_RESET} ${C_WHT}%s gagal — lihat %s/c4rd_pkg.log${C_RESET}\n" "$label" "$LOG_DIR"
        tail -3 "$LOG_DIR/c4rd_pkg.log" 2>/dev/null | sed 's/^/      /'
        return 1
    fi
}

ensure_npm() {
    local mod="$1"
    local pkg="$2"
    local label="${3:-$2}"
    if [ -d "node_modules/$mod" ]; then
        return 0
    fi
    if ! command -v npm >/dev/null 2>&1; then
        printf "  ${C_YEL}⚠${C_RESET} ${C_WHT}npm tidak ada — skip %s${C_RESET}\n" "$label"
        return 1
    fi
    printf "  ${C_CYAN}⬇${C_RESET} ${C_WHT}Install npm %s...${C_RESET}\n" "$label"
    if npm install --silent "$pkg" >"$LOG_DIR/c4rd_npm.log" 2>&1; then
        printf "  ${C_GRN}✔${C_RESET} ${C_WHT}npm %s installed${C_RESET}\n" "$label"
        return 0
    else
        printf "  ${C_RED}✘${C_RESET} ${C_WHT}npm %s gagal${C_RESET}\n" "$label"
        tail -3 "$LOG_DIR/c4rd_npm.log" 2>/dev/null | sed 's/^/      /'
        return 1
    fi
}

# ============ RUN ============
matrix_rain 1500
banner
echo "  ${C_DIM}──────────────────────────────────────────────────${C_RESET}"
echo

if command -v pkg >/dev/null 2>&1; then
    printf "  ${C_CYAN}⬇${C_RESET} ${C_WHT}Update pkg index...${C_RESET}\n"
    pkg update -y >"$LOG_DIR/c4rd_update.log" 2>&1 || true
fi

ensure_pkg python     python      "python"
ensure_pkg pip        python      "pip (python)"
ensure_pkg node       nodejs      "nodejs"
ensure_pkg npm        nodejs      "npm (nodejs)"
ensure_pkg ffmpeg     ffmpeg      "ffmpeg (buat .stiker)"
ensure_pkg cwebp      libwebp     "libwebp (fallback stiker)"
ensure_pkg tinyproxy  tinyproxy   "tinyproxy (proxy report)"
ensure_pkg cloudflared cloudflared "cloudflared (tunnel phishing)"

if [ -f hook.txt ]; then
    spinner_run "pip install -q -r hook.txt" pip install -q -r hook.txt
else
    printf "  ${C_YEL}⚠${C_RESET} ${C_WHT}hook.txt tidak ada — skip pip deps${C_RESET}\n"
fi

if command -v pip >/dev/null 2>&1; then
    spinner_run "pip: requests / rich / fake-useragent / qrcode / pillow" \
        pip install -q requests rich fake-useragent qrcode pillow
fi

ensure_npm "@whiskeysockets/baileys" "@whiskeysockets/baileys" "baileys"
ensure_npm "pino"                    "pino"                    "pino"
ensure_npm "qrcode-terminal"         "qrcode-terminal"         "qrcode-terminal"

if [ ! -d "node_modules/sharp" ] && command -v npm >/dev/null 2>&1; then
    printf "  ${C_CYAN}⬇${C_RESET} ${C_WHT}Install npm sharp (opsional)...${C_RESET}\n"
    if npm install --silent sharp >"$LOG_DIR/c4rd_sharp.log" 2>&1; then
        printf "  ${C_GRN}✔${C_RESET} ${C_WHT}sharp installed${C_RESET}\n"
    else
        printf "  ${C_YEL}⚠${C_RESET} ${C_WHT}sharp gagal (normal di Termux) — .stiker pakai ffmpeg${C_RESET}\n"
    fi
fi

echo
echo "  ${C_GRN}${C_BOLD}▸ DEPS READY${C_RESET}"
echo "  ${C_CYAN}  python  :${C_RESET} ${C_WHT}$(command -v python >/dev/null && python --version 2>&1 || echo 'missing')${C_RESET}"
echo "  ${C_CYAN}  node    :${C_RESET} ${C_WHT}$(command -v node >/dev/null && node --version || echo 'missing')${C_RESET}"
echo "  ${C_CYAN}  npm     :${C_RESET} ${C_WHT}$(command -v npm >/dev/null && npm --version || echo 'missing')${C_RESET}"
echo "  ${C_CYAN}  ffmpeg  :${C_RESET} ${C_WHT}$(command -v ffmpeg >/dev/null && echo 'yes' || echo 'no (stiker fallback cwebp)')${C_RESET}"
echo "  ${C_CYAN}  cwebp   :${C_RESET} ${C_WHT}$(command -v cwebp >/dev/null && echo 'yes' || echo 'no')${C_RESET}"
echo "  ${C_CYAN}  tinyproxy:${C_RESET} ${C_WHT}$(command -v tinyproxy >/dev/null && echo 'yes' || echo 'no')${C_RESET}"
echo "  ${C_CYAN}  cloudflared:${C_RESET} ${C_WHT}$(command -v cloudflared >/dev/null && echo 'yes' || echo 'no')${C_RESET}"
echo "  ${C_CYAN}  baileys :${C_RESET} ${C_WHT}$([ -d node_modules/@whiskeysockets/baileys ] && echo 'yes' || echo 'no')${C_RESET}"
echo "  ${C_CYAN}  sharp   :${C_RESET} ${C_WHT}$([ -d node_modules/sharp ] && echo 'yes' || echo 'no (fallback ffmpeg)')${C_RESET}"
echo

progress "Booting engine"
echo
echo "  ${C_GRN}${C_BOLD}▸ ENGINE READY${C_RESET}  ${C_CYAN}▸ LAUNCHING CYBER4RD 2027${C_RESET}"
echo
sleep 0.4

printf "\033[?25h"
trap - INT TERM EXIT
exec python scBan_Spam.py
