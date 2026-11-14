#!/bin/sh

#Define where to output (typically a node_exporter text directory)
output_file="/tmp/prometheus_metrics.prom"

echo "output:: $output_file"

#Ensure file is empty before writing (prevents duplicate entries into metris)
> $output_file


while read -r PID USER TIME COMMAND; do
  if [[ $PID == "PID" ]]; then
     continue
  fi

  # var=$(awk '{print "custom_time_usage{process=\""$4"\", pid=\""$1"\"}", $3z}')

  process=$(echo $COMMAND  | head -n1 | cut -d " " -f1)
  echo "custom_time_usage{pid=\""$PID"\", process=\""$process"\"} 15.4" >> $output_file
done < <(ps aux  | tail -n +2 tmp)

