#!/usr/bin/env bash
# ==============================================================================
# Script para Exponer el Despliegue Local a Internet (Cloudflare Quick Tunnel)
# Genera una URL HTTPS pública temporal sin abrir puertos en el router.
# ==============================================================================
set -euo pipefail

LOCAL_PORT="${1:-8080}"
BIN_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CLOUDFLARED="${BIN_DIR}/cloudflared"

echo "============================================================"
echo " Exponiendo WordPress local (puerto ${LOCAL_PORT}) a Internet"
echo "============================================================"

# Descargar cloudflared si no está disponible
if ! command -v cloudflared >/dev/null 2>&1 && [ ! -f "${CLOUDFLARED}" ]; then
  echo "📥 Descargando binario ligero de Cloudflare Tunnel..."
  OS="$(uname -s | tr '[:upper:]' '[:lower:]')"
  ARCH="$(uname -m)"

  case "${ARCH}" in
    x86_64) ARCH_URL="amd64" ;;
    aarch64|arm64) ARCH_URL="arm64" ;;
    *) echo "Arquitectura no soportada automáticamente: ${ARCH}"; exit 1 ;;
  esac

  if [ "${OS}" = "darwin" ]; then
    curl -fsSL "https://github.com/cloudflare/cloudflared/releases/latest/download/cloudflared-darwin-${ARCH_URL}.tgz" | tar -xz -C "${BIN_DIR}"
  else
    curl -fsSL -o "${CLOUDFLARED}" "https://github.com/cloudflare/cloudflared/releases/latest/download/cloudflared-linux-${ARCH_URL}"
    chmod +x "${CLOUDFLARED}"
  fi
fi

CMD="cloudflared"
if [ -f "${CLOUDFLARED}" ]; then
  CMD="${CLOUDFLARED}"
fi

echo "🚀 Iniciando túnel seguro hacia http://localhost:${LOCAL_PORT}..."
echo "👉 La URL pública HTTPS aparecerá a continuación en unos segundos:"
echo "------------------------------------------------------------"

exec "${CMD}" tunnel --url "http://localhost:${LOCAL_PORT}"
