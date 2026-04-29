#!/bin/bash

# =========================
# Input
# =========================
if [ -z "$1" ] || [ -z "$2" ]; then
  echo "Usage: $0 <phone_number> <track_id_or_url>"
  exit 1
fi

PHONE_NUMBER="$1"
INPUT="$2"

BASE_DIR="./sessions/$PHONE_NUMBER"
COOKIE_JAR="$BASE_DIR/cookies.txt"
SESSION_FILE="$BASE_DIR/session.json"
DOWNLOAD_DIR="./downloads"

mkdir -p "$DOWNLOAD_DIR"

# =========================
# Extract Track ID (POSIX-safe)
# =========================
if [[ "$INPUT" == http* ]]; then
  # Try query param first (artist/player URLs)
  TRACK_ID=$(echo "$INPUT" | awk -F'playing_track_id=' '{print $2}' | awk -F'&' '{print $1}')

  # fallback: last 6 chars
  if [ -z "$TRACK_ID" ]; then
    TRACK_ID=$(echo "$INPUT" | awk -F/ '{print $NF}' | cut -c1-6)
  fi
else
  TRACK_ID="$INPUT"
fi

if [ -z "$TRACK_ID" ]; then
  echo "[!] Could not extract track ID from input"
  exit 1
fi

echo "[*] Using Track ID: $TRACK_ID"

API_URL="https://aparatmusic.com/api/v1/tracks/$TRACK_ID"

# =========================
# Check session
# =========================
if [ ! -f "$SESSION_FILE" ]; then
  echo "[!] No session found. Run auth.sh first."
  exit 1
fi

# =========================
# Check jq
# =========================
if ! command -v jq &> /dev/null; then
  echo "[!] jq is required"
  exit 1
fi

# =========================
# Extract token
# =========================
TOKEN=$(jq -r '.token // .access_token // empty' "$SESSION_FILE")

if [ -z "$TOKEN" ]; then
  echo "[!] Token not found in session.json"
  exit 1
fi

# =========================
# Fetch track info
# =========================
echo "[*] Fetching track info..."

response=$(curl -s "$API_URL" \
  -b "$COOKIE_JAR" \
  -H "accept: application/json" \
  -H "authorization: Bearer $TOKEN" \
  -H "x-web-version: 1.0.3"
)

DOWNLOAD_URL=$(echo "$response" | jq -r '.url')
TITLE=$(echo "$response" | jq -r '.title')
ARTIST=$(echo "$response" | jq -r '.artists[0].name')

# =========================
# Validate response
# =========================
if [ "$DOWNLOAD_URL" == "null" ] || [ -z "$DOWNLOAD_URL" ]; then
  echo "[!] Failed to get download URL"
  exit 1
fi

# =========================
# Clean filename
# =========================
SAFE_TITLE=$(echo "$TITLE" | tr '/\\:*?"<>|' '-' | tr -d '\n')
SAFE_ARTIST=$(echo "$ARTIST" | tr '/\\:*?"<>|' '-' | tr -d '\n')

FILENAME="$SAFE_ARTIST - $SAFE_TITLE.mp3"
OUTPUT_PATH="$DOWNLOAD_DIR/$FILENAME"

# =========================
# Skip if exists
# =========================
if [ -f "$OUTPUT_PATH" ]; then
  echo "[✓] Already downloaded: $FILENAME"
  exit 0
fi

# =========================
# Download with fast progress
# =========================
echo "[*] Downloading: $FILENAME"

# If 'pv' is installed, use it for clean progress bar
if command -v pv &> /dev/null; then
  TOTAL_SIZE=$(curl -sI "$DOWNLOAD_URL" | awk '/content-length/ {print $2}' | tr -d '\r')
  curl -sL "$DOWNLOAD_URL" | pv -s "$TOTAL_SIZE" > "$OUTPUT_PATH"
else
  # fallback to curl progress bar
  curl -# -L "$DOWNLOAD_URL" -o "$OUTPUT_PATH"
fi

# =========================
# Done
# =========================
echo "[✓] Saved: $OUTPUT_PATH"