FROM mcr.microsoft.com/devcontainers/base:ubuntu

ARG JJ_VERSION=0.27.0

# Install JJ (Jujutsu) version control
RUN set -eux; \
    curl -fsSL "https://github.com/jj-vcs/jj/releases/download/v${JJ_VERSION}/jj-v${JJ_VERSION}-x86_64-unknown-linux-musl.tar.gz" \
    | tar xz -C /usr/local/bin; \
    chmod +x /usr/local/bin/jj; \
    jj --version

# Install Podman (daemonless container tool)
RUN apt-get update && \
    apt-get install -y podman buildah skopeo uidmap && \
    apt-get clean && \
    rm -rf /var/lib/apt/lists/*

# Configure Podman to use vfs storage (most compatible in nested containers)
RUN mkdir -p /etc/containers && \
    printf '[storage]\ndriver = "vfs"\n' > /etc/containers/storage.conf

# Configure subuid/subgid for rootless podman
RUN echo "vscode:100000:65536" >> /etc/subuid && \
    echo "vscode:100000:65536" >> /etc/subgid
