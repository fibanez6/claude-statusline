#!/bin/sh


cqlsh_cmd='cqlsh cassandra-seed 9042'

# ---------------- CYCLING --------------- #
keySpace=cycling
table_test=test
table_sensorlocation=sensors_locations

echo "Deleting keyspace..."
$cqlsh_cmd -e "DROP KEYSPACE IF EXISTS $keySpace;"

echo "Creating '$keySpace' keyspace and table..."
$cqlsh_cmd -e "CREATE KEYSPACE IF NOT EXISTS $keySpace WITH REPLICATION = {'class' : 'SimpleStrategy',    'replication_factor' : 2 };"
$cqlsh_cmd -e "CREATE TABLE IF NOT EXISTS $keySpace.$table_test (sensor_id uuid, registered_at timestamp, temperature int, location text, PRIMARY KEY ((sensor_id), registered_at)) WITH CLUSTERING ORDER BY (registered_at DESC);"
$cqlsh_cmd -e "CREATE TABLE IF NOT EXISTS $keySpace.$table_sensorlocation (bucket text, location text, sensor_id uuid, PRIMARY KEY((bucket), location));"

$cqlsh_cmd -e "insert into $keySpace.$table_sensorlocation (bucket, location, sensor_id) values ('default', 'kitchen', 99051fe9-6a9c-46c2-b949-38ef78858dd0);";
$cqlsh_cmd -e "insert into $keySpace.$table_sensorlocation (bucket, location, sensor_id) values ('default', 'bedroom', 99051fe9-6a9c-46c2-b949-38ef78858dd1);";

echo "Describing keyspace..."
$cqlsh_cmd -e "DESCRIBE KEYSPACE $keySpace"


# ---------------- MYSTIKO --------------- #
keySpace=mystiko
table_sign=signature
table_doc=documents

echo "Creating '$keySpace' keyspace and table..."
$cqlsh_cmd -e "CREATE KEYSPACE IF NOT EXISTS $keySpace WITH replication = {'class':'NetworkTopologyStrategy','DC1':'2'}"
$cqlsh_cmd -e "CREATE TYPE IF NOT EXISTS $keySpace.$table_sign (signer TEXT, comment TEXT, timestamp BIGINT,);"
$cqlsh_cmd -e "CREATE TABLE IF NOT EXISTS $keySpace.$table_doc (id TIMEUUID, company TEXT, name TEXT, tags SET<TEXT>, signatures SET<frozen <signature>>, status TEXT, timestamp TIMESTAMP, PRIMARY KEY(company, id));"

echo "Describing keyspace..."
$cqlsh_cmd -e "DESCRIBE KEYSPACE $keySpace"