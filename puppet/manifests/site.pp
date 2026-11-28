# ==============================================================================
# UNIR - Máster Universitario en DevOps
# Asignatura: MUDEVOPS 04 - Gestión de la Configuración y Automatización
# Actividad 1: Instalación completa de WordPress con Puppet
# Caso: FinTech Solutions, S.A. / TechOps Solutions
# ==============================================================================

# Variables de configuración
$db_name      = 'wordpress_db'
$db_user      = 'wordpress_user'
$db_password  = 'WordpressSecurePass2024!'
$db_host      = 'localhost'
$wp_root      = '/var/www/html'
$admin_user   = 'admin'
$admin_pass   = 'FintechAdmin2024!'
$admin_email  = 'admin@fintechsolutions.com'
$site_title   = 'FinTech Solutions - Portal de Gestión Financiera'

# ------------------------------------------------------------------------------
# 1. Actualización de repositorios de paquetes
# ------------------------------------------------------------------------------
exec { 'apt-update':
  command => '/usr/bin/apt-get update -qq',
  unless  => '/usr/bin/test -f /var/lib/apt/periodic/update-success-stamp && /usr/bin/find /var/lib/apt/periodic/update-success-stamp -mmin -60 | /bin/grep -q .',
  path    => ['/usr/bin', '/bin', '/usr/sbin', '/sbin'],
}

# ------------------------------------------------------------------------------
# 2. Servidor Web Apache (Cumple Criterio 1: 50% de la nota)
# ------------------------------------------------------------------------------
package { 'apache2':
  ensure  => installed,
  require => Exec['apt-update'],
}

service { 'apache2':
  ensure     => running,
  enable     => true,
  hasrestart => true,
  hasstatus  => true,
  require    => Package['apache2'],
}

# Activar módulo rewrite para permalinks de WordPress
exec { 'a2enmod-rewrite':
  command => '/usr/sbin/a2enmod rewrite',
  unless  => '/usr/sbin/apache2ctl -M 2>/dev/null | /bin/grep -q rewrite_module',
  require => Package['apache2'],
  notify  => Service['apache2'],
}

# ------------------------------------------------------------------------------
# 3. Base de Datos MySQL / MariaDB
# ------------------------------------------------------------------------------
package { 'mariadb-server':
  ensure  => installed,
  require => Exec['apt-update'],
}

service { 'mariadb':
  ensure     => running,
  enable     => true,
  hasrestart => true,
  hasstatus  => true,
  require    => Package['mariadb-server'],
}

# Creación de base de datos y usuario de forma idempotente
exec { 'create-wordpress-db':
  command => "/usr/bin/mariadb -e \"CREATE DATABASE IF NOT EXISTS ${db_name} CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci; CREATE USER IF NOT EXISTS '${db_user}'@'localhost' IDENTIFIED BY '${db_password}'; GRANT ALL PRIVILEGES ON ${db_name}.* TO '${db_user}'@'localhost'; FLUSH PRIVILEGES;\"",
  unless  => "/usr/bin/mariadb -e \"SHOW DATABASES LIKE '${db_name}';\" | /bin/grep -q ${db_name}",
  require => [Package['mariadb-server'], Service['mariadb']],
}

# ------------------------------------------------------------------------------
# 4. Lenguaje PHP y extensiones para WordPress
# ------------------------------------------------------------------------------
$php_packages = [
  'php',
  'libapache2-mod-php',
  'php-mysql',
  'php-curl',
  'php-gd',
  'php-mbstring',
  'php-xml',
  'php-zip',
  'php-intl',
  'php-soap',
]

package { $php_packages:
  ensure  => installed,
  require => Exec['apt-update'],
  notify  => Service['apache2'],
}

# Herramientas auxiliares de sistema
$util_packages = ['curl', 'tar', 'gzip']
package { $util_packages:
  ensure  => installed,
  require => Exec['apt-update'],
}

# ------------------------------------------------------------------------------
# 5. Instalación de WordPress (Cumple Criterio 2: 30% de la nota)
# ------------------------------------------------------------------------------
exec { 'download-wordpress':
  command => '/usr/bin/curl -fsSL https://wordpress.org/latest.tar.gz -o /tmp/wordpress.tar.gz',
  creates => '/tmp/wordpress.tar.gz',
  require => Package['curl'],
}

exec { 'extract-wordpress':
  command => "/bin/tar -xzf /tmp/wordpress.tar.gz --strip-components=1 -C ${wp_root} && /bin/rm -f ${wp_root}/index.html",
  creates => "${wp_root}/wp-settings.php",
  require => [Exec['download-wordpress'], Package['apache2']],
}

# Configuración de wp-config.php con soporte multi-entorno dinámico
file { "${wp_root}/wp-config.php":
  ensure  => file,
  owner   => 'www-data',
  group   => 'www-data',
  mode    => '0644',
  require => Exec['extract-wordpress'],
  content => "<?php
/**
 * Configuración de WordPress generada automáticamente por Puppet.
 * Proyecto: FinTech Solutions - UNIR DevOps Actividad 1
 */
define( 'DB_NAME', '${db_name}' );
define( 'DB_USER', '${db_user}' );
define( 'DB_PASSWORD', '${db_password}' );
define( 'DB_HOST', '${db_host}' );
define( 'DB_CHARSET', 'utf8mb4' );
define( 'DB_COLLATE', '' );

// Claves únicas de autenticación y salado (SALT)
define( 'AUTH_KEY',         '1a2b3c4d5e6f7a8b9c0d1e2f3a4b5c6d7e8f9a0b1c2d3e4f5a6b7c8d9e0f1a2b' );
define( 'SECURE_AUTH_KEY',  'c1d2e3f4a5b6c7d8e9f0a1b2c3d4e5f6a7b8c9d0e1f2a3b4c5d6e7f8a9b0c1d2' );
define( 'LOGGED_IN_KEY',    'f0e1d2c3b4a5f6e7d8c9b0a1f2e3d4c5b6a7f8e9d0c1b2a3f4e5d6c7b8a9f0e1' );
define( 'NONCE_KEY',        '9876543210fedcba9876543210fedcba9876543210fedcba9876543210fedcba' );
define( 'AUTH_SALT',        'a1b2c3d4e5f6a1b2c3d4e5f6a1b2c3d4e5f6a1b2c3d4e5f6a1b2c3d4e5f6a1b2' );
define( 'SECURE_AUTH_SALT', '1234567890abcdef1234567890abcdef1234567890abcdef1234567890abcdef' );
define( 'LOGGED_IN_SALT',   'fedcba0987654321fedcba0987654321fedcba0987654321fedcba0987654321' );
define( 'NONCE_SALT',       'bbccddeeff0011223344556677889900bbccddeeff0011223344556677889900' );

\$table_prefix = 'wp_';

// URLs dinámicas para funcionar tanto en localhost:8080, IP privada o Nube
if ( isset( \$_SERVER['HTTP_HOST'] ) ) {
    \$protocol = ( ! empty( \$_SERVER['HTTPS'] ) && \$_SERVER['HTTPS'] !== 'off' ) ? 'https://' : 'http://';
    define( 'WP_HOME', \$protocol . \$_SERVER['HTTP_HOST'] );
    define( 'WP_SITEURL', \$protocol . \$_SERVER['HTTP_HOST'] );
}

define( 'WP_DEBUG', false );

if ( ! defined( 'ABSPATH' ) ) {
    define( 'ABSPATH', __DIR__ . '/' );
}

require_once ABSPATH . 'wp-settings.php';
",
}

# Permisos del árbol de directorios de WordPress
file { $wp_root:
  ensure  => directory,
  owner   => 'www-data',
  group   => 'www-data',
  recurse => false,
  require => Exec['extract-wordpress'],
}

# ------------------------------------------------------------------------------
# 6. Autoconfiguración Completa del Blog (Cumple Criterio 3: 20% de la nota)
#    Garantiza que responda directamente el blog sin pasar por install.php
# ------------------------------------------------------------------------------

# Instalación de WP-CLI
exec { 'install-wp-cli':
  command => '/usr/bin/curl -fsSL https://raw.githubusercontent.com/wp-cli/builds/gh-pages/phar/wp-cli.phar -o /usr/local/bin/wp && /bin/chmod +x /usr/local/bin/wp',
  creates => '/usr/local/bin/wp',
  require => [Package['curl'], Package['php']],
}

# Inicialización del Core de WordPress (Crea tablas y datos del primer sitio)
exec { 'wp-core-install':
  command     => "/usr/local/bin/wp core install --path=${wp_root} --url=\"http://localhost:8080\" --title=\"${site_title}\" --admin_user=\"${admin_user}\" --admin_password=\"${admin_pass}\" --admin_email=\"${admin_email}\" --skip-email --allow-root",
  unless      => "/usr/local/bin/wp core is-installed --path=${wp_root} --allow-root",
  require     => [
    Exec['install-wp-cli'],
    File["${wp_root}/wp-config.php"],
    Exec['create-wordpress-db'],
    Service['apache2'],
    Service['mariadb']
  ],
  environment => ['HOME=/root'],
}

# Creación del primer post publicado para el blog de FinTech Solutions
exec { 'wp-create-first-post':
  command     => "/usr/local/bin/wp post create --path=${wp_root} --post_title=\"Primer Blog: FinTech Solutions Portal\" --post_content=\"Bienvenido al nuevo servidor de gestión financiera de FinTech Solutions, S.A. Desplegado y configurado de forma 100% automatizada mediante Puppet y Vagrant por el equipo de TechOps Solutions.\" --post_status=publish --allow-root",
  unless      => "/usr/local/bin/wp post list --path=${wp_root} --post_type=post --field=post_title --allow-root | /bin/grep -q \"FinTech Solutions Portal\"",
  require     => Exec['wp-core-install'],
  environment => ['HOME=/root'],
}

# Actualizar descripción del sitio (tagline)
exec { 'wp-update-tagline':
  command     => "/usr/local/bin/wp option update blogdescription \"Plataforma Automatizada con Puppet - UNIR DevOps\" --path=${wp_root} --allow-root",
  unless      => "/usr/local/bin/wp option get blogdescription --path=${wp_root} --allow-root | /bin/grep -q \"Plataforma Automatizada con Puppet\"",
  require     => Exec['wp-core-install'],
  environment => ['HOME=/root'],
}

# Personalización estética de la portada corporativa de FinTech Solutions
exec { 'wp-customize-homepage':
  command     => "/usr/bin/test -f /workspaces/unir-devops-act1-puppet-wordpress/scripts/customize-portal.sh && /bin/bash /workspaces/unir-devops-act1-puppet-wordpress/scripts/customize-portal.sh ${wp_root} || /usr/bin/test -f /vagrant/scripts/customize-portal.sh && /bin/bash /vagrant/scripts/customize-portal.sh ${wp_root} || true",
  unless      => "/usr/local/bin/wp post list --path=${wp_root} --post_type=page --field=post_title --allow-root | /bin/grep -q \"Inicio - FinTech Solutions\"",
  require     => [Exec['wp-create-first-post'], Exec['wp-update-tagline']],
  environment => ['HOME=/root'],
}
