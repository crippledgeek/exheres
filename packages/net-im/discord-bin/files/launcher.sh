#!/usr/bin/env bash
# Launcher for net-im/discord-bin.
# The install path below is substituted at build time.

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

# Stops Discord demanding a download that this package controls. If it does not
# run, the application's own updater comes back on, so report that rather than
# failing silently.
if [[ -x @@DESTDIR@@/disable-breaking-updates.py ]] ; then
	@@DESTDIR@@/disable-breaking-updates.py >/dev/null \
		|| echo "discord: could not disable host updates; Discord may ask to update itself" >&2
else
	echo "discord: @@DESTDIR@@/disable-breaking-updates.py is missing or not executable" >&2
fi

exec @@DESTDIR@@/Discord "${discord_parameters[@]}" "$@"
