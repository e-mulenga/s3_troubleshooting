#!/bin/bash
# ═══════════════════════════════════════════════════════════════
# generate_presigned_url.sh
# Called by Terraform's `data "external"` block.
# Reads a JSON query object from stdin, returns JSON on stdout.
# ═══════════════════════════════════════════════════════════════
set -euo pipefail

eval "$(jq -r '@sh "BUCKET=\(.bucket) KEY=\(.key) EXPIRES=\(.expires_in) REGION=\(.region)"')"

URL=$(aws s3 presign "s3://${BUCKET}/${KEY}" \
  --expires-in "${EXPIRES}" \
  --region "${REGION}")

jq -n --arg url "$URL" '{"url": $url}'
