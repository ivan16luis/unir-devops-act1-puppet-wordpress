#!/usr/bin/env bash
# ==============================================================================
# Script de Despliegue Local con Vagrant + Puppet (Entorno Oficial)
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
echo "🌐 URL Principal (Host): http://localhost:8080"

# Obtener dinámicamente las IPs asignadas a la máquina virtual
VM_IPS=$(vagrant ssh -c "hostname -I" 2>/dev/null | tr -d '\r' || echo "")
if [ -n "${VM_IPS}" ]; then
  DHCP_IP=$(echo "${VM_IPS}" | awk '{print $2}')
  if [ -n "${DHCP_IP}" ]; then
    echo "🌐 IP Dinámica Asignada por VirtualBox (DHCP): http://${DHCP_IP}"
  fi
fi
echo ""

# 3. Ejecutar test automático de la rúbrica
echo "🔍 Ejecutando verificación de la rúbrica oficial..."
if [ -f "${SCRIPT_DIR}/test-rubric.sh" ]; then
  bash "${SCRIPT_DIR}/test-rubric.sh" "http://localhost:8080"
fi
