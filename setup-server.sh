#!/bin/bash

set -euo pipefail
IFS=$'\n\t'

if [[ "$EUID" -ne 0 ]]; then
  echo "Помилка: скрипт потрібно запускати через sudo."
  exit 1
fi

#Замініть значення змінної TAILSCALE_KEY на Ваш ключ Tailscale для авторизації
TAILSCALE_KEY="ваш-ключ-tailscale" 
mkdir -pv /tmp/setup 

#Install base utils
echo "Install base utils"

apt update -y 
apt install curl wget git nano ufw fail2ban -y

#Setup Fail2ban
echo "Setup Fail2ban" 
systemctl enable --now fail2ban 

cat <<EOF | tee /etc/fail2ban/jail.d/sshd.conf > /dev/null
[sshd]
enabled = true
port = ssh
filter = sshd
logpath = /var/log/auth.log
maxretry = 2
bantime = 1200
ignoreip = localhost
EOF

systemctl restart fail2ban

#Install Cockpit, Netdata, Webmin, Tailscale
echo "Install Cockpit, Netdata, Webmin, Tailscale" 

#Install Cockpit
apt install cockpit -y

#Install Netdata
wget -O /tmp/setup/netdata-kickstart.sh https://get.netdata.cloud/kickstart.sh 
sh /tmp/setup/netdata-kickstart.sh --non-interactive

#Install Webmin
curl -o /tmp/setup/webmin-setup-repo.sh https://raw.githubusercontent.com/webmin/webmin/master/webmin-setup-repo.sh 
sh /tmp/setup/webmin-setup-repo.sh --force
apt install webmin --install-recommends -y

#Install Tailscale
#тут була правка від гпт, бо на убунту сервер баг стався з dpkg
while fuser /var/lib/dpkg/lock-frontend >/dev/null 2>&1 ; do
	echo "dpkg зайнятий, чекаємо 10 секунд..."
	sleep 10
done
curl -fsSL https://tailscale.com/install.sh | sh

#Enable and start all services
systemctl enable cockpit.socket
systemctl enable netdata
systemctl enable webmin

systemctl start netdata
systemctl start webmin
systemctl start cockpit.socket

#Setup Cockpit, Netdata, Webmin for tunnel only with Tailscale
echo "Setup Cockpit, Netdata, Webmin for tunnel only with Tailscale"

#Setup Tailscale
tailscale up --auth-key=$TAILSCALE_KEY
TAILSCALE_IP=$(tailscale ip -4)

#Setup Netdata
wget -O /etc/netdata/netdata.conf http://localhost:19999/netdata.conf
sed -i "s/# bind to = .*/  bind to = ${TAILSCALE_IP}/" /etc/netdata/netdata.conf

#Setup Cockpit
mkdir -p /etc/cockpit
tee /etc/cockpit/cockpit.conf <<EOF
[WebService]
BindAddress=${TAILSCALE_IP}
Port=9090
EOF

#Setup Webmin
echo "bind=${TAILSCALE_IP}" | sudo tee -a /etc/webmin/miniserv.conf

#Restart all service
systemctl daemon-reload
systemctl restart cockpit.socket
systemctl restart netdata
systemctl restart webmin

#Setup ufw
echo "Setup ufw" 

ufw default deny incoming
ufw default allow outgoing
ufw allow in on tailscale0

ufw allow 22

ufw enable

#Clear the temp dir
rm -fr /tmp/setup

#Echo the url for services
#Рекомендую ці посилання зберегти
echo "http://${TAILSCALE_IP}:10000/ -- Webmin"
echo "http://${TAILSCALE_IP}:9090/ -- Cockpit"
echo "http://${TAILSCALE_IP}:19999/ -- Netdata"