import os
from datetime import datetime

LOG_FILE = "/opt/infrastructure/logs/alerts.log"
REPORT_FILE = "/opt/infrastructure/logs/incident-report.txt"

DATE_FORMAT = "%Y-%m-%d %H:%M:%S"

incidents = []

if not os.path.exists(LOG_FILE):
    print("Error: Alert log file not found.")
    exit(1)

with open(LOG_FILE, "r") as file:
    for line in file:
        line = line.strip()

        if "ALERT:" in line:
            timestamp_text = line[:19]
            service = line.split("ALERT:")[1].replace("is unavailable", "").strip().rstrip(":")

            incidents.append({
                "service": service,
                "start": datetime.strptime(timestamp_text, DATE_FORMAT),
                "recovery": None
            })

        elif "RECOVERY:" in line:
            timestamp_text = line[:19]
            service = line.split("RECOVERY:")[1].replace("is healthy again", "").strip().rstrip(":")

            for incident in reversed(incidents):
                if incident["service"] == service and incident["recovery"] is None:
                    incident["recovery"] = datetime.strptime(timestamp_text, DATE_FORMAT)
                    break


report_lines = []

report_lines.append("========== INCIDENT REPORT ==========")
report_lines.append(f"Generated: {datetime.now().strftime(DATE_FORMAT)}")
report_lines.append("")

for incident in incidents:
    report_lines.append(f"Service: {incident['service']}")
    report_lines.append(f"Incident Start: {incident['start']}")

    if incident["recovery"]:
        duration = incident["recovery"] - incident["start"]
        report_lines.append(f"Recovery Time: {incident['recovery']}")
        report_lines.append(f"Downtime: {duration.total_seconds()} seconds")
        report_lines.append("Status: RESOLVED")
    else:
        report_lines.append("Recovery Time: Not recorded")
        report_lines.append("Downtime: Unknown")
        report_lines.append("Status: UNRESOLVED")

    report_lines.append("-------------------------------------")

report_lines.append("")

resolved_count = sum(1 for incident in incidents if incident["recovery"] is not None)
unresolved_count = len(incidents) - resolved_count

report_lines.append(f"Total incidents: {len(incidents)}")
report_lines.append(f"Resolved incidents: {resolved_count}")
report_lines.append(f"Unresolved incidents: {unresolved_count}")

report_text = "\n".join(report_lines)

print(report_text)

with open(REPORT_FILE, "w") as report:
    report.write(report_text + "\n")

print(f"\nReport saved to: {REPORT_FILE}")
