#!/bin/bash
# Uninstall Linux Doctor automatic maintenance

echo "Removing Linux Doctor scheduled tasks..."

# Remove systemd timer
sudo -S -p '' systemctl disable --now linux-doctor.timer 2>/dev/null || true
sudo -S -p '' rm -f /etc/systemd/system/linux-doctor.service /etc/systemd/system/linux-doctor.timer
sudo -S -p '' systemctl daemon-reload 2>/dev/null || true

# Remove journal limit (optional - user can keep it)
# sudo rm -f /etc/systemd/journald.conf.d/99-linux-doctor.conf
# sudo systemctl restart systemd-journald 2>/dev/null || true

# Remove cron entry if present
(crontab -l 2>/dev/null | grep -v linux-doctor) | crontab - 2>/dev/null || true

echo "Done. Linux Doctor automatic maintenance removed."
