#! /bin/bash

set -eu

cd ${BASH_SOURCE%/*}/..

src=sect

cmake=(exec cmake -G 'Ninja Multi-Config' -S $src -B $src/build --install-prefix=$PWD/$src/install
	-D CMAKE_EXPORT_COMPILE_COMMANDS=true

	--toolchain $PWD/vcpkg/scripts/buildsystems/vcpkg.cmake

	# The following script wrongly hardcodes cmake compiler var to x86_64-w64-mingw32-g++!
	# Standalone llvm-mingw distribution puts g++ as an alias for clang++ :-(
	# For msys, this makes no sense as we can install both gcc and clang.
	# The whole script is useless in our case since we only have one compiler and cmake picks it up.
	#-D VCPKG_CHAINLOAD_TOOLCHAIN_FILE=$src/.ci/cmake/toolchains/x86_64-w64-mingw32.cmake

	#-D VCPKG_OVERLAY_PORTS=$src/.ci/vcpkg/overlay-ports # already done by: $src/cmake/WZVcpkgInit.cmake
	#-D VCPKG_OVERLAY_TRIPLETS=$src/.ci/vcpkg/overlay-triplets # already done by: $src/cmake/WZVcpkgInit.cmake
	-D VCPKG_HOST_TRIPLET=x64-mingw-dynamic-release
	-D VCPKG_TARGET_TRIPLET=x64-mingw-dynamic
	# The following is used during installation as a hint to find and copy the C++ standard library (and its dependencies) to the install directory:
	#-D WZ_MINGW_DIST_PATH=$(cygpath --windows $(dirname $(command -v c++)))

	#-D BUILD_SHARED_LIBS=false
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

	-D ENABLE_DISCORD=false
	#-D DISCORD_RPC_APPID=1586517373287014410

	-D WZ_BUILD_SENTRY=false
	#-D SENTRY_BACKEND=crashpad
	#-D WZ_PROJECT_BUILD=true # allow sentry to use the DSN
	#-D CMAKE_ASM_MASM_COMPILER=llvm-ml64 # this is for sentry

	-D WZ_DISTRIBUTOR='sect distributor'

	-D WZ_BUILDMANIFEST=true
	-D WZ_BUILDMANIFEST_PUBLISHER='sect publisher'
	-D WZ_BUILDMANIFEST_PLATFORM=windows-x64
)

# case $(uname) in
#	(mingw)
#	(linux)
# esac

# if [[ -v CI ]]; then
# else
# fi

"${cmake[@]}"

exit

cmake --build $src/build --config Debug --verbose -- -k0 -j1
cmake --build $src/build --config Release

cmake --install $src/build --config Release

cpack -G ZIP -C Release \
	-D CPACK_PACKAGE_FILE_NAME=warzone2100_archive \
	-D CPACK_COMPONENTS_ALL_IN_ONE_PACKAGE=true \
	-D CPACK_INCLUDE_TOPLEVEL_DIRECTORY=false \
	-D CPACK_ARCHIVE_COMPONENT_INSTALL=true \

cpack -G 7Z -C Release \
	-D CPACK_PACKAGE_FILE_NAME=warzone2100_debugsymbols \
	-D CPACK_COMPONENTS_ALL='DebugSymbols;AdditionalDebugSymbols' \
	-D CPACK_INCLUDE_TOPLEVEL_DIRECTORY=false \
	-D CPACK_ARCHIVE_COMPONENT_INSTALL=true
