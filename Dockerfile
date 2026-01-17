# UniFi Network Controller on Ubuntu
FROM ubuntu:20.04

LABEL maintainer="docker-unifi"
LABEL description="UniFi Network Controller on Ubuntu"

ENV DEBIAN_FRONTEND=noninteractive
ENV UNIFI_HTTP_PORT=8080
ENV UNIFI_HTTPS_PORT=8443

# Install dependencies and add OpenJDK PPA for Java 17
RUN apt-get update && apt-get install -y \
    apt-transport-https \
    ca-certificates \
    curl \
    gnupg \
    wget \
    software-properties-common \
    libcap2-bin \
    procps \
    gosu \
    && add-apt-repository -y ppa:openjdk-r/ppa \
    && apt-get update \
    && apt-get install -y openjdk-17-jre-headless \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

# Add MongoDB 4.4 repo (UniFi requires MongoDB 4.4)
RUN curl -fsSL https://www.mongodb.org/static/pgp/server-4.4.asc | gpg --dearmor -o /usr/share/keyrings/mongodb-archive-keyring.gpg \
    && echo "deb [arch=amd64 signed-by=/usr/share/keyrings/mongodb-archive-keyring.gpg] https://repo.mongodb.org/apt/ubuntu focal/mongodb-org/4.4 multiverse" > /etc/apt/sources.list.d/mongodb-org-4.4.list

# Add UniFi repo
RUN curl -fsSL https://dl.ui.com/unifi/unifi-repo.gpg | gpg --dearmor -o /usr/share/keyrings/unifi-archive-keyring.gpg \
    && echo "deb [arch=amd64 signed-by=/usr/share/keyrings/unifi-archive-keyring.gpg] https://www.ui.com/downloads/unifi/debian stable ubiquiti" > /etc/apt/sources.list.d/unifi.list

# Install MongoDB and UniFi
RUN apt-get update && apt-get install -y \
    mongodb-org \
    unifi \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

# Copy entrypoint script
COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

# Volumes for persistent data
VOLUME ["/var/lib/unifi", "/var/log/unifi"]

# UniFi ports
# 8080  - Device inform
# 8443  - Web UI (HTTPS)
# 8880  - HTTP portal redirect
# 8843  - HTTPS portal redirect
# 6789  - Speed test
# 3478  - STUN
# 10001 - Device discovery
EXPOSE 8080 8443 8880 8843 6789 3478/udp 10001/udp

ENTRYPOINT ["/entrypoint.sh"]
