#!/bin/bash

# Define the process PID (change this to your desired PID)
PID=9  # Replace with the actual process PID

# Define the output file for metrics
PROM_FILE="/tmp/textfile/prometheus_metrics.prom"

# Function to extract specific fields from /proc/<PID>/stats
get_stat_value() {
  local field_number="$1"
  cat /proc/$PID/stat | awk '{print $'"$field_number"'}'
}

# Function to generate Prometheus metric
generate_metric() {
  local metric_name="$1"
  local metric_value="$2"
  local help_message="$3"
  echo "# HELP $metric_name $help_message" >> "$PROM_FILE"
  echo "$metric_name $metric_value" >> "$PROM_FILE"
}

# Gather metrics from /proc/<PID>/stats
user_time=$(get_stat_value 14)
system_time=$(get_stat_value 15)
cpu_time=$((user_time + system_time))
read_bytes=$(get_stat_value 17)
write_bytes=$(get_stat_value 18)

# Generate Prometheus metrics
generate_metric "process_cpu_seconds_total" "$cpu_time" "Total CPU time spent by process (user + system time)"
generate_metric "process_read_bytes_total" "$read_bytes" "Total bytes read by process"
generate_metric "process_write_bytes_total" "$write_bytes" "Total bytes written by process"

# (Optional) Reload Prometheus configuration to pick up the updated metrics file
# This might require additional configuration depending on your setup
# curl -X POST http://localhost:9090/-/reload

echo "Metrics written to: $PROM_FILE"

exit 0
