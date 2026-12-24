#!/bin/bash
set -euxo pipefail
sudo apt-get update
sudo apt-get install -y curl ca-certificates git unzip jq fontconfig openjdk-21-jre python3
sudo install -d -m 755 /etc/apt/keyrings
cd /etc/apt/keyrings
sudo curl -fsSL https://download.docker.com/linux/ubuntu/gpg -o docker.asc
sudo curl -fsSL https://apt.releases.hashicorp.com/gpg -o hashicorp.asc
sudo curl -fsSL https://pkg.jenkins.io/debian-stable/jenkins.io-2026.key -o jenkins.asc
sudo chmod 644 docker.asc hashicorp.asc jenkins.asc
repo() {
  echo "deb [signed-by=/etc/apt/keyrings/$1.asc] $2 $3" |
    sudo tee "/etc/apt/sources.list.d/$1.list"
}
repo docker https://download.docker.com/linux/ubuntu 'noble stable'
repo hashicorp https://apt.releases.hashicorp.com 'noble main'
repo jenkins https://pkg.jenkins.io/debian-stable 'binary/'
sudo apt-get update
sudo apt-get install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin \
  docker-compose-plugin terraform jenkins
sudo systemctl enable --now docker jenkins
sudo usermod -aG docker jenkins
sudo usermod -aG docker "$USER"
sudo install -d -o jenkins -g jenkins -m 700 /var/lib/jenkins/lab-state
sudo systemctl restart jenkins
sudo sysctl -w vm.max_map_count=1048576
sudo -Hu jenkins docker ps
docker compose version
terraform version
