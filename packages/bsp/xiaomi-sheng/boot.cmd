# Armbian boot script for Xiaomi Pad 6S Pro 12.4 (sheng), U-Boot path.
# Hand-written for this port: no overlays, fixed load addresses.
# U-Boot sets devtype/devnum/distro_bootpart/prefix before sourcing this file.
# Root device comes from /boot/armbianEnv.txt (rootdev=UUID=...).
# Files used: /boot/armbianEnv.txt /boot/Image /boot/uInitrd
#             /boot/dtb/qcom/sm8550-xiaomi-sheng.dtb

# load and import armbianEnv.txt (rootdev, rootfstype, extraargs, ...)
if test -e ${devtype} ${devnum}:${distro_bootpart} ${prefix}armbianEnv.txt ; then
	load ${devtype} ${devnum}:${distro_bootpart} ${scriptaddr} ${prefix}armbianEnv.txt
	env import -t ${scriptaddr} ${filesize}
fi

# fallback when armbianEnv.txt is missing or has no rootdev
if test -z "${rootdev}" ; then
	setenv rootdev PARTLABEL=linux
fi
if test -z "${rootfstype}" ; then
	setenv rootfstype ext4
fi

setenv bootargs "console=tty0 quiet loglevel=3 udmabuf.size_limit_mb=256 androidboot.slot_suffix=_b root=${rootdev} rootfstype=${rootfstype} rw rootwait ${extraargs}"

# kernel, device tree, initramfs (uInitrd), then boot
if test -e ${devtype} ${devnum}:${distro_bootpart} ${prefix}Image ; then
	load ${devtype} ${devnum}:${distro_bootpart} ${kernel_addr_r} ${prefix}Image || exit
else
	echo "sheng: ${prefix}Image not found"
	exit
fi
load ${devtype} ${devnum}:${distro_bootpart} ${fdt_addr_r} ${prefix}dtb/qcom/sm8550-xiaomi-sheng.dtb || exit
load ${devtype} ${devnum}:${distro_bootpart} ${ramdisk_addr_r} ${prefix}uInitrd || exit

booti ${kernel_addr_r} ${ramdisk_addr_r} ${fdt_addr_r}
