#!/bin/bash

# Define output file path (modify as needed)
OUTPUT_FILE="/tmp/textfile/prometheus_metrics.prom"

system_metrics=()
cpu_time_metrics=()
memory_rss_metrics=()

# Function to extract process name from stat file
get_process_group() {
  local pid="$1"
  head -n 1 "/proc/$pid/cmdline" | tr '\0' '\n' | head -n 1 | cut -d ' ' -f1
}

# Function to extract specific metric from stat file
get_stat_value() {
  local pid="$1"
  local metric_index="$2"
  awk '{print $'"$((metric_index + 1))"'}' "/proc/$pid/stat"
}

print_system_metrics() {
  echo "# HELP node_process_system System time spent by process"
  echo "# TYPE node_process_system gauge"
  for metric in "${system_metrics[@]}"; do
    echo "$metric"
  done
}

print_cpu_time_metrics() {
  echo "# HELP node_process_cpu_time Total CPU time spent by process"
  echo "# TYPE node_process_cpu_time gauge"
  for metric in "${cpu_time_metrics[@]}"; do
    echo "$metric"
  done
}

print_memory_rss_metrics() {
  echo "# HELP node_process_memory_rss Resident Set Size (memory used) by process"
  echo "# TYPE node_process_memory_rss gauge"
  for metric in "${memory_rss_metrics[@]}"; do
    echo "$metric"
  done
}

get_process_metrics() {
  # Loop through all processes under /proc
  for pid in /proc/[0-9]*/; do

    pid=$(echo "$pid" | cut -d '/' -f 3)

    # Get process name
    process_group=$(get_process_group "$pid")

    # Skip processes without a name
    if [[ -z "$process_group" ]]; then
      continue
    fi

    # Extract relevant metrics (modify as needed)
    process_name=$(get_stat_value "$pid" 1 | sed 's/[()]//g')
    user=$(get_stat_value "$pid" 2)
    system=$(get_stat_value "$pid" 3)
    cpu_time=$(get_stat_value "$pid" 14 + get_stat_value "$pid" 15)
    memory_rss=$(get_stat_value "$pid" 24)
  
    system_metrics+=("node_process_system{groupname=\"$process_group\", user=\"$user\", name=\"$process_name\",  pid=\"$pid\"} $system")
    cpu_time_metrics+=("node_process_cpu_time{groupname=\"$process_group\", user=\"$user\", name=\"$process_name\",  pid=\"$pid\"} $cpu_time")
    memory_rss_metrics+=("node_process_memory_rss{groupname=\"$process_group\", user=\"$user\", name=\"$process_name\",  pid=\"$pid\"} $memory_rss")

  done
}

get_process_metrics

# Open output file for writing
exec > "$OUTPUT_FILE"

# PRINT
print_system_metrics
print_cpu_time_metrics
print_memory_rss_metrics

echo "# End of process metrics"

# Close output file
exec > /dev/tty
