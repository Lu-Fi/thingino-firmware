# thingino-motors v2 (subcommand CLI, JSON line protocol, gpio / vendor /
# gc6153 backends) from Lu-Fi's v2-websocket branch: upstream v2 plus fixes
# that are offered upstream, and an optional WebSocket listener that is only
# compiled in with BR2_PACKAGE_THINGINO_MOTORS_WS (default on timps builds).
# The callers in files/ use the v2 CLI.
THINGINO_MOTORS_SITE_METHOD = git
THINGINO_MOTORS_SITE = https://github.com/Lu-Fi/thingino-motors.git
THINGINO_MOTORS_SITE_BRANCH = v2-websocket-v2
THINGINO_MOTORS_VERSION = 469a486a3be193071823551a82452502455dd57a
THINGINO_MOTORS_LICENSE = MIT

THINGINO_MOTORS_DEPENDENCIES += thingino-jct

# `motors --version` and the status "version" key name the build; := because
# generic-package rewrites THINGINO_MOTORS_VERSION to "custom" when an
# OVERRIDE_SRCDIR is set.
THINGINO_MOTORS_PINNED_VERSION := $(THINGINO_MOTORS_VERSION)
ifneq ($(call qstrip,$(THINGINO_MOTORS_OVERRIDE_SRCDIR)),)
THINGINO_MOTORS_GIT_DESCRIBE := $(shell git -C $(call qstrip,$(THINGINO_MOTORS_OVERRIDE_SRCDIR)) describe --tags --always --dirty 2>/dev/null)
endif
THINGINO_MOTORS_BUILD_VERSION = $(or $(THINGINO_MOTORS_GIT_DESCRIBE),$(shell echo $(THINGINO_MOTORS_PINNED_VERSION) | cut -c1-12))

THINGINO_MOTORS_MAKE_OPTS = \
	CC="$(TARGET_CC)" \
	CFLAGS="$(TARGET_CFLAGS) -Os -ffunction-sections -fdata-sections" \
	LDFLAGS="$(TARGET_LDFLAGS) -s -Wl,--gc-sections" \
	VERSION="$(THINGINO_MOTORS_BUILD_VERSION)"

ifeq ($(BR2_PACKAGE_THINGINO_MOTORS_WS),y)
THINGINO_MOTORS_MAKE_OPTS += WS=1
ifeq ($(BR2_PACKAGE_THINGINO_MOTORS_WS_TLS),y)
THINGINO_MOTORS_DEPENDENCIES += mbedtls
THINGINO_MOTORS_MAKE_OPTS += WS_TLS=1
endif
# the listener only starts with motors.ws_enabled
define THINGINO_MOTORS_INSTALL_WS_JSON_CMDS
	printf '{"motors":{"ws_enabled":true}}\n' > \
		$(TARGET_DIR)/usr/share/thingino-defaults/31-motors-ws.json
endef
endif

# timps keeps the picture flips in /etc/timps.conf and pushes no `view`
ifeq ($(BR2_PACKAGE_THINGINO_STREAMER_TIMPS),y)
define THINGINO_MOTORS_INSTALL_FLIP_JSON_CMDS
	printf '{"motors":{"flip_from_config":true}}\n' > \
		$(TARGET_DIR)/usr/share/thingino-defaults/31-motors-flip.json
endef
endif

define THINGINO_MOTORS_BUILD_CMDS
	$(MAKE) -C $(@D) $(THINGINO_MOTORS_MAKE_OPTS) motors motors-daemon
endef

define THINGINO_MOTORS_INSTALL_JSON_CMDS
	# Stage defaults for later merge by thingino-core
	$(INSTALL) -D -m 0644 $(THINGINO_MOTORS_PKGDIR)/files/motors.json \
		$(TARGET_DIR)/usr/share/thingino-defaults/30-motors.json
	$(THINGINO_MOTORS_INSTALL_WS_JSON_CMDS)
	$(THINGINO_MOTORS_INSTALL_FLIP_JSON_CMDS)
endef

ifeq ($(BR2_PACKAGE_THINGINO_MOTORS_DW9714_ONLY),y)
define THINGINO_MOTORS_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0755 $(THINGINO_MOTORS_PKGDIR)/files/dw9714-ctrl \
		$(TARGET_DIR)/usr/sbin/dw9714-ctrl

	$(THINGINO_MOTORS_INSTALL_JSON_CMDS)
endef
else

ifeq ($(BR2_PACKAGE_THINGINO_WEBUI),y)
# Web pages must be installed after thingino-webui so that the
# plugin assembly finalize hook discovers the motors manifest.
THINGINO_MOTORS_DEPENDENCIES += thingino-webui

define THINGINO_MOTORS_INSTALL_WWW_CMDS
	$(INSTALL) -d $(TARGET_DIR)/var/www/a
	$(INSTALL) -d $(TARGET_DIR)/var/www/x
	$(INSTALL) -d $(TARGET_DIR)/var/www/a/plugins
	$(INSTALL) -D -m 0644 $(THINGINO_MOTORS_PKGDIR)/files/www/config-motors.html \
		$(TARGET_DIR)/var/www/config-motors.html
	$(INSTALL) -D -m 0644 $(THINGINO_MOTORS_PKGDIR)/files/www/a/config-motors.js \
		$(TARGET_DIR)/var/www/a/config-motors.js
	$(INSTALL) -D -m 0644 $(THINGINO_MOTORS_PKGDIR)/files/www/a/preview-motors.js \
		$(TARGET_DIR)/var/www/a/preview-motors.js
	$(INSTALL) -D -m 0644 $(THINGINO_MOTORS_PKGDIR)/files/www/a/preview-motors-settings.js \
		$(TARGET_DIR)/var/www/a/preview-motors-settings.js
	$(INSTALL) -D -m 0644 $(THINGINO_MOTORS_PKGDIR)/files/www/a/preview-motors-presets.js \
		$(TARGET_DIR)/var/www/a/preview-motors-presets.js
	$(INSTALL) -D -m 0755 $(THINGINO_MOTORS_PKGDIR)/files/www/x/json-motor.cgi \
		$(TARGET_DIR)/var/www/x/json-motor.cgi
	$(INSTALL) -D -m 0755 $(THINGINO_MOTORS_PKGDIR)/files/www/x/json-motor-params.cgi \
		$(TARGET_DIR)/var/www/x/json-motor-params.cgi
	$(INSTALL) -D -m 0755 $(THINGINO_MOTORS_PKGDIR)/files/www/x/json-motor-stream.cgi \
		$(TARGET_DIR)/var/www/x/json-motor-stream.cgi
	$(INSTALL) -D -m 0755 $(THINGINO_MOTORS_PKGDIR)/files/www/x/json-motors-config.cgi \
		$(TARGET_DIR)/var/www/x/json-motors-config.cgi

	# Install plugin manifest for build-time assembly by thingino-webui
	$(INSTALL) -D -m 0644 $(THINGINO_MOTORS_PKGDIR)/files/motors.webui.json \
		$(TARGET_DIR)/var/www/a/plugins/motors.webui.json
endef
endif


define THINGINO_MOTORS_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0755 $(@D)/motors \
		$(TARGET_DIR)/usr/bin/motors

	$(INSTALL) -D -m 0755 $(@D)/motors-daemon \
		$(TARGET_DIR)/usr/bin/motors-daemon

	$(INSTALL) -D -m 0755 $(THINGINO_MOTORS_PKGDIR)/files/S59motor \
		$(TARGET_DIR)/etc/init.d/S59motor

	$(INSTALL) -D -m 0755 $(THINGINO_MOTORS_PKGDIR)/files/ptz_presets \
		$(TARGET_DIR)/usr/sbin
	$(INSTALL) -D -m 0755 $(THINGINO_MOTORS_PKGDIR)/files/ptz_set_home \
		$(TARGET_DIR)/usr/sbin

	$(INSTALL) -D -m 0755 $(THINGINO_MOTORS_PKGDIR)/files/ptz-ctrl \
		$(TARGET_DIR)/usr/sbin/ptz-ctrl

	$(INSTALL) -D -m 0755 $(THINGINO_MOTORS_PKGDIR)/files/motors-v1json \
		$(TARGET_DIR)/usr/sbin/motors-v1json

	$(THINGINO_MOTORS_INSTALL_JSON_CMDS)

	$(THINGINO_MOTORS_INSTALL_WWW_CMDS)
endef
endif

$(eval $(generic-package))
