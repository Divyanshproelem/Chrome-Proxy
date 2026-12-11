#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
PROFILE_DIR="${REPO_ROOT}/.chrome-profile"
ENV_FILE="${SCRIPT_DIR}/chrome-proxy.env"
LOGO_SRC="${SCRIPT_DIR}/logo.png"
STARTPAGE_SRC="${SCRIPT_DIR}/startpage.html"

mkdir -p "${PROFILE_DIR}"

# Copy custom Chrome Proxy logo and start page into persistent /config mount
if [ -f "${LOGO_SRC}" ]; then
  cp -f "${LOGO_SRC}" "${PROFILE_DIR}/chrome-proxy-logo.png"
fi
if [ -f "${STARTPAGE_SRC}" ]; then
  cp -f "${STARTPAGE_SRC}" "${PROFILE_DIR}/startpage.html"
fi

# Remove any previous container instance cleanly
docker rm -f chrome >/dev/null 2>&1 || true

# Launch Chrome Proxy (Selkies + Chrome) with WebRTC, WebGL, 2GB SHM, fast DNS, and persistent profile
docker run -d \
  --name chrome \
  --restart unless-stopped \
  --shm-size=2gb \
  --ulimit nofile=65536:65536 \
  --dns=1.1.1.1 \
  --dns=8.8.8.8 \
  --security-opt seccomp=unconfined \
  --env-file "${ENV_FILE}" \
  -v "${PROFILE_DIR}:/config" \
  -p 3001:3000 \
  lscr.io/linuxserver/chrome:latest

echo "Chrome Proxy started on port 3001."

# Automatically make port 3001 public in GitHub Codespaces once forwarded
if [ -n "${CODESPACE_NAME:-}" ] && command -v gh >/dev/null 2>&1; then
  (
    for _ in $(seq 1 12); do
      if gh codespace ports visibility 3001:public -c "${CODESPACE_NAME}" >/dev/null 2>&1; then
        echo "Port 3001 visibility set to public."
        break
      fi
      sleep 3
    done
  ) &
fi
