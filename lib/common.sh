#!/bin/bash
# Common helpers - Linux Janitor Swiss Knife

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

log() { echo -e "${BLUE}[$(date +%H:%M:%S)]${NC} $1"; }
success() { echo -e "${GREEN}✓${NC} $1"; }
warn() { echo -e "${YELLOW}!${NC} $1"; }

get_disk_usage() {
    df -h / | tail -1 | awk '{print $3 " used / " $2 " total (" $5 " full)"}'
}

get_bytes() {
    df / --output=used | tail -1 | tr -d ' '
}

human_bytes() {
    num=$1
    for unit in B K M G T; do
        if [ "$num" -lt 1024 ]; then
            echo "${num}${unit}"
            return
        fi
        num=$((num / 1024))
    done
    echo "${num}P"
}

run_cmd() {
    if $DRY_RUN; then
        echo "  [DRY] $*"
    else
        eval "$@" 2>/dev/null || true
    fi
}
