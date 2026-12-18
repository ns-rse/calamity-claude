#!/bin/sh
#shellcheck disable=SC2016
# This script is run as root each time the container starts. The one-time steps are skipped
# after the first start; sshd is then run in the foreground.
set -eu

if [ ! -f /etc/setup-done ]; then
    # Update the system; install the SSH server, git, and curl.
    # Add your own toolchains to this line (e.g. python nodejs npm).
    pacman -Syu --noconfirm --needed openssh git curl uv
    pacman -Scc --noconfirm

    # User "dev" with your host UID/GID, so project files stay owned by you.
    # Password "*" = password login impossible, but key login allowed.
    getent group "${HOST_GID}" >/dev/null || groupadd -g "${HOST_GID}" dev
    id dev >/dev/null 2>&1 || useradd -M -d /home/dev -u "${HOST_UID}" -g "${HOST_GID}" -s /bin/bash dev
    usermod -p '*' dev
    chown "${HOST_UID}:${HOST_GID}" /home/dev

    # Add claude install path to the profile loaded by SSH sessions (/etc/profile)
    echo 'export PATH="$HOME/.local/bin:$PATH"' > /etc/profile.d/local-bin.sh

    mkdir -p /etc/ssh/hostkeys && chmod 700 /etc/ssh/hostkeys
    touch /etc/setup-done
fi

# If not already present install Claude Code as dev to /home/dev/.local/bin using Anthropic's official installer.
if [ ! -x /home/dev/.local/bin/claude ]; then
    runuser -u dev -- env HOME=/home/dev sh -c 'curl -fsSL https://claude.ai/install.sh | bash'
fi

# Create this container's SSH keys on first run only: ECDSA, and the
# hybrid post-quantum ML-DSA-44 + Ed25519 key (needs OpenSSH 10.6 or newer).
KEY_DIR=/etc/ssh/hostkeys
for key_algo in ecdsa mldsa44-ed25519; do
    KEY="${KEY_DIR}/ssh_host_$(echo "${key_algo}" | tr - _)_key"
    if [ ! -f "${KEY}" ]; then
        ssh-keygen -q -t "$key_algo" -N '' -f "${KEY}" || {
            echo "ssh-keygen cannot make '${key_algo}' keys with $(ssh -V 2>&1); OpenSSH 10.6+ is needed." >&2
            exit 1
        }
    fi
done

# Copy the Public SSH key mounted at /opt/setup/dev.pub and set the correct permissions
install -d -o root -g root -m 755 /etc/ssh/authorized_keys
install -o root -g root -m 644 /opt/setup/dev.pub /etc/ssh/authorized_keys/dev

# SSH server in the foreground, using our config, logging to `docker compose logs`.
exec /usr/bin/sshd -D -e -f /opt/setup/sshd_config
