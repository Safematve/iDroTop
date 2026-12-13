#!/bin/sh
# SPDX-License-Identifier: GPL-3.0-or-later

# Makes what the restore process leaves on a device and the firmware image does not carry:
# the Data volume's directories, the disk, the persona manifest, a finished Setup
# Assistant, the phone's lock screen (an iPhone's), the daemons of missing hardware off.
# That is `fwprep data` (tools/fwprep/data.go, which says why each is there; the app's own
# install runs the same code), run here on the device as the owner of the root. It keeps
# what a boot has made since, and runs before every boot from a computer (run.sh, boot.sh,
# demo.sh).
# IDROID_LOCKSCREEN=0 leaves the lock screen off (SpringBoard's SBDontLockEver), as the
# phone was before the lock screen was the default.
# With IDROID_TARGET=local it is this machine's fwprep (build/host), on this machine's root.
set -e
cd "$(dirname "$0")/.."
. scripts/device.sh
LOCKSCREEN=""
if [ "${IDROID_LOCKSCREEN:-1}" = 0 ]; then LOCKSCREEN="-lockscreen=false"; fi
if [ "${IDROID_TARGET:-shell}" = local ]; then
  # Run directly, not through dsh: the directory's path may have spaces.
  scripts/build-fwprep.sh host
  mkdir -p "$DEV"
  dput build/host/fwprep "$DEV/fwprep"
  exec "$DEV/fwprep" data -root "$D/root" -ikernel "$IK" $LOCKSCREEN
fi
scripts/build-fwprep.sh android
dsh "mkdir -p $DEV"
dput build/android/fwprep $DEV/fwprep
dsh "$DEV/fwprep data -root $D/root -ikernel $IK $LOCKSCREEN"
