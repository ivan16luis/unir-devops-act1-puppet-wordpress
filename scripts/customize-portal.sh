#!/usr/bin/env bash
# ==============================================================================
# Personalización de la Portada Corporativa de FinTech Solutions (WP-CLI)
# ==============================================================================
set -euo pipefail

WP_PATH="${1:-/var/www/html}"
WP_CLI="/usr/local/bin/wp"

if [ ! -f "${WP_CLI}" ]; then
  if command -v wp >/dev/null 2>&1; then
    WP_CLI="$(command -v wp)"
  else
    echo "❌ Error: WP-CLI no está instalado."
    exit 1
  fi
fi

echo "🎨 Personalizando la portada corporativa de FinTech Solutions..."

PAGE_CONTENT='
<div style="background: linear-gradient(135deg, #0a192f 0%, #172a45 50%, #1f4068 100%); color: #ffffff; padding: 45px 35px; border-radius: 12px; margin-bottom: 35px; box-shadow: 0 10px 25px rgba(0,0,0,0.2);">
  <div style="max-width: 900px; margin: 0 auto; text-align: center;">
    <span style="background: rgba(255,255,255,0.15); color: #64ffda; padding: 5px 16px; border-radius: 20px; font-size: 0.85rem; font-weight: 600; text-transform: uppercase; letter-spacing: 1px;">Entorno de Producción FinTech</span>
    <h1 style="font-size: 2.8rem; margin: 15px 0 10px 0; color: #ffffff; font-weight: 700;">FinTech Solutions, S.A.</h1>
    <h3 style="font-weight: 400; color: #ccd6f6; margin-top: 0; font-size: 1.3rem;">Plataforma Segura para la Gestión Financiera</h3>
    <p style="color: #8892b0; font-size: 1.1rem; line-height: 1.7; margin: 20px auto 25px auto; max-width: 750px;">
      Infraestructura empresarial aprovisionada de forma 100% automatizada e idempotente mediante <strong>Puppet</strong> y <strong>Vagrant</strong> por el equipo de ingeniería de <strong>TechOps Solutions</strong>.
    </p>
    <div style="display: flex; justify-content: center; gap: 12px; flex-wrap: wrap; margin-top: 20px;">
      <span style="background: #00b894; color: #ffffff; padding: 6px 16px; border-radius: 20px; font-size: 0.85rem; font-weight: bold;">✔ Apache 2.4 (Rewrite Activo)</span>
      <span style="background: #0984e3; color: #ffffff; padding: 6px 16px; border-radius: 20px; font-size: 0.85rem; font-weight: bold;">✔ MariaDB 10.x OK</span>
      <span style="background: #6c5ce7; color: #ffffff; padding: 6px 16px; border-radius: 20px; font-size: 0.85rem; font-weight: bold;">✔ PHP 8.x con Extensiones</span>
      <span style="background: #e17055; color: #ffffff; padding: 6px 16px; border-radius: 20px; font-size: 0.85rem; font-weight: bold;">✔ Puppet 100% Automatizado</span>
    </div>
  </div>
</div>

<div style="display: grid; grid-template-columns: repeat(auto-fit, minmax(280px, 1fr)); gap: 24px; margin-bottom: 40px;">
  <div style="background: #ffffff; border: 1px solid #e2e8f0; border-radius: 10px; padding: 28px; box-shadow: 0 4px 6px -1px rgba(0,0,0,0.05);">
    <div style="font-size: 2rem; margin-bottom: 12px;">🛡️</div>
    <h3 style="color: #0a192f; margin-top: 0; font-size: 1.25rem;">Seguridad y Cumplimiento</h3>
    <p style="color: #4a5568; line-height: 1.6; font-size: 0.95rem;">
      Entorno aislado y configurado con permisos estrictos de usuario y base de datos relacional dedicada para salvaguardar las transacciones financieras.
    </p>
  </div>
  <div style="background: #ffffff; border: 1px solid #e2e8f0; border-radius: 10px; padding: 28px; box-shadow: 0 4px 6px -1px rgba(0,0,0,0.05);">
    <div style="font-size: 2rem; margin-bottom: 12px;">⚡</div>
    <h3 style="color: #0a192f; margin-top: 0; font-size: 1.25rem;">Gestión de Configuración</h3>
    <p style="color: #4a5568; line-height: 1.6; font-size: 0.95rem;">
      Declaración formal del estado deseado mediante código Puppet, eliminando derivas de configuración y garantizando despliegues consistentes.
    </p>
  </div>
  <div style="background: #ffffff; border: 1px solid #e2e8f0; border-radius: 10px; padding: 28px; box-shadow: 0 4px 6px -1px rgba(0,0,0,0.05);">
    <div style="font-size: 2rem; margin-bottom: 12px;">🚀</div>
    <h3 style="color: #0a192f; margin-top: 0; font-size: 1.25rem;">Autoconfiguración Zero-Touch</h3>
    <p style="color: #4a5568; line-height: 1.6; font-size: 0.95rem;">
      El servidor se entrega completamente inicializado y en servicio gracias a WP-CLI, sin requerir intervención manual con asistentes web.
    </p>
  </div>
</div>

<div style="background: #edf2f7; border-left: 5px solid #0984e3; padding: 22px 25px; border-radius: 6px;">
  <h4 style="margin: 0 0 8px 0; color: #1a202c; font-size: 1.1rem;">📰 Artículo Inaugural de TechOps Solutions</h4>
  <p style="margin: 0; color: #4a5568; line-height: 1.6;">
    Se ha publicado automáticamente el primer artículo: <strong><a href="/?p=4" style="color: #0984e3; text-decoration: underline;">Primer Blog: FinTech Solutions Portal</a></strong>.
  </p>
</div>
'

# Buscar si ya existe la página de inicio personalizada
PAGE_ID=$($WP_CLI post list --path="${WP_PATH}" --post_type=page --field=ID --name=inicio --allow-root 2>/dev/null || echo "")

if [ -z "${PAGE_ID}" ]; then
  echo "📄 Creando página de inicio estática personalizada..."
  PAGE_ID=$($WP_CLI post create --path="${WP_PATH}" \
    --post_type=page \
    --post_title="Inicio - FinTech Solutions" \
    --post_name="inicio" \
    --post_status=publish \
    --post_content="${PAGE_CONTENT}" \
    --porcelain \
    --allow-root)
else
  echo "📄 Actualizando página de inicio existente (ID: ${PAGE_ID})..."
  $WP_CLI post update "${PAGE_ID}" --path="${WP_PATH}" --post_content="${PAGE_CONTENT}" --allow-root
fi

# Configurar WordPress para usar esta página como portada estática
$WP_CLI option update show_on_front page --path="${WP_PATH}" --allow-root
$WP_CLI option update page_on_front "${PAGE_ID}" --path="${WP_PATH}" --allow-root

echo "✅ Portada personalizada configurada exitosamente."
