# FIXME: This Makefile is incomplete.

include ../../pkg-config.mak
include $(RSCHEME_DIR)/resource/buildenv/preamble.mak

CFILES=main.c cursesx.c
OFILES=$(CFILES:.c=.o)
DEPFILES=$(CFILES:%.c=$(DEPDIR)/%.d)

PRODUCT=rsmail

.PHONY: all install clean

all:: $(PRODUCT) curses.img

$(PRODUCT): $(OFILES)
	$(CC) $(OFILES) $(LDX_FLAGS) -o $(PRODUCT) -lrs -lm -lcurses

%.o: %.c | $(DEPDIR)
	$(CC) -c $< -o $@ $(CPPFLAGS) $(ALL_CFLAGS)

$(DEPDIR):
	mkdir -p $@

clean::
	rm -f $(OFILES) $(PRODUCT)
	rm -rf $(DEPDIR)

curses.mif: wfuncs.scm curses.mcf smail.scm viewquery.scm query.scm
	$(RSC) -v -p curses.mcf

curses.img: curses.mif
	echo '(load "bld")' | $(RSC)

PKG=curses

install::
	cp $(PKG_STAGING_INSTALL_DIR)/$(PKG).mif $(INSTALL_DIR)/resource/modules
	cp $(PKG_STAGING_INSTALL_DIR)/$(PKG).mx $(INSTALL_DIR)/resource/modules

-include $(DEPFILES)
