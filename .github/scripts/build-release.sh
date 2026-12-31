#!/bin/sh
# Run from the top of the source directory to configure/build the tree.
#
# Args: host kind build-dir install-dir
#   host is one of i386-linux, amd64-linux, aarch64-linux, aarch64-darwin
#   kind is one of: base, stage0-source, with-stage0
#    TODO: full (includes full-numeric-tower, maybe more), via-stage0
#   build-dir is where to do the build
#   install-dir is the argument to --prefix
#
# N.B. We assume existing rs for bootstrapping is in $PATH.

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

# This can be a relative path
BUILD_DIR=$3

# This must be an absolute path
INSTALL_DIR=$4

case "$KIND" in
base | stage0-source | with-stage0) ;;
*)
  echo >&2 "Bad build kind"
  exit 1
  ;;
esac

case "$INSTALL_DIR" in
/*) ;;
*)
  echo >&2 "install-dir is not an absolute path"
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

JOBS=10

build_stage0_source() {
  case $HOST in
  i386-linux)
    CC="gcc -m32" LD="ld -m elf_i386" /bin/sh $DASH_X "$SRC_DIR/configure" \
      --host=i386-linux --prefix=`pwd`/discard --disable-stage0-bootstrap
    # The contents of config.h helps debugging. KISS and always dump it.
    cat config.h
    make -w -j$JOBS stage0-source CC="gcc -m32" LD="ld -m elf_i386"
    ;;

  amd64-linux | aarch64-linux | aarch64-darwin)
    /bin/sh $DASH_X "$SRC_DIR/configure" \
      --prefix=`pwd`/discard --disable-stage0-bootstrap
    # The contents of config.h helps debugging. KISS and always dump it.
    cat config.h
    make -w -j$JOBS stage0-source
    ;;
  esac

  # Simple sanity check
  if test ! -f stage0/system.bas
  then
    echo >&2 "make stage0-source failed, stage0/system.bas not present"
    exit 1
  fi

  # Install stage0 source into the source tree for later use during the build.
  make -w -j$JOBS install-stage0-source
}

build_release() {
  if test "$KIND" = "with-stage0"
  then
    bootstrap_arg=--enable-stage0-bootstrap
    # Put a bogus rs into $PATH to catch cases where we erroneously use it.
    mkdir bad-bin
    cat >bad-bin/rs <<EOF
#!/bin/sh
echo >&2 "BAD RS INVOKED, ARGS: $@"
exit 1
EOF
    chmod +x bad-bin/rs
    PATH=`pwd`/bad-bin:$PATH
    # Print which rs is found for assurance purposes.
    echo "\$PATH RS for bootstrap test is: `which rs`"
  else
    bootstrap_arg=--disable-stage0-bootstrap
  fi

  case $HOST in
  i386-linux)
    CC="gcc -m32" LD="ld -m elf_i386" /bin/sh $DASH_X "$SRC_DIR/configure" \
      --host=i386-linux --prefix="$INSTALL_DIR" $bootstrap_arg
    # The contents of config.h helps debugging. KISS and always dump it.
    cat config.h
    if test "$KIND" = "with-stage0"
    then
      make -w -j$JOBS stage0 CC="gcc -m32" LD="ld -m elf_i386"
    fi
    make -w -j$JOBS all CC="gcc -m32" LD="ld -m elf_i386"
    make -w -j$JOBS rsc CC="gcc -m32" LD="ld -m elf_i386"
    make -w -j$JOBS install
    # Lib module builds don't support parallel makes yet, but -j isn't passed
    # on by lib-bld yet.
    PATH="$INSTALL_DIR/release/bin:$PATH" make -w -j$JOBS lib-modules \
      CC="gcc -m32" LD="ld -m elf_i386"
    PATH="$INSTALL_DIR/release/bin:$PATH" make -w -j$JOBS install-lib-modules
    ;;

  amd64-linux | aarch64-linux | aarch64-darwin)
    /bin/sh $DASH_X "$SRC_DIR/configure" \
      --prefix="$INSTALL_DIR" $bootstrap_arg
    # The contents of config.h helps debugging. KISS and always dump it.
    cat config.h
    if test "$KIND" = "with-stage0"
    then
      make -w -j$JOBS stage0
    fi
    make -w -j$JOBS all
    make -w -j$JOBS rsc
    make -w -j$JOBS install
    # Lib module builds don't support parallel makes yet, but -j isn't passed
    # on by lib-bld yet.
    PATH="$INSTALL_DIR/release/bin:$PATH" make -w -j$JOBS lib-modules
    PATH="$INSTALL_DIR/release/bin:$PATH" make -w -j$JOBS install-lib-modules
    ;;

  *)
    echo >&2 "Invalid host: $HOST"
    exit 1
    ;;
  esac
}

case "$KIND" in
base | with-stage0)
  build_release
  ;;
stage0-source)
  build_stage0_source
  ;;
esac
