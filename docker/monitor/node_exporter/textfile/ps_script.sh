#!/bin/bash

# Define output file
OUTPUT_FILE="/tmp/textfile/prometheus_metrics.prom"

# Clear output file before starting
rm -f "$OUTPUT_FILE"

# Loop through running processes
for pid in $(pgrep -a); do
  # Get process information
  process_name=$(ps -p "$pid" -o comm=)
  service_name=${process_name%%:*}  # Extract service name before colon

  # Skip system processes
  if [[ "$service_name" =~ ^[a-z0-9]+$ ]]; then
    continue
  fi

  # Get process uptime
  uptime=$(ps -p "$pid" -o lstart=)

  # Generate metric in Prometheus format
  echo "# HELP process_uptime_seconds Uptime of process $process_name in seconds" >> "$OUTPUT_FILE"
  echo "process_uptime_seconds{group=\"$service_name\", name=\"$process_name\"} $(($(date +%s) - $(date +%s -d "$uptime")))">> "$OUTPUT_FILE"
  echo "" >> "$OUTPUT_FILE"
done


echo "Metrics generated and saved to: $OUTPUT_FILE"
