#! /bin/bash

set -eu

cd ${BASH_SOURCE%/*}/..

if [[ ! -e vcpkg ]]; then
	git clone https://github.com/microsoft/vcpkg.git
fi
if [[ ! -e vcpkg/vcpkg.exe ]]; then
	vcpkg/bootstrap-vcpkg.sh
fi

src=sect

exec vcpkg/vcpkg install \
	--triplet=x64-mingw-dynamic \
	--host-triplet=x64-mingw-dynamic-release \
	--overlay-ports=$src/.ci/vcpkg/overlay-ports \
	--x-manifest-root=$src
