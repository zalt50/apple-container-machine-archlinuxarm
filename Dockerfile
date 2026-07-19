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
    man-pages \
    xorg-server \
    xorg-xinit \
    xfce4 \
    xfce4-goodies \
    libfdk-aac \
    ffmpeg \
    fuse3 \
    x264 \
    pipewire \
    pipewire-pulse \
    wireplumber
    fcitx5 \
    fcitx5-skk \
    fcitx5-configtool \
    fcitx5-gtk \
    skk-jisyo \
    noto-fonts-cjk

# Build AUR packages as non-root user
RUN useradd -m builder && \
    echo 'builder ALL=(ALL) NOPASSWD: ALL' > /etc/sudoers.d/builder && \
    chmod 440 /etc/sudoers.d/builder

USER builder
WORKDIR /home/builder

RUN --mount=type=cache,target=/home/builder/.cache,sharing=locked \
    --mount=type=cache,target=/var/cache/pacman/pkg,sharing=locked \
    git clone --depth=1 https://aur.archlinux.org/xrdp.git && \
    cd xrdp && \
    makepkg -si --noconfirm --skippgpcheck && \
    cd .. && \
    git clone --depth=1 https://aur.archlinux.org/xorgxrdp.git && \
    cd xorgxrdp && \
    makepkg -si --noconfirm --skippgpcheck && \
    cd .. && \
    git clone --depth=1 https://aur.archlinux.org/pipewire-module-xrdp.git && \
    cd pipewire-module-xrdp && \
    sed -i '/^arch=/c\arch=("x86_64" "aarch64")' PKGBUILD && \
    makepkg -si --noconfirm --skippgpcheck

USER root
WORKDIR /

# Cleanup builder user
RUN userdel -r builder && \
    rm -f /etc/sudoers.d/builder

# Cleanup and systemd configuration
RUN systemctl set-default multi-user.target && \
    systemctl mask \
      sys-fs-fuse-connections.mount \
      systemd-remount-fs.service \
      dev-hugepages.mount && \
    systemctl enable xrdp && \
    systemctl --global enable pipewire.socket && \
    systemctl --global enable pipewire-pulse.socket && \
    pacman -Scc --noconfirm

COPY skel/ /etc/skel/

ENV container=docker
STOPSIGNAL SIGRTMIN+3
CMD ["/usr/lib/systemd/systemd"]
