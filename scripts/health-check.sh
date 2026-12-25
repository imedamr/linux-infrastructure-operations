#!/usr/bin/env bash

LOG_DIR="/opt/infrastructure/logs"
LOG_FILE="$LOG_DIR/health-check.log"
ALERT_FILE="$LOG_DIR/alerts.log"
ALERT_STATE_DIR="$LOG_DIR/alert-state"

mkdir -p "$LOG_DIR" "$ALERT_STATE_DIR"

exec > >(tee -a "$LOG_FILE") 2>&1

echo ""
echo "Execution time: $(date '+%Y-%m-%d %H:%M:%S')"

# Linux Infrastructure Operations Platform
# Independent Infrastructure Health Checks

CHECKS_FAILED=0

check_service() {
    SERVICE_NAME="$1"
    shift

    STATE_FILE="$ALERT_STATE_DIR/${SERVICE_NAME//:/}.state"

    if "$@" > /dev/null 2>&1; then
        printf "%-12s OK\n" "$SERVICE_NAME"

        if [ -f "$STATE_FILE" ]; then
            echo "$(date '+%Y-%m-%d %H:%M:%S') RECOVERY: $SERVICE_NAME is healthy again" | tee -a "$ALERT_FILE"
            rm -f "$STATE_FILE"
        fi
    else
        printf "%-12s FAILED\n" "$SERVICE_NAME"
        CHECKS_FAILED=1

        if [ ! -f "$STATE_FILE" ]; then
            echo "$(date '+%Y-%m-%d %H:%M:%S') ALERT: $SERVICE_NAME is unavailable" | tee -a "$ALERT_FILE"
            touch "$STATE_FILE"
        fi
    fi
}

echo "=================================="
echo " Infrastructure Health Check"
echo "=================================="

echo ""
echo "Checking infrastructure services..."

# Nginx: independent endpoint
check_service "Nginx:" curl -fsS --max-time 5 http://localhost:8080/nginx-health

# FastAPI: direct request inside its container
check_service "FastAPI:" docker compose -f /opt/infrastructure/compose.yaml exec -T api python -c "import urllib.request; urllib.request.urlopen('http://127.0.0.1:8000/health', timeout=5)"

# PostgreSQL: independent readiness check
check_service "PostgreSQL:" docker compose -f /opt/infrastructure/compose.yaml exec -T database pg_isready -U infrauser -d infrastructure

# Prometheus
check_service "Prometheus:" curl -fsS --max-time 5 http://localhost:9090/-/healthy

# Grafana
check_service "Grafana:" curl -fsS --max-time 5 http://localhost:3000/api/health

echo ""
echo "=================================="

if [ "$CHECKS_FAILED" -eq 0 ]; then
    echo "Overall Status: HEALTHY"
    exit 0
else
    echo "Overall Status: FAILURE"
    exit 1
fi
