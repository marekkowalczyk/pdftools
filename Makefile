PREFIX ?= /usr/local
BINDIR := $(DESTDIR)$(PREFIX)/bin

.PHONY: install uninstall test lint hooks

install:
	install -d "$(BINDIR)"
	ln -sf "$(CURDIR)/pdftools" "$(BINDIR)/pdftools"

uninstall:
	rm -f "$(BINDIR)/pdftools"

lint:
	shellcheck pdftools install.sh hooks/pre-commit hooks/install.sh
	shellcheck -s bash lib/pdftools-globs.sh

test:
	bats tests/pdftools.bats lib/tests/pdftools-globs.bats

hooks:
	bash hooks/install.sh
