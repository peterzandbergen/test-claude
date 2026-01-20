FROM mcr.microsoft.com/devcontainers/base:ubuntu

ARG JJ_VERSION=0.27.0

# Install JJ (Jujutsu) version control
RUN set -eux; \
    curl -fsSL "https://github.com/jj-vcs/jj/releases/download/v${JJ_VERSION}/jj-v${JJ_VERSION}-x86_64-unknown-linux-musl.tar.gz" \
    | tar xz -C /usr/local/bin; \
    chmod +x /usr/local/bin/jj; \
    jj --version
