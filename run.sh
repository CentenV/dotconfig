#!/bin/bash
set -e

TAG="rhel9-dotconfig"

podman build -t $TAG -f .images/rhel9.Dockerfile .

podman run -it --rm $TAG || true

# podman rmi $TAG
