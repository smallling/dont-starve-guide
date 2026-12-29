FROM mcr.microsoft.com/devcontainers/base:1-bookworm

RUN apt-get update \
    && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
       lua5.1 make python3 \
    && rm -rf /var/lib/apt/lists/*
