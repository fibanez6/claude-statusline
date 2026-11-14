#!/bin/bash

docker exec -i local-kafka-1 kafka-acls --authorizer-properties zookeeper.connect=zookeeper:2181 --list