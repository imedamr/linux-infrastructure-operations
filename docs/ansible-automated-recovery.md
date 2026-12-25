# Automated Nginx Recovery with Ansible

## Overview

This procedure uses Ansible to detect whether the Nginx
container is running and start it if it is stopped.

## Environment

- Ubuntu 24.04
- Docker Engine
- Docker Compose
- Ansible Core 2.16.3
- Nginx container
- FastAPI application

## Recovery Process

1. Ansible checks which Docker Compose services are running.
2. It checks whether Nginx appears in the running service list.
3. If Nginx is not running, Ansible executes:
   `docker compose up -d --no-deps nginx`
4. Ansible verifies the application through HTTP.
5. The playbook expects HTTP status code 200.

## Controlled Incident Simulation

Nginx was manually stopped using:

`docker compose stop nginx`

The recovery playbook was then executed.

## Results

- Ansible detected that Nginx was stopped.
- The conditional recovery task executed successfully.
- Nginx started successfully.
- HTTP verification passed.
- No Ansible tasks failed.
- All five containers were subsequently confirmed running.

## Verification

The following command confirmed the final container state:

`docker compose ps`

All five services were running:
- Nginx
- FastAPI
- PostgreSQL
- Prometheus
- Grafana

## Limitations

The current playbook detects whether the Nginx container
is running. It does not detect every possible application
failure or an unhealthy container that is still running.

The HTTP verification checks the complete Nginx-to-FastAPI
request path, rather than Nginx independently.

## Conclusion

The controlled test demonstrated conditional service
recovery using Ansible and successful HTTP verification.
