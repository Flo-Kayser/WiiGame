#!/bin/sh

export DEVKITPRO=/opt/devkitpro
export DEVKITPPC=/opt/devkitpro/devkitPPC
export PATH="$DEVKITPRO/portlibs/wii/bin:$DEVKITPRO/portlibs/ppc/bin:$DEVKITPRO/tools/bin:$DEVKITPPC/bin:$PATH"

echo "Wii toolchain environment loaded: DEVKITPPC=$DEVKITPPC"
