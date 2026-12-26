FROM node:24-trixie-slim

# Orca release to install: "latest" or a version such as 1.4.323
ARG ORCA_VERSION=latest
# npm packages of the agents to include
ARG AGENTS="@anthropic-ai/claude-code @openai/codex"
# Extra Debian packages your projects need, e.g. "python3 build-essential"
ARG EXTRA_APT=""

RUN apt-get update \
 && apt-get install -y --no-install-recommends \
      bash ca-certificates curl git less openssh-client procps ripgrep $EXTRA_APT \
 && rm -rf /var/lib/apt/lists/*

RUN set -eu; \
    arch=$(uname -m | sed 's/x86_64/x64/; s/aarch64/arm64/'); \
    repo=https://github.com/stablyai/orca/releases; \
    if [ "$ORCA_VERSION" = latest ]; then base=$repo/latest/download; \
    else base=$repo/download/v$ORCA_VERSION; fi; \
    cd /tmp; \
    curl -fsSLO "$base/orca-server-linux-$arch.tar.gz" -O "$base/orca-server-sha256sums.txt"; \
    sha256sum --check --ignore-missing orca-server-sha256sums.txt; \
    mkdir -p /opt/orca-server; \
    tar -xzf "orca-server-linux-$arch.tar.gz" -C /opt/orca-server --strip-components=1; \
    ln -s /opt/orca-server/bin/orca-ide /usr/local/bin/orca-ide; \
    rm orca-server-*

RUN npm install -g $AGENTS && npm cache clean --force

ENV ORCA_PORT=6768 SHELL=/bin/bash
USER node
WORKDIR /home/node

HEALTHCHECK --interval=30s --timeout=5s --start-period=30s \
  CMD bash -c 'exec 3<>"/dev/tcp/127.0.0.1/$ORCA_PORT"'

CMD ["sh", "-c", "exec orca-ide serve --supervise --no-pairing --port \"$ORCA_PORT\""]
