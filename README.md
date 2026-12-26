# open3e-docker

Docker images for [open3e](https://github.com/open3e/open3e), built automatically from the official open3e releases.

This is an independent community project and not maintained by the open3e project. The images contains only the unmodified open3e source of the respective release. This repository only contains the resources (worklows and Dockerfile) needed for the build.

* Problems with the image: open an issue in this repository.
* Problems or questions about open3e itself: refer to [open3e](https://github.com/open3e/open3e).

## Image

    docker pull ghcr.io/lgraf/open3e-docker:latest

Available for `linux/amd64` and `linux/arm64` (e.g. Raspberry Pi with 64-bit OS).

| Tag       | Description                     |
|-----------|---------------------------------|
| `latest`  | latest open3e release           |
| `v0.10.0` | specific open3e release         |

The versions are the same as the [open3e releases](https://github.com/open3e/open3e/releases).

## Usage

The working directory of the container is `/open3e-data`. Mount a directory to keep the files created by open3e, e.g. `devices.json`. The CAN interface has to be set up on the host, see [Setup CAN Bus](https://github.com/open3e/open3e#setup-can-bus). Host networking is required to access it from the container.

The image use the open3e binary as default [entrypoint](https://docs.docker.com/reference/dockerfile/#entrypoint) and can be used just like a pypi installation of open3e.

### 1. Scan the system and other open3e tools

Run once before the first start and after every firmware update of your device, see [Depict System](https://github.com/open3e/open3e#depict-system). This takes several minutes and creates `devices.json` and the data point files in `./data`:

    docker run --rm -it --network host -v ./data:/open3e-data \
      --entrypoint open3e_depictSystem ghcr.io/lgraf/open3e-docker:latest -c can0

The other open3e tools (`open3e_depictSysDev`, `open3e_dids2json`, ...) can be started the same way.

### 2. Run open3e

Read a single data point:

    docker run --rm --network host -v ./data:/open3e-data ghcr.io/lgraf/open3e-docker:latest -c can0 -r 0x680.256

Run permanently in listener mode with docker compose:

```yaml
services:
  open3e:
    image: ghcr.io/lgraf/open3e-docker:latest
    container_name: open3e
    network_mode: host
    restart: unless-stopped
    environment:
      TZ: Europe/Berlin
    volumes:
      - ./data:/open3e-data
    command: >
      --can can0
      --mqtt <mqtt_host>:1883:open3e
      --mqttformatstring "{device}_{ecuAddr:03X}_{didNumber}_{didName}"
      --listen open3e/cmnd
      --config devices.json
```

The open3e arguments are given as `command` to the entrypoint.

See the [open3e documentation](https://github.com/open3e/open3e#usage) for all arguments.

### Several containers

The open3e [bus guard](https://github.com/open3e/open3e#bus-guard) shares its state between processes using a file. If you run open3e in several containers, mount a common directory into all of them and set the environment variable `OPEN3E_BUSGUARD_DIR` to its path.

## Verify an image

The images are built by [GitHub Actions](.github/workflows/build-and-publish.yml) with a signed build provenance:

    gh attestation verify oci://ghcr.io/lgraf/open3e-docker:latest --repo lgraf/open3e-docker

The open3e commit is linked in the [release](https://github.com/lgraf/open3e-docker/releases) and stored in the image label `io.github.open3e.revision`.

## Build process

The workflow [Check for new open3e release](.github/workflows/check-release.yml) runs every night and starts the workflow [Build and publish](.github/workflows/build-and-publish.yml) if the latest open3e release is not published here yet. If several versions are released between two checks, only the latest one is built.


Build the image locally:

    docker build --build-arg OPEN3E_COMMIT=<commit or tag> -t open3e .

## License

[Apache-2.0](LICENSE), same as open3e.
