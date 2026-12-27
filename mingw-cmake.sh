#! /bin/bash

set -eu

cd ${BASH_SOURCE%/*}/..

src=sect

cmake=(exec cmake
	-G 'Ninja Multi-Config' -S $src -B $src/build --install-prefix=$PWD/$src/install
	--toolchain $PWD/vcpkg/scripts/buildsystems/vcpkg.cmake
	# The following script wrongly hardcodes cmake compiler var to x86_64-w64-mingw32-g++!
	# Standalone llvm-mingw distribution puts g++ as an alias for clang++ :-(
	# For msys, this makes no sense as we can install both gcc and clang.
	# The whole script appears to be useless unless we cross-compile.
	#-D VCPKG_CHAINLOAD_TOOLCHAIN_FILE=$src/.ci/cmake/toolchains/x86_64-w64-mingw32.cmake
	-D VCPKG_HOST_TRIPLET=x64-mingw-dynamic-release
	-D VCPKG_TARGET_TRIPLET=x64-mingw-dynamic
	-D WZ_MINGW_DIST_PATH=$(dirname $(command -v c++)) # let install find runtime libs
	-D WZ_DISTRIBUTOR='sect distributor'
	-D WZ_BUILDMANIFEST=1
	-D WZ_BUILDMANIFEST_PUBLISHER='sect publisher'
	-D WZ_BUILDMANIFEST_PLATFORM=windows-x64
	-D ENABLE_GNS_NETWORK_BACKEND=0
	-D ENABLE_DISCORD=0
	-D DISCORD_RPC_APPID=1586517373287014410
	-D WZ_BUILD_SENTRY=0
	-D SENTRY_BACKEND=crashpad
	-D WZ_PROJECT_BUILD=ON # allow sentry to use the DSN
	-D CMAKE_ASM_MASM_COMPILER=llvm-ml64 # this is for sentry
)
"${cmake[@]}"
