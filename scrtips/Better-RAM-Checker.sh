#!/bin/bash

# 1. PRÜFUNG: Sind alle benötigten Programme installiert?
REQUIRED_CMDS=("awk" "grep" "df" "mktemp" "sort" "tail" "cat")
MISSING_CMDS=()

for cmd in "${REQUIRED_CMDS[@]}"; do
    if ! command -v "$cmd" &> /dev/null; then
        MISSING_CMDS+=("$cmd")
    fi
done

# Wenn Programme fehlen, Fehler ausgeben und abbrechen
if [ ${#MISSING_CMDS[@]} -ne 0 ]; then
    echo "Fehler: Folgende benötigte Programme fehlen auf deinem System:"
    for missing in "${MISSING_CMDS[@]}"; do
        echo "  - $missing"
    done
    echo "Bitte installiere die fehlenden Pakete über deinen Paketmanager."
    exit 1
fi

# 2. PRÜFUNG: Wird das Skript als root ausgeführt?
if [ "$EUID" -ne 0 ]; then
    echo "Fehler: Dieses Skript muss mit root-Rechten (sudo) ausgeführt werden!"
    exit 1
fi

echo "Berechne exakte RAM-Aufteilung mit Prozenten..."

# Temporäre Dateien für die Verarbeitung
TMP_RAW_FEST=$(mktemp)
TMP_FEST=$(mktemp)
TMP_VERF=$(mktemp)

# Gesamtdaten aus /proc/meminfo holen (in KiB)
TOTAL_RAM=$(awk '/^MemTotal:/ {print $2}' /proc/meminfo)
CACHED_RAM=$(awk '/^Cached:/ {print $2}' /proc/meminfo)
BUFFERS_RAM=$(awk '/^Buffers:/ {print $2}' /proc/meminfo)
FREE_RAM=$(awk '/^MemFree:/ {print $2}' /proc/meminfo)

# Prozesse analysieren und passgenau zusammenfassen
for pid in /proc/[0-9]*/; do
    if [ -f "${pid}smaps" ]; then
        proc_name=$(cat "${pid}comm" 2>/dev/null)
        [ -z "$proc_name" ] && continue
        
        # Gezielte Zusammenführung zu logischen Anwendungsblöcken
        case "$proc_name" in
            firefox|"Isolated Web Co"|"Web Content"|"Privileged Cont"|"WebExtensions"|"RDD Process"|"Socket Process"|"Utility Process")
                proc_name="Firefox (Gesamt)"
                ;;
            steam|"steamwebhelper"|"steam-runtime-l"|"srt-bwrap"|"srt-logger")
                proc_name="Steam (Gesamt)"
                ;;
            kitty|kitten)
                proc_name="Kitty Terminal (Gesamt)"
                ;;
        esac
        
        pss=$(awk '/^Pss:/ {sum+=$2} END {print sum}' "${pid}smaps" 2>/dev/null)
        if [ ! -z "$pss" ] && [ "$pss" -gt 0 ]; then
            echo -e "$proc_name\t$pss" >> "$TMP_RAW_FEST"
        fi
    fi
done

# Aggregieren nach den bereinigten Namen
awk -F'\t' '{arr[$1]+=$2} END {for (i in arr) print arr[i] "\tAnwendung: " i}' "$TMP_RAW_FEST" > "$TMP_FEST"

# Tmpfs / RAM-Disks erfassen
while read -r line; do
    size=$(echo "$line" | awk '{print $3}')
    mount=$(echo "$line" | awk '{print $6}')
    if [ "$size" -gt 0 ]; then
        echo -e "$size\tTmpfs-Mount: $mount" >> "$TMP_FEST"
    fi
done < <(df -k -t tmpfs 2>/dev/null | tail -n +2)

# Cache und Buffer als VERFÜGBAR listen
if [ "$CACHED_RAM" -gt 0 ]; then echo -e "$CACHED_RAM\tDateicache (Page-Cache)" >> "$TMP_VERF"; fi
if [ "$BUFFERS_RAM" -gt 0 ]; then echo -e "$BUFFERS_RAM\tDateipuffer (Buffers)" >> "$TMP_VERF"; fi

# Hilfsfunktion zur Formatierung der Listen und Zusammenfassung von "Sonstiges" (< 10 MiB)
print_category_list() {
    local file=$1
    sort -rn "$file" | while read -r size name; do
        if [ "$size" -lt 10240 ]; then
            continue
        fi
        
        # Prozentberechnung (Größe * 100 / Gesamt-RAM)
        local pct=$(( size * 100 / TOTAL_RAM ))
        
        if [ "$size" -gt 1048576 ]; then
            printf "  %-12s (%2d%%) | %s\n" "$((size / 1048576)).$(( (size * 10 / 1048576) % 10 )) GiB" "$pct" "$name"
        else
            printf "  %-12s (%2d%%) | %s\n" "$((size / 1024)) MiB" "$pct" "$name"
        fi
    done
    
    local sonst_total=$(awk -v limit=10240 '$1 < limit {sum+=$1} END {print sum+0}' "$file")
    if [ "$sonst_total" -gt 0 ]; then
        local sonst_pct=$(( sonst_total * 100 / TOTAL_RAM ))
        printf "  %-12s (%2d%%) | %s\n" "$((sonst_total / 1024)) MiB" "$sonst_pct" "Sonstiges (Alle Einträge < 10 MiB zusammengefasst)"
    fi
}

# Gesamtsummen für die Übersicht berechnen
SUM_FEST=$(awk '{sum+=$1} END {print sum+0}' "$TMP_FEST")
SUM_VERF=$(awk '{sum+=$1} END {print sum+0}' "$TMP_VERF")
SUM_BELEGT=$(( SUM_FEST + SUM_VERF ))
SUM_VERFUEGBAR=$(( SUM_VERF + FREE_RAM ))

to_gib() { echo "$(( $1 / 1048576 ))"; }
to_pct() { echo "$(( $1 * 100 / TOTAL_RAM ))"; }

# --- AUSGABE ---
echo -e "\n========================================================"
echo -e " I. KATEGORIE: FEST BELEGT (Echte Apps & Tmpfs)"
echo -e "========================================================"
print_category_list "$TMP_FEST"

echo -e "\n========================================================"
echo -e " II. KATEGORIE: VERFÜGBAR (Temporärer Cache)"
echo -e "========================================================"
print_category_list "$TMP_VERF"

echo -e "\n========================================================"
echo -e " III. MATHEMATISCHE GESAMTÜBERSICHT (Aktuelle wird sich hier verrechnet...)"
echo -e "========================================================"
printf " Gesamt Belegt      / Vorhanden : %2d GiB / %2d GiB (%3d%%)\n" "$(to_gib $SUM_BELEGT)" "$(to_gib $TOTAL_RAM)" "$(to_pct $SUM_BELEGT)"
printf " Gesamt fest Belegt / Vorhanden : %2d GiB / %2d GiB (%3d%%)\n" "$(to_gib $SUM_FEST)" "$(to_gib $TOTAL_RAM)" "$(to_pct $SUM_FEST)"
printf " Gesamt Verfügbar   / Vorhanden : %2d GiB / %2d GiB (%3d%%)\n" "$(to_gib $SUM_VERFUEGBAR)" "$(to_gib $TOTAL_RAM)" "$(to_pct $SUM_VERFUEGBAR)"
printf " Absolut Frei       / Vorhanden : %2d GiB / %2d GiB (%3d%%)\n" "$(to_gib $FREE_RAM)" "$(to_gib $TOTAL_RAM)" "$(to_pct $FREE_RAM)"
echo -e "========================================================"

# Temporäre Dateien löschen
rm -f "$TMP_RAW_FEST" "$TMP_FEST" "$TMP_VERF"

echo -e "\n========================================================"
echo -e "SCRIPT IST FERTIG"
echo -e "========================================================"
echo -e "Erstellt von ChatGPT, sehr zu meiner schande, aber ich brauchte es schnell und dringend!"
