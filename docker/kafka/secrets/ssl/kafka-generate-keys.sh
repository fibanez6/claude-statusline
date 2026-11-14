#!/usr/bin/env bash

set -eu

# With user prompts
#keytool -keystore kafka.server.keystore.jks -alias localhost -keyalg RSA -genkey

# Without user prompts, pass command line arguments
VALIDITY_IN_DAYS=3650
KEY_STORE_LOCATION=kafka.server.keystore.jks
KEY_STORE_PASSWORD=confluent
KEY_PASSWORD=confluent

#keytool -keystore kafka.server.keystore.jks -alias localhost -keyalg RSA -validity $VALIDITY_IN_DAYS -genkey -storepass $STORE_PASSWORD -keypass $KEY_PASSWORD -dname {distinguished-name} -ext SAN=DNS:{hostname}
keytool -keystore $KEY_STORE_LOCATION -alias localhost -keyalg RSA -validity $VALIDITY_IN_DAYS -genkey -storepass $KEY_STORE_PASSWORD -keypass $KEY_PASSWORD