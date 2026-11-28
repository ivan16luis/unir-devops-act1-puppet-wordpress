#!/usr/bin/env bash
# ==============================================================================
# Script de Validación Automática según la Rúbrica de la UNIR
# ==============================================================================
set -euo pipefail

TARGET_URL="${1:-http://localhost:8080}"

echo "============================================================"
echo " Evaluador Automático de Rúbrica - UNIR DevOps Actividad 1"
echo " Evaluando URL objetivo: ${TARGET_URL}"
echo "============================================================"

SCORE=0
MAX_SCORE=10

# Esperar a que el servicio esté disponible (hasta 15 reintentos)
echo -n "⏳ Conectando con el servidor..."
for i in {1..15}; do
  if curl -s -f -o /dev/null "${TARGET_URL}" 2>/dev/null; then
    echo " ¡Conexión establecida!"
    break
  fi
  echo -n "."
  sleep 2
done

# Obtener respuesta HTTP y volcar contenido a un archivo temporal
HTTP_STATUS=$(curl -s -o /dev/null -w "%{http_code}" "${TARGET_URL}" || echo "000")

TMP_HTML=$(mktemp /tmp/wp_test_XXXXXX.html)
trap 'rm -f "${TMP_HTML}"' EXIT
curl -sL "${TARGET_URL}" -o "${TMP_HTML}" 2>/dev/null || true

echo ""
echo "------------------------------------------------------------"
echo " Comprobación de Criterios Oficiales de Evaluación"
echo "------------------------------------------------------------"

# ------------------------------------------------------------------------------
# Criterio 1: Servidor Web Apache instalado y operativo (5 puntos / 50%)
# ------------------------------------------------------------------------------
echo -n "[Criterio 1 - 50%] Servidor Web Apache operativo: "
if [ "${HTTP_STATUS}" -eq 200 ] || [ "${HTTP_STATUS}" -eq 301 ] || [ "${HTTP_STATUS}" -eq 302 ]; then
  echo "✅ SUPERADO (+5.0 pts)"
  echo "   -> Código HTTP recibido: ${HTTP_STATUS}"
  SCORE=$((SCORE + 5))
else
  echo "❌ NO SUPERADO (Código HTTP: ${HTTP_STATUS})"
fi

# ------------------------------------------------------------------------------
# Criterio 2: Aplicación WordPress instalada y respondiendo (3 puntos / 30%)
# ------------------------------------------------------------------------------
echo -n "[Criterio 2 - 30%] WordPress instalado y respondiendo: "
if grep -qiE "wp-content|wp-includes|wordpress" "${TMP_HTML}"; then
  echo "✅ SUPERADO (+3.0 pts)"
  echo "   -> Estructura y assets del CMS WordPress identificados en el DOM."
  SCORE=$((SCORE + 3))
else
  echo "❌ NO SUPERADO (No se identificaron firmas de WordPress en la respuesta)"
fi

# ------------------------------------------------------------------------------
# Criterio 3: WordPress completamente configurado mostrando el primer blog (2 puntos / 20%)
# ------------------------------------------------------------------------------
echo -n "[Criterio 3 - 20%] WordPress autoconfigurado (Primer blog activo): "
IS_NOT_INSTALLER=false
HAS_BLOG_CONTENT=false

# Verificar que NO nos manda a la pantalla de instalación
if ! grep -qi "wp-admin/install.php" "${TMP_HTML}"; then
  IS_NOT_INSTALLER=true
fi

# Verificar presencia del título o post inicial
if grep -qiE "FinTech Solutions|Primer Blog|TechOps Solutions|Hello world" "${TMP_HTML}"; then
  HAS_BLOG_CONTENT=true
fi

if [ "${IS_NOT_INSTALLER}" = true ] && [ "${HAS_BLOG_CONTENT}" = true ]; then
  echo "✅ SUPERADO (+2.0 pts)"
  echo "   -> El sitio ya está desplegado con su primer post publicado y activo."
  SCORE=$((SCORE + 2))
else
  echo "❌ NO SUPERADO"
  if [ "${IS_NOT_INSTALLER}" = false ]; then
    echo "   -> Advertencia: El servidor aún muestra la pantalla de bienvenida / wp-admin/install.php"
  fi
fi

echo "------------------------------------------------------------"
echo " RESUMEN DE CALIFICACIÓN ESTIMADA"
echo "------------------------------------------------------------"
echo " Puntuación Final: ${SCORE} / ${MAX_SCORE} puntos ($((SCORE * 10))%)"

if [ "${SCORE}" -eq 10 ]; then
  echo " 🏆 ¡Excelente! El despliegue cumple el 100% de la rúbrica oficial."
  exit 0
else
  echo " ⚠️ Se requiere revisar el aprovisionamiento para obtener la puntuación máxima."
  exit 1
fi
