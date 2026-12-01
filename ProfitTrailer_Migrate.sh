#!/bin/bash

# 2.8 Migrate — Old VPS se data copy (sirf migration ke time)
# Use: (a) alag file ki tarah chalayein: bash ProfitTrailer_Migrate.sh
#      (b) ya main script ke last me paste/append karein
# Pehle se zaroori: new VPS par PT + PM2 install ho chuka ho (main script), aur old pem file new VPS par rakhi ho.

# --- sirf yeh 2 lines badlein ---
OLD="ubuntu@OLD_IP"          # old VPS ka user@IP
PEM="$HOME/old.pem"          # old VPS ki pem file (new VPS par rakhi hui)

# Safety check — pem file na mile ya OLD_IP na badla ho to yahin ruk jao
[ -f "$PEM" ] || { echo "Pem file nahi mili: $PEM"; exit 1; }
case "$OLD" in *OLD_IP*) echo "OLD me old VPS ka IP daalein"; exit 1;; esac
chmod 600 "$PEM"

# Old VPS ka bot stop — copy se pehle zaroori, 10 sec wait data safe band hone ke liye
# (stop fail hua to yahin ruk jata hai, copy nahi hogi)
ssh -i "$PEM" -o StrictHostKeyChecking=accept-new "$OLD" "pm2 stop profit-trailer" || { echo "Old VPS par pm2 stop fail. 'pm2 list' me naam check karein"; exit 1; }
sleep 10

# New VPS ka fresh bot band (na ho to bhi error nahi)
pm2 delete profit-trailer || true

# Fresh folder ko backup ke taur par side mein rakhein (time ke saath naam, dobara chalane par bhi safe)
[ -d /var/opt/pt ] && sudo mv /var/opt/pt "/var/opt/pt.fresh.$(date +%Y%m%d%H%M%S)"

# Old VPS ka poora folder new VPS par copy
sudo mkdir /var/opt/pt
ssh -i "$PEM" "$OLD" "sudo tar czf - -C /var/opt/pt ." | sudo tar xzf - -C /var/opt/pt

# Permission theek karein
sudo chown -R "$USER":"$USER" /var/opt/pt

# Bot start aur save
cd /var/opt/pt
pm2 start pm2-ProfitTrailer.json
pm2 save
