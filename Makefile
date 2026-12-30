# CabApp: the software centre for Cabpatch, in Cabby.
#
#   make            cabapp, compiled
#   make check      type- and ownership-check it, and its style
#   make test       its tests (tests/run.sh): its window run by a script
#                   with no screen, on a catalogue of its own, nothing
#                   installed for real
#   make install    into $(PREFIX)/bin, with a .desktop file
#   make uninstall  takes them out again
#
# Needs Cabby 1.113.0 or newer. What it shows comes from AppStream
# (appstreamcli: the appstream package on Debian, appstream and
# archlinux-appstream-data on Arch), Flatpak (if it's installed), and the
# Cabby suite's repositories on GitHub (git, and Cabby, to build them).

CABBY   ?= cabby
PREFIX  ?= /usr/local
SOURCES := $(wildcard src/*.cby)

all: cabapp

cabapp: $(SOURCES)
	$(CABBY) -c src/cabapp.cby -o $@

check:
	$(CABBY) --check src/cabapp.cby
	$(CABBY) --style src/cabapp.cby

test: cabapp
	tests/run.sh ./cabapp

install: cabapp
	install -d $(DESTDIR)$(PREFIX)/bin $(DESTDIR)$(PREFIX)/share/applications $(DESTDIR)$(PREFIX)/share/icons/hicolor/scalable/apps
	install -m 755 cabapp $(DESTDIR)$(PREFIX)/bin/cabapp
	install -m 644 cabapp.desktop $(DESTDIR)$(PREFIX)/share/applications/cabapp.desktop
	install -m 644 data/cabapp.svg $(DESTDIR)$(PREFIX)/share/icons/hicolor/scalable/apps/cabapp.svg

uninstall:
	rm -f $(DESTDIR)$(PREFIX)/bin/cabapp $(DESTDIR)$(PREFIX)/share/applications/cabapp.desktop \
		$(DESTDIR)$(PREFIX)/share/icons/hicolor/scalable/apps/cabapp.svg

.PHONY: all check test install uninstall clean

clean:
	rm -f cabapp

# A newer Cabby: the programs built again with it. Each carries Cabby's
# runtime inside it, so a fix in Cabby (a library's, the gui's) reaches a
# program only when it's built again, not when only Cabby is.
CABBY_BUILT := $(firstword $(shell command -v $(CABBY) 2>/dev/null))
cabapp: $(CABBY_BUILT)
