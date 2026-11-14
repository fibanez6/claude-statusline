#!/bin/sh

# Start node_exporter
# /usr/bin/node_exporter \
  # --path.rootfs=/proc \
  # --collector.processes \
  # --collector.filesystem.mount-points-exclude=^/(sys|dev|host|etc)($$|/)' \
  # --web.config.file=/etc/node_exporter/configs/web-config.yml \
  # --web.listen-address=:9100

/tmp/node_exporter-files/node_exporter \
  --collector.processes \
  --collector.textfile.directory=/tmp/textfile \
  --web.listen-address=:9100