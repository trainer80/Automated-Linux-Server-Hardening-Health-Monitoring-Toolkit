#!/usr/bin/env bash
LOG="${LOG:-/var/log/health.log}"
LIMIT="${LIMIT:-80}"
log() { echo "$(date '+%F %T') $*" >> "$LOG"; }
disk=$(df -P / | awk 'NR==2 {print $5}' | tr -d '%')
load=$(awk '{print $1}' /proc/loadavg)
cores=$(nproc)
(( disk > LIMIT )) && log "ALERT disk ${disk}%"
awk -v l="$load" -v c="$cores" 'BEGIN{exit !(l>c)}' && log "ALERT load $load on $cores cores"
systemctl is-active --quiet nginx || log "ALERT nginx is down"
# Log parsing: failed SSH logins recorded in the auth log
fails=$(grep -c "Failed password" /var/log/auth.log 2>/dev/null)
(( ${fails:-0} > 20 )) && log "ALERT ${fails} failed SSH logins in auth.log"
log "OK disk=${disk}% load=$load uptime=$(uptime -p)"
