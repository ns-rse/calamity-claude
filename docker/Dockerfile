# Claude Code on Arch Linux, as an unprivileged user.
# Build:  docker build --build-arg UID=$(id -u) --build-arg GID=$(id -g) -t claude-box .
FROM archlinux:latest

ARG UID=1000
ARG GID=1000
ARG USERNAME=dev
# Space-separated list of extra pacman packages for your toolchains,
# e.g. --build-arg EXTRA_PACKAGES="python nodejs npm rust go"
ARG EXTRA_PACKAGES=""

RUN pacman -Syu --noconfirm --needed \
        base-devel git ripgrep curl ca-certificates less openssh ${EXTRA_PACKAGES} \
    && pacman -Scc --noconfirm

# Create a user whose UID/GID match yours on the host, so files Claude
# writes in the mounted project are owned by you, not root.
RUN (getent group ${GID} || groupadd -g ${GID} ${USERNAME}) \
    && useradd -m -u ${UID} -g ${GID} -s /bin/bash ${USERNAME}

USER ${USERNAME}
WORKDIR /home/${USERNAME}

# Native installer -> ~/.local/bin/claude
RUN curl -fsSL https://claude.ai/install.sh | bash

# CLAUDE_CONFIG_DIR: login + settings live in one dir the launcher mounts as a volume.
# DISABLE_AUTOUPDATER: you update by rebuilding; in-container updates would be lost.
ENV PATH="/home/${USERNAME}/.local/bin:${PATH}" \
    CLAUDE_CONFIG_DIR="/home/${USERNAME}/.claude-config" \
    DISABLE_AUTOUPDATER=1

RUN mkdir -p "${CLAUDE_CONFIG_DIR}" && claude --version

WORKDIR /workspace
ENTRYPOINT ["claude"]