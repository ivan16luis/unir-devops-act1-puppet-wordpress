# -*- mode: ruby -*-
# vi: set ft=ruby :

# ==============================================================================
# UNIR - Máster Universitario en DevOps
# Asignatura: MUDEVOPS 04 - Gestión de la Configuración y Automatización
# Actividad 1: Instalación completa de WordPress con Puppet
# Entorno: FinTech Solutions / TechOps Solutions
# ==============================================================================

Vagrant.configure("2") do |config|
  # Box base: Ubuntu 22.04 LTS (Jammy Jellyfish)
  config.vm.box = "ubuntu/jammy64"
  config.vm.hostname = "wp-server.fintech.local"

  # Configuración de Red
  # 1. Red privada (Host-Only) accesible directamente por IP
  config.vm.network "private_network", ip: "192.168.56.10"

  # 2. Reenvío de puertos para acceso desde http://localhost:8080
  config.vm.network "forwarded_port", guest: 80, host: 8080, auto_correct: true

  # Ajustes de Recursos del Hipervisor (VirtualBox)
  config.vm.provider "virtualbox" do |vb|
    vb.name = "unir-devops-wordpress-puppet"
    vb.memory = "2048"
    vb.cpus = 2
    vb.customize ["modifyvm", :id, "--natdnshostresolver1", "on"]
  end

  # Fase 1: Bootstrap Shell (Asegura que Puppet y dependencias mínimas estén instaladas)
  config.vm.provision "shell", inline: <<-SHELL
    set -e
    echo ">>> [Bootstrap] Comprobando instalación de Puppet..."
    if ! command -v puppet >/dev/null 2>&1; then
      echo ">>> [Bootstrap] Instalando Puppet en la máquina virtual..."
      export DEBIAN_FRONTEND=noninteractive
      apt-get update -qq
      apt-get install -y -qq puppet curl tar
    fi
    echo ">>> [Bootstrap] Puppet listo: $(puppet --version)"
  SHELL

  # Fase 2: Aprovisionamiento con Puppet
  config.vm.provision "puppet" do |puppet|
    puppet.manifests_path = "puppet/manifests"
    puppet.manifest_file  = "site.pp"
    puppet.options = ["--verbose"]
  end
end
