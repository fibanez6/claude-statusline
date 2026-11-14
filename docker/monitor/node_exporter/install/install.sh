#!/bin/sh

VERSION=1.8.0
ARTIFACT=node_exporter-$VERSION.linux-amd64

# Download
wget https://github.com/prometheus/node_exporter/releases/download/v$VERSION/$ARTIFACT.tar.gz -P /tmp

# install
cd /tmp
tar -xvf $ARTIFACT.tar.gz
mv $ARTIFACT node_exporter-files
# cp node_exporter-files/node_exporter /usr/bin/

# rm -rf node_exporter-files


# Create a service
# cp /etc/node_exporter/install/node_exporter.service /usr/lib/systemd/system/node_exporter.service

# Reload the systemd service 
# systemctl daemon-reload

# Start the systemd service 
# systemctl start node_exporter

# Check the Node Exporter service status
# systemctl status node_exporter

# Configure node_exporter to start at boot
# systemctl enable node_exporter