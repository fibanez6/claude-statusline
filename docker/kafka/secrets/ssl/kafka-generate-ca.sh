#!/usr/bin/env bash

set -eu

VALIDITY_IN_DAYS=3650
TRUSTSTORE_CLIENT_LOCATION=kafka.client.truststore.jks
TRUSTSTORE_SERVER_LOCATION=kafka.server.truststore.jks
CA_KEY_LOCATION=ca-key
CA_CERT_LOCATION=ca-cert
PASSWORD=confluent

# Generate a CA that is simply a public-private key pair and certificate, and it is intended to sign other certificates.
openssl req -new -x509 -keyout $CA_KEY_LOCATION -out $CA_CERT_LOCATION -days $VALIDITY_IN_DAYS

# Add the generated CA to the clients’ truststore so that the clients can trust this CA:
keytool -keystore $TRUSTSTORE_CLIENT_LOCATION -alias CARoot -importcert -file $CA_CERT_LOCATION

# Add the generated CA to the brokers’ truststore so that the brokers can trust this CA.
keytool -keystore $TRUSTSTORE_SERVER_LOCATION -alias CARoot -importcert -file $CA_CERT_LOCATION

