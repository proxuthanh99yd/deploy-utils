#!/bin/bash
set -e

# Update hệ thống
sudo apt update -y
sudo apt upgrade -y

# Cài các gói phụ thuộc
sudo apt install -y \
    ca-certificates \
    curl \
    gnupg \
    lsb-release

# Thêm GPG key của Docker
sudo mkdir -p /etc/apt/keyrings
curl -fsSL https://download.docker.com/linux/ubuntu/gpg | sudo gpg --dearmor -o /etc/apt/keyrings/docker.gpg

# Thêm Docker repo
echo \
  "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] https://download.docker.com/linux/ubuntu \
  $(lsb_release -cs) stable" | sudo tee /etc/apt/sources.list.d/docker.list > /dev/null

# Cài Docker Engine + Docker Compose plugin
sudo apt update -y
sudo apt install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin

# Thêm user hiện tại vào group docker
sudo usermod -aG docker $USER

echo "✅ Docker & Docker Compose đã cài xong."
echo "⚠️ Bạn cần đăng nhập lại để áp dụng group 'docker'."

# Thoát shell luôn
exit
