#!/usr/bin/env bash
# What this install keeps that isn't in Git: printers.toml, settings.json and
# the uploaded pictures. install.sh copies this to /etc/backup.d/labelpi.
#
# It is for a nightly backup that runs every script in /etc/backup.d with
# BACKUP_OUT_DIR set to an empty folder and keeps what they put there. With no
# such backup on the Pi, nothing runs it and it does no harm.
#
#   sudo /etc/backup.d/labelpi --restore <folder>   puts a saved copy back
#
# The enabled service this speaks for, so that backup can name any it misses:
# covers: labelpi.service
set -euo pipefail

DIR="@DIR@"

if [ "${1:-}" = "--restore" ]; then
    from=${2:-}
    if [ "$(id -u)" -ne 0 ] || [ ! -s "$from/labelpi-config.tar.gz" ]; then
        echo "usage: sudo $0 --restore <folder holding labelpi-config.tar.gz>" >&2
        exit 2
    fi
    systemctl stop labelpi
    # Whoever owns the checkout owns the files, whatever user saved them.
    tar -xzf "$from/labelpi-config.tar.gz" -C "$DIR" --no-same-owner
    chown -R --reference="$DIR" "$DIR/config"
    systemctl start labelpi
    exit 0
fi

if [ ! -d "${BACKUP_OUT_DIR:-}" ]; then
    echo "labelpi: BACKUP_OUT_DIR isn't set; a nightly backup runs this" >&2
    exit 2
fi
umask 077
# The whole folder, so a file added to it later is saved too. The app writes
# settings.json whole and swaps it in, so it's safe to copy while it runs.
test -s "$DIR/config/printers.toml"
tar -czf "$BACKUP_OUT_DIR/labelpi-config.tar.gz" -C "$DIR" config
