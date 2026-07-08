FROM menci/archlinuxarm:base

# Disable CheckSpace and DisableSandbox globally FIRST
RUN sed -i 's/^CheckSpace/#CheckSpace/' /etc/pacman.conf && \
    sed -i '/\[options\]/a DisableSandbox' /etc/pacman.conf

# Initialize keys
RUN pacman-key --init && \
    pacman-key --populate archlinuxarm

# System upgrade
RUN pacman -Syu --noconfirm

# Install utilities and development tools
RUN pacman -S --noconfirm \
    base-devel \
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
RUN pacman -Scc --noconfirm
RUN systemctl set-default multi-user.target
RUN systemctl mask \
      sys-fs-fuse-connections.mount \
      systemd-remount-fs.service \
      dev-hugepages.mount

ENV container=docker
STOPSIGNAL SIGRTMIN+3
CMD ["/usr/lib/systemd/systemd"]

