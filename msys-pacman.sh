#! /bin/bash

set -eu

cd ${BASH_SOURCE%/*}/..

if test $(cygpath --windows --absolute msys64) != $(cygpath --windows --absolute /); then
	echo not in per-project msys dir >&2
	exit 1
fi

# Use a per-project msys dir.
#
# Bootstrapping with pacman --root is a bit complicated.
# The easier way, which also doesn't require having an existing msys:
#
# 1. Download https://repo.msys2.org/distrib/msys2-x86_64-latest.tar.zst
# 2. Extract => msys64
# 3. Put env MSYS=winsymlinks:nativestrict MSYS2_PATH_TYPE=inherit
# 4. Launch msys64/clang64.exe (first time initialises some stuff and user home dir)
# 5. Edit /etc/nsswitch.conf to put db_home: env
# 6. Close the terminal
# 7. Remove msys64/home/$USER (or move files to your home if first install)
# 8. Launch msys64/clang64.exe
# 9. Do everything from within the new terminal
#
# Note:
# msys-2.0.dll transmits shared context to child msys processes.
# So from msys, to call a different msys install, we have to interpose
# a non-msys process between the parent and child, e.g. using cmd //c $PWD/msys64/usr/bin/pacman -Q
# Getting the quoting and path translation right is left as an exercice.

unix_packages=(
	#zip # does not work reliably with parallel builds, so instead: winget install GnuWin32.Zip, and manually add to PATH env var.
)

win_packages=(
	git
	cmake
	ninja
	clang
	clang-tools-extra # for clangd
	#lldb brings python which breaks vcpkg build of angle due to bin on msys vs Scripts on win
	vulkan-headers
	vulkan-loader
	shaderc
	gettext
	asciidoctor
)

exec pacman --sync --noconfirm --needed ${unix_packages[*]} ${win_packages[*]/#/mingw-w64-clang-x86_64-}
