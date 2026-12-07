# SCx61 Week 1 — Cluster Node Image
#
# One image, reused for node0 / node1 / node2 (see compose.yaml).
# Each container becomes a different "machine" only because Compose
# gives it a different service name / hostname — the image itself
# is identical for all three nodes.
#
# Installs:
#   - openssh-server / openssh-client : container-to-container SSH (Week 2's mpirun transport)
#   - python3                          : per Prerequisites (students already know Python)
#   - iputils-ping, iproute2, net-tools: OBSERVE-step diagnostics (Section P/S)
#   - procps                           : provides `pgrep`, used by the healthcheck
#
# SSH key strategy:
#   A single keypair is generated at BUILD time and baked into every
#   node's image. Because all three services are built from this same
#   image, every node holds the same private key AND the same public
#   key in its own authorized_keys — so node0 can SSH to node1, node1
#   to node2, etc., with no interactive password and no per-node key
#   exchange step. This mirrors the shared-key pattern used by the
#   community MPI-cluster references in the Source Map (S3: oweidner/
#   docker.openmpi, S4: PAWSeySC), which Week 2 will reuse directly.
#
# TESTING NOTE (documented deviation — see Evidence Report):
#   `docker compose exec <service> <cmd>` defaults to the container's
#   root user unless `-u` is given, and the Execution Brief's Section P
#   command reference (`docker compose exec node0 bash` / `ssh <user>@
#   node1`) does not pass `-u`. To make that reference usable EXACTLY
#   as written, root is given the *same* shared keypair, authorized_keys
#   trust, and no-prompt SSH config as the `student` user below, so
#   `docker compose exec node0 ssh node1` (as root) works out of the
#   box. `student` remains the account for interactive/hands-on work
#   (see the `.ssh/config` comment further down). This was discovered
#   as a real failure ("Host key verification failed") during testing
#   and is recorded in testing/test_log.md.

FROM debian:bookworm-slim

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update && apt-get install -y --no-install-recommends \
        openssh-server \
        openssh-client \
        python3 \
        iputils-ping \
        iproute2 \
        net-tools \
        procps \
        sudo \
    && rm -rf /var/lib/apt/lists/* \
    && mkdir -p /var/run/sshd

# Non-root user all lab work happens as. Password login is disabled
# everywhere (key-only SSH) — this is a lab cluster, not a production
# box, but "no password auth" is still the habit worth building.
RUN useradd -m -s /bin/bash student \
    && echo "student ALL=(ALL) NOPASSWD:ALL" > /etc/sudoers.d/student \
    && mkdir -p /home/student/.ssh \
    && chmod 700 /home/student/.ssh

# Generate ONE shared keypair at build time and trust it against itself.
# (Deliberately not a per-node key: the point of this lab is "any node
# can reach any other node by name", not per-node key management.)
RUN ssh-keygen -t ed25519 -N "" -f /home/student/.ssh/id_ed25519 -C "scx61-week01-cluster" \
    && cat /home/student/.ssh/id_ed25519.pub >> /home/student/.ssh/authorized_keys \
    && chmod 600 /home/student/.ssh/authorized_keys /home/student/.ssh/id_ed25519 \
    && chmod 644 /home/student/.ssh/id_ed25519.pub \
    && chown -R student:student /home/student/.ssh

# Skip host-key confirmation prompts between OUR OWN cluster nodes only.
# (Fine for a disposable teaching cluster; call this out to students as
# something you would NOT do against a real/untrusted host.)
RUN printf 'Host node0 node1 node2 node3 node4\n\tStrictHostKeyChecking no\n\tUserKnownHostsFile /dev/null\n\tLogLevel ERROR\n' \
    > /home/student/.ssh/config \
    && chmod 600 /home/student/.ssh/config \
    && chown student:student /home/student/.ssh/config

# Mirror the exact same SSH identity/config/trust for root — see the
# TESTING NOTE at the top of this file for why. Root needs its OWN
# authorized_keys (sshd checks the target account's own file, not
# student's) — a first attempt that skipped this failed with
# "Permission denied (publickey)"; recorded in testing/test_log.md.
RUN mkdir -p /root/.ssh \
    && cp /home/student/.ssh/id_ed25519 /home/student/.ssh/id_ed25519.pub /root/.ssh/ \
    && cp /home/student/.ssh/id_ed25519.pub /root/.ssh/authorized_keys \
    && cp /home/student/.ssh/config /root/.ssh/config \
    && chmod 700 /root/.ssh \
    && chmod 600 /root/.ssh/id_ed25519 /root/.ssh/config /root/.ssh/authorized_keys \
    && chmod 644 /root/.ssh/id_ed25519.pub

# sshd needs its own host keys (identity of the SSH *server*, distinct
# from the client keypairs above).
RUN ssh-keygen -A

EXPOSE 22

# Run sshd in the foreground as PID 1 so `docker compose logs` shows
# sshd's own log lines and the container exits if sshd dies.
CMD ["/usr/sbin/sshd", "-D", "-e"]
