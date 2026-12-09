# Allow build scripts to be referenced without being copied into the final image
FROM scratch AS ctx
COPY build_files/system /system
COPY system_files/system /system_files

# Base Image
FROM quay.io/fedora/fedora-bootc:latest
ARG GPU=AMD
# KERNEL=stock keeps the Fedora kernel (debug builds); default installs the OGC kernel.
ARG KERNEL=ogc

# Fallback for local builds; the template adds a dated version for clean builds.
LABEL org.opencontainers.image.version="latest"

# MODIFICATIONS

RUN --mount=type=bind,from=ctx,source=/,target=/ctx \
    cp -avf /ctx/system_files/. /

RUN --mount=type=bind,from=ctx,source=/,target=/ctx \
    --mount=type=cache,dst=/var/cache \
    --mount=type=cache,dst=/var/log \
    --mount=type=tmpfs,dst=/tmp \
    "/ctx/system/01-setup-repos.sh"

RUN --mount=type=bind,from=ctx,source=/,target=/ctx \
    --mount=type=cache,dst=/var/cache \
    --mount=type=cache,dst=/var/log \
    --mount=type=tmpfs,dst=/tmp \
    "/ctx/system/02-base-packages.sh"

RUN --mount=type=bind,from=ctx,source=/,target=/ctx \
    --mount=type=cache,dst=/var/cache \
    --mount=type=cache,dst=/var/log \
    if [ "$KERNEL" = "ogc" ]; then \
        "/ctx/system/03-ogc-kernel.sh"; \
    else \
        echo "KERNEL=$KERNEL: keeping the stock Fedora kernel"; \
    fi

RUN --mount=type=bind,from=ctx,source=/,target=/ctx \
    --mount=type=cache,dst=/var/cache \
    --mount=type=cache,dst=/var/log \
    --mount=type=tmpfs,dst=/tmp \
    "/ctx/system/04-gpu.sh"

RUN --mount=type=bind,from=ctx,source=/,target=/ctx \
    --mount=type=cache,dst=/var/cache \
    --mount=type=cache,dst=/var/log \
    --mount=type=tmpfs,dst=/tmp \
    "/ctx/system/05-fonts.sh"

RUN --mount=type=bind,from=ctx,source=/,target=/ctx \
    --mount=type=cache,dst=/var/cache \
    --mount=type=cache,dst=/var/log \
    --mount=type=tmpfs,dst=/tmp \
    "/ctx/system/06-wm-desktop.sh"

RUN --mount=type=bind,from=ctx,source=/,target=/ctx \
    --mount=type=cache,dst=/var/cache \
    --mount=type=cache,dst=/var/log \
    --mount=type=tmpfs,dst=/tmp \
    "/ctx/system/07-desktop-apps.sh"

RUN --mount=type=bind,from=ctx,source=/,target=/ctx \
    --mount=type=cache,dst=/var/cache \
    --mount=type=cache,dst=/var/log \
    "/ctx/system/99-cleanup.sh"

# LINTING
RUN bootc container lint
