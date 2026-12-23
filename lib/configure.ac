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

AC_CONFIG_SUBDIRS([graphics/gd])

AC_CONFIG_FILES([Makefile])
AC_OUTPUT
