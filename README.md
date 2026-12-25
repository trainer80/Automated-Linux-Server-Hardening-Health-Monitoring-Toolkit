# Automated Linux Server Hardening & Health Monitoring Toolkit

Bash scripts for Ubuntu. Run it on your own VM first.

- `harden.sh`: disables root and password SSH login, sets UFW rules, enables security updates.
- `monitor.sh`: logs disk, load, uptime, Nginx status and failed SSH logins with alerts.

## Run
    sudo ./harden.sh yourusername
    sudo cp monitor.sh /usr/local/bin/
    sudo crontab -e
    */5 * * * * /usr/local/bin/monitor.sh

## Warning
Test on a lab VM and keep one SSH session open. CentOS needs dnf/firewalld changes.
