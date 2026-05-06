#!/usr/bin/env bash
set -euo pipefail

PROFILE="${AWS_PROFILE:-${1:-ultrahope-admin}}"
REGION="${AWS_REGION:-ap-northeast-1}"
MODEL="${BEDROCK_MANTLE_MODEL:-openai.gpt-oss-120b}"
ENDPOINT="https://bedrock-mantle.${REGION}.api.aws/v1/responses"

body_file="$(mktemp)"
headers_file="$(mktemp)"
response_file="$(mktemp)"
cleanup() {
  rm -f "$body_file" "$headers_file" "$response_file"
}
trap cleanup EXIT

cat > "$body_file" <<JSON
{
  "model": "${MODEL}",
  "input": [
    {
      "role": "user",
      "content": "Reply with exactly: mantle direct test"
    }
  ],
  "max_output_tokens": 32
}
JSON

eval "$(aws configure export-credentials --profile "$PROFILE" --format env)"

curl \
  --silent \
  --show-error \
  --location \
  --request POST "$ENDPOINT" \
  --aws-sigv4 "aws:amz:${REGION}:bedrock-mantle" \
  --user "${AWS_ACCESS_KEY_ID}:${AWS_SECRET_ACCESS_KEY}" \
  --header "x-amz-security-token: ${AWS_SESSION_TOKEN}" \
  --header "content-type: application/json" \
  --dump-header "$headers_file" \
  --output "$response_file" \
  --write-out "HTTP_STATUS=%{http_code}\n" \
  --data @"$body_file"

request_id="$(awk 'BEGIN{IGNORECASE=1} /^x-amzn-requestid:/ {print $2}' "$headers_file" | tr -d '\r' | tail -n 1)"
date_header="$(awk 'BEGIN{IGNORECASE=1} /^date:/ {sub(/^[^:]+: /, ""); print}' "$headers_file" | tr -d '\r' | tail -n 1)"

printf 'REQUEST_ID=%s\n' "${request_id:-unknown}"
printf 'DATE=%s\n' "${date_header:-unknown}"
printf 'RESPONSE_BODY=\n'
cat "$response_file"
printf '\n'
