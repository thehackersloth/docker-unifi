#!/bin/bash
set -e

echo "=== UniFi Network Controller Starting ==="

# Ensure data directories exist with correct permissions
mkdir -p /var/lib/unifi /var/log/unifi /var/run/unifi
chown -R unifi:unifi /var/lib/unifi /var/log/unifi /var/run/unifi

# Start MongoDB
echo "Starting MongoDB..."
mkdir -p /var/lib/mongodb /var/log/mongodb
chown -R mongodb:mongodb /var/lib/mongodb /var/log/mongodb
mongod --fork --logpath /var/log/mongodb/mongod.log --dbpath /var/lib/mongodb --bind_ip 127.0.0.1

# Wait for MongoDB to be ready
echo "Waiting for MongoDB..."
for i in {1..30}; do
    if mongosh --eval "db.adminCommand('ping')" &>/dev/null; then
        echo "MongoDB is ready."
        break
    fi
    sleep 1
done

# Start UniFi
echo "Starting UniFi Network Controller..."
cd /usr/lib/unifi

# Run UniFi as unifi user
exec gosu unifi java \
    -Xmx1024M \
    -Djava.awt.headless=true \
    -Dfile.encoding=UTF-8 \
    -jar /usr/lib/unifi/lib/ace.jar start
