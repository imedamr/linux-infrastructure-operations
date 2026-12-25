# Incident Reporting Automation

## Overview

This component uses Python to analyze infrastructure alert logs
and generate an incident report.

## Technologies

- Python 3.12
- Bash-generated alert logs
- Linux filesystem
- datetime module

## Script

Location:

scripts/incident-report.py

## Input

The script reads:

logs/alerts.log

It identifies two event types:

- ALERT: A service becomes unavailable.
- RECOVERY: A service becomes healthy again.

## Processing

The script:

1. Reads the alert log.
2. Extracts service names and timestamps.
3. Identifies incident start times.
4. Matches recovery events to the latest preceding unresolved alert for that service.
5. Calculates downtime for resolved incidents.
6. Counts resolved and unresolved incidents.
7. Generates a timestamped report.

## Output

Generated report:

logs/incident-report.txt

The report includes:

- Service name
- Incident start time
- Recovery time
- Downtime
- Incident status
- Total incident count
- Resolved incident count
- Unresolved incident count

## Execution

Run:

python3 scripts/incident-report.py

## Current Test Results

Three Grafana alerts were found in the test log.

- Total incidents: 3
- Resolved incidents: 1
- Unresolved incidents: 2
- Recorded downtime: 58 seconds

The two older incidents have no corresponding recovery records.

## Limitations

The report depends on the alert log containing complete and correctly
ordered events.

If a recovery event is missing, the incident is marked unresolved.

This is a local reporting tool. It does not send email or external
notifications.
