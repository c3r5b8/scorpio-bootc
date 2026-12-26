ARG BASE_IMAGE=quay.io/fedora/fedora-bootc:45

FROM scratch AS ctx
COPY build /build
COPY files /files

FROM ${BASE_IMAGE}
ARG IMAGE=base
ARG SCORPIO_HOST=base

RUN --mount=type=bind,from=ctx,source=/,target=/ctx \
    --mount=type=cache,dst=/var/cache \
    --mount=type=cache,dst=/var/log \
    --mount=type=tmpfs,dst=/tmp \
    SCORPIO_HOST="${SCORPIO_HOST}" bash "/ctx/build/images/${IMAGE}.sh"

RUN bootc container lint
