dnl Process this file with autoconf to produce a configure script.

AC_INIT
AC_CONFIG_SRCDIR([timebase.h])

AC_PROG_CC
AC_PROG_CPP
AC_CANONICAL_HOST

dnl -------------------------------------------------------------------------
dnl  Configure options
dnl -------------------------------------------------------------------------

dnl Assume we're invoked by make.pkg, and therefore --with-rs and
dnl --prefix are passed.

AC_ARG_WITH(rs,
  AS_HELP_STRING([--with-rs=/path/to/rs],
    [specify the path to rs to use, which can come from PATH]),
    [],
    AC_MSG_ERROR([--with-rs=/path/to/rs must be provided]))
rs_prefix="`$with_rs --install`"
AC_SUBST(rs_prefix)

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

dnl -------------------------------------------------------------------------

echo "host is: $host"

case "$host" in
  rs6000-*-aix*)   ARCH=rs6000   ;;
  powerpc-*-aix*)  ARCH=rs6000   ;;
  powerpc-*-darwin*) ARCH=ppcdarwin ;;
  powerpc-*-*)     ARCH=ppc      ;;
  *)               ARCH=posix    ;;
esac

if test -f "$ARCH"/readtime.s
then READ_S="$ARCH"/readtime.s
     AC_DEFINE(HAS_NATIVE_TIMEBASE,1)
     echo " (using $ARCH/readtime.s)"
else if test -f "$ARCH"/readtime.c
     then READ_C="$ARCH"/readtime.c
          AC_DEFINE(HAS_NATIVE_TIMEBASE,1)
          echo " (using $ARCH/readtime.c)"
     else READ_C=""
          AC_DEFINE(HAS_NATIVE_TIMEBASE,0)
          echo " (no $ARCH/readtime.s; Using timeval)"
     fi
fi

AC_SUBST(READ_C)
AC_SUBST(READ_S)

AC_CONFIG_HEADERS([config.h])
AC_CONFIG_FILES([Makefile])
AC_OUTPUT
