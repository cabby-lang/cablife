#!/bin/sh
# What CabLife's tests need, on Arch or Debian: Cabby's build (with SDL 3 for gui), a
# font, and for a household's test a keyring (gnome-keyring, in a D-Bus
# session of its own).
set -eu
if command -v pacman >/dev/null; then
	pacman -Syu --noconfirm --needed base-devel clang llvm git libffi pkgconf sdl3 ttf-dejavu procps-ng gnome-keyring dbus libsecret
else
	# (Debian: where gnome-keyring starts in a container, for a household's test)
	apt-get update && apt-get install -y build-essential clang llvm pkg-config libffi-dev git libsdl3-dev \
		fonts-dejavu-core procps gnome-keyring libsecret-1-0 dbus
fi
