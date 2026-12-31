#!/usr/bin/env bash
set -ouex pipefail

install_packages() {
    local -a packages=(
        vim
        zsh
        foot
        # Virtualization packages.
        # Finer control than @virtualization group.
        # https://libvirt.org/kbase/rpm-deployment.html
        libvirt-daemon-config-network
        libvirt-daemon-driver-network
        libvirt-daemon-driver-nodedev
        libvirt-daemon-driver-qemu
        libvirt-daemon-driver-storage-core
        libvirt-nss
        qemu-audio-spice
        qemu-char-spice
        qemu-device-display-qxl
        qemu-device-display-virtio-gpu
        qemu-device-display-virtio-vga
        qemu-device-usb-redirect
        qemu-system-x86-core
        qemu-user-binfmt
        qemu-user-static
        virt-manager
        # For pre-built Node.js binaries.
        libatomic
    )

    dnf5 -y install "${packages[@]}"
    dnf5 clean all
}

depmod_kernel_modules() {
    local kernel_ver
    kernel_ver=$(rpm -q --qf '%{VERSION}-%{RELEASE}.%{ARCH}\n' kernel)
    depmod -a "${kernel_ver}"
}

install_packages
depmod_kernel_modules
