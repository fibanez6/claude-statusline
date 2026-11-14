
# Monitoring Stack

* [Monitoring a Linux host with Prometheus, Node Exporter, and Docker Compose](https://grafana.com/docs/grafana-cloud/send-data/metrics/metrics-prometheus/prometheus-config-examples/docker-compose-linux/)
* [Grafana Setup](https://grafana.com/docs/grafana/latest/setup-grafana/installation/docker/)
* [Grafana Dashboards](https://grafana.com/grafana/dashboards/)
* [Textfile Collector Example Scripts](https://github.com/prometheus-community/node-exporter-textfile-collector-scripts)
* [Prometheus Pushgateway](https://github.com/prometheus/pushgateway)
* [Prometheus Process Exporter Setup](https://developer.couchbase.com/tutorial-process-exporter-setup)
* [Node Exporter installation on Linux/Ubuntu](https://medium.com/@abdullah.eid.2604/node-exporter-installation-on-linux-ubuntu-8203d033f69c)
* [Node Exporter Web configuration](https://github.com/prometheus/exporter-toolkit/blob/master/docs/web-configuration.md)


## Deploy

To deploy the monitoring stack, use the Docker CLI in the same folder as your docker-compose.yml to run the following command (the -d causes the containers to run in the background): 
```bash
docker-compose -f monitoring-stack-compose.yaml up -d
```

Start a profile
```bash
docker-compose -f monitoring-stack-compose.yaml --profile node-exporter up -d
docker-compose -f monitoring-stack-compose.yaml --profile process-exporter up -d
```

If you run the `docker ps -a` command,  you should see three running containers:
```bash
docker ps -a
```

## Prometheus configuration file
In this step, you’ll configure Prometheus to scrape node-exporter metrics and ship them to Grafana Cloud. We’ll configure the following sections:

* **global**: Global Prometheus config defaults. In this example, we set the scrape_interval for scraping metrics from configured jobs to 15 seconds.
* **scrape_configs**: Defined scrape jobs.
* **remote_write**: Configuration for Prometheus to send scraped metrics to a remote endpoint.

## Grafana UI

Go to:

```text
http://localhost:3000/
```

If the Anonymous authentication is disabled, then:

* **User**: admin
* **Password**: admin

### Importing Datasources

```bash
for i in grafana/provisioning/datasources/*; do \
  curl -X "POST" "http://localhost:3000/api/datasources"  \
    --user admin:admin \
    --header "Content-Type: application/json" \
    --data @$i
done
```

### Importing Dashboards

```bash
for i in grafana/provisioning/dashboards/*; do \
  curl -X "POST" "http://localhost:3000/api/dashboards/db"  \
    --user admin:admin \
    --header "Content-Type: application/json" \
    --data @$i
done
```

## Prometheus UI
```text
http://localhost:9093/
http://localhost:9093/metrics
```

### Setup Prometheus datasource in Grafana

Set the connection:
```
Connection url: http://host.docker.internal:9093
```
![Setup Prometheus datasource in Grafana](./img/prometheus_datasource_setup.png)


## Node-exporter
See logs:
```bash
docker-compose -f monitoring-stack-compose.yaml logs -f node-exporter
```
![Node Exporter Logs](./img/node_exporter_logs.png)

SSH Access:
```bash
docker exec -it node-exporter /bin/sh
```

### Textfile Collector

The textfile collector is similar to the Pushgateway, in that it allows exporting of statistics from batch jobs. It can also be used to export static metrics, such as what role a machine has. The Pushgateway should be used for service-level metrics. The textfile module is for metrics that are tied to a machine.

To use it, set the `--collector.textfile.directory` flag on the node_exporter commandline. The collector will parse all files in that directory matching the glob `*.prom` using the text format. Note: Timestamps are not supported.

## Process exporter

Start:
```bash
/bin/grafana-agent --config.file=/etc/agent/agent.yaml --metrics.wal-directory=/etc/agent/data
```