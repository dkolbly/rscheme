#!/bin/sh
# Perform the various build tests.
# Usage: sh run-build-test.sh top-src-dir kind
#
# These tests are written here to keep all the shell complexity out of the
# Makefile.

# Strict error checking
set -eu

if test $# -ne 2
then
  echo >&2 "Usage: run-build-test.sh top-src-dir kind"
  exit 1
fi

set -x

TOP_SRC_DIR=$1
KIND=$2

# Note that .gitignore will ignore this directory if the user happens to be
# building in the source tree. However, doing so is not recommended.
BUILD_DIR=`pwd`/${KIND}.build
PREFIX_DIR="$BUILD_DIR/release"

prep_test_dir() {
  testdir=$1
  rm -rf "$testdir"
  mkdir "$testdir"
}

case $KIND in
build-with-installed-rs)
  prep_test_dir "$BUILD_DIR"
  cd "$BUILD_DIR"
  # Disable bootstrapping so that this tests with the installed rs even if
  # stage0 is in the source tree.
  "$TOP_SRC_DIR/configure" --disable-stage0-bootstrap --prefix="$PREFIX_DIR"
  make -w all
  make -w rsc
  make -w install
  $PREFIX_DIR/bin/rs -e '(display "hello\n")' -exit
  ;;

build-full-stage0-bootstrap)
  # Test a full bootstrap of building stage0 sources and then using those
  # sources to do a bootstrap. We need to install our own copy of stage0 into
  # the source tree. Therefore we make a copy and use that.

  current_branch=`cd $TOP_SRC_DIR && git branch --show-current`
  prep_test_dir "$BUILD_DIR"
  cd "$BUILD_DIR"
  git clone `cd "$TOP_SRC_DIR" && pwd`
  cd rscheme
  git switch "$current_branch"

  # First build stage0 sources and install them into our newly cloned tree.
  (
    set -eu
    mkdir stage0.build
    cd stage0.build
    ../configure --disable-stage0-bootstrap --prefix=`pwd`/discard
    make -w stage0-source
    # We could test for more files, but this is good enough for now.
    if test ! -f stage0/system.bas
    then
      echo >&2 "make stage0-source failed, system.bas not present"
      exit 1
    fi
    make -w install-stage0-source
  )
  if test $? -ne 0 ; then exit 1 ; fi

  # Build rs using stage0 sources.
  (
    set -eu
    prep_test_dir bootstrap.build
    cd bootstrap.build
    # Make sure there is no valid RS in $PATH.
    mkdir bin
    cat >bin/rs <<EOF
#!/bin/sh
echo >&2 "BAD RS INVOKED, ARGS: $@"
exit 1
EOF
    chmod +x bin/rs
    PATH=`pwd`/bin:$PATH
    # Print which rs is found for assurance purposes.
    echo "\$PATH RS for bootstrap test is: `which rs`"
    ../configure --enable-stage0-bootstrap --prefix="$PREFIX_DIR"
    make -w stage0
    make -w all
    make -w rsc
    make -w install
    $PREFIX_DIR/bin/rs -e '(display "hello\n")' -exit
  )
  if test $? -ne 0 ; then exit 1 ; fi
  ;;

build-packages)
  prep_test_dir "$BUILD_DIR"
  cd "$BUILD_DIR"
  # Disable bootstrapping so that this tests with the installed rs even if
  # stage0 is in the source tree.
  "$TOP_SRC_DIR/configure" --disable-stage0-bootstrap --prefix="$PREFIX_DIR"
  make -w all
  make -w rsc
  make -w install
  PATH="$PREFIX_DIR/bin:$PATH" make -w packages
  PATH="$PREFIX_DIR/bin:$PATH" make -w install-packages
  ;;

# Build with several features turned on, eg, numeric tower.
# TODO: builds but gets panic on startup
# --enable-full-numeric-tower
build-with-all-enables)
  prep_test_dir "$BUILD_DIR"
  cd "$BUILD_DIR"
  # Disable bootstrapping so that this tests with the installed rs even if
  # stage0 is in the source tree.
  "$TOP_SRC_DIR/configure" --disable-stage0-bootstrap --prefix="$PREFIX_DIR" \
    --enable-dynamic-linking \
    --enable-trace-signal-latency \
    --enable-profiling-hooks \
    --enable-read-barrier \
    --enable-pstore-unmapper \
    --enable-utf-process-code \
    CPPFLAGS="$CPPFLAGS" \
    LDFLAGS="$LDFLAGS"
  make -w all
  make -w rsc
  make -w install
  $PREFIX_DIR/bin/rs -e '(display "hello\n")' -exit
  ;;

*)
  echo >&2 "Error: invalid build test kind: $KIND"
  exit 1
  ;;
esac

# If we get there then the build has completed successfully.
