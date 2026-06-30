#!/bin/bash
# Install Linux Doctor automatic maintenance

set -e

JANITOR_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
JANITOR_SCRIPT="$JANITOR_DIR/janitor.sh"

echo "=== Installing Linux Doctor automatic maintenance ==="
echo ""

# Journal limits (prevents the giant log problem)
if command -v journalctl >/dev/null 2>&1; then
    sudo -S -p '' mkdir -p /etc/systemd/journald.conf.d
    sudo -S -p '' tee /etc/systemd/journald.conf.d/99-linux-doctor.conf > /dev/null << 'JCONF'
[Journal]
SystemMaxUse=2G
SystemKeepFree=4G
SystemMaxFileSize=500M
SystemMaxFiles=10
MaxRetentionSec=1month
JCONF
    sudo -S -p '' systemctl restart systemd-journald 2>/dev/null || true
    echo "✓ Journal limits set (stops runaway logs forever)"
fi

# Prefer systemd timer
if command -v systemctl >/dev/null 2>&1; then
    sudo -S -p '' tee /etc/systemd/system/linux-doctor.service > /dev/null << EOF
[Unit]
Description=Linux Doctor - Daily System Tune-Up
After=network.target

[Service]
Type=oneshot
ExecStart=$JANITOR_SCRIPT
User=$USER
EOF

    sudo -S -p '' tee /etc/systemd/system/linux-doctor.timer > /dev/null << EOF
[Unit]
Description=Run Linux Doctor daily (automatic maintenance)

[Timer]
OnCalendar=daily
Persistent=true
RandomizedDelaySec=2h

[Install]
WantedBy=timers.target
EOF

    sudo -S -p '' systemctl daemon-reload
    sudo -S -p '' systemctl enable --now linux-doctor.timer 2>/dev/null || true
    echo "✓ Automatic daily tune-up installed (systemd timer)"
else
    (crontab -l 2>/dev/null | grep -v linux-doctor; echo "0 3 * * * $JANITOR_SCRIPT >> ~/.local/share/linux-doctor.log 2>&1") | crontab -
    echo "✓ Automatic daily tune-up installed (cron)"
fi

echo ""
echo "Installation complete."
echo "Linux Doctor will now run automatically every day."
echo ""
echo "Manual commands:"
echo "  $JANITOR_SCRIPT                 # Full tune-up now"
echo "  $JANITOR_SCRIPT --dry-run       # Preview"
echo "  $JANITOR_SCRIPT doctor          # Health check"
