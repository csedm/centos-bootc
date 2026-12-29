#!/bin/bash
# Upgrade every package. dnf reports success even when a package's scripts
# fail, so the checks at the end catch the ways this has broken booting.
set -euxo pipefail

# The base image adds path mappings to this file that bootc needs to label /etc
# correctly. An selinux-policy upgrade replaces it, so put lost lines back.
subs=/etc/selinux/targeted/contexts/files/file_contexts.subs_dist
stock_subs=$(<"$subs")

dnf -y upgrade --refresh

{ grep -vxFf "$subs" <<<"$stock_subs" || true; } > /run/lost-subs
cat /run/lost-subs >> "$subs"
rm -f /run/lost-subs /boot/symvers-*

# Check: the one installed kernel has an initramfs. A tmpfs on /tmp breaks this.
test -s "/usr/lib/modules/$(rpm -q --qf '%{VERSION}-%{RELEASE}.%{ARCH}' kernel-core)/initramfs.img"

# Check: bootc will label files in /etc like the policy says
test "$(matchpathcon -n /usr/etc/ld.so.cache)" = "$(matchpathcon -n /etc/ld.so.cache)"
