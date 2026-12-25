#!/usr/bin/env bash
# Prevent multiple instances from running simultaneously
exec 200>/tmp/auto-recover-nginx.lock
/usr/bin/flock -n 200 || exit 0

LOG_FILE="/opt/infrastructure/logs/auto-recovery.log"
PLAYBOOK="/opt/infrastructure/ansible/recover-nginx.yml"
INVENTORY="/opt/infrastructure/ansible/inventory.ini"

echo "==================================" | tee -a "$LOG_FILE"
echo "Execution time: $(date '+%Y-%m-%d %H:%M:%S')" | tee -a "$LOG_FILE"

# Check Nginx independently
if curl -fsS --max-time 5 http://localhost:8080/nginx-health > /dev/null 2>&1; then

    echo "STATUS: Nginx is healthy. No recovery needed." | tee -a "$LOG_FILE"

else

    echo "ALERT: Nginx is unavailable. Starting Ansible recovery." | tee -a "$LOG_FILE"

    /usr/bin/timeout 60s /usr/bin/ansible-playbook -i "$INVENTORY" "$PLAYBOOK" >> "$LOG_FILE" 2>&1

    ANSIBLE_STATUS=$?

     if [ "$ANSIBLE_STATUS" -eq 124 ]; then
    echo "ERROR: Ansible recovery timed out after 60 seconds." | tee -a "$LOG_FILE"
    exit 1
     fi

    if [ "$ANSIBLE_STATUS" -eq 0 ]; then

        echo "Ansible recovery playbook completed." | tee -a "$LOG_FILE"

        if curl -fsS --max-time 5 http://localhost:8080/nginx-health > /dev/null 2>&1; then
           echo "RECOVERY: Nginx is healthy again." | tee -a "$LOG_FILE"
        else
           echo "ERROR: Ansible completed, but Nginx health verification failed." | tee -a "$LOG_FILE"
           exit 1
        fi

    else

    echo "ERROR: Ansible recovery failed with exit code $ANSIBLE_STATUS." | tee -a "$LOG_FILE"
    exit 1

fi

fi
