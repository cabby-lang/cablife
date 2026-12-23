#!/bin/sh
# What CabLife's tests need, on Arch: Cabby's build (with SDL 3 for gui), a
# font, and for a household's test a keyring (gnome-keyring, in a D-Bus
# session of its own).
set -eu
pacman -Syu --noconfirm --needed base-devel clang llvm git libffi pkgconf sdl3 ttf-dejavu procps-ng gnome-keyring dbus libsecret
