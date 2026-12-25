# Independent Infrastructure Health Checks

## Overview

The health-check script monitors five infrastructure
services independently to improve fault isolation.

## Monitoring Architecture

- Nginx: Dedicated /nginx-health endpoint.
- FastAPI: Direct HTTP request inside its container.
- PostgreSQL: PostgreSQL pg_isready utility.
- Prometheus: Native health endpoint.
- Grafana: API health endpoint.

## Problem Identified

Previously, Nginx, FastAPI, and PostgreSQL checks
depended on the same application request path.

If FastAPI stopped, PostgreSQL could incorrectly
appear unavailable.

## Improvements

Each service now has an independent health check.

The script also maintains:
- Execution logs.
- Alert history.
- Alert state files.
- Duplicate alert prevention.
- Recovery event detection.

## Fault Isolation Test

FastAPI was deliberately stopped.

Results:

- Nginx: OK
- FastAPI: FAILED
- PostgreSQL: OK
- Prometheus: OK
- Grafana: OK

This confirmed that PostgreSQL remained healthy
while the application was unavailable.

## Recovery Test

FastAPI was restarted.

The monitoring script detected recovery and
recorded the event in alerts.log.

Observed incident duration: 73 seconds.

## Conclusion

Independent health checks improve service visibility,
fault isolation, and troubleshooting accuracy.
