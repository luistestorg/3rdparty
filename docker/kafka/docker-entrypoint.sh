#!/bin/bash
set -e

# Configuration via environment variables
KAFKA_CONF_FILE="${KAFKA_HOME}/config/server.properties"

# Function to update config
update_config() {
    local key="$1"
    local value="$2"
    if grep -q "^${key}=" "$KAFKA_CONF_FILE"; then
        sed -i "s|^${key}=.*|${key}=${value}|" "$KAFKA_CONF_FILE"
    else
        echo "${key}=${value}" >> "$KAFKA_CONF_FILE"
    fi
}

# Apply environment variables to config
# KAFKA_CFG_* environment variables are converted to properties
for var in $(env | grep '^KAFKA_CFG_' | cut -d= -f1); do
    key=$(echo "$var" | sed 's/^KAFKA_CFG_//' | tr '[:upper:]' '[:lower:]' | tr '_' '.')
    value="${!var}"
    update_config "$key" "$value"
done

# Set broker.id from KAFKA_BROKER_ID if provided
if [[ -n "${KAFKA_BROKER_ID:-}" ]]; then
    update_config "broker.id" "$KAFKA_BROKER_ID"
fi

# Set zookeeper.connect if provided
if [[ -n "${KAFKA_ZOOKEEPER_CONNECT:-}" ]]; then
    update_config "zookeeper.connect" "$KAFKA_ZOOKEEPER_CONNECT"
fi

# Set listeners if provided
if [[ -n "${KAFKA_LISTENERS:-}" ]]; then
    update_config "listeners" "$KAFKA_LISTENERS"
fi

if [[ -n "${KAFKA_ADVERTISED_LISTENERS:-}" ]]; then
    update_config "advertised.listeners" "$KAFKA_ADVERTISED_LISTENERS"
fi

if [[ -n "${KAFKA_LISTENER_SECURITY_PROTOCOL_MAP:-}" ]]; then
    update_config "listener.security.protocol.map" "$KAFKA_LISTENER_SECURITY_PROTOCOL_MAP"
fi

if [[ -n "${KAFKA_INTER_BROKER_LISTENER_NAME:-}" ]]; then
    update_config "inter.broker.listener.name" "$KAFKA_INTER_BROKER_LISTENER_NAME"
fi

# Set log dirs
if [[ -n "${KAFKA_LOG_DIRS:-}" ]]; then
    update_config "log.dirs" "$KAFKA_LOG_DIRS"
else
    update_config "log.dirs" "/var/lib/kafka/data"
fi

# Auto create topics
if [[ -n "${KAFKA_AUTO_CREATE_TOPICS_ENABLE:-}" ]]; then
    update_config "auto.create.topics.enable" "$KAFKA_AUTO_CREATE_TOPICS_ENABLE"
fi

echo "===> Starting Kafka..."
echo "===> Broker ID: $(grep '^broker.id=' $KAFKA_CONF_FILE | cut -d= -f2)"
echo "===> ZooKeeper: $(grep '^zookeeper.connect=' $KAFKA_CONF_FILE | cut -d= -f2)"

exec "$@"