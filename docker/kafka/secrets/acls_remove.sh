#!/bin/bash

docker exec -i local-kafka-1 kafka-acls --authorizer-properties zookeeper.connect=zookeeper:2181 --remove --allow-principal "User:CN=$1,OU=TEST,O=CONFLUENT,L=PaloAlto,ST=Ca,C=US" --group '*' --topic mach-dlq