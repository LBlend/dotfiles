#!/usr/bin/env bash

VM="win10"
LIBVIRT_CONN="qemu:///system"
STATE_FILE="/tmp/usb_toggle_state"

USB_DEVICES=(
  "0x046d:0xc547" # HyperX
  "0x35ef:0x0012" # Dygma
  "0x0951:0x16a4" # Logitech
  "0x19f7:0x001"  # Røde
)

VM_STATE=$(virsh -c $LIBVIRT_CONN domstate "$VM" 2>/dev/null)
if [[ "$VM_STATE" != "running" ]]; then
  echo 0 >"$STATE_FILE"
  STATE=0
else
  if [[ -f $STATE_FILE ]]; then
    STATE=$(<"$STATE_FILE")
  else
    STATE=0
  fi
fi

# Toggle state
if [[ $STATE -eq 0 ]]; then
  ACTION="attach-device"
  NEW_STATE=1
else
  ACTION="detach-device"
  NEW_STATE=0
fi

for DEV in "${USB_DEVICES[@]}"; do
  VENDOR=${DEV%%:*}
  PRODUCT=${DEV##*:}

  TMPFILE=$(mktemp /tmp/usb-hostdev-XXXX.xml)
  cat >"$TMPFILE" <<EOF
<hostdev mode='subsystem' type='usb' managed='no'>
  <source>
    <vendor id='$VENDOR'/>
    <product id='$PRODUCT'/>
  </source>
</hostdev>
EOF

  virsh -c $LIBVIRT_CONN $ACTION "$VM" "$TMPFILE" --live 2>/tmp/usb-error.log

  rm "$TMPFILE"
done

# Save new state
echo "$NEW_STATE" >"$STATE_FILE"
