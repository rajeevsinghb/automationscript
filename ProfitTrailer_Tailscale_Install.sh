#!/bin/bash

# 2.1 Ubuntu Setup

# Update system — install latest packages and patches
sudo apt update && sudo apt upgrade -y

# Reboot — only if required by updates (run manually if needed)
# sudo reboot


# 2.2 Optional: Create 2 GB Swap
# Use only if RAM is limited (2 GB).

# Create and enable 2 GB swap
sudo fallocate -l 2G /swapfile && sudo chmod 600 /swapfile && sudo mkswap /swapfile && sudo swapon /swapfile

# Enable swap after reboot — run only once; no duplicate /swapfile lines in /etc/fstab
echo '/swapfile none swap sw 0 0' | sudo tee -a /etc/fstab


# 2.3 Java 8 (Temurin)

# Install prerequisites — tools to add the Java repository
sudo apt-get install -y wget gnupg ca-certificates curl

# Create keyring directory — folder for signing keys
sudo install -m 0755 -d /etc/apt/keyrings

# Add Adoptium signing key — verifies Java packages
curl -fsSL https://packages.adoptium.net/artifactory/api/gpg/key/public | sudo gpg --dearmor -o /etc/apt/keyrings/adoptium.gpg

# Allow apt to read the key
sudo chmod a+r /etc/apt/keyrings/adoptium.gpg

# Add Adoptium repository — Java download source
echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/adoptium.gpg] https://packages.adoptium.net/artifactory/deb $(. /etc/os-release && echo "$VERSION_CODENAME") main" | sudo tee /etc/apt/sources.list.d/adoptium.list

# Install Java 8 — PT runtime
sudo apt update && sudo apt install -y temurin-8-jdk


# 2.4 Node.js, npm & PM2

# Add Node.js 22 repository
curl -fsSL https://deb.nodesource.com/setup_22.x | sudo -E bash -

# Install Node.js + npm — needed for PM2
sudo apt-get install -y nodejs

# Install PM2 — keeps the bot running 24/7
sudo npm install pm2@latest -g


# 2.5 Install ProfitTrailer

# Install unzip — opens the release ZIP
sudo apt-get install -y unzip

# Download latest release — newest official ZIP
sudo wget -O /tmp/ProfitTrailer-latest.zip "$(curl -fsSL https://api.github.com/repos/taniman/profit-trailer/releases/latest | python3 -c 'import json,sys; d=json.load(sys.stdin); print(next(a["browser_download_url"] for a in d["assets"] if a["name"].startswith("ProfitTrailer-") and a["name"].endswith(".zip")))' )"

# Extract release
mkdir -p /tmp/pt-install && unzip -q /tmp/ProfitTrailer-latest.zip -d /tmp/pt-install

# Create parent folder and move PT files — standard bot folder
sudo mkdir -p /var/opt && sudo mv /tmp/pt-install/ProfitTrailer-* /var/opt/pt

# Set ownership and folder permissions — prevents PT data/SQLite file errors
sudo chown -R "$USER":"$USER" /var/opt/pt && sudo chmod u+rwx /var/opt/pt

# Enter PT folder
cd /var/opt/pt


# 2.6 Run with PM2

# Fix possible trailing comma in PM2 JSON — prevents startup error; no change if absent
sed -i 's/"exec_mode": "fork",/"exec_mode": "fork"/' /var/opt/pt/pm2-ProfitTrailer.json

# Start bot
pm2 start pm2-ProfitTrailer.json

# Create and enable PM2 systemd startup service — automatically starts the bot after VPS reboot
sudo env PATH="$PATH:/usr/bin" "$(command -v pm2)" startup systemd -u "$USER" --hp "$HOME"

# Save process list for automatic startup
pm2 save


# 2.7 Tailscale

# Install Tailscale — private VPN; GUI never goes public
curl -fsSL https://tailscale.com/install.sh | sh

# Connect Tailscale — copy the login URL into a browser, sign in with your email, and follow the prompts.
# For mobile access, install Tailscale on your phone and sign in with the same email.
sudo tailscale up

# Get Tailscale IP — used in the GUI URL
tailscale ip -4

# Display complete ProfitTrailer GUI URL — copy and paste into browser
echo "http://$(tailscale ip -4):8081"
