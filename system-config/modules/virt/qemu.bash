#!/run/current-system/sw/bin/bash

# SOURCE : https://gitlab.com/risingprismtv/single-gpu-passthrough/-/blob/master/hooks/qemu
# IMPORTANT! If you want to add more VMS with different names copy the if/fi bellow as is and change "win11" to the name of the VM
OBJECT="$1"
OPERATION="$2"

if [[ $OBJECT == "win11" ]]; then
	case "$OPERATION" in
		"prepare")
			systemctl start libvirt-nosleep@"$OBJECT" 2>&1 | tee -a /var/log/libvirt/custom_hooks.log
			/var/lib/libvirt/bin/vfio-startup.bash 2>&1 | tee -a /var/log/libvirt/custom_hooks.log
		;;

		"release")
			systemctl stop libvirt-nosleep@"$OBJECT" 2>&1 | tee -a /var/log/libvirt/custom_hooks.log
			/var/lib/libvirt/bin/vfio-teardown.bash 2>&1 | tee -a /var/log/libvirt/custom_hooks.log
		;;
	esac
fi
