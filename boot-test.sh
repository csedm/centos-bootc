#!/bin/bash
# Install an image to a disk and boot it in a VM. Fails unless it reaches a
# login prompt without any failed service. Needs root and KVM.
set -euo pipefail

image=$1
dir=$(mktemp -d)
console=$dir/console.log

truncate -s 10G "$dir/disk.img"
podman run --rm --privileged --pid=host -v /dev:/dev \
  -v /var/lib/containers:/var/lib/containers -v "$dir:/out" "$image" \
  bootc install to-disk --generic-image --via-loopback --filesystem xfs \
  --karg console=ttyS0 --wipe /out/disk.img

timeout 200 qemu-system-x86_64 -enable-kvm -cpu host -smp 2 -m 4096 \
  -bios /usr/share/ovmf/OVMF.fd -drive "file=$dir/disk.img,format=raw,if=virtio" \
  -display none -serial "file:$console" &
for _ in $(seq 90); do
  grep -aqsE 'login:|Kernel panic' "$console" && break
  sleep 2
done
sleep 5 # Let late services finish or fail
kill %1
cat "$console"

if ! grep -aq 'login:' "$console" || grep -aq 'FAILED' "$console"; then
  echo "Boot test failed: $image"
  exit 1
fi
echo "Boot test passed: $image"
