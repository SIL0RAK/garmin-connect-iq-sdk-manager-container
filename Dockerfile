FROM ubuntu:22.04

ARG DEBIAN_FRONTEND=noninteractive
ARG UID=1000
ARG GID=1000

RUN apt-get update && apt-get install -y --no-install-recommends \
    bash \
    ca-certificates \
    curl \
    libcurl4 \
    libcanberra-gtk3-module \
    libcanberra-gtk-module \
    packagekit-gtk3-module \
    unzip \
    openjdk-17-jre-headless \
    libfreetype6 \
    libglib2.0-0 \
    libgtk-3-0 \
    libice6 \
    libsm6 \
    libx11-6 \
    libxext6 \
    libxi6 \
    libxrender1 \
    libxtst6 \
    libxxf86vm1 \
    libwebkit2gtk-4.0-37 \
    xvfb \
    && rm -rf /var/lib/apt/lists/*

RUN groupadd -g ${GID} ciq && useradd -m -u ${UID} -g ${GID} -s /bin/bash ciq

COPY ciq-sdkmanager.sh /usr/local/bin/ciq-sdkmanager
COPY ciq-download-sdk.sh /usr/local/bin/ciq-download-sdk
RUN chmod +x /usr/local/bin/ciq-sdkmanager /usr/local/bin/ciq-download-sdk

USER ciq
WORKDIR /workspace
ENTRYPOINT ["/usr/local/bin/ciq-sdkmanager"]
