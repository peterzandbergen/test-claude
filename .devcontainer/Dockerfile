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
    apt-get install -y podman buildah skopeo fuse-overlayfs slirp4netns && \
    apt-get clean && \
    rm -rf /var/lib/apt/lists/*

# Configure Podman for rootless operation in container
RUN mkdir -p /etc/containers && \
    echo '[storage]' > /etc/containers/storage.conf && \
    echo 'driver = "overlay"' >> /etc/containers/storage.conf && \
    echo '[storage.options.overlay]' >> /etc/containers/storage.conf && \
    echo 'mount_program = "/usr/bin/fuse-overlayfs"' >> /etc/containers/storage.conf
