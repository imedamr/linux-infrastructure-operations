# Linux Infrastructure Operations Platform

## Overview

A hands-on Linux infrastructure operations project designed to simulate real-world infrastructure support, monitoring, troubleshooting, and automated recovery.

The platform runs on Ubuntu and uses Docker Compose to deploy multiple services. It includes independent health checks, centralized monitoring, incident detection, automated Nginx recovery using Ansible, and Python-based incident reporting.

## Architecture

Client → Nginx → FastAPI → PostgreSQL

Monitoring:
Prometheus → Grafana

Automation:
Cron → Bash Health Checks → Ansible Recovery → Recovery Logs

## Technologies

- Ubuntu Linux
- Docker and Docker Compose
- Nginx
- Python and FastAPI
- PostgreSQL
- Prometheus
- Grafana
- Bash scripting
- Ansible
- Cron

## Main Features

- Multi-service containerized environment.
- Independent health checks for five services.
- Prometheus metrics collection.
- Grafana monitoring dashboard.
- Automated Nginx recovery using Ansible.
- Cron-based monitoring and recovery.
- Python incident reporting.
- Incident documentation and troubleshooting.

## Project Structure

- `app/` – FastAPI application.
- `nginx/` – Nginx configuration.
- `monitoring/` – Prometheus configuration.
- `ansible/` – Automation playbooks.
- `scripts/` – Bash and Python automation.
- `docs/` – Incident reports and technical documentation.
- `compose.yaml` – Docker Compose configuration.

## Monitoring and Recovery

The health-check script independently monitors:

- Nginx
- FastAPI
- PostgreSQL
- Prometheus
- Grafana

A separate automated recovery script checks Nginx every minute through cron.

If Nginx becomes unavailable, Ansible attempts recovery and verifies the HTTP health endpoint.

## Incident Simulations

The project includes controlled tests involving:

- FastAPI service unavailability.
- Grafana service unavailability.
- Nginx automatic recovery.

Each scenario was investigated, resolved, and documented.

## Limitations

- Ansible currently uses a local connection within the lab VM.
- Automated recovery currently covers Nginx.
- External alert notifications are not configured.

## Author

Linux Infrastructure Operations Lab Project

## Setup and Installation

### Requirements

- Ubuntu 24.04
- Docker Engine
- Docker Compose plugin
- Git

### 1. Clone the repository

```bash
git clone https://github.com/imedamr/linux-infrastructure-operations.git
cd linux-infrastructure-operations
```
## Architecture Diagram

```mermaid
flowchart TD
    Client[Client] --> Nginx[Nginx Reverse Proxy]
    Nginx --> API[FastAPI Application]
    API --> DB[(PostgreSQL Database)]

    API --> Prometheus[Prometheus]
    Prometheus --> Grafana[Grafana Dashboard]

    Cron[Cron Scheduler] --> Health[Bash Health Checks]
    Health --> Ansible[Ansible Recovery]
    Ansible --> Nginx
    Health --> Logs[Incident and Recovery Logs]
```

## Screenshots

### 1. Grafana Monitoring Dashboard

![Grafana Dashboard](screenshots/01-grafana-dashboard.PNG)

### 2. Prometheus Monitoring Targets

![Prometheus Targets](screenshots/02-prometheus-targets.PNG)

### 3. Docker Compose Services

![Docker Compose Services](screenshots/03-docker-compose-services.PNG)

### 4. Ansible Automated Recovery

![Ansible Automated Recovery](screenshots/04-ansible-automated-recovery.PNG)

### 5. Automated Nginx Recovery

![Automated Nginx Recovery](screenshots/05-automated-nginx-recovery.PNG)
