# UNIR DevOps - Actividad 1: Instalación completa de WordPress con Puppet

Repositorio de Infraestructura como Código (IaC) para la automatización completa de una pila **LAMP + WordPress** autoconfigurada mediante **Puppet** y gestionada con **Vagrant**.

> **Caso Práctico:** FinTech Solutions, S.A.  
> **Proveedor:** TechOps Solutions  
> **Asignatura:** MUDEVOPS 04 - Gestión de la Configuración y Automatización  
> **Institución:** Universidad Internacional de La Rioja (UNIR)

---

## 🚀 Arquitectura Dual de Despliegue

Este proyecto está diseñado para funcionar de manera **idéntica y determinista** en dos entornos:
1. **Local (Entorno Oficial UNIR):** Mediante `Vagrant` + `VirtualBox`.
2. **Cloud / Standalone:** En cualquier máquina Ubuntu/Debian en la nube gratuita (GitHub Codespaces, Oracle Cloud Always Free, AWS EC2, GCP).

```
unir-devops-act1-puppet-wordpress/
├── Vagrantfile                   # Configuración de VM (Ubuntu 22.04 LTS) y aprovisionador Puppet
├── puppet/
│   ├── manifests/
│   │   └── site.pp               # Manifiesto principal de Puppet (LAMP + WP + WP-CLI)
│   └── templates/
│       ├── vhost.conf.erb        # Configuración VirtualHost Apache
│       └── wp-config.php.erb     # Configuración dinámica de WordPress
├── scripts/
│   ├── deploy-local.sh           # Despliegue automatizado local (Vagrant)
│   ├── deploy-cloud.sh           # Despliegue automatizado en la nube (Puppet standalone)
│   ├── test-rubric.sh            # Validador automático de la rúbrica (10/10)
│   └── expose-tunnel.sh          # Generador de URL pública HTTPS temporal (Cloudflare)
├── docs/
│   └── informe_actividad1.md     # Plantilla de informe oficial de la UNIR
└── README.md
```

---

## 🛠️ Requisitos Previos

### Para Despliegue Local:
* [Vagrant](https://www.vagrantup.com/downloads) (>= 2.2)
* [VirtualBox](https://www.virtualbox.org/wiki/Downloads) (>= 6.1 o 7.0)

### Para Despliegue Cloud (GitHub Codespaces / VPS):
* Una instancia con Ubuntu 20.04 o 22.04 LTS con permisos `sudo`.

---

## 💻 Instrucciones de Uso

### Opción A: Despliegue Local (Oficial para la entrega)

1. **Iniciar la máquina virtual y aprovisionar:**
   ```bash
   ./scripts/deploy-local.sh
   # O manualmente:
   vagrant up --provision
   ```

2. **Acceder a la aplicación:**
   * **URL Reenviada:** [http://localhost:8080](http://localhost:8080)
   * **IP Privada de la VM:** [http://192.168.56.10](http://192.168.56.10)

3. **Ejecutar test automático de la rúbrica:**
   ```bash
   ./scripts/test-rubric.sh http://localhost:8080
   ```

4. **Detener o destruir la VM al terminar:**
   ```bash
   vagrant halt     # Pausar máquina
   vagrant destroy  # Destruir máquina y liberar espacio
   ```

---

### Opción B: Despliegue en la Nube (GitHub Codespaces / Oracle Cloud / AWS)

1. En tu terminal en la nube, clona el repositorio o abre en Codespaces:
2. Ejecuta el script de aprovisionamiento directo:
   ```bash
   ./scripts/deploy-cloud.sh
   ```
3. El script instalará Puppet, compilará los manifiestos, configurará Apache, MariaDB, PHP, descargará WordPress, inicializará el blog y ejecutará la validación.
4. Accede a través de la URL que te asigne Codespaces o la IP pública de tu VPS.

---

### Opción C: Exponer tu servidor local a Internet con URL Pública (Opcional para el Informe)

Si quieres incluir en tu informe un enlace público accesible desde cualquier dispositivo:
```bash
./scripts/expose-tunnel.sh 8080
```
Obtendrás una URL segura HTTPS gratuita (ej. `https://xxx-xxx.trycloudflare.com`).

---

## 📊 Cobertura de la Rúbrica Oficial (10 / 10 Puntos)

| Criterio | Puntos | Implementación |
| :--- | :---: | :--- |
| **Criterio 1: Apache instalado y arrancado** | 5.0 (50%) | Puppet asegura el paquete `apache2`, servicio activo en el arranque y módulo `rewrite`. |
| **Criterio 2: WordPress instalado** | 3.0 (30%) | Instalación de MariaDB, PHP y librerías, descarga del core oficial y archivo `wp-config.php`. |
| **Criterio 3: Configuración inicial completa** | 2.0 (20%) | **WP-CLI** crea las tablas, las opciones del sitio y publica el primer blog automáticamente sin pantalla de instalación. |

---

## 📦 Generación del ZIP para la Entrega en UNIR

Según las pautas de la actividad, la entrega consiste en un archivo ZIP con los ficheros de las prácticas y el informe PDF. Para empaquetar los archivos requeridos:

```bash
zip -r entrega_mudevops04_act1.zip Vagrantfile puppet/ docs/informe_actividad1.pdf
```
