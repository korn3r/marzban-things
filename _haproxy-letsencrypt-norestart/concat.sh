#!/bin/bash
set -euo pipefail

cat "${RENEWED_LINEAGE}/fullchain.pem" "${RENEWED_LINEAGE}/privkey.pem"  > "/opt/haproxy/certs/$(basename "$RENEWED_LINEAGE").pem"
