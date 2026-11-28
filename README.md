# UNIR DevOps - Actividad 1: Instalación completa de WordPress con Puppet

Repositorio de Infraestructura como Código (IaC) para la automatización completa de una pila **LAMP + WordPress** autoconfigurada mediante **Puppet** y gestionada con **Vagrant**.

> **Caso Práctico:** FinTech Solutions, S.A.  
> **Proveedor:** TechOps Solutions  
> **Asignatura:** MUDEVOPS 04 - Gestión de la Configuración y Automatización  
> **Institución:** Universidad Internacional de La Rioja (UNIR)

---

## 🚀 Arquitectura Dual de Despliegue

Este proyecto está diseñado para funcionar de manera **idéntica y determinista** en dos entornos:
1. **Local (Entorno Oficial):** Mediante `Vagrant` + `VirtualBox`.
2. **Nube Gratuita (GitHub Codespaces):** Entorno 100% gratuito directamente en el navegador con GitHub Codespaces (incluye 120 core-horas/mes gratis para cualquier cuenta de GitHub, sin requerir tarjeta de crédito).

```
unir-devops-act1-puppet-wordpress/
├── .devcontainer/                # Configuración nativa para 1-clic en GitHub Codespaces
├── Vagrantfile                   # Configuración de VM (Ubuntu 22.04 LTS) y aprovisionador Puppet
├── puppet/
│   ├── manifests/
│   │   └── site.pp               # Manifiesto principal de Puppet (LAMP + WP + WP-CLI)
│   └── templates/
│       ├── vhost.conf.erb        # Configuración VirtualHost Apache
│       └── wp-config.php.erb     # Configuración dinámica de WordPress
├── scripts/
│   ├── customize-portal.sh       # Personalización de la portada corporativa FinTech
│   ├── deploy-local.sh           # Despliegue automatizado local (Vagrant)
│   ├── deploy-cloud.sh           # Despliegue automatizado en GitHub Codespaces
│   └── test-rubric.sh            # Validador automático de la rúbrica (10/10)
├── docs/
│   ├── informe_actividad1.pdf    # Informe final de la actividad (entregable)
│   ├── capturas/                 # Capturas reales: despliegue en Codespaces y portal
│   └── informe/                  # Fuente LaTeX reproducible del informe
│       ├── main.tex · Makefile · referencias.bib (APA 7)
│       ├── preamble/             # Estilo UNIR, cards de código, iconos tecnológicos
│       ├── sections/             # Contenido por secciones
│       └── diagramas/            # Diagramas TikZ con logos oficiales (.tex + .pdf)
└── README.md
```

---

## 🛠️ Requisitos Previos

### Para Despliegue Local:
* [Vagrant](https://www.vagrantup.com/downloads) (>= 2.2)
* [VirtualBox](https://www.virtualbox.org/wiki/Downloads) (>= 6.1 o 7.0)

### Para Despliegue en la Nube (GitHub Codespaces):
* Cuenta estándar gratuita de GitHub (incluye 120 horas mensuales de cómputo y 15 GB de almacenamiento sin coste ni tarjeta).

---

## 💻 Instrucciones de Uso

### Opción A: Despliegue Local (Oficial)

1. **Iniciar la máquina virtual y aprovisionar:**
   ```bash
   ./scripts/deploy-local.sh
   # O manualmente:
   vagrant up --provision
   ```

2. **Acceder a la aplicación:**
   * **URL Universal (Recomendada):** [http://localhost:8080](http://localhost:8080) *(funciona en cualquier PC mediante reenvío de puertos).*
   * **IP Dinámica de la VM (DHCP):** La IP asignada por VirtualBox se mostrará automáticamente al finalizar `vagrant up` (o ejecutando `vagrant ssh -c "hostname -I"`). Al usar DHCP, se evitan conflictos de subred entre diferentes ordenadores.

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

### Opción B: Despliegue Gratuito en la Nube (GitHub Codespaces)

1. Sube este repositorio a tu cuenta de GitHub.
2. En la página de tu repositorio, haz clic en el botón verde **`Code`** > pestaña **`Codespaces`** > **`Create codespace on main`**.
3. Una vez abierto el terminal en tu navegador, ejecuta:
   ```bash
   ./scripts/deploy-cloud.sh
   ```
4. El script instalará Puppet standalone, aplicará los manifiestos, configurará Apache, MariaDB, PHP y WordPress, autoinstalará el blog y ejecutará las pruebas.
5. GitHub Codespaces detectará automáticamente el puerto **`80`** y mostrará una notificación emergente para **abrir en el navegador** con una URL HTTPS pública directa.

---

## 📊 Cobertura de la Rúbrica Oficial (10 / 10 Puntos)

| Criterio | Puntos | Implementación |
| :--- | :---: | :--- |
| **Criterio 1: Apache instalado y arrancado** | 5.0 (50%) | Puppet asegura el paquete `apache2`, servicio activo en el arranque y módulo `rewrite`. |
| **Criterio 2: WordPress instalado** | 3.0 (30%) | Instalación de MariaDB, PHP y librerías, descarga del core oficial y archivo `wp-config.php`. |
| **Criterio 3: Configuración inicial completa** | 2.0 (20%) | **WP-CLI** crea las tablas, las opciones del sitio y publica el primer blog automáticamente sin pantalla de instalación. |

---

## 📄 Informe de la Actividad

El informe final está en [`docs/informe_actividad1.pdf`](docs/informe_actividad1.pdf). Se genera con LuaLaTeX a partir de `docs/informe/`. Los fragmentos de código se leen directamente de los ficheros del repositorio, con las credenciales enmascaradas:

```bash
cd docs/informe
make        # compila diagramas + informe y ejecuta las verificaciones (make check)
```

Requisitos: TeX Live 2025 (`lualatex`, `biber`, `latexmk`) y `poppler` (`pdfinfo`, `pdftotext`, `pdffonts`).

