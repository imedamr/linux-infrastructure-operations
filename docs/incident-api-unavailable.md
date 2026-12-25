# Incident Runbook: FastAPI Service Unavailable

## 1. Incident Overview

**Incident:** FastAPI application unavailable  
**Environment:** Linux Infrastructure Operations Platform  
**Services involved:** Nginx, FastAPI, PostgreSQL, Prometheus, Grafana  
**Severity:** Simulated service outage  
**Status:** Resolved

## 2. Incident Symptoms

During the incident simulation, the FastAPI container was intentionally stopped.

Observed symptoms:

- API requests through Nginx returned HTTP 502 Bad Gateway.
- Prometheus reported an error scraping `http://api:8000/metrics`.
- The FastAPI container appeared as stopped in Docker.
- PostgreSQL, Nginx, Prometheus and Grafana remained running.

## 3. Investigation

### Step 1: Check container status

```bash
sudo docker ps -a
```

Identified the FastAPI container as stopped.

### Step 2: Check application availability

```bash
curl -i http://localhost:8080/health
```

Result: HTTP 502 Bad Gateway.

### Step 3: Check monitoring

Opened the Prometheus Targets page:

`http://localhost:9090/targets`

The FastAPI target was unavailable while the Prometheus self-monitoring target remained UP.

### Step 4: Identify the cause

The FastAPI service had been intentionally stopped using:

```bash
sudo docker compose stop api
```

## 4. Root Cause

The FastAPI application container was stopped during a controlled incident simulation.

Nginx could not reach its upstream application, resulting in HTTP 502 responses. Prometheus could not scrape the application's metrics endpoint.

## 5. Resolution

Restarted the FastAPI service:

```bash
sudo docker compose start api
```

## 6. Recovery Verification

Tested the application through Nginx:

```bash
curl http://localhost:8080/
curl http://localhost:8080/health
curl http://localhost:8080/db-health
```

All three endpoints returned successful responses.

Also verified that the FastAPI target returned to UP in Prometheus.

## 7. Lessons Learned

- Docker container status helps identify unavailable services.
- Nginx HTTP 502 errors can indicate an unavailable upstream application.
- Prometheus helps detect monitoring and connectivity failures.
- Application logs and metrics support incident investigation.
- Recovery must be verified through application and database health checks.

## 8. Useful Troubleshooting Commands

```bash
sudo docker compose ps
sudo docker compose logs --tail=50 api
sudo docker compose start api
sudo docker compose stop api
curl -i http://localhost:8080/health
```

**Final Status:** Incident resolved. All tested application endpoints recovered successfully.

