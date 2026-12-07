dnl Process this file with autoconf to produce a configure script.

AC_INIT
AC_CONFIG_SRCDIR([README])

AC_PROG_CC()

AC_ARG_WITH([rs],
  [AS_HELP_STRING([--with-rs],
    [specify the path to the `rs' program])],
  [],
  AC_MSG_ERROR([--with-rs=/absolute/path/to/rs must be provided]))

AC_SUBST(with_rs)
AC_SUBST(prefix)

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

AC_CONFIG_SUBDIRS([graphics/gd])

AC_CONFIG_FILES([Makefile])
AC_OUTPUT
