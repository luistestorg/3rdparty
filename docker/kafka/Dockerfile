FROM eclipse-temurin:17-jre-jammy

EXPOSE 9092

USER root

ENV KAFKA_HOME=/opt/kafka \
    KAFKA_CONF_DIR=/opt/kafka/config

ARG KAFKA_VERSION=3.7.0
ARG SCALA_VERSION=2.13

LABEL org.label-schema.name="kafka" \
      org.label-schema.description="Apache Kafka" \
      org.label-schema.vcs-url="https://github.com/apache/kafka" \
      maintainer="Apache Kafka"

# Install dependencies
RUN set -eux; \
    apt-get update; \
    apt-get install -y --no-install-recommends \
        curl \
        gnupg \
        netcat-openbsd \
        procps \
        bash \
        jq; \
    rm -rf /var/lib/apt/lists/*

# Create kafka user
RUN groupadd -r kafka --gid=1000 && \
    useradd -r -g kafka --uid=1000 -d /opt/kafka kafka

# Download and install Kafka
RUN set -eux; \
    curl -fsSL "https://archive.apache.org/dist/kafka/${KAFKA_VERSION}/kafka_${SCALA_VERSION}-${KAFKA_VERSION}.tgz" -o /tmp/kafka.tgz; \
    curl -fsSL "https://archive.apache.org/dist/kafka/${KAFKA_VERSION}/kafka_${SCALA_VERSION}-${KAFKA_VERSION}.tgz.asc" -o /tmp/kafka.tgz.asc; \
    curl -fsSL https://downloads.apache.org/kafka/KEYS -o /tmp/KEYS; \
    gpg --import /tmp/KEYS; \
    gpg --batch --verify /tmp/kafka.tgz.asc /tmp/kafka.tgz; \
    mkdir -p /opt/kafka; \
    tar -xzf /tmp/kafka.tgz -C /opt/kafka --strip-components=1; \
    rm -rf /tmp/kafka.tgz /tmp/kafka.tgz.asc /tmp/KEYS ~/.gnupg

# Create directories
RUN mkdir -p /var/lib/kafka/data /var/log/kafka /etc/kafka/secrets && \
    chown -R kafka:kafka /opt/kafka /var/lib/kafka /var/log/kafka /etc/kafka

COPY --chown=kafka:kafka docker-entrypoint.sh /opt/kafka/
RUN chmod +x /opt/kafka/docker-entrypoint.sh

USER kafka
WORKDIR /opt/kafka

VOLUME ["/var/lib/kafka/data", "/etc/kafka/secrets"]

ENTRYPOINT ["/opt/kafka/docker-entrypoint.sh"]
CMD ["kafka-server-start.sh", "config/server.properties"]