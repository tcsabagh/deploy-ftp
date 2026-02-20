#!/bin/bash

# Ez a script csak a módosított fájlokat tölti fel az FTP szerverre.
# Feltétel, hogy fent legyen az lftp csomag (sudo apt install lftp).
# 
# Hozd létre a .env fájlt ezzel a tartalommal:
# FTP_USER="felhasznalonev"
# FTP_PASS="nagyon_titkos_jelszo"
# FTP_HOST="szerver.hu"

# Változók betöltése a .env fájlból
if [ -f .env ]; then
    source .env
else
    echo "Hiba: A .env fájl nem található!"
    exit 1
fi

SOURCE="/mnt" # Mit töltünk fel?
TARGET="/www" # Hová?

lftp -u "$FTP_USER","$FTP_PASS" ftp://"$FTP_HOST" << EOF
set ftp:ssl-auth TLS
set ftp:ssl-force true
set ftp:ssl-allow true
set ftp:ssl-protect-list true
set ftp:ssl-protect-data true
set ftp:ssl-protect-fxp true
set ftp:passive-mode true
set net:timeout 10
set net:max-retries 3
mirror -R \
    --only-newer \
    --delete \
    --verbose \
    --parallel=3 \
    --exclude .git/ \
    --exclude .env \
    "$SOURCE" "$TARGET"
quit
EOF

echo "Szinkronizáció kész!"
