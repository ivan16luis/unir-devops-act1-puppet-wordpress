#!/usr/bin/env bash
# ==============================================================================
# Script de Despliegue Local con Vagrant + Puppet (Entorno Oficial UNIR)
# ==============================================================================
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"

echo "============================================================"
echo " [UNIR DevOps] Despliegue Local: WordPress + Puppet"
echo "============================================================"

cd "${ROOT_DIR}"

# 1. Comprobación de herramientas necesarias
if ! command -v vagrant >/dev/null 2>&1; then
  echo "❌ Error: 'vagrant' no está instalado o no se encuentra en el PATH."
  echo "👉 Para instalarlo en macOS: brew install --cask vagrant virtualbox"
  echo "👉 En Linux (Ubuntu): sudo apt-get install vagrant virtualbox"
  exit 1
fi

echo "✅ Vagrant detectado: $(vagrant --version)"

# 2. Levantar la máquina virtual y aprovisionar con Puppet
echo "🚀 Levantando máquina virtual y ejecutando aprovisionamiento con Puppet..."
vagrant up --provision

echo ""
echo "🎉 ¡Aprovisionamiento completado con éxito!"
echo "🌐 URL Local: http://localhost:8080"
echo "🌐 IP Privada VM: http://192.168.56.10"
echo ""

# 3. Ejecutar test automático de la rúbrica
echo "🔍 Ejecutando verificación de la rúbrica oficial..."
if [ -f "${SCRIPT_DIR}/test-rubric.sh" ]; then
  bash "${SCRIPT_DIR}/test-rubric.sh" "http://localhost:8080"
fi
