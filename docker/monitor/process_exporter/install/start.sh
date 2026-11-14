#!/bin/sh

# Start  process_exporter
# /usr/bin/process-exporter \
#   --config.path /etc/process_exporter/configs/process-config.yaml \
#   --web.listen-address=:9256

/tmp/process_exporter-files/process-exporter \
  --config.path /etc/process_exporter/configs/process-config.yaml \
  --web.listen-address=:9256