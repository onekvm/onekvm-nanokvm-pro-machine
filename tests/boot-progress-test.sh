#!/bin/sh
# The root system's boot bar units and the initramfs animator.
set -eu
project=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
mkdir -p "$work/bin"
cat >"$work/bin/onekvm-boot-splash" <<SH
#!/bin/sh
printf '%s\n' "\$*" >>"$work/calls"
SH
chmod +x "$work/bin/onekvm-boot-splash"
export PATH=$work/bin:$PATH

# Units name checkpoints in boot order and finish before the screen service.
[ "$(ls "$project"/boot-splash/systemd/*.service | wc -l)" -eq 3 ]
names=$(sed -n '/boot_stages\[\] = {/,/};/p' "$project/boot-splash/onekvm-boot-splash.c" | grep -o '"[a-z]*"' | tr -d '"' | tr '\n' ' ')
[ "$names" = "storage early sysinit basic screen done " ]
for stage in early sysinit basic; do
    unit=$project/boot-splash/systemd/onekvm-boot-progress-$stage.service
    grep -qx "ExecStart=-/usr/sbin/onekvm-boot-splash progress $stage" "$unit"
    grep -qx 'Before=onekvm-device-screen-display.service' "$unit"
    grep -qx 'DefaultDependencies=no' "$unit"
    grep -qx 'RemainAfterExit=yes' "$unit"
    # Never hold up a target; the stages only order among themselves.
    ! grep -q '^Before=.*\.target' "$unit"
done
grep -qx 'After=sysinit.target onekvm-boot-progress-early.service' \
    "$project/boot-splash/systemd/onekvm-boot-progress-sysinit.service"
grep -qx 'After=basic.target onekvm-boot-progress-sysinit.service' \
    "$project/boot-splash/systemd/onekvm-boot-progress-basic.service"

# The initramfs module starts the animator in the background, after Recovery.
: >"$work/calls"
. "$project/boot-splash/initramfs/80-bootprogress"
module=80-bootprogress
module=${module#*-}
module=${module%%-*}
[ "$module" = bootprogress ]
# Recovery is 20-recovery; the root filesystem is mounted from 85 on.
[ "$(ls "$project/boot-splash/initramfs")" = 80-bootprogress ]
bootprogress_run
wait
[ "$(cat "$work/calls")" = animate ]

echo 'boot progress unit and initramfs tests passed'
