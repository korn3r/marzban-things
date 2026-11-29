#!/bin/bash
set -euo pipefail

SOCKET="/opt/haproxy/admin/admin.sock"

declare -A CERTS=(
    ["@crt1/crt1"]="/opt/haproxy/certs/server1.com.pem"
    ["@crt2/crt2"]="/opt/haproxy/certs/server2.com.pem"
)

for CERT_ID in "${!CERTS[@]}"; do
    CERT_FILE="${CERTS[$CERT_ID]}"

    if [ ! -s "$CERT_FILE" ]; then
        echo "ОШИБКА: файл не существует или пуст: $CERT_FILE" >&2
        exit 1
    fi

    echo "Обновление $CERT_ID из $CERT_FILE ..."

    {
        printf 'set ssl cert %s <<\n' "$CERT_ID"
        grep -v '^$' "$CERT_FILE"
        printf '\n\n'
    } | socat stdio "UNIX-CONNECT:${SOCKET}"

    echo "commit ssl cert $CERT_ID" | socat stdio "UNIX-CONNECT:${SOCKET}"
done

echo "Готово: все сертификаты обновлены."
