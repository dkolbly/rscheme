include $(INSTALL_DIR)/resource/buildenv/preamble.mak

RSC=$(INSTALL_DIR)/bin/rsc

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
	cp $(PKG)/$(PKG).mif $(INSTALL_DIR)/resource/modules
	cp $(PKG)/$(PKG).mx $(INSTALL_DIR)/resource/modules
