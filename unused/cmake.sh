#! /bin/bash

set -eu

cd ${BASH_SOURCE%/*}/../..

src=$PWD/master

cmake=(cmake -G 'Ninja Multi-Config' -S $src -B $src/build --install-prefix $src/install)
declare -A cmake_cache_vars

arch=$(uname --machine)
case $arch in
	(x86_64) ms_arch=x64;;
	(aarch64) ms_arch=arm64;;
esac

case $(uname --kernel-name) in
	(Linux)
		os=linux
	;;
	(MINGW64_NT-*)
		os=windows
		cmake+=(--toolchain $PWD/vcpkg/scripts/buildsystems/vcpkg.cmake)
		cmake_cache_vars+=(
			# The following script wrongly hardcodes cmake compiler var to $arch-w64-mingw32-g++!
			# Standalone llvm-mingw distribution puts g++ as an alias for clang++ :-(
			# For msys, this makes no sense as we can install both gcc and clang.
			#[VCPKG_CHAINLOAD_TOOLCHAIN_FILE]=$src/.ci/cmake/toolchains/$arch-w64-mingw32.cmake

			[VCPKG_HOST_TRIPLET]=$ms_arch-mingw-dynamic-release
			[VCPKG_TARGET_TRIPLET]=$ms_arch-mingw-dynamic

			# The following is used during installation as a hint to find and copy the C++ standard library (and its dependencies) to the install directory:
			#[WZ_MINGW_DIST_PATH]=$(cygpath --windows $(dirname $(command -v c++)))
		)
	;;
esac

if [[ -v CI ]]; then
	ci=true
else
	ci=false
fi

cmake_cache_vars+=(
	[CMAKE_EXPORT_COMPILE_COMMANDS]=true
	[BUILD_SHARED_LIBS]= # unset
	[BUILD_TESTING]=$ci
	[ENABLE_DOCS]=$ci
	[ENABLE_NLS]=$ci
	[ENABLE_GNS_NETWORK_BACKEND]=$ci
	[ENABLE_DISCORD]=$ci
	[WZ_DISCORD_RPC_APPID]=$(! $ci || echo 1586517373287014410)
	[WZ_ENABLE_WARNINGS]=$ci
	[WZ_ENABLE_WARNINGS_AS_ERRORS]=$ci
	[WZ_ENABLE_BACKEND_VULKAN]=true
	[WZ_ENABLE_BASIS_UNIVERSAL]=$ci
	[WZ_ENABLE_WEBM]=$ci
	[WZ_ENABLE_VIDEO_BACKEND_MF]=$ci
	[WZ_USE_STACK_PROTECTION]=$ci
	[WZ_BUILD_SENTRY]=$ci
	[WZ_SENTRY_BACKEND]=$(! $ci || echo crashpad)
	[WZ_PROJECT_BUILD]=$ci # allow sentry to use the DSN
	[CMAKE_ASM_MASM_COMPILER]=$(! $ci || echo llvm-ml64) # this is for sentry
	[WZ_BUILTIN_MODS_CAMCLASSIC]=$ci
	[WZ_BUILTIN_MODS_FRACTUREDKINGDOM]=$ci
	[WZ_BUILTIN_MODS_RECLAMATION]=$ci
	[WZ_INCLUDE_VIDEOS]=false
	[WZ_INCLUDE_GRAPHICS_HIGH]=$ci
	[WZ_INCLUDE_TERRAIN_HIGH]=$ci
	[WZ_DOWNLOAD_PREBUILT_PACKAGES]=true # for WZ_INCLUDE_GRAPHICS_HIGH and WZ_INCLUDE_TERRAIN_HIGH
	[WZ_FORCE_MINIMAL_OPUSFILE]=$ci
	[WZ_DEBUG_GFX_API_LEAKS]=false
	[WZ_PROFILING_NVTX]=false
	[WZ_DISTRIBUTOR]='sect distributor'
	[WZ_BUILDMANIFEST]=$ci
	[WZ_BUILDMANIFEST_PUBLISHER]=$(! $ci || echo sect publisher)
	[WZ_BUILDMANIFEST_PLATFORM]=$os-$ms_arch
	[WZMAPLIB_ENABLE_ZIPIOPROVIDER]=$ci
)

for key in ${!cmake_cache_vars[*]}; do
	value=${cmake_cache_vars[$key]}
	if [[ $value ]]; then
		cmake+=(-D ${key}="${value}")
	fi
done

printf '%q ' "${cmake[@]}"; echo
"${cmake[@]}"

if ! $ci; then
	exit
fi

#cmake --build $src/build --config Debug --verbose -- -k0 -j1
cmake --build $src/build --config Release

cmake --install $src/build --config Release

case $(uname --kernel-name) in
	(Linux)
		cpack -G TGZ -C Release \
			-D CPACK_PACKAGE_FILE_NAME=warzone2100-$os-$arch \
			-D CPACK_COMPONENTS_ALL_IN_ONE_PACKAGE=true \
			-D CPACK_INCLUDE_TOPLEVEL_DIRECTORY=false \
			-D CPACK_ARCHIVE_COMPONENT_INSTALL=true
	;;
	(MINGW64_NT-*)
		cpack -G ZIP -C Release \
			-D CPACK_PACKAGE_FILE_NAME=warzone2100-$os-$arch \
			-D CPACK_COMPONENTS_ALL_IN_ONE_PACKAGE=true \
			-D CPACK_INCLUDE_TOPLEVEL_DIRECTORY=false \
			-D CPACK_ARCHIVE_COMPONENT_INSTALL=true

		cpack -G 7Z -C Release \
			-D CPACK_PACKAGE_FILE_NAME=warzone2100-debug-symbols-$os-$arch \
			-D CPACK_COMPONENTS_ALL='DebugSymbols;AdditionalDebugSymbols' \
			-D CPACK_INCLUDE_TOPLEVEL_DIRECTORY=false \
			-D CPACK_ARCHIVE_COMPONENT_INSTALL=true
	;;
esac
