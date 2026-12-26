base_image := "quay.io/fedora/fedora-bootc:45"

build image host=image base=base_image:
    sudo podman build \
        --build-arg BASE_IMAGE={{base}} \
        --build-arg IMAGE={{image}} \
        --build-arg SCORPIO_HOST={{host}} \
        -t localhost/scorpio-{{host}}:latest .

chunk host:
    sudo podman run --rm --log-driver=none \
        --mount=type=image,src=localhost/scorpio-{{host}}:latest,dst=/chunkah \
        -e CHUNKAH_CONFIG_STR="$(sudo podman inspect localhost/scorpio-{{host}}:latest)" \
        quay.io/coreos/chunkah:v0.7.1 build --prune /sysroot/ --max-layers 256 \
        --label ostree.commit- --label ostree.final-diffid- --label rpmostree.inputhash- \
        -t localhost/scorpio-{{host}}:latest | sudo podman load

base: (build "base" "base")
desktop: (build "desktop" "desktop" "localhost/scorpio-base:latest")
shaula: (build "shaula" "shaula" "localhost/scorpio-desktop:latest")

registry-start:
    sudo podman rm -f scorpio-registry >/dev/null 2>&1 || true
    sudo podman run -d --name scorpio-registry -p 127.0.0.1:5000:5000 docker.io/library/registry:2

registry-push host:
    sudo podman push --tls-verify=false localhost/scorpio-{{host}}:latest 127.0.0.1:5000/scorpio-{{host}}:latest
