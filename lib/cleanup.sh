#!/bin/bash
# Cleanup modules — Glary/TuneUp style

source "$(dirname "${BASH_SOURCE[0]}")/common.sh"

declare -gA SPACE_FREED=()
declare -g FREED_TOTAL=0

record_freed() {
    local name="$1" before="$2"
    local after=$(get_bytes)
    local diff=$((before - after))
    if [ "$diff" -gt 0 ]; then
        SPACE_FREED["$name"]=$diff
        FREED_TOTAL=$((FREED_TOTAL + diff))
    fi
}

start_cleanup() {
    echo ""
    echo "Before: $(get_disk_usage)"
    FREED_TOTAL=0
    declare -gA SPACE_FREED=()
}

end_cleanup() {
    echo ""
    echo "After:  $(get_disk_usage)"
    if [ "$FREED_TOTAL" -gt 0 ]; then
        success "Total space freed this tune-up: $(human_bytes "$FREED_TOTAL")"
        echo ""
        echo "Breakdown:"
        for name in "${!SPACE_FREED[@]}"; do
            printf "  %-20s %s\n" "$name:" "$(human_bytes "${SPACE_FREED[$name]}")"
        done
    else
        echo "No big space changes this time (system was already pretty clean)."
    fi
}

cleanup_journal() {
    [ "${CLEAN_JOURNAL:-true}" != "true" ] && return
    local before=$(get_bytes)
    log "Vacuuming systemd journal..."
    run_cmd "journalctl --vacuum-time=${JOURNAL_RETENTION_DAYS:-14}d --vacuum-size=${JOURNAL_MAX_SIZE:-1G}"
    record_freed "journal" "$before"
    success "Journal cleaned"
}

cleanup_logs() {
    [ "${CLEAN_LOGS:-true}" != "true" ] && return
    local before=$(get_bytes)
    log "Running logrotate + removing old rotated logs..."
    for conf in /etc/logrotate.d/rsyslog /etc/logrotate.d/syslog /etc/logrotate.conf; do
        [ -f "$conf" ] && run_cmd "logrotate -f $conf" && break
    done
    run_cmd "sudo find /var/log -name '*.gz' -mtime +30 -delete"
    run_cmd "sudo find /var/log -name '*.[0-9]' -mtime +30 -delete"
    record_freed "old_logs" "$before"
    success "Old logs cleaned"
}

cleanup_caches() {
    [ "${CLEAN_CACHES:-true}" != "true" ] && return
    local before=$(get_bytes)
    log "Pruning user caches (pip, huggingface, chrome, thumbnails, tracker)..."
    run_cmd "rm -rf ~/.cache/pip ~/.cache/tracker3 ~/.cache/thumbnails/*"
    run_cmd "rm -rf ~/.cache/google-chrome/Cache* ~/.cache/google-chrome/Code\\ Cache*"
    if [ -d ~/.cache/huggingface ]; then
        run_cmd "find ~/.cache/huggingface -type f -mtime +${HUGGINGFACE_MAX_AGE_DAYS:-45} -delete"
    fi
    record_freed "user_caches" "$before"
    success "User caches pruned"
}

cleanup_package_managers() {
    [ "${CLEAN_PACKAGE_MANAGERS:-true}" != "true" ] && return
    local before=$(get_bytes)
    log "Cleaning package managers (apt/dnf/pacman + snap + flatpak)..."
    if command -v apt >/dev/null 2>&1; then
        run_cmd "sudo apt clean && sudo apt autoremove -y"
    elif command -v dnf >/dev/null 2>&1; then
        run_cmd "sudo dnf clean all"
    elif command -v pacman >/dev/null 2>&1; then
        run_cmd "sudo pacman -Sc --noconfirm"
    fi
    if command -v snap >/dev/null 2>&1; then
        run_cmd "snap list --all | awk '/disabled/{print \$1, \$3}' | while read s r; do sudo snap remove \"\$s\" --revision=\"\$r\"; done"
    fi
    if command -v flatpak >/dev/null 2>&1; then
        run_cmd "flatpak uninstall --unused -y"
    fi
    record_freed "pkg_managers" "$before"
    success "Package managers cleaned"
}

cleanup_dev_tools() {
    [ "${CLEAN_DEV_TOOLS:-false}" != "true" ] && return
    local before=$(get_bytes)
    log "Cleaning dev tool caches (npm, cargo, optional Docker)..."
    run_cmd "npm cache clean --force 2>/dev/null || true"
    run_cmd "cargo cache --autoclean 2>/dev/null || true"
    if [ "${CLEAN_DOCKER:-false}" = "true" ] && command -v docker >/dev/null 2>&1; then
        run_cmd "docker system prune -f --volumes 2>/dev/null || true"
    fi
    record_freed "dev_caches" "$before"
    success "Dev caches cleaned"
}

cleanup_temp() {
    [ "${CLEAN_TEMP:-true}" != "true" ] && return
    local before=$(get_bytes)
    log "Removing old temporary files..."
    run_cmd "sudo find /tmp -type f -mtime +7 -delete"
    run_cmd "sudo find /var/tmp -type f -mtime +7 -delete"
    record_freed "temp_files" "$before"
    success "Old temp files removed"
}

cleanup_old_kernels() {
    [ "${CLEAN_OLD_KERNELS:-true}" != "true" ] && return
    if ! command -v apt >/dev/null 2>&1; then return; fi
    local before=$(get_bytes)
    log "Removing old kernels..."
    run_cmd "sudo apt autoremove --purge -y"
    record_freed "old_kernels" "$before"
    success "Old kernels cleaned (if any)"
}
