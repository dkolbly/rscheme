# FIXME: This Makefile is incomplete.

include ../../pkg-config.mak
include $(RSCHEME_DIR)/resource/buildenv/preamble.mak

CFILES=main.c cursesx.c
OFILES=$(CFILES:.c=.o)

PRODUCT=rsmail

.PHONY: all install clean

all:: $(PRODUCT) curses.img

$(PRODUCT): $(OFILES)
	$(CC) $(OFILES) $(LDX_FLAGS) -o $(PRODUCT) -lrs -lm -lcurses

clean::
	rm -f $(OFILES) $(PRODUCT)

depend::
	$(CC) $(CFLAGS) -MM -I. $(CFILES) > depends

#.. include depends

curses.mif: wfuncs.scm curses.mcf smail.scm viewquery.scm query.scm
	$(RSC) -v -p curses.mcf

curses.img: curses.mif
	echo '(load "bld")' | $(RSC)

PKG=curses

install::
	cp $(PKG_STAGING_INSTALL_DIR)/$(PKG).mif $(INSTALL_DIR)/resource/modules
	cp $(PKG_STAGING_INSTALL_DIR)/$(PKG).mx $(INSTALL_DIR)/resource/modules
