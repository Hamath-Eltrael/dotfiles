#!/bin/bash

# echo -e "Zeigt alle Ramdisks, auch die standard vom System. Zusätzlich werden das manuell in der größe festgelegte \"/tmp\" als auch die komplett manuell angelegten \"/home/hamath/tmp/\" und \"/home/hamath/.cache/\" angezeigt.\n\nFür eine komplette Übersicht des Systems mit den Harddisks einfach \"df -h\" ausführen.\n"
# df -h | grep -E 'tmpfs|/tmp|\.cache|Dateisystem'
echo -e "Es wird das manuell in der größe festgelegte \"/tmp\" als auch die komplett manuell angelegten \"/home/hamath/tmp/\" und \"/home/hamath/.cache/\" angezeigt.\n\nFür eine komplette Übersicht des Systems mit den Harddisks einfach \"df -h\" ausführen.\n"
df -h | grep -E '/tmp|\.cache|Dateisystem'
echo -e "\nDenk dran, dass aus \"/home/hamath/.local/share/persisten_caches/\" nach dem einhängen in den \"/home/hamath/.cache/\" gelinkt werden, dies muss manuell im Systemd Service eingetragen werden!\n\nHier gibt es auch glatt noch die Infos zum SWAP:\n"
swapon --show
echo -e "\nzram ist komprimierter RAM"
