#!/bin/bash

set -e

# Builds a docker image with versioning extracted from yaml file
# This uses 'buildx' for a cross-platform build allowing it be be built on MacOS 
# where we have Docker available, then the image can be transferred to the cluster
# and singuliarity used to create a .sif image. 

# Doing a direct singularity build requires sudo access, or can be run on MacOS 
# in a VM....

if [[ ! -e "colabfold_batch.yaml" ]]; then
	echo "Please run this script from the root of the repository" 
	echo "i.e. ./containers/$0"
	exit 1
fi

version=$(grep "ColabFold.git" colabfold_batch.yaml|cut -d@ -f3|sed 's/^v//')
sif_file="colabfold_${version}.sif"
echo "Building version ${version}..."

if [[ -e "${sif_file}" ]]; then
	rm -v ${sif_file}
fi

docker buildx prune -a -f
singularity cache clean -f

docker buildx build --platform linux/amd64 -f containers/Dockerfile -t colabfold_batch:${version} --load .
docker buildx prune -f
singularity build ${sif_file} docker-daemon://colabfold_batch:${version}

