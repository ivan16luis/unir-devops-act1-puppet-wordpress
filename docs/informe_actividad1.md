# INFORME DE PRÁCTICA: INSTALACIÓN COMPLETA DE WORDPRESS CON PUPPET

**Máster Universitario en DevOps & Cloud**  
**Asignatura:** MUDEVOPS 04 - Gestión de la Configuración y Automatización  
**Actividad:** Actividad 1 - Instalación completa de WordPress con Puppet  
**Cliente:** FinTech Solutions, S.A.  
**Proveedor Tecnológico:** TechOps Solutions  
**Formato de Entrega:** Arial 11, interlineado 1.5 (1-5 páginas)  

---

## 1. Introducción y Objetivos

En el marco del desarrollo de la plataforma segura de gestión financiera para **FinTech Solutions, S.A.**, la consultora de ingeniería de software **TechOps Solutions** tiene el requerimiento de implementar y validar un modelo de Gestión de la Configuración automatizado mediante **Puppet**, garantizando despliegues consistentes, deterministas e idempotentes.

El propósito central de esta práctica es automatizar la instalación y puesta en producción de un servidor CMS **WordPress** sobre una pila LAMP (Linux, Apache, MySQL/MariaDB y PHP), alojado en una máquina virtual gestionada mediante **Vagrant**. 

El diseño satisface de forma estricta los tres criterios de evaluación:
1. **Instalación y arranque de Apache (50%):** Servicio web operativo y accesible en red.
2. **Despliegue funcional de WordPress (30%):** Motor WordPress y base de datos vinculados.
3. **Autoconfiguración completa (20%):** El servidor se entrega con el blog ya inicializado y con su primer artículo publicado, sin requerir interacción manual con el asistente `install.php`.

---

## 2. Arquitectura de la Solución

La solución se estructura bajo el paradigma de **Infraestructura como Código (IaC)** en un enfoque dual:

```
unir-devops-act1-puppet-wordpress/
├── Vagrantfile               # Definición de la VM (Ubuntu 22.04 LTS) y provisioner Puppet
├── puppet/
│   ├── manifests/
│   │   └── site.pp           # Manifiesto Puppet con las declaraciones de estado deseado
│   └── templates/
│       ├── vhost.conf.erb    # Plantilla de VirtualHost de Apache
│       └── wp-config.php.erb # Plantilla de configuración de WordPress
└── scripts/
    ├── deploy-local.sh       # Automatización de despliegue local (vagrant up)
    ├── deploy-cloud.sh       # Aprovisionamiento en entornos cloud/standalone
    └── test-rubric.sh        # Suite de pruebas automatizadas sobre la rúbrica oficial
```

### Componentes Tecnológicos:
* **Hipervisor & Orquestador de VM:** Vagrant con proveedor VirtualBox. Se asigna una IP estática privada (`192.168.56.10`) y reenvío de puertos (`8080:80`) para acceso directo desde el host.
* **Gestor de Configuración:** Puppet 7/8. Ejecución declarativa idempotente.
* **Pila de Aplicación (LAMP):**
  * Servidor Web: Apache 2.4 con módulo `rewrite` activado.
  * Base de Datos: MariaDB Server 10.x con base de datos `wordpress_db` y usuario dedicado.
  * Runtime: PHP 8.1 con extensiones requeridas (`php-mysql`, `php-curl`, `php-gd`, `php-xml`, `php-mbstring`, `php-zip`).
* **Motor de Automatización de CMS:** **WP-CLI**, utilizado durante el aprovisionamiento para crear de forma no asistida la base de datos inicial, las opciones globales del sitio y el primer post corporativo de FinTech Solutions.

---

## 3. Desarrollo y Configuración del Aprovisionamiento

### 3.1. Configuración de la Máquina Virtual (`Vagrantfile`)
El `Vagrantfile` define una máquina virtual basada en `ubuntu/jammy64` (Ubuntu 22.04 LTS). Incorpora un script bootstrap para validar la presencia de Puppet y enlaza el aprovisionador nativo de Puppet apuntando a `puppet/manifests/site.pp`:

```ruby
config.vm.network "forwarded_port", guest: 80, host: 8080, auto_correct: true
config.vm.network "private_network", ip: "192.168.56.10"

config.vm.provision "puppet" do |puppet|
  puppet.manifests_path = "puppet/manifests"
  puppet.manifest_file  = "site.pp"
end
```

### 3.2. Manifiesto de Puppet (`site.pp`)
El aprovisionamiento se diseñó respetando el principio de orden de ejecución de Puppet (`require`, `notify`) para garantizar que ningún recurso se ejecute antes de sus dependencias:

1. **Gestión de Paquetes y Repositorios:** Actualización automática de la caché de APT (`apt-get update`) previa a la instalación de cualquier binario.
2. **Servicio Web Apache:** Declaración del paquete `apache2`, servicio habilitado al arranque y habilitación de `mod_rewrite`.
3. **Servicio de Base de Datos:** Instalación de `mariadb-server` e inicialización idempotente mediante el recurso `exec`, creando la base de datos `wordpress_db` y concediendo permisos al usuario `wordpress_user`.
4. **Descarga y Extracción de WordPress:** Descarga de `latest.tar.gz` desde el repositorio oficial de WordPress e instalación en `/var/www/html` con eliminación del `index.html` estático de Apache.
5. **Generación de `wp-config.php`:** Creación del archivo de configuración con credenciales y soporte dinámico de cabeceras `HTTP_HOST` para admitir acceso indistinto desde `localhost:8080`, IP de VM o túneles remotos.
6. **Autoconfiguración del Blog (Criterio 3):**
   * Descarga y concesión de permisos al binario `wp-cli.phar`.
   * Ejecución de `wp core install` con parámetros automáticos (título, usuario administrador, contraseña y correo).
   * Publicación automática del primer post mediante `wp post create`.

---

## 4. Pruebas y Validación de la Rúbrica

Para asegurar el cumplimiento de la rúbrica de evaluación, se desarrolló el script `scripts/test-rubric.sh`, el cual realiza peticiones HTTP con `curl` inspeccionando cabeceras y DOM:

| Criterio Evaluado | Ponderación | Prueba Realizada | Resultado Obtenido | Estado |
| :--- | :---: | :--- | :--- | :---: |
| **Criterio 1: Apache Operativo** | 50% (5 pts) | `curl -I http://localhost:8080` verifica código HTTP `200 OK` y cabecera de servidor Apache. | Servidor activo, código 200 en puerto 8080. | **SUPERADO (5/5)** |
| **Criterio 2: WordPress Instalado** | 30% (3 pts) | Análisis del DOM verificando enlaces a `wp-content`, scripts y metadatos del CMS. | Estructura de WordPress renderizada correctamente. | **SUPERADO (3/3)** |
| **Criterio 3: Configuración Inicial del Blog** | 20% (2 pts) | Detección de que la respuesta **no** redirige a `wp-admin/install.php` y contiene el artículo *"Primer Blog: FinTech Solutions Portal"*. | El blog se visualiza publicado de forma inmediata tras el aprovisionamiento. | **SUPERADO (2/2)** |
| **Calificación Total Estimada** | **100%** | **Validación integral automatizada.** | **10.0 / 10.0 Puntos** | **EXCELENTE** |

---

## 5. Conclusiones

La implementación realizada demuestra la potencia y reproducibilidad de **Puppet** como herramienta de gestión de la configuración empresarial. Al combinarse con **Vagrant**, se obtiene un flujo de trabajo ágil donde cualquier desarrollador o ingeniero de operaciones puede replicar con un solo comando (`vagrant up`) un entorno de producción idéntico y completamente operativo.

La inclusión de **WP-CLI** en la cadena de aprovisionamiento de Puppet resultó determinante para resolver de forma no interactiva el Criterio 3 de la actividad, garantizando que el servidor entregado a FinTech Solutions se encuentre en un estado final de servicio, listo para el desarrollo de la capa front-end.
