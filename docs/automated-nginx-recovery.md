# Automated Nginx Recovery

## 1. Overview

This project implements an automated Nginx monitoring and recovery workflow using Bash, Ansible, and Docker Compose.

A Bash script independently monitors Nginx through an HTTP health endpoint. If Nginx becomes unavailable, the script automatically launches an Ansible recovery playbook.

The workflow is scheduled through cron and records monitoring and recovery events in a log file.

## 2. Architecture

Components:

1. Bash monitoring and recovery script.
2. Nginx independent health endpoint.
3. Ansible recovery playbook.
4. Docker Compose service management.
5. Cron scheduling.
6. Recovery logs.

Workflow:

Cron → Bash Monitoring → Failure Detection → Ansible Recovery → HTTP Verification → Recovery Log

## 3. Health Monitoring

Monitoring script:

`/opt/infrastructure/scripts/auto-recover-nginx.sh`

Health endpoint:

`http://localhost:8080/nginx-health`

The script checks Nginx independently.

- If healthy, no recovery action is required.
- If unavailable, Ansible recovery starts automatically.

A file lock using `flock` prevents concurrent executions.

## 4. Ansible Recovery

Playbook:

`/opt/infrastructure/ansible/recover-nginx.yml`

The playbook:

- Checks running Docker Compose services.
- Starts Nginx if its container is stopped.
- Checks the Nginx health endpoint.
- Restarts Nginx if it is running but unhealthy.
- Verifies the final HTTP response.

Ansible execution has a 60-second timeout.

The Bash script records timeout and execution failures using explicit non-zero exit codes.

## 5. Automatic Scheduling

Cron configuration:

```cron
* * * * * /opt/infrastructure/scripts/auto-recover-nginx.sh
```

The script executes every minute without manual intervention.

## 6. Incident Simulation

A controlled outage was simulated using:

```bash
sudo docker compose stop nginx
```

Cron detected the outage during its next execution.

The monitoring script launched Ansible, which successfully started the stopped Nginx container.

## 7. Recovery Verification

The automated recovery test confirmed:

- Nginx outage detected at 16:04.
- Ansible recovery started automatically.
- Nginx container started successfully.
- Ansible completed with `failed=0`.
- Final health verification succeeded.
- HTTP endpoint returned `200 OK`.
- Subsequent cron executions reported Nginx healthy.

Successful response:

`nginx is healthy`

## 8. Logging

Log file:

`/opt/infrastructure/logs/auto-recovery.log`

Records include:

- Execution timestamps.
- Health-check results.
- Failure alerts.
- Ansible execution output.
- Recovery verification.
- Timeout and failure messages.

## 9. Limitations

- Recovery currently covers Nginx only.
- External notifications are not configured.
- The Ansible inventory uses a local connection in this lab environment rather than a separate remote server.
- A successful Nginx health check confirms the Nginx endpoint, not the health of every application dependency.

## 10. Skills Demonstrated

- Linux administration and troubleshooting.
- Bash scripting.
- Ansible automation.
- Docker Compose.
- Cron scheduling.
- HTTP health checks.
- Automated incident detection and recovery.
- Process locking and timeout handling.
- Logging and technical documentation.
