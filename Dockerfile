# syntax=docker/dockerfile:1.7
FROM menci/archlinuxarm:base-devel

# Disable CheckSpace and DisableSandbox globally FIRST
RUN sed -i 's/^CheckSpace/#CheckSpace/' /etc/pacman.conf && \
    sed -i '/\[options\]/a DisableSandbox' /etc/pacman.conf

# Install utilities and development tools
RUN --mount=type=cache,target=/var/cache/pacman/pkg,sharing=locked \
    pacman-key --init && \
    pacman-key --populate archlinuxarm && \
    pacman -Syu --noconfirm && \
    pacman -S --noconfirm --needed \
    systemd \
    openssh \
    iproute2 \
    iputils \
    curl \
    wget \
    vim \
    git \
    sudo \
    man-db \
    man-pages

# Cleanup and systemd configuration
RUN systemctl set-default multi-user.target && \
    systemctl mask \
      sys-fs-fuse-connections.mount \
      systemd-remount-fs.service \
      dev-hugepages.mount && \
    pacman -Scc --noconfirm

ENV container=docker
STOPSIGNAL SIGRTMIN+3
CMD ["/usr/lib/systemd/systemd"]
