if [ "$EUID" -ne 0 ]; then
    echo "Fehler: Dieses Skript muss als root (z. B. mit sudo) ausgeführt werden." >&2
    exit 1
fi
tmp=$(mktemp -d)
pacman -Qlq | sort -u > "$tmp/installed"
find /etc /usr /opt /var -path /var/lib/pacman -prune -o -type f -print | sort -u > "$tmp/fs"
comm -23 "$tmp/fs" "$tmp/installed"
rm -rf "$tmp"
