#! /bin/bash

set -eu

cd ${BASH_SOURCE%/*}/..

src=$PWD/sect

cmake=(cmake -G 'Ninja Multi-Config' -S $src -B $src/build --install-prefix $src/install
	#-D CMAKE_C_COMPILER=cc
	#-D CMAKE_CXX_COMPILER=c++
	-D CMAKE_EXPORT_COMPILE_COMMANDS=true
	#-D BUILD_SHARED_LIBS=false

	-D WZ_DISTRIBUTOR='sect distributor'
)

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
		cmake+=(
			--toolchain $PWD/vcpkg/scripts/buildsystems/vcpkg.cmake

			# The following script wrongly hardcodes cmake compiler var to $arch-w64-mingw32-g++!
			# Standalone llvm-mingw distribution puts g++ as an alias for clang++ :-(
			# For msys, this makes no sense as we can install both gcc and clang.
			# The whole script is useless in our case since we only have one compiler and cmake picks it up.
			#-D VCPKG_CHAINLOAD_TOOLCHAIN_FILE=$src/.ci/cmake/toolchains/$arch-w64-mingw32.cmake

			#-D VCPKG_OVERLAY_PORTS=$src/.ci/vcpkg/overlay-ports # already done by: $src/cmake/WZVcpkgInit.cmake
			#-D VCPKG_OVERLAY_TRIPLETS=$src/.ci/vcpkg/overlay-triplets # already done by: $src/cmake/WZVcpkgInit.cmake
			-D VCPKG_HOST_TRIPLET=$ms_arch-mingw-dynamic-release
			-D VCPKG_TARGET_TRIPLET=$ms_arch-mingw-dynamic
			# The following is used during installation as a hint to find and copy the C++ standard library (and its dependencies) to the install directory:
			#-D WZ_MINGW_DIST_PATH=$(cygpath --windows $(dirname $(command -v c++)))
		)
	;;
esac

if [[ -v CI ]]; then
	cmake+=(
		-D BUILD_TESTING=true

		-D ENABLE_GNS_NETWORK_BACKEND=true
		-D ENABLE_DOCS=true
		-D ENABLE_NLS=true
		-D WZ_BUILTIN_MODS_CAMCLASSIC=true
		-D WZ_BUILTIN_MODS_FRACTUREDKINGDOM=true
		-D WZ_BUILTIN_MODS_RECLAMATION=true
		-D WZ_DEBUG_GFX_API_LEAKS=false
		-D WZ_DOWNLOAD_PREBUILT_PACKAGES=true
		-D WZ_ENABLE_WEBM=true
		-D WZ_ENABLE_VIDEO_BACKEND_MF=true
		-D WZ_ENABLE_BACKEND_VULKAN=true
		-D WZ_ENABLE_BASIS_UNIVERSAL=true
		-D WZ_ENABLE_WARNINGS=true
		-D WZ_ENABLE_WARNINGS_AS_ERRORS=true
		-D WZ_FORCE_MINIMAL_OPUSFILE=true
		-D WZ_INCLUDE_TERRAIN_HIGH=true
		-D WZ_PROFILING_NVTX=false
		-D WZ_USE_STACK_PROTECTION=true
		-D WZMAPLIB_ENABLE_ZIPIOPROVIDER=true

		-D ENABLE_DISCORD=true
		-D DISCORD_RPC_APPID=1586517373287014410

		-D WZ_BUILD_SENTRY=true
		-D SENTRY_BACKEND=crashpad
		-D WZ_PROJECT_BUILD=true # allow sentry to use the DSN
		-D CMAKE_ASM_MASM_COMPILER=llvm-ml64 # this is for sentry

		-D WZ_BUILDMANIFEST=true
		-D WZ_BUILDMANIFEST_PUBLISHER='sect publisher'
		-D WZ_BUILDMANIFEST_PLATFORM=$os-$ms_arch
	)
else
	cmake+=(
		-D BUILD_TESTING=false

		-D ENABLE_GNS_NETWORK_BACKEND=false
		-D ENABLE_DOCS=false
		-D ENABLE_NLS=false
		-D WZMAPLIB_ENABLE_ZIPIOPROVIDER=false
		-D WZ_BUILTIN_MODS_CAMCLASSIC=false
		-D WZ_BUILTIN_MODS_FRACTUREDKINGDOM=false
		-D WZ_BUILTIN_MODS_RECLAMATION=false
		-D WZ_DEBUG_GFX_API_LEAKS=false
		-D WZ_DOWNLOAD_PREBUILT_PACKAGES=true
		-D WZ_ENABLE_WEBM=false
		-D WZ_ENABLE_VIDEO_BACKEND_MF=false
		-D WZ_ENABLE_BACKEND_VULKAN=true
		-D WZ_ENABLE_BASIS_UNIVERSAL=false
		-D WZ_ENABLE_WARNINGS=true
		-D WZ_ENABLE_WARNINGS_AS_ERRORS=false
		-D WZ_FORCE_MINIMAL_OPUSFILE=true
		-D WZ_INCLUDE_TERRAIN_HIGH=false
		-D WZ_PROFILING_NVTX=false
		-D WZ_USE_STACK_PROTECTION=true
		-D WZMAPLIB_ENABLE_ZIPIOPROVIDER=false

		-D ENABLE_DISCORD=false
		-D WZ_BUILD_SENTRY=false
		-D WZ_BUILDMANIFEST=false
	)
fi

printf '%q ' "${cmake[@]}"; echo
"${cmake[@]}"

if [[ ! -v CI ]]; then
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
