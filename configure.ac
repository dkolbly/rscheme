dnl Top level configure for Rscheme
dnl This is the only configure humans have to run, further configurations are
dnl handled internally.

AC_INIT
AC_CONFIG_SRCDIR([BASE-VER])
AC_CONFIG_HEADERS([config.h])

RSCHEME_VERSION=`cat $srcdir/BASE-VER`
AC_SUBST(RSCHEME_VERSION)

AC_ARG_WITH(build_id,
  AS_HELP_STRING([--with-build_id=build-id],
    [specify a build id to use, default is Dev Build, <date>]))
if test x"${with_build_id}" != x
then RSCHEME_BUILD="$with_build_id"
else RSCHEME_BUILD="Dev Build, `date +'%Y-%m-%d %H:%M'`"
fi
AC_SUBST(RSCHEME_BUILD)

echo "Configuring: RScheme ($RSCHEME_VERSION $RSCHEME_BUILD)"

###############################################################################

# Configure arguments

AC_MSG_CHECKING([for flat install tree])
AC_ARG_ENABLE(flat_tree,
  AS_HELP_STRING([--enable-flat-tree=no|yes],
    [enable flat install tree]),
  enable_flat_tree=$enableval,
  enable_flat_tree=no)
case "$enable_flat_tree" in
no | yes) ;;
*)
  AC_MSG_ERROR([--enable-flat-tree argument must be yes or no])
  ;;
esac
AC_MSG_RESULT([$enable_flat_tree])
AC_SUBST(enable_flat_tree)

# This value is used by the top level Makefile for RSCHEME_DIR.
AC_MSG_CHECKING([for Rscheme installation directory])
# We can't use $exec_prefix directly here as the configure script hasn't
# processed defaults yet, the value could be NONE at this point.
if test "$enable_flat_tree" = yes
then rs_prefix='${exec_prefix}'
else rs_prefix='${exec_prefix}/lib/rs/${RSCHEME_VERSION}'
fi
AC_MSG_RESULT([$rs_prefix])
AC_SUBST(rs_prefix)

# Set up the "install" rule for the specified tree layout.
if test "$enable_flat_tree" = yes
then install_rules=install-common
else install_rules="install-common install-bin"
fi
AC_SUBST(install_rules)

# Enable the tree for building with the stage0 source directory.
# This is an internal parameter, not intended for general use.
AC_MSG_CHECKING([for building stage0])
AC_ARG_ENABLE(stage0-build,
  AS_HELP_STRING([--enable-stage0-build=no|yes],
    [enable building stage0 sources]),
  enable_stage0_build=$enableval,
  enable_stage0_build=no)
case "$enable_stage0_build" in
no) ;;
yes)
  if test ! -d $srcdir/stage0
  then
    AC_MSG_ERROR([cannot enable stage0 build, stage0 sources not present])
  fi
  ;;
*)
  AC_MSG_ERROR([--enable-stage0-build argument must be yes or no])
  ;;
esac
AC_MSG_RESULT([$enable_stage0_build])
AC_SUBST(enable_stage0_build)

# FIXME: Why not stage0/modules ?
if test "$enable_stage0_build" = yes
then MODULES_SUBDIR=stage0
     SYSTEM_BAS=stage0-system.bas
else MODULES_SUBDIR=modules
     SYSTEM_BAS=system.bas
fi
AC_SUBST(MODULES_SUBDIR)
AC_SUBST(SYSTEM_BAS)

# Default to yes if stage0 is in the tree, and we're not building stage0,
# otherwise no.
if test -d "$srcdir/stage0" -a "$enable_stage0_build" = no
then
  default_bootstrap=yes
else
  default_bootstrap=no
fi
AC_MSG_CHECKING([for bootstrapping via stage0])
AC_ARG_ENABLE(stage0_bootstrap,
  AS_HELP_STRING([--enable-stage0-bootstrap=no|yes],
    [enable bootstrapping via stage0]),
  enable_stage0_bootstrap=$enableval,
  enable_stage0_bootstrap=$default_bootstrap)
case "$enable_stage0_bootstrap" in
no) ;;
yes)
  if test ! -d $srcdir/stage0
  then
    AC_MSG_ERROR([Bootstrap directory stage0 not present in source tree])
  fi
  ;;
*)
  AC_MSG_ERROR([--enable-stage0-bookstrap argument must be yes or no])
  ;;
esac
AC_MSG_RESULT([$enable_stage0_bootstrap])
AC_SUBST(enable_stage0_bootstrap)

if test "$enable_stage0_build" = yes -a "$enable_stage0_bootstrap" = yes
then
  AC_MSG_ERROR([cannot specify both --enable-stage0-build --enable-stage0-bootstrap])
fi

# Set BUILD_RS to either the value from $PATH or stage0 if bootstrapping.
# N.B. The value set here has to be valid in the modules subdir.
AS_IF([test "$enable_stage0_bootstrap" = yes],
      [BUILD_RS="\$(abs_top_builddir)/build0/install/bin/rs"
       AC_SUBST(BUILD_RS)],
      [test "$enable_stage0_build" = yes],
      [BUILD_RS="\$(abs_top_builddir)/install/bin/rs"
       AC_SUBST(BUILD_RS)],
      [AC_PATH_PROG(BUILD_RS, rs, rs)])

AC_ARG_ENABLE(debug,
  AS_HELP_STRING([--enable-debug=no|yes],
    [enable debug support]))

AC_ARG_ENABLE(debug_info,
  AS_HELP_STRING([--enable-debug-info=no|yes],
    [generate compiler debug info]))

AC_MSG_CHECKING([whether to enable maintainer-specific portions of Makefiles])
AC_ARG_ENABLE(maintainer-mode,
  [AS_HELP_STRING([--enable-maintainer-mode=no|yes],
    [enable make rules and dependencies for maintainers])],
  USE_MAINTAINER_MODE=$enableval,
  USE_MAINTAINER_MODE=no)
AC_MSG_RESULT($USE_MAINTAINER_MODE)
if test "$USE_MAINTAINER_MODE" = yes
then MAINT=
else MAINT='#'
fi      
AC_SUBST(MAINT)dnl

AC_ARG_ENABLE(full_numeric_tower,
  AS_HELP_STRING([--enable-full-numeric-tower=no|yes],
    [enable full numeric tower (via GMP)]))

AC_ARG_ENABLE(dynamic_linking,
  AS_HELP_STRING([--enable-dynamic-linking=no|yes],
    [enable shared library support]))

AC_ARG_ENABLE(trace_signal_latency,
  AS_HELP_STRING([--enable-trace-signal-latency=no|yes],
    [enable trace signal latency]))

AC_ARG_ENABLE(profiling_hooks,
  AS_HELP_STRING([--enable-profiling-hooks=no|yes],
    [enable profiling hooks]))

AC_ARG_ENABLE(read_barrier,
  AS_HELP_STRING([--enable-read-barrier=no|yes],
    [enable read barrier]))

AC_ARG_ENABLE(pstore_unmapper,
  AS_HELP_STRING([--enable-pstore-unmapper=no|yes],
    [enable pstore unmapper]))

AC_ARG_ENABLE(utf_process_code,
  AS_HELP_STRING([--enable-utf-process-code=no|yes],
    [enable utf process code]))

AC_MSG_CHECKING([for readline support])
AC_ARG_WITH(readline,
  AS_HELP_STRING([--with-readline=no|std|yes|gnu],
    [select whether to use GNU readline, no=std, yes=gnu]))
case "$with_readline" in
  "") with_readline=no ;;
  no | yes | std | gnu) ;;
  *)
    AC_MSG_ERROR([invalid value for --with-readline: $with_readline])
    ;;
esac
AC_MSG_RESULT($with_readline)

AC_MSG_CHECKING([for GC support])
AC_ARG_WITH(gc,
  AS_HELP_STRING([--with-gc=irc|freelist|rtgc],
    [select which garbage-collection support to use]))
case "$with_gc" in
  "") with_gc=irc ;;
  irc | freelist | rtgc) ;;
  *)
    AC_MSG_ERROR([invalid value for --with-gc: $with_gc])
    ;;
esac
AC_MSG_RESULT($with_gc)

###############################################################################

# Compilation configury

AC_PROG_CC
AC_PROG_CPP

#
#  use C++ if using the RTGC
#

if test "$with_gc" = "rtgc"
then AC_LANG([C++])
     AC_PROG_CXX
     AC_PROG_CXXCPP
     gnu_c="$GXX"
     COMPILE="$CXX"
else gnu_c="$GCC"
     COMPILE="$CC"
fi

AC_SUBST(COMPILE)

# Set RSC_FLAGS to "-ccode" to compile all Scheme modules to C.
# The default is to not to.
if test -z "${RSC_FLAGS+is-set}"
then
  RSC_CFLAGS=""
fi
AC_SUBST(RSC_FLAGS)

# Default LL_RSC_FLAGS to "-ccode" to compile certain low level Scheme modules
# to C. This affects modules:
# corelib lowscm objsys iolib highscm compiler codegen
if test -z "${LL_RSC_FLAGS+is-set}"
then
  LL_RSC_FLAGS="-ccode"
fi
AC_SUBST(LL_RSC_FLAGS)

# By convention CFLAGS is for the user to override on the command line when
# running make. Eg, If the default CFLAGS is "-g -O2", and one wants to
# compile without optimization, one can do:
#
# $ make clean
# $ make all CFLAGS=-g
#
# If CFLAGS has other values, eg, those necessary for successful compilation,
# then that doesn't work. So the only flags we (generally) put in CFLAGS are
# -g and -O2 (or more generally -g<x> -O<n>), as well as things like
# -DNDEBUG.

# If CFLAGS is not set, default to -g -O2.
if test -z "${CFLAGS+is-set}"
then
  CFLAGS="-g -O2"
fi
AC_SUBST(CFLAGS)

# This is built up incrementally and then stored in the Makefile as RS_CFLAGS.
# The ultimate CFLAGS is defined in the Makefile using this and other values.

RS_CFLAGS=""

USE_INLINES=false
ASSERTIONS=false
PERMIT_APPLY_BACKTRACE=false
USE_STACK_CACHE=true
FAKE_TIME_THREADS=false

if test "$enable_debug" = "yes"
then ASSERTIONS=true
fi

if ! $ASSERTIONS
then CFLAGS="$CFLAGS -DNDEBUG"
fi

# FIXME: AC_PROG_LD
if test "${gnu_c}" = "yes" ; then
  GNU_C=true
  LD=${LD:-gcc}
  PERMIT_APPLY_BACKTRACE=true
  USE_INLINES=true
  STYLE=gcc
else
  GNU_C=false
  LD=${LD:-ld}
  PERMIT_APPLY_BACKTRACE=false
  USE_INLINES=false
  STYLE=ansi
fi

if test "$enable_debug" = "yes"
then USE_INLINES=false
     AC_DEFINE(DEBUG_BCI, 1)
else AC_DEFINE(DEBUG_BCI, 0)
fi

AC_CANONICAL_HOST
AC_C_BIGENDIAN

###############################################################################

# Platform configury

default_lib_modules=""
dl_default=no

include_rstore=rstore

# The cases here are sorted. Keep it that way.

case "${host}" in
  aarch64-*-*)  ARCH=aarch64 ; AC_DEFINE(PLATFORM_ARCH_AARCH64,1)
                # rstore does not work (yet) on 64-bit
                include_rstore="" ;;
  alpha*-*-*)   ARCH=alpha ; AC_DEFINE(PLATFORM_ARCH_ALPHA,1) ;;
  i?86-*-*)     ARCH=i386 ; AC_DEFINE(PLATFORM_ARCH_I386,1) ;;
  m68k-*-*)     ARCH=m68k ; AC_DEFINE(PLATFORM_ARCH_M68K,1) ;;
  mips-*-*)     ARCH=mips ; AC_DEFINE(PLATFORM_ARCH_MIPS,1) ;;
  powerpc-*-*)  ARCH=powerpc ; AC_DEFINE(PLATFORM_ARCH_PPC,1) ;;
  rs6000-*-*)   ARCH=powerpc ; AC_DEFINE(PLATFORM_ARCH_PPC,1) ;;
  s390-*-*)     ARCH=s390 ; AC_DEFINE(PLATFORM_ARCH_S390,1) ;;
  sparc-*-*)    ARCH=sparc ; AC_DEFINE(PLATFORM_ARCH_SPARC,1) ;;
  x86_64-*-*)   ARCH=x86_64 ; AC_DEFINE(PLATFORM_ARCH_X86_64,1)
                # rstore does not work (yet) on 64-bit
                include_rstore="" ;;
  *-*-*)        ARCH=unknown ; AC_DEFINE(PLATFORM_ARCH_UNKNOWN,1) ;;
esac
AC_MSG_RESULT(Found architecture: $ARCH)

# configure PLATFORM and PLATCAP (used in various #defines and
# for reading platform-specific config files)
#
# Also, for some systems, augment the set of default modules
# and whether dynamic linking is configured by default or not.

LDX_FLAGS="-lm"

# Some targets require extra base-lib support.
platform_base_lib=""

# The cases here are sorted. Keep it that way.

case "${host}" in
  m68k-*-nextstep*) PLATFORM=next ; PLATCAP=NEXT
                 ;;
  *-*-aix*)      PLATFORM=aix ; PLATCAP=AIX
                 dl_default=yes
                 default_lib_modules="fasl threads lss ${include_rstore}"
                 platform_base_lib=base-lib-aix
                 ;;
  *-*-bsdi*)     PLATFORM=bsdi ; PLATCAP=BSDI
                 ;;
  *-*-*bsd*)	 PLATFORM=bsd ; PLATCAP=BSD
                 dl_default=yes
                 default_lib_modules="fasl threads lss ${include_rstore}"
		 ;;
  *-*-darwin*)   PLATFORM=darwin ; PLATCAP=DARWIN
                 dl_default=yes
                 default_lib_modules="fasl threads lss"
                 ;;
  *-*-irix6*)    PLATFORM=irix ; PLATCAP=IRIX
                 LD="ld -old_ld"
                 default_lib_modules=""
                 dl_default=yes
                 ;;
  *-*-irix*)     PLATFORM=irix ; PLATCAP=IRIX
                 ;;
  *-*-linux*)    PLATFORM=linux ; PLATCAP=LINUX
                 dl_default=yes
                 default_lib_modules="fasl threads lss ${include_rstore}"
                 ;;
  *-*-rhapsody*) PLATFORM=rhapsody ; PLATCAP=RHAPSODY
                 default_lib_modules="fasl"
	         LDX_FLAGS=""
                 ;;
  *-*-sunos* | *-*-solaris*) PLATFORM=sunos ; PLATCAP=SUNOS
                 dl_default=yes
                 default_lib_modules="fasl threads lss ${include_rstore}"
                 ;;
  *-*-*)         PLATFORM=com ; PLATCAP=ANSI
                 ;;
esac
AC_MSG_RESULT(Found platform: $PLATFORM $PLATCAP)
AC_DEFINE_UNQUOTED([PLATFORM_$PLATCAP], 1)
AC_DEFINE_UNQUOTED([PLATFORM_TYPE], ["$PLATFORM"])

AC_SUBST(platform_base_lib)

default_lib_modules="general syscalls unixm calendar sets $default_lib_modules"

if test "$PLATFORM" = "linux"
then LDX_FLAGS="$LDX_FLAGS -ldl"
fi

if test "$PLATFORM" = "aix"
then LDX_FLAGS="$LDX_FLAGS -lcur -lbsd"
fi

if test "$PLATFORM" = "next"
then LDX_FLAGS="-sectcreate IMAGE system install/resource/system.img $LDX_FLAGS"
fi

if test "$PLATFORM" = "aix"
then RS_CFLAGS="$RS_CFLAGS -D_BSD=43 -D_ALL_SOURCE"
fi

# HWREGS is broken on the latest GCC (3.3) on both
# 68K and PowerPC...

hwregs=none

# AC_MSG_CHECKING(if we should use hardware registers)
#
# hwregs=platform/arch/$ARCH/hwregs
#
# if test "$PLATFORM" = "rhapsody"
# then # broken on Rhapsody, even though it is a gcc
#      hwregs=none
# fi
# 
# if test -r $hwregs -a $GNU_C = true
# then AC_MSG_RESULT(yes)
#      RS_CFLAGS="$RS_CFLAGS -DUSE_HW_REGS `cat $hwregs`"
# else AC_MSG_RESULT(no)
# fi

###############################################################################

# Option handling

#
#  handle specification of --with-gc={irc,freelist,rtgc}
#

GC=$with_gc

# If using readline library, add appropriate LDX flags.

case "$with_readline" in
  gnu | yes )
     rdln_dir=""
     for i in /lib /usr/lib /usr/local/lib $HOME/lib
     do if test -r $i/libreadline.a
        then rdln_dir=$i
	fi
     done
     if test -z "$rdln_dir"
     then echo "WARNING: could not find GNU readline library" >&2
          echo "         may need to patch rshell/Makefile" >&2
          LDX_FLAGS="-lreadline $LDX_FLAGS"
     else LDX_FLAGS="-L$rdln_dir -lreadline $LDX_FLAGS"
     fi
     if test -r /usr/lib/libcur.a
     then LDX_FLAGS="$LDX_FLAGS -lcur"
     else if test -r /usr/lib/libtermcap.a
	  then LDX_FLAGS="$LDX_FLAGS -ltermcap"
	  fi
     fi
     RDLN="gnu"
     ;;
  "std" | "no")
     RDLN="std"
     ;;
esac
AC_MSG_RESULT($RDLN)

if test "$enable_dynamic_linking" = "" -a "$dl_default" = "yes"
then enable_dynamic_linking=yes
fi

case "$enable_dynamic_linking" in
  yes )
     AC_CHECK_LIB(dl,dlopen)
	case "${host}" in
        *-*-aix*)
            LDX_FLAGS="-Wl,-bE:\$(INSTALL_DIR)/lib/rs.exp $LDX_FLAGS"
            ;;
	*-*-darwin*)
	    LDX_FLAGS="-dynamic $LDX_FLAGS"
	    ;;
	*-*-freebsd2*)
	    LDX_FLAGS="-Wl,-Bforcedynamic $LDX_FLAGS"
	    ;;
        *-*-sunos | *-*-solaris*)
	    LDX_FLAGS="$LDX_FLAGS -ldl"
	    ;;
	*)
	    LDX_FLAGS="-rdynamic $LDX_FLAGS"
	    ;;
	esac;
     ;;
  no )
     ;;
esac

if test "$enable_trace_signal_latency" = "yes"
then AC_DEFINE(TRACE_SIGNAL_LATENCY, 1)
else AC_DEFINE(TRACE_SIGNAL_LATENCY, 0)
fi

if test "$enable_profiling_hooks" = "yes"
then AC_DEFINE(PROFILING_HOOKS, 1)
     AC_DEFINE(ACCUM_GF_CACHE_HISTOGRAM,1)
     AC_DEFINE(ACCUM_BYTECODE_CORRELATION,1)
else AC_DEFINE(PROFILING_HOOKS, 0)
     AC_DEFINE(ACCUM_GF_CACHE_HISTOGRAM,0)
     AC_DEFINE(ACCUM_BYTECODE_CORRELATION,0)
fi

if test "$enable_read_barrier" = "yes"
then AC_DEFINE(INCLUDE_READ_BARRIER, 1)
     echo "*** WARNING:  read barrier support is still under development"
else AC_DEFINE(INCLUDE_READ_BARRIER, 0)
fi

if test "$enable_pstore_unmapper" = "yes"
then AC_DEFINE(INCLUDE_PSTORE_UNMAPPER, 1)
else AC_DEFINE(INCLUDE_PSTORE_UNMAPPER, 0)
fi

#
#  NOTE:  full-numeric-tower support is not fully implemented yet!
#         (fixnums roll over to longints, but not to MPs.  Also,
#         the implementation is still sketchy.)
#
if test "$enable_full_numeric_tower" = "yes"
then AC_DEFINE(FULL_NUMERIC_TOWER, 1)
     LDX_FLAGS="$LDX_FLAGS -lgmp"
     echo "*** WARNING:  full numeric tower support is sketchy at best."
     echo "              this option is still under development"
else AC_DEFINE(FULL_NUMERIC_TOWER, 0)
fi

if test "$enable_utf_process_code" = "yes"
then AC_DEFINE(UTF_PROCESS_CODE, 1)
else AC_DEFINE(UTF_PROCESS_CODE, 0)
fi

###############################################################################

# Compilation environment checks

AC_HEADER_DIRENT
AC_CHECK_HEADERS([alloca.h db3/db_185.h db/db.h db.h dirent.h execinfo.h ndir.h sys/dir.h sys/ndir.h sys/select.h sys/socket.h sys/time.h unistd.h])

AC_PATH_PROG(AR, ar, ar)
AC_PATH_PROG(RANLIB, ranlib, :)

AC_CHECK_TYPES(long long)
AC_CHECK_TYPE(socklen_t,[AC_DEFINE(HAVE_SOCKLEN_T,1)],[AC_DEFINE(HAVE_SOCKLEN_T,0)],[#include <sys/types.h>
#if HAVE_SYS_SOCKET_H
#include <sys/socket.h>
#endif])

# This sets SIZEOF_VOIDP in config.h.
AC_CHECK_SIZEOF([void*])

# We assume all current platforms support 64 bit ints, even 32-bit platforms.
AC_TYPE_INT64_T
AC_TYPE_UINT64_T

# Pointer ints for {,U}INT_WORD.
AC_TYPE_INTPTR_T
AC_TYPE_UINTPTR_T

AC_CHECK_MEMBER(struct timeval.tv_usec,
                [AC_DEFINE(HAVE_STRUCT_TIMEVAL,1)],
                [AC_DEFINE(HAVE_STRUCT_TIMEVAL,0)],
                [
#if HAVE_SYS_TIME_H
#include <sys/time.h>
#endif])

AC_CHECK_FUNCS(getcwd getenv gettimeofday getwd realpath \
  memcpy memmove ntohl ntohs setitimer strerror \
  stat mkdir chdir wait waitpid flock lockf getrusage usleep symlink \
  fgetln alloca erand48 backtrace)

dnl Check if the compiler supports computed gotos
AC_CACHE_CHECK(if computed goto works, rs_cv_computed_goto_works,
if test "$with_gc" = "rtgc"
then rs_cv_computed_goto_works=no
else AC_COMPILE_IFELSE([AC_LANG_PROGRAM([[]], [[void *target = &&destination;
destination: goto *target;]])],[rs_cv_computed_goto_works=yes],[rs_cv_computed_goto_works=no])
fi
)

dnl Check to see how to implement fcanget()
AC_CACHE_CHECK(if can use select in fcanget, rs_cv_fcanget_do_select,
AC_COMPILE_IFELSE([AC_LANG_PROGRAM([[#include <sys/time.h>
#include <stdio.h>
#include <sys/types.h>
#include <sys/select.h>
#include <unistd.h>]], [[  
  FILE *strm = stdin;
  fd_set r, w, x;
  int n, fd;
  struct timeval nodelay;
      
  nodelay.tv_sec = 0;
  nodelay.tv_usec = 0;

  fd = fileno( strm );

  FD_ZERO( &r );
  FD_ZERO( &w );
  FD_ZERO( &x );
  FD_SET( fd, &r );

  select( fd+1, &r, &w, &x, &nodelay );
]])],[rs_cv_fcanget_do_select=yes],[rs_cv_fcanget_do_select=no]))

AC_CACHE_CHECK(if FILE* has _IO_read_ptr, rs_cv_fcanget_use_io_read_ptr,
AC_COMPILE_IFELSE([AC_LANG_PROGRAM([[#include <stdio.h>]], [[FILE *strm = stdin;
int n = strm->_IO_read_end - strm->_IO_read_ptr;]])],[rs_cv_fcanget_use_io_read_ptr=yes],[rs_cv_fcanget_use_io_read_ptr=no]))

AC_CACHE_CHECK(if FILE* has _cnt, rs_cv_fcanget_use_cnt,
AC_COMPILE_IFELSE([AC_LANG_PROGRAM([[#include <stdio.h>]], [[FILE *strm = stdin;
int n = strm->_cnt;]])],[rs_cv_fcanget_use_cnt=yes],[rs_cv_fcanget_use_cnt=no]))

AC_CACHE_CHECK(if FILE* has _r, rs_cv_fcanget_use_r,
AC_COMPILE_IFELSE([AC_LANG_PROGRAM([[#include <stdio.h>]], [[FILE *strm = stdin;
int n = strm->_r;]])],[rs_cv_fcanget_use_r=yes],[rs_cv_fcanget_use_r=no]))


dnl Check if we can use the Pentium rdtsc instruction
AC_CACHE_CHECK(if Pentium RDTSC access works, rs_cv_pentium_rdtsc,
AC_COMPILE_IFELSE([AC_LANG_PROGRAM([[]], [[unsigned long long int t;
   __asm__ volatile( ".byte 0x0f,0x31" : "=A"(t) );]])],[rs_cv_pentium_rdtsc=yes],[rs_cv_pentium_rdtsc=no]))

dnl Check if Berkeley db is available

if test $ac_cv_header_db3_db_185_h = yes
then db_hh="db3/db_185.h"
else if test $ac_cv_header_db_db_h = yes
     then db_hh="db/db.h"
     else if test $ac_cv_header_db_h = yes
	  then db_hh="db.h"
	  else db_hh=""
	  fi
     fi
fi

if test "$db_hh"
then AC_CACHE_CHECK(if Berkeley db, rs_cv_db_works,
     AC_COMPILE_IFELSE([AC_LANG_PROGRAM([[#include <${db_hh}>
#include <stdio.h>
#include <sys/types.h>
#include <fcntl.h>]], [[
DB *db;
DBT k, v;
  db = dbopen( "test.db", O_CREAT|O_TRUNC, 0666, DB_BTREE, NULL );
  k.data = "hello";
  k.size = 5;
  v.data = "there";
  v.size = 5;
  db->put( db, &k, &v, R_NOOVERWRITE );
]])],[rs_cv_db_works=yes],[rs_cv_db_works=no]))
fi

if test "$rs_cv_db_works" = yes
then default_lib_modules="$default_lib_modules db"
fi

AC_MSG_RESULT(Default modules: ${default_lib_modules})
AC_SUBST(default_lib_modules)

AC_CACHE_CHECK(if ntoh protos are ok, rs_cv_ntoh_proto_ok,
AC_COMPILE_IFELSE([AC_LANG_PROGRAM([[#include <sys/types.h>]], [[extern unsigned long int ntohl( unsigned long int );
                extern unsigned short int ntohs( unsigned short int );]])],[rs_cv_ntoh_proto_ok=yes],[rs_cv_ntoh_proto_ok=no]))

AC_CACHE_CHECK(if <netinet/in.h> has ntoh protos, rs_cv_netinet_has_ntoh,
AC_COMPILE_IFELSE([AC_LANG_PROGRAM([[#include <netinet/in.h>]], [[return ntohl(2);]])],[rs_cv_netinet_has_ntoh=yes],[rs_cv_netinet_has_ntoh=no]))

if test "$rs_cv_ntoh_proto_ok" = no; then
  AC_DEFINE(NTOH_PROTO_OK, 0)
fi
if test "$rs_cv_netinet_has_ntoh" = yes; then
  AC_DEFINE(USE_NETINET_FOR_NTOH_PROTO, 1)
fi

if test "$rs_cv_pentium_rdtsc" = yes
then AC_DEFINE(USE_TIMEOFDAY_CLOCK,0)
     AC_DEFINE(USE_i586_CLOCK,1)
fi

if test $rs_cv_computed_goto_works = yes; then
  AC_DEFINE(USE_COMPUTED_GOTO, 1)
fi

if test $rs_cv_fcanget_do_select = yes
then AC_DEFINE(FCANGET_DO_SELECT, 1)
else AC_DEFINE(FCANGET_DO_SELECT, 0)
fi

if test $rs_cv_fcanget_use_io_read_ptr = yes
then AC_DEFINE(FCANGET_USE_IO_READ_PTR, 1)
else if test $rs_cv_fcanget_use_cnt = yes
     then AC_DEFINE(FCANGET_USE_CNT, 1)
     else if test $rs_cv_fcanget_use_r = yes
          then AC_DEFINE(FCANGET_USE_R, 1)
          fi
     fi
fi

dnl Check the return type of sprintf.  Kind of ugly ...
AC_CACHE_CHECK(sprintf returns int, rs_cv_sprintf_returns_int,
AC_COMPILE_IFELSE([AC_LANG_PROGRAM([[#include <stdio.h>
changequote(,)
changequote([,])dnl
]], [[changequote(<,>)dnl
char buf[20]; 
changequote([,])dnl
return (buf + sprintf(buf, "%d", 34))-buf;]])],[rs_cv_sprintf_returns_int=yes],[rs_cv_sprintf_returns_int=no]))

if test $rs_cv_sprintf_returns_int = no; then
  AC_DEFINE(SPRINTF_RETURNS_INT, 0)
fi

dnl Check to see if sigset_t is available (POSIX signals)
AC_CACHE_CHECK(for POSIX signals, rs_cv_posix_signals,
AC_COMPILE_IFELSE([AC_LANG_PROGRAM([[#include <signal.h>
changequote(,)
changequote([,])dnl
]], [[sigset_t new_sig, old_sig;
sigfillset( &new_sig );
sigemptyset( &old_sig );
sigprocmask( SIG_BLOCK, &new_sig, &old_sig )]])],[rs_cv_posix_signals=yes],[rs_cv_posix_signals=no]))
if test $rs_cv_posix_signals = no; then
  AC_DEFINE(USE_POSIX_SIGNALS, 0)
fi

###############################################################################

# Create auxiliary configury files

rm -f handc/heapi/mapf.c \
      handc/runtime/osglue.c \
      handc/runtime/dynlink.c

mkdir -p install/bin
mkdir -p install/include/rscheme
mkdir -p install/lib
mkdir -p install/resource/buildenv

dnl ... XXX need to figure out how to use libtool to generalize this...
dnl ... XXX currently, dynamic linking is very Linux/GCC specific

if test "$enable_dynamic_linking" = "yes"
then
  DL_C=
else
  DL_C="#"
fi
AC_SUBST(DL_C)

#
# pick up platform-dependent implementations of
# `mapf.c', `osglue.c', and `dynlink.c', if available else use the common ones
#

choose_most_specific() {
  dest=$1
  file=$2
  mkdir -p $dest
  # Compensate for "dest" being "foo/bar".
  case "$srcdir" in
  /*) top_srcdir="$srcdir" ;;
  *) top_srcdir="../../$srcdir" ;;
  esac
  if test -r $top_srcdir/handc/platform/$PLATFORM/$file
  then ln -f -s $top_srcdir/handc/platform/$PLATFORM/$file $dest/$file
  else ln -f -s $top_srcdir/handc/platform/com/$file $dest/$file
  fi
}

choose_most_specific handc/heapi mapf.c
choose_most_specific handc/runtime osglue.c
choose_most_specific handc/runtime dynlink.c

#
#  run some little config scripts, but only
#  if the platform doesn't supply a file
#

if test -r $srcdir/handc/platform/$PLATFORM/modulo.h
then cp $srcdir/handc/platform/$PLATFORM/modulo.h install/include/rscheme
else $COMPILE $srcdir/handc/cfg/mod.c
     test $? -ne 0 && exit 1
     if test -x ./a.exe
     then ax=./a.exe
     else ax=./a.out
     fi
     $ax > install/include/rscheme/modulo.h 
     test $? -ne 0 && exit 1
     rm -f $ax
fi

#
#  collect other compile-time flags
#

if $USE_INLINES
then RS_CFLAGS="$RS_CFLAGS -DINLINES"
     if test $GC = "irc"
     then RS_CFLAGS="$RS_CFLAGS -DGC_MACROS"
     fi
fi

if $PERMIT_APPLY_BACKTRACE
then AC_DEFINE([RECORD_CALL_CHAIN], 1, [/* for apply backtrace */])
fi

if $USE_STACK_CACHE
then AC_DEFINE([STACK_CACHE], 1)
fi

if $GNU_C
then RS_CFLAGS="$RS_CFLAGS -Wall -Wno-unused"
     if $ASSERTIONS
     then AC_DEFINE([USE_CONSTRUCTOR_EXPRS], 1)
     fi
     echo AC_DEFINE([_rs_inline], [inline])
     echo AC_DEFINE([_rs_noreturn], [__attribute__((__noreturn__))])
else echo AC_DEFINE([_rs_inline], [/* empty */])
     echo AC_DEFINE([_rs_noreturn], [/* empty */])
fi

if $FAKE_TIME_THREADS
then AC_DEFINE([TIMER_IS_MONOTONE_COUNTER], 1)
fi

###############################################################################

# Finish up

# Comment prefix for excluding GNU-make specific lines.
# Assume GNU make.
# TODO: Support for other makes?
# Use C=# to comment out GNU-make specific lines.
C=
AC_SUBST(C)

#
#............. configure RTGC includes .............
#

if test "$GC" = "rtgc"
then rm -rf install/include/rtgc
     cp -r $srcdir/handc/cfg/gc/rtgc/rtgc install/include
     rm -f install/include/rtgc/langtype.h
     ln -f -s ../rtgc/gcserver.h install/include/rscheme
     ln -f -s ../rscheme/langtype.h install/include/rtgc/langtype.h
     ln -f -s ../rscheme/gcclient1.ci install/include/rtgc/gcclient1.ci
     ln -f -s ../rscheme/gcclient2.ci install/include/rtgc/gcclient2.ci
fi

AC_SUBST(USE_INLINES)

AC_SUBST(RS_CFLAGS)

AC_SUBST(LD)
AC_SUBST(LDX_FLAGS)

AC_CONFIG_FILES([Makefile])
AC_CONFIG_FILES([build-preamble.mak build-postamble.mak build-config.sh])

# External module makefile fragments.
AC_CONFIG_FILES([
  install/resource/buildenv/preamble.mak:resource/buildenv/preamble.mak.in
  install/resource/buildenv/postamble.mak:resource/buildenv/postamble.mak.in
])

AC_CONFIG_FILES([lib-bld lib-config.mak])

# This line is suggested by autoconf.info "Automatic Remaking"
# so ‘config.status’ ensures that ‘config.h’ is considered up to date.
AC_CONFIG_FILES([config.stamp], [echo timestamp > config.stamp])

AC_CONFIG_FILES([handc/Makefile])
AS_IF([test "$enable_stage0_build" = yes],
  AC_CONFIG_FILES([stage0/Makefile:modules/Makefile.in]),
  AC_CONFIG_FILES([modules/Makefile]))

# handc subdirs
AC_CONFIG_FILES([
    handc/bci/Makefile:handc/bci/Makefile.in
    handc/dfltmain/Makefile:handc/dfltmain/Makefile.in
    handc/hasht/Makefile:handc/hasht/Makefile.in
    handc/heapi/Makefile:handc/heapi/Makefile.in
    handc/loadboot/Makefile:handc/loadboot/Makefile.in
    handc/runtime/Makefile:handc/runtime/Makefile.in
    handc/rshell/Makefile:handc/rshell/Makefile.in
    handc/unstub/Makefile:handc/unstub/Makefile.in
])

# Set up subdirs that depend on configuration choices.
#
# Autoconf docs recommend always passing literal strings to AC_CONFIG_FILES.
# That gets complicated here as there can only be one invocation of
# AC_CONFIG_FILES per "tag" (eg, rdln/Makefile). Therefore we take an alternate
# approach derived from gdb-18.1/sim/configure.ac:SIM_BUILD_TARGET.
# By the way, the GNU tools gcc,gdb,binutils provide a wealth of examples of
# how to use GNU's autotools.
AC_CONFIG_FILES([handc/rdln/Makefile:handc/cfg/rdln/$RDLN/Makefile.in])
AC_CONFIG_FILES([handc/gc/Makefile:handc/cfg/gc/$GC/Makefile.in])
AC_CONFIG_FILES([handc/gcadapt/Makefile:handc/cfg/gcadapt/$GC/Makefile.in])

AC_CONFIG_FILES([test/Makefile])

# If building stage0 then there are makefiles in stage0 that we need to copy
# to the build directory, and other build-time files to support building
# Rscheme without having an existing copy to bootstrap from.
if test "$enable_stage0_build" = yes
then
  for d in `ls -1 $srcdir/stage0`
  do
    if test -f "$srcdir/stage0/$d/Makefile"
    then
      AC_MSG_NOTICE([Installing Makefile for stage0/$d])
      mkdir -p stage0/$d
      rm -f stage0/$d/Makefile
      sed -e "s,^srcdir=.*\$,srcdir=\$(abs_top_srcdir)/stage0/$d," \
        < $srcdir/stage0/$d/Makefile > stage0/$d/Makefile
    fi
  done
  # These files are generated by the Rscheme compiler and saved in stage0.
  # Since they are generated files that need to exist in the build tree
  # we don't use symlinks back to their original copies in the source tree.
  cp $srcdir/stage0/subproj.mak stage0/subproj.mak
  mkdir -p install/include/rscheme handc/bci
  cp $srcdir/stage0/rlseconf.h install/include/rscheme/rlseconf.h
  cp $srcdir/stage0/stdmodul.h install/include/rscheme/stdmodul.h
  cp $srcdir/stage0/bcfrags.ci handc/bci/bcfrags.ci
  cp $srcdir/stage0/bcojump.ci handc/bci/bcojump.ci
  cp $srcdir/stage0/bcpjump.ci handc/bci/bcpjump.ci
  # Rename system.bas so Makefile won't try to rebuild it.
  cp $srcdir/stage0/system.bas stage0-system.bas
fi

AC_OUTPUT
