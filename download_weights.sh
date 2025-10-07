#!/usr/bin/env bash

# Downlaod weights for colabfold_batch into /mnt/weights bound in singularity image

set -e

export TINI_SUBREAPER=1

SCRIPT_PATH=$(realpath $(dirname ${BASH_SOURCE[0]}))
IMAGE=$(ls ${SCRIPT_PATH}/*sif)
IMAGE_FILE=$(basename $IMAGE)

# based on the image being named 'colabfold[_.]?.?.?.sif'...
VERSION=$(echo $IMAGE_FILE|sed -r 's/.*colabfold[_.]([0-9\.]+).sif$/\1/')
echo "Downloading weights for colabfold version ${VERSION}..."

singularity exec -B weights:/mnt/weights ${IMAGE} source /root/.bashrc && conda activate colabfold_batch_${VERSION} && python -m colabfold.download
