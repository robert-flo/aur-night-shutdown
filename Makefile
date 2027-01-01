PREFIX ?= /usr
DESTDIR ?=

.PHONY: install

install:
	install -Dm755 rf-night-shutdown "$(DESTDIR)$(PREFIX)/bin/rf-night-shutdown"
	install -Dm644 systemd/rf-night-shutdown.service "$(DESTDIR)$(PREFIX)/lib/systemd/system/rf-night-shutdown.service"
	install -Dm644 systemd/rf-night-shutdown.timer "$(DESTDIR)$(PREFIX)/lib/systemd/system/rf-night-shutdown.timer"
	install -Dm644 systemd/rf-night-guard.timer "$(DESTDIR)$(PREFIX)/lib/systemd/system/rf-night-guard.timer"
	install -Dm644 systemd/rf-night-warn15.service "$(DESTDIR)$(PREFIX)/lib/systemd/system/rf-night-warn15.service"
	install -Dm644 systemd/rf-night-warn15.timer "$(DESTDIR)$(PREFIX)/lib/systemd/system/rf-night-warn15.timer"
	install -Dm644 systemd/rf-night-warn5.service "$(DESTDIR)$(PREFIX)/lib/systemd/system/rf-night-warn5.service"
	install -Dm644 systemd/rf-night-warn5.timer "$(DESTDIR)$(PREFIX)/lib/systemd/system/rf-night-warn5.timer"
