#!/usr/bin/env bash

set -eu

VALIDITY_IN_DAYS=3650
TRUSTSTORE_SERVER_LOCATION=kafka.server.truststore.jks
CERT_LOCATION=cert-file
CERT_SIGNED_LOCATION=cert-signed
CA_PASSWORD=confluent

# Export the certificate from the keystore:
keytool -keystore $TRUSTSTORE_SERVER_LOCATION -alias localhost -certreq -file $CERT_LOCATION

# Sign it with the CA:
openssl x509 -req -CA ca-cert -CAkey ca-key -in $CERT_LOCATION -out $CERT_SIGNED_LOCATION -days $VALIDITY_IN_DAYS -CAcreateserial -passin pass:$CA_PASSWORD

# Import both the certificate of the CA and the signed certificate into the broker keystore:
keytool -keystore $TRUSTSTORE_SERVER_LOCATION -alias CARoot -importcert -file $CERT_LOCATION
keytool -keystore $TRUSTSTORE_SERVER_LOCATION -alias localhost -importcert -file $CERT_SIGNED_LOCATION
