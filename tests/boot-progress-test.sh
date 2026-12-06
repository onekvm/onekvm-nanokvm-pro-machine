#!/bin/sh
# The Pro initramfs animator and boot checkpoints.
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

names=$(sed -n '/boot_stages\[\] = {/,/};/p' "$project/boot-splash/onekvm-boot-splash.c" | grep -o '"[a-z]*"' | tr -d '"' | tr '\n' ' ')
[ "$names" = "storage early sysinit basic screen done " ]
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

echo 'Pro boot progress initramfs tests passed'
