#!/bin/sh
# Run from the top of the source directory to configure/build the tree.
#
# Args: host kind build-dir install-dir
#   host is one of i386-linux, amd64-linux, aarch64-linux, aarch64-darwin
#   kind is one of: base
#    TODO: full (includes full-numeric-tower, maybe more), via-stage0
#   build-dir is where to do the build
#   install-dir is the argument to --prefix
#
# N.B. We assume existing rs for bootstrapping is in $PATH.
#
# TODO:
# - build packages

# false or true, for debugging the build
# This has actually proved useful, some failures have only appeared in CI.
DEBUG=false

if [ $# -ne 4 ]
then
  echo >&2 "Usage: build-release.sh host kind build-dir install-dir"
  exit 1
fi

set -eu
set -x

HOST=$1
KIND=$2
BUILD_DIR=$3
INSTALL_DIR=$4

case "$KIND" in
base) ;;
*)
  echo >&2 "Bad build kind"
  exit 1
  ;;
esac

SRC_DIR=`pwd`
mkdir "$BUILD_DIR"
cd "$BUILD_DIR"

if $DEBUG
then
  DASH_X=-x
else
  DASH_X=
fi

case $HOST in
i386-linux)
  CC="gcc -m32" LD="ld -m elf_i386" /bin/sh $DASH_X "$SRC_DIR/configure" --host=i386-linux --prefix="$INSTALL_DIR"
  # The contents of config.h helps debugging. KISS and always dump it.
  cat config.h
  make -w all CC="gcc -m32" LD="ld -m elf_i386"
  make -w rsc CC="gcc -m32" LD="ld -m elf_i386"
  make -w install
  PATH="$INSTALL_DIR/release/bin:$PATH" make -w packages CC="gcc -m32" LD="ld -m elf_i386"
  PATH="$INSTALL_DIR/release/bin:$PATH" make -w install-packages
  ;;
amd64-linux | aarch64-linux | aarch64-darwin)
  /bin/sh $DASH_X "$SRC_DIR/configure" --prefix="$INSTALL_DIR"
  # The contents of config.h helps debugging. KISS and always dump it.
  cat config.h
  make -w all
  make -w rsc
  make -w install
  PATH="$INSTALL_DIR/release/bin:$PATH" make -w packages
  PATH="$INSTALL_DIR/release/bin:$PATH" make -w install-packages
  ;;
*)
  echo >&2 "Invalid host: $HOST"
  exit 1
  ;;
esac
