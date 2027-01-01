#!/bin/sh
# Perform the various build tests.
# Usage: sh run-build-test.sh top-src-dir kind
#
# kind can have options appended to the base builds, separated by "~".
# "~" is chosen to not interfere with make's rules: colon and | are out.
#
# The current supported options are:
# flat: pass --enable-flat-tree to configure
#
# These tests are written here to keep all the shell complexity out of the
# Makefile.
#
# N.B. The stage0 build test requires making a copy of the tree, and we use
# "git clone" to do this. Therefore this test only tests what's checked in,
# and not the tree with any uncommited changes.
#
# TODO: Run the testsuite on each build.

# Strict error checking
set -eu

if test $# -ne 2
then
  echo >&2 "Usage: run-build-test.sh top-src-dir kind"
  exit 1
fi

set -x

source ../build-config.sh

TOP_SRC_DIR=$1
KIND=$2

BASE_KIND=`echo $KIND | sed -e 's,~.*$,,'`
OPTIONS=`echo $KIND | sed -e 's,^[^~]*~,,' | sed -e 's,~, ,g'`
if test "$OPTIONS" = $KIND
then
  OPTIONS=""
fi

extra_configure_options=""
for opt in $OPTIONS
do
  case $opt in
  flat)
    extra_configure_options="$extra_configure_options --enable-flat-tree"
    ;;
  *)
    echo >&2 "Invalid option: $opt"
    exit 1
    ;;
  esac
done

# Note that .gitignore will ignore this directory if the user happens to be
# building in the source tree. However, doing so is not recommended.
BUILD_DIR=`pwd`/${KIND}.build
PREFIX_DIR="$BUILD_DIR/release"

JOBS=10

prep_test_dir() {
  testdir=$1
  rm -rf "$testdir"
  mkdir "$testdir"
}

case $BASE_KIND in
build-with-installed-rs)
  prep_test_dir "$BUILD_DIR"
  cd "$BUILD_DIR"
  # Disable bootstrapping so that this tests with the installed rs even if
  # stage0 is in the source tree.
  "$TOP_SRC_DIR/configure" --disable-stage0-bootstrap --prefix="$PREFIX_DIR" \
    $extra_configure_options
  make -w -j$JOBS all
  make -w -j$JOBS rsc
  make -w -j$JOBS install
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
    ../configure --disable-stage0-bootstrap --prefix=`pwd`/discard \
      $extra_configure_options
    make -w -j$JOBS stage0-source
    # We could test for more files, but this is good enough for now.
    if test ! -f stage0/system.bas
    then
      echo >&2 "make stage0-source failed, system.bas not present"
      exit 1
    fi
    make -w -j$JOBS install-stage0-source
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
    ../configure --enable-stage0-bootstrap --prefix="$PREFIX_DIR" \
      $extra_configure_options
    make -w -j$JOBS stage0
    make -w -j$JOBS all
    make -w -j$JOBS rsc
    make -w -j$JOBS install
    $PREFIX_DIR/bin/rs -e '(display "hello\n")' -exit
  )
  if test $? -ne 0 ; then exit 1 ; fi
  ;;

build-lib-modules)
  prep_test_dir "$BUILD_DIR"
  cd "$BUILD_DIR"
  # Disable bootstrapping so that this tests with the installed rs even if
  # stage0 is in the source tree.
  "$TOP_SRC_DIR/configure" --disable-stage0-bootstrap --prefix="$PREFIX_DIR" \
    $extra_configure_options
  make -w -j$JOBS all
  make -w -j$JOBS rsc
  make -w -j$JOBS install
  # Lib module builds don't support parallel makes yet, but -j isn't passed
  # on by lib-bld yet.
  PATH="$PREFIX_DIR/bin:$PATH" make -w -j$JOBS lib-modules
  PATH="$PREFIX_DIR/bin:$PATH" make -w -j$JOBS install-lib-modules
  ;;

# Build with several features turned on.
# TODO: --enable-full-numeric-tower builds but gets panic on startup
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
    --enable-utf-process-code
  make -w -j$JOBS all
  make -w -j$JOBS rsc
  make -w -j$JOBS install
  $PREFIX_DIR/bin/rs -e '(display "hello\n")' -exit
  ;;

*)
  echo >&2 "Error: invalid build test base kind: $BASE_KIND"
  exit 1
  ;;
esac

# If we get there then the build has completed successfully.
