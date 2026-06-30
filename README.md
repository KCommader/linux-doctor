# Linux Doctor

**The Linux Swiss Army Knife**

A focused, pure-Linux CLI tool that keeps your system clean and healthy.

It does the essential maintenance that actually matters (journal, logs, caches, packages, kernels, temp files) so your disk doesn't slowly fill up.

It tells you:
- What it can do (up front)
- What it actually did (with numbers: space freed + categories)

Run it manually for a full "tune-up", or let it run automatically every day.

Pure Linux. Safe by default (`--dry-run` everywhere). No bloat.

## The Commands (the ones that stay)

```bash
./scripts/janitor.sh                 # Full tune-up / optimize now (default)
./scripts/janitor.sh --dry-run       # Preview everything first
./scripts/janitor.sh analyze         # Show biggest space users
./scripts/janitor.sh doctor          # Quick health check + recommendations
./scripts/janitor.sh status          # Current disk + journal status

./scripts/install.sh                 # Set up automatic daily runs
./scripts/uninstall.sh               # Remove automatic runs
```

## Quick Start

```bash
cd linux-doctor
chmod +x scripts/*.sh

# See what a full tune-up would do
./scripts/janitor.sh --dry-run

# Run the actual optimization
./scripts/janitor.sh

# Check what's using space
./scripts/janitor.sh analyze

# Health check
./scripts/janitor.sh doctor

# Make it run automatically every day
./scripts/install.sh
```

## What It Cleans (focused set)

- Journal + old syslog
- User & system caches (pip, huggingface, chrome, thumbnails, tracker, etc.)
- Package manager leftovers (apt/dnf/pacman + snap/flatpak)
- Old kernels
- Temp files
- Optional: dev caches (npm, cargo, Docker)

## Configuration

Copy `config/example.conf` → `~/.config/linux-doctor/config` (or leave as default).

You can turn individual cleanups on/off.

## Philosophy

We only keep the things that repeatedly cause real pain on normal Linux desktops.

No kitchen sink. Everything earns its place by solving the problems we actually hit.

Safe, boring, effective.

## Installation

```bash
./scripts/install.sh     # sets daily run + safe journal limits
./scripts/uninstall.sh   # removes automation
```

That's it.
