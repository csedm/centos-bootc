ARG STREAM=stream10
FROM quay.io/centos-bootc/centos-bootc:${STREAM}

# The tmpfs mounts keep dnf's caches and logs out of the image. Don't add one
# for /tmp: building the initramfs then fails, and dnf still reports success.
RUN --mount=type=tmpfs,target=/var/cache \
    --mount=type=tmpfs,target=/var/log \
    --mount=type=tmpfs,target=/var/lib/dnf \
    dnf -y upgrade --refresh \
    && rm -f /boot/symvers-*

# An image without an initramfs for its one kernel doesn't boot
RUN test -s "/usr/lib/modules/$(rpm -q --qf '%{VERSION}-%{RELEASE}.%{ARCH}' kernel-core)/initramfs.img"

RUN bootc container lint
