#!/bin/sh

VERSION=0.8.2
ARTIFACT=process-exporter-$VERSION.linux-amd64

# Download
wget https://github.com/ncabatoff/process-exporter/releases/download/v$VERSION/$ARTIFACT.tar.gz -P /tmp

# install
cd /tmp
tar -xvf $ARTIFACT.tar.gz
mv $ARTIFACT process_exporter-files
# cp process_exporter-files/process-exporter /usr/bin/

# rm -rf process_exporter-files

# Create a service
# cp /etc/process_exporter/install/process_exporter.service /usr/lib/systemd/system/process_exporter.service
# chmod 664 /usr/lib/systemd/system/process_exporter.service

# Reload the systemd service 
# systemctl daemon-reload

# Start the systemd service 
# systemctl start process_exporter

# Check the Process Exporter service status
# systemctl status process_exporter

# Configure process_exporter to start at boot
# systemctl enable process_exporter.service
