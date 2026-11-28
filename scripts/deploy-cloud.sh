#!/usr/bin/env bash
# ==============================================================================
# Script de Despliegue en la Nube (GitHub Codespaces - 100% Gratuito)
# ==============================================================================
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"

echo "============================================================"
echo " [UNIR DevOps] Despliegue en GitHub Codespaces (Puppet)"
echo "============================================================"

cd "${ROOT_DIR}"

SUDO=""
if [ "$(id -u)" -ne 0 ]; then
  if command -v sudo >/dev/null 2>&1; then
    SUDO="sudo"
  else
    echo "❌ Error: Este script requiere permisos de superusuario (root o sudo)."
    exit 1
  fi
fi

# 1. Instalar Puppet y herramientas si no existen
if ! command -v puppet >/dev/null 2>&1; then
  echo "📦 Instalando Puppet standalone y dependencias básicas..."
  $SUDO apt-get update -qq
  $SUDO DEBIAN_FRONTEND=noninteractive apt-get install -y -qq puppet curl tar gzip
fi

echo "✅ Puppet versión: $(puppet --version)"

# 2. Aplicar manifiesto de Puppet
echo "🚀 Aplicando manifiesto 'puppet/manifests/site.pp'..."
$SUDO puppet apply --verbose puppet/manifests/site.pp

# 2.1 Aplicar diseño de portada corporativa personalizada
if [ -f "${SCRIPT_DIR}/customize-portal.sh" ]; then
  $SUDO bash "${SCRIPT_DIR}/customize-portal.sh" "/var/www/html"
fi

echo ""
echo "🎉 ¡Despliegue con Puppet completado exitosamente!"
echo ""

# 3. Detectar puerto y verificar
TEST_URL="http://localhost"
if [ -f "${SCRIPT_DIR}/test-rubric.sh" ]; then
  echo "🔍 Ejecutando verificación de la rúbrica oficial..."
  bash "${SCRIPT_DIR}/test-rubric.sh" "${TEST_URL}"
fi
