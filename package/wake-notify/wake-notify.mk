################################################################################
#
# wake-notify
#
################################################################################

WAKE_NOTIFY_VERSION = 1.0
WAKE_NOTIFY_SITE_METHOD = local
WAKE_NOTIFY_SITE = $(WAKE_NOTIFY_PKGDIR)/files
WAKE_NOTIFY_LICENSE = MIT

WAKE_NOTIFY_IFACE = wlan0
WAKE_NOTIFY_CFLAGS = -DWN_IFACE='"$(WAKE_NOTIFY_IFACE)"' -DWN_REASONS='"$(call qstrip,$(BR2_PACKAGE_WAKE_NOTIFY_REASONS))"'
# xr871-bridge: wake reason from xr871d, WiFi link state from xr871net
ifeq ($(BR2_PACKAGE_XR871_BRIDGE),y)
WAKE_NOTIFY_CFLAGS += -DWN_REASON_FILE='"/run/xr871d.wake"' -DWN_LINK_FILE='"/run/xr871net.status"'
else
WAKE_NOTIFY_CFLAGS += -DWN_LINK_FILE='""'
endif

define WAKE_NOTIFY_BUILD_CMDS
	$(TARGET_CC) $(TARGET_CFLAGS) -Os -Wall -Wextra $(WAKE_NOTIFY_CFLAGS) \
		-o $(@D)/wakenotify $(@D)/wakenotify.c $(TARGET_LDFLAGS)
	$(TARGET_CC) $(TARGET_CFLAGS) -Os -Wall -Wextra \
		-o $(@D)/webhold $(@D)/webhold.c $(TARGET_LDFLAGS)
endef

# webhold first: it must listen before xr871net brings the WiFi frames in
ifeq ($(BR2_PACKAGE_WAKE_NOTIFY_WEB_HOLD),y)
define WAKE_NOTIFY_INSTALL_WEB_HOLD
	$(INSTALL) -D -m 0755 $(@D)/webhold $(TARGET_DIR)/usr/sbin/webhold
	printf 'run /usr/sbin/webhold\n' >$(TARGET_DIR)/usr/share/thingino-fastboot/fast.d/wake-notify.list
endef
endif

# fastinit starts it after the first JPEG; fastcfg keeps the MQTT settings
# and the last lease in its snapshot (the overlay is not mounted then); the
# udhcpc hook writes that lease
define WAKE_NOTIFY_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0755 $(@D)/wakenotify $(TARGET_DIR)/usr/sbin/wakenotify
	$(INSTALL) -d $(TARGET_DIR)/usr/share/thingino-fastboot/fast.d \
		$(TARGET_DIR)/usr/share/thingino-fastboot/snapshot.d \
		$(TARGET_DIR)/usr/share/udhcpc/default.script.d
	rm -f $(TARGET_DIR)/usr/share/thingino-fastboot/fast.d/wake-notify.list
	$(WAKE_NOTIFY_INSTALL_WEB_HOLD)
	echo 'run /usr/sbin/wakenotify' \
		>>$(TARGET_DIR)/usr/share/thingino-fastboot/fast.d/wake-notify.list
	printf '/etc/send2.json\n/etc/wakenotify.lease\n' \
		>$(TARGET_DIR)/usr/share/thingino-fastboot/snapshot.d/wake-notify.list
	sed 's/@IFACE@/$(WAKE_NOTIFY_IFACE)/' $(@D)/lease-hook \
		>$(TARGET_DIR)/usr/share/udhcpc/default.script.d/wake-notify
	chmod 0755 $(TARGET_DIR)/usr/share/udhcpc/default.script.d/wake-notify
endef

$(eval $(generic-package))
