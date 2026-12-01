# Godot build environment: the Steam Runtime 4.0 SDK.
#
# Steam Runtime 4 is Debian 13 "trixie" (glibc 2.41, GCC 14). A template built
# in here runs in Steam Linux Runtime 4.0, and outside Steam on distros with
# glibc 2.41 or newer.
#
#   docker build -t godot-steamrt4-build .
#
FROM registry.gitlab.steamos.cloud/steamrt/steamrt4/sdk:latest

# The SDK already has everything the Linux build needs: GCC, SCons 4.8,
# pkg-config, git, and the X11, Wayland (with wayland-scanner), xkbcommon, ALSA,
# PulseAudio, udev, D-Bus and fontconfig headers. Godot loads those libraries at
# run time (use_sowrap), so nothing else has to be installed.

# The container runs as your host UID, so keep SCons' scratch files out of
# root-owned directories.
ENV HOME=/tmp
WORKDIR /src

RUN gcc --version && scons --version && wayland-scanner --version
