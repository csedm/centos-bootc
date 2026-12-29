ARG STREAM=stream10
FROM quay.io/centos-bootc/centos-bootc:${STREAM}

# The tmpfs mounts keep dnf's caches and logs out of the image
RUN --mount=type=bind,target=/ctx \
    --mount=type=tmpfs,target=/var/cache \
    --mount=type=tmpfs,target=/var/log \
    --mount=type=tmpfs,target=/var/lib/dnf \
    /ctx/patch.sh

RUN bootc container lint
