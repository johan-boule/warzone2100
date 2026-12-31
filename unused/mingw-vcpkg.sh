#! /bin/bash

set -eu

cd ${BASH_SOURCE%/*}/../..

if [[ ! -e vcpkg ]]; then
	git clone https://github.com/microsoft/vcpkg.git
fi
if [[ ! -e vcpkg/vcpkg.exe ]]; then
	vcpkg/bootstrap-vcpkg.sh
fi

src=master

# Note that cmake automatically runs vcpkg install at configure time,
# So running it manually is unnecessary and risks misalignment with cmake settings.

exec vcpkg/vcpkg install \
	--x-manifest-root=$src \
	--x-install-root=$src/build/vcpkg_installed \
	--overlay-ports=$src/.ci/vcpkg/overlay-ports \
	--overlay-triplets=$src/.ci/vcpkg/overlay-triplets \
	--host-triplet=x64-mingw-dynamic-release \
	--triplet=x64-mingw-dynamic \
	--clean-after-build
