#!/usr/bin/env bash
#
# Script to build and sign the acpi_call kernel module.
set -ouex pipefail

#
# Build kernel module.
#
KERNEL_VER=$(rpm -q --qf '%{VERSION}-%{RELEASE}.%{ARCH}\n' kernel)

dnf install -y \
    "kernel-devel-${KERNEL_VER}" \
    gcc \
    make \
    git \
    openssl \
    xz

git clone --depth=1 https://github.com/nix-community/acpi_call.git /tmp/acpi_call
make -C /tmp/acpi_call KDIR="/usr/src/kernels/${KERNEL_VER}"

#
# Sign kernel module.
#
SIGN_FILE="/usr/src/kernels/${KERNEL_VER}/scripts/sign-file"

"${SIGN_FILE}" sha256 /run/secrets/mok.priv /run/secrets/mok.cert /tmp/acpi_call/acpi_call.ko
xz -f /tmp/acpi_call/acpi_call.ko

mkdir -p "/out/lib/modules/${KERNEL_VER}/extra"
cp /tmp/acpi_call/acpi_call.ko.xz "/out/lib/modules/${KERNEL_VER}/extra/"
