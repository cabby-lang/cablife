# CabLife: your calendar, in Cabby.
#
#   make            cablife, compiled
#   make check      type- and ownership-check it, and its style
#   make test       its tests (tests/run.sh): its parts, and its window run
#                   by a script with no screen
#   make install    into $(PREFIX)/bin, with a .desktop file
#   make uninstall  takes them out again
#   make apk        cablife.apk, an Android app (Cabby's android/README.md
#                   says what that needs)
#
# Needs Cabby 1.118.0 or newer. It syncs through Cabweb's sync server
# (cabweb-sync, from Cabweb's pull request that adds cablife), where Cabweb
# syncs.

CABBY   ?= cabby
PREFIX  ?= /usr/local
SOURCES := $(wildcard src/*.cby)

all: cablife

cablife: $(SOURCES)
	$(CABBY) -c src/cablife.cby -o $@

apk: $(SOURCES)
	$(CABBY) -c src/cablife.cby --android --app-name CabLife --app-id org.cabby.cablife -o cablife.apk

check:
	$(CABBY) --check src/cablife.cby
	$(CABBY) --style src/cablife.cby

test: cablife
	tests/run.sh ./cablife

# CabLife as a Mac app (CabLife.app: its icon in Launchpad, the Dock and
# Spotlight), made by Cabby's cabby-mac-app; make install on a Mac puts it
# in /Applications (APPLICATIONS=~/Applications: your own alone)
APPLICATIONS ?= /Applications
# (beside the cabby it's built with, if that's Cabby's own folder; else installed)
CABBY_MAC_APP ?= $(if $(wildcard $(dir $(CABBY))tools/cabby-mac-app),$(dir $(CABBY))tools/cabby-mac-app,cabby-mac-app)
CabLife.app: cablife data/cablife.svg
	$(CABBY_MAC_APP) CabLife ./cablife data/cablife.svg --camera "To scan a sync code's QR code."

install: cablife
	install -d $(DESTDIR)$(PREFIX)/bin $(DESTDIR)$(PREFIX)/share/applications $(DESTDIR)$(PREFIX)/share/icons/hicolor/scalable/apps
	install -m 755 cablife $(DESTDIR)$(PREFIX)/bin/cablife
	install -m 644 cablife.desktop $(DESTDIR)$(PREFIX)/share/applications/cablife.desktop
	install -m 644 data/cablife.svg $(DESTDIR)$(PREFIX)/share/icons/hicolor/scalable/apps/cablife.svg
ifeq ($(shell uname -s),Darwin)
	@# (on a Mac: CabLife.app in Applications, opened from Launchpad and the Dock)
	@# (with a Cabby that has cabby-mac-app, 1.114 or newer: else said, and left)
	@if command -v $(CABBY_MAC_APP) > /dev/null 2>&1; then \
		$(MAKE) CabLife.app && mkdir -p $(DESTDIR)$(APPLICATIONS) && rm -rf $(DESTDIR)$(APPLICATIONS)/CabLife.app && \
		cp -R CabLife.app $(DESTDIR)$(APPLICATIONS)/CabLife.app && \
		echo "CabLife is in $(APPLICATIONS): open it from Launchpad or Spotlight (and keep it in the Dock)"; \
	else echo "No CabLife.app: this Cabby hasn't cabby-mac-app (it's in 1.114 and newer)"; fi
endif

uninstall:
	rm -rf $(DESTDIR)$(APPLICATIONS)/CabLife.app
	rm -f $(DESTDIR)$(PREFIX)/bin/cablife $(DESTDIR)$(PREFIX)/share/applications/cablife.desktop \
		$(DESTDIR)$(PREFIX)/share/icons/hicolor/scalable/apps/cablife.svg

.PHONY: all apk check test install uninstall clean

clean:
	rm -f cablife cablife.apk
	rm -rf shots CabLife.app

# A newer Cabby: the programs built again with it. Each carries Cabby's
# runtime inside it, so a fix in Cabby (a library's, the gui's) reaches a
# program only when it's built again, not when only Cabby is.
CABBY_BUILT := $(firstword $(shell command -v $(CABBY) 2>/dev/null))
cablife apk: $(CABBY_BUILT)
