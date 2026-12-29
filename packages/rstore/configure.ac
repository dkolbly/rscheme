dnl Process this file with autoconf to produce a configure script. -*-sh-*-

AC_INIT
AC_CONFIG_SRCDIR([swizzler.h])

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

echo "RScheme `$with_rs --version` in $rs_prefix, prefix=$prefix"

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

AC_CONFIG_HEADERS([config.h])
AC_CONFIG_FILES([Makefile glue.scm])
AC_CONFIG_FILES([lru_model/Makefile old_model/Makefile])

AC_OUTPUT
