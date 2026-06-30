#!/bin/bash
#
# Linux Doctor
# The Linux Swiss Army Knife (focused)
#
# Does the essential maintenance so your system stays clean.
# Run it or let it run daily. It tells you what it will do and what it did.
#

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
LIB_DIR="$SCRIPT_DIR/../lib"
CONFIG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/linux-doctor"

for f in common.sh cleanup.sh; do
    [ -f "$LIB_DIR/$f" ] && source "$LIB_DIR/$f"
done

DRY_RUN=false
COMMAND="tuneup"

[ -f "$CONFIG_DIR/config" ] && source "$CONFIG_DIR/config"

usage() {
    cat << EOF
Linux Doctor - The Linux Swiss Army Knife

Usage: ./janitor.sh [command] [--dry-run]

Commands (the core ones):
  (no command)   Full tune-up / optimize now (default)
  analyze        Show biggest space users
  doctor         Quick health check + recommendations
  status         Current disk + journal status
  install        Set up automatic daily runs
  uninstall      Remove automatic runs

Options:
  --dry-run      Preview only, no changes

Examples:
  ./janitor.sh --dry-run
  ./janitor.sh
  ./janitor.sh doctor
  ./scripts/install.sh
EOF
}

show_what_it_does() {
    echo "What this does:"
    echo "  - Clean journal + old logs"
    echo "  - Prune user/system caches (pip, huggingface, chrome, etc.)"
    echo "  - Remove package leftovers (apt/dnf/pacman/snap/flatpak)"
    echo "  - Clean old kernels and temp files"
    echo "  - Optional dev caches (npm, cargo)"
    echo ""
    echo "It reports exactly what was cleaned and how much space was freed."
    echo "Safe by default. Use --dry-run to preview."
    echo ""
}

do_tuneup() {
    echo "Linux Doctor - Full Tune-Up"
    echo "Disk before: $(get_disk_usage)"
    echo ""
    show_what_it_does

    if $DRY_RUN; then
        echo "[DRY-RUN] No changes will be made."
        echo ""
    fi

    cleanup_journal
    cleanup_logs
    cleanup_caches
    cleanup_package_managers
    cleanup_old_kernels
    cleanup_temp
    cleanup_dev_tools

    echo ""
    echo "After: $(get_disk_usage)"
    end_cleanup 2>/dev/null || true

    echo ""
    echo "Done. Run daily with ./scripts/install.sh"
}

run_analyze() {
    echo "Biggest space users:"
    du -sh /* 2>/dev/null | sort -hr | head -10
    echo ""
    journalctl --disk-usage 2>/dev/null || true
}

run_doctor() {
    echo "Linux Doctor Doctor"
    echo "Disk: $(get_disk_usage)"
    echo ""
    echo "Journal: $(journalctl --disk-usage 2>/dev/null || echo 'N/A')"
    echo ""
    echo "Recommendations:"
    echo "  - Run ./janitor.sh for a full tune-up"
    echo "  - Use --dry-run first if you want to preview"
    echo "  - Run ./scripts/install.sh to make it automatic"
}

parse_args() {
    for arg in "$@"; do
        case "$arg" in
            --dry-run) DRY_RUN=true ;;
            analyze) COMMAND="analyze" ;;
            doctor) COMMAND="doctor" ;;
            status) COMMAND="status" ;;
            install) COMMAND="install" ;;
            uninstall) COMMAND="uninstall" ;;
            -h|--help) usage; exit 0 ;;
        esac
    done
}

main() {
    parse_args "$@"

    case "$COMMAND" in
        tuneup) do_tuneup ;;
        analyze) run_analyze ;;
        doctor) run_doctor ;;
        status)
            echo "Disk: $(get_disk_usage)"
            journalctl --disk-usage 2>/dev/null || true
            ;;
        install) exec "$SCRIPT_DIR/install.sh" ;;
        uninstall) exec "$SCRIPT_DIR/uninstall.sh" ;;
        *) do_tuneup ;;
    esac
}

main "$@"
