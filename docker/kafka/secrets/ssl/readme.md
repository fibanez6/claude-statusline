Creating SSL Keys and Certificates
=================================

https://docs.confluent.io/platform/current/security/security_tutorial.html#security-tutorial

https://stackoverflow.com/questions/54903381/kafka-failed-authentication-due-to-ssl-handshake-failed

## Generate the keys and certificates

You can use Java’s keytool utility for this process. Consult the Java documentation for more information on the commands and arguments.

1.- Generate the key and the certificate for each Kafka broker in the cluster. Generate the key into a keystore called kafka.server.keystore so that you can export and sign it later with CA. The keystore file contains the private key of the certificate; therefore, it needs to be kept safely.
```
./kafka-generate-keys.sh
```

result:
```
- kafka.server.keystore.jks
```

## Create your own Certificate Authority

2.- Generate a CA that is simply a public-private key pair and certificate, and it is intended to sign other certificates.
3.- Add the generated CA to the clients’ truststore so that the clients can trust this CA:
4.- Add the generated CA to the brokers’ truststore so that the brokers can trust this CA.

```
./kafka-generate-ca.sh

PASSWORD=confluent

Country Name (2 letter code) []:UK
State or Province Name (full name) []:
Locality Name (eg, city) []:
Organization Name (eg, company) []:
Organizational Unit Name (eg, section) []:
Common Name (eg, fully qualified host name) []:
Email Address []:
```
result:
```
- ca-cert (new)
- ca-key (new)
- ca-key
- kafka.client.truststore.jks (new)
- kafka.server.keystore.jks
- kafka.server.truststore.jks (new)
```

## Sign the certificate
5.- Export the certificate from the keystore:
6.- Sign it with the CA:
7.- Import both the certificate of the CA and the signed certificate into the broker keystore:
```
./kafka-generate-sign.sh

PASSWORD=confluent
```
Result
```
- ca-cert
- ca-cert.srl (new)
- ca-key
- cert-file (new)
- cert-signed (new)
- kafka.client.truststore.jks
- kafka.server.keystore.jks
- kafka.server.truststore.jks
```


## Summary
```
export PASSWORD=confluent

keytool -keystore kafka.server.keystore.jks -alias localhost -keyalg RSA -validity 3650 -genkey
openssl req -new -x509 -keyout ca-key -out ca-cert -days 3650
keytool -keystore kafka.client.truststore.jks -alias CARoot -importcert -file ca-cert
keytool -keystore kafka.server.truststore.jks -alias CARoot -importcert -file ca-cert
keytool -keystore kafka.server.keystore.jks -alias localhost -certreq -file cert-file
openssl x509 -req -CA ca-cert -CAkey ca-key -in cert-file -out cert-signed -days 3650 -CAcreateserial -passin pass:confluent
keytool -keystore kafka.server.keystore.jks -alias CARoot -importcert -file ca-cert
keytool -keystore kafka.server.keystore.jks -alias localhost -importcert -file cert-signed
```
Result
```
- ca-key
- ca-cert.srl
- ca-key
- cert-file
- cert-signed
- kafka.client.truststore.jks
- kafka.server.keystore.jks
- kafka.server.truststore.jks
```