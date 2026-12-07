#!/bin/bash
# One-time setup for a fresh Ubuntu EC2 (t2/t3.micro):
# swap, Docker, Jenkins (LTS) and Uptime Kuma. Run with: bash server-setup.sh
set -e
export DEBIAN_FRONTEND=noninteractive NEEDRESTART_MODE=a

if ! swapon --show | grep -q /swapfile; then
  sudo fallocate -l 2G /swapfile
  sudo chmod 600 /swapfile
  sudo mkswap /swapfile
  sudo swapon /swapfile
  echo '/swapfile none swap sw 0 0' | sudo tee -a /etc/fstab
fi

sudo -E apt-get update
sudo -E apt-get install -y docker.io docker-compose-v2 git
sudo systemctl enable --now docker
sudo usermod -aG docker ubuntu

sudo -E apt-get install -y fontconfig openjdk-21-jre
sudo wget -qO /etc/apt/keyrings/jenkins-keyring.asc https://pkg.jenkins.io/debian-stable/jenkins.io-2026.key
echo "deb [signed-by=/etc/apt/keyrings/jenkins-keyring.asc] https://pkg.jenkins.io/debian-stable binary/" | sudo tee /etc/apt/sources.list.d/jenkins.list > /dev/null
sudo -E apt-get update
sudo -E apt-get install -y jenkins
sudo usermod -aG docker jenkins
sudo systemctl restart jenkins

sudo docker rm -f uptime-kuma 2>/dev/null || true
sudo docker run -d --restart=always -p 3001:3001 -v uptime-kuma:/app/data --name uptime-kuma louislam/uptime-kuma:1

echo
echo "Done. Jenkins: http://<server-ip>:8080   Uptime Kuma: http://<server-ip>:3001"
echo "Jenkins first-login password:"
until sudo test -f /var/lib/jenkins/secrets/initialAdminPassword; do sleep 3; done
sudo cat /var/lib/jenkins/secrets/initialAdminPassword
