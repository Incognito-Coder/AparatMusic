#!/bin/bash

# =========================
# Input
# =========================
if [ -z "$1" ]; then
  echo "Usage: $0 <phone_number> [otp] [--force]"
  exit 1
fi

PHONE_NUMBER="$1"
OTP="$2"
FORCE="$3"

BASE_DIR="./sessions/$PHONE_NUMBER"
COOKIE_JAR="$BASE_DIR/cookies.txt"
VERIFY_FILE="$BASE_DIR/session.json"

LOGIN_URL="https://aparatmusic.com/api/v1/login"
VERIFY_URL="https://aparatmusic.com/api/v1/verify-otp"

mkdir -p "$BASE_DIR"

# =========================
# Check existing session
# =========================
if [ -f "$VERIFY_FILE" ] && [ "$FORCE" != "--force" ]; then
  echo "[✓] Session already exists for $PHONE_NUMBER"
  echo "[+] Loaded session from $VERIFY_FILE"

  if command -v jq &> /dev/null; then
    jq . "$VERIFY_FILE"
  else
    cat "$VERIFY_FILE"
  fi

  exit 0
fi

# =========================
# Step 1: Request OTP
# =========================
echo "[*] Sending OTP to $PHONE_NUMBER..."

login_response=$(curl -s "$LOGIN_URL" \
  -c "$COOKIE_JAR" \
  -b "$COOKIE_JAR" \
  -H "accept: application/json" \
  -H "content-type: application/json" \
  -H "x-web-version: 1.0.3" \
  --data-raw "{\"phone_number\":\"$PHONE_NUMBER\"}"
)

echo "$login_response" > "$BASE_DIR/login.json"
echo "[+] Login response saved"

# =========================
# Step 2: Get OTP
# =========================
if [ -z "$OTP" ]; then
  read -p "[?] Enter OTP: " OTP
fi

# =========================
# Step 3: Verify OTP
# =========================
echo "[*] Verifying OTP..."

verify_response=$(curl -s "$VERIFY_URL" \
  -c "$COOKIE_JAR" \
  -b "$COOKIE_JAR" \
  -H "accept: application/json" \
  -H "content-type: application/json" \
  -H "x-web-version: 1.0.3" \
  --data-raw "{\"phone_number\":\"$PHONE_NUMBER\",\"otp\":\"$OTP\"}"
)

echo "$verify_response" > "$VERIFY_FILE"

echo "[✓] Session saved to $VERIFY_FILE"

# Pretty print
if command -v jq &> /dev/null; then
  jq . "$VERIFY_FILE"
fi