#!/bin/bash

set -ouex pipefail

dnf install -y \
	mesa-dri-drivers.i686 \
	mesa-vulkan-drivers.i686
