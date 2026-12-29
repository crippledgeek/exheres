#!/usr/bin/env bash
# Launcher for net-im/discord-bin.
# The install paths below are substituted at build time.

declare -a discord_parameters

# Set from the package options at build time.
EBUILD_SECCOMP=true
EBUILD_WAYLAND=false

"${EBUILD_SECCOMP}" || discord_parameters+=( --disable-seccomp-filter-sandbox )

"${EBUILD_WAYLAND}" && [[ -n ${WAYLAND_DISPLAY} ]] && discord_parameters+=(
	--enable-features=UseOzonePlatform
	--ozone-platform=wayland
	--enable-wayland-ime
)

# Stops Discord demanding a download that this package controls.
@@DESTDIR@@/disable-breaking-updates.py

exec @@DESTDIR@@/Discord "${discord_parameters[@]}" "$@"
