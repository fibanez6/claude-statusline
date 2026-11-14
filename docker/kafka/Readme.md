
# Docker-compose

The docker-compose contains 5 services:

- **kafka**: A distributed streaming platform. 
[More info](https://kafka.apache.org/)
- **kafka-rest-proxy**: A RESTful interface to a Kafka cluster, making it easy to produce and consume messages, 
view the state of the cluster, and perform administrative actions without using the native Kafka 
protocol or clients. 
[More info](https://docs.confluent.io/current/kafka-rest/index.html)
- **kafka-topics-ui**: UI for viewing Kafka Topics config and data using kafka-rest. 
[More info](https://hub.docker.com/r/landoop/kafka-topics-ui/)


## Local deploy scripts
 
### [Optional] Update your /etc/hosts
Maybe, you are interested to update your /etc/hosts file with:
```
127.0.0.1     kafka
``` 
into your host file `/etc/hosts`
```
##
# Host Database
#
# localhost is used to configure the loopback interface
# when the system is booting.  Do not change this entry.
##
127.0.0.1       localhost
127.0.0.1       kafka
255.255.255.255 broadcasthost
::1             localhost
```

### 1. Login into AWS to pull ECR images to local machine

Please, follow the instruction from 
'[How to pull images from ECR to local machine](https://confluence.ipttools.info/display/PIT/How+to+pull+images+from+ECR+to+local+machine)' 
confluent page.

### 2. Run the containers
Then go into the docker-compose directory in this project and run

```
# All services
docker-compose up
```

or run with selected services
```
docker-compose up kafka kafka-topics-ui
```


This will start images containing kafka (inc zookeeper), ess, kafka-rest-proxy and kafka-topic-ui apps.
```
Creating network "docker-compose_default" with the default driver
Creating docker-compose_kafka_1  ... done
Creating docker-compose_kafka-rest-proxy_1 ... done
Creating docker-compose_kafka-topics-ui_1  ... done
```


### when you want to shutdown
```
docker-compose down 
```
It will display the following:
```
Removing docker-compose_kafka-topics-ui_1  ... done
Removing docker-compose_kafka-rest-proxy_1 ... done
Removing docker-compose_kafka_1            ... done
Removing network docker-compose_default
```

### 3. The Topic UI

Open your favorite internet browser and go to 'http://localhost:18000'

At the startup, it could show an error related to 'kafka-rest-proxy', please refresh the page 
after a few seconds.

### Some useful docker commands

```
docker ps
```
will show containers (running only)

```
docker ps -a
```
containers including stopped

You can combine the output of these commands (using the -q flag to only get the ids back )

for example
```
docker stop $(docker ps -aq)
```

remove containers
```
docker rm $(docker ps -aq)
```

remove images with the rmi command
```
docker rmi <image>
```

### Some useful kafka commands

To check if the message has been pushed to Kafka topic, download the Kafka scripts from [here](https://kafka.apache.org/quickstart#quickstart_download) and run the following command:
```
${KAFKA_PATH}bin/kafka-console-consumer.sh --bootstrap-server localhost:9092 --topic <topic-name>  --from-beginning