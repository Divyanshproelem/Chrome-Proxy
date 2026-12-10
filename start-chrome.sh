#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
PROFILE_DIR="${REPO_ROOT}/.chrome-profile"
ENV_FILE="${SCRIPT_DIR}/chrome-proxy.env"
LOGO_SRC="${SCRIPT_DIR}/logo.png"

mkdir -p "${PROFILE_DIR}"

# Copy custom Chrome Proxy logo into persistent /config mount
if [ -f "${LOGO_SRC}" ]; then
  cp -f "${LOGO_SRC}" "${PROFILE_DIR}/chrome-proxy-logo.png"
fi

# Remove any previous container instance cleanly
docker rm -f chrome >/dev/null 2>&1 || true

# Launch Chrome Proxy (Selkies + Chrome) with WebGL, 2GB SHM, high-quality A/V, and persistent profile
docker run -d \
  --name chrome \
  --restart unless-stopped \
  --shm-size=2gb \
  --security-opt seccomp=unconfined \
  --env-file "${ENV_FILE}" \
  -v "${PROFILE_DIR}:/config" \
  -p 3001:3000 \
  lscr.io/linuxserver/chrome:latest

echo "Chrome Proxy started on port 3001."
