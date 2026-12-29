#!/usr/bin/env bash
# Lenovo LOQ 15AHP9 (83DX) only: stop a firmware bug from waking the NVIDIA GPU
source "$(dirname "$0")/../lib/common.sh"

# This firmware fires ACPI event gpe10 about a second after the GPU sleeps, waking it again.
# Idle draw was 19-25 W with the bug and 12-15 W without. gpe10 means something else on other
# machines, so this refuses to run there. NVIDIA's own fix is tracked in
# https://github.com/NVIDIA/open-gpu-kernel-modules/issues/905
model="$(cat /sys/class/dmi/id/product_name 2>/dev/null || true)"
[[ $model == 83DX || ${FORCE:-0} == 1 ]] || die "this laptop is '$model', not 83DX (FORCE=1 overrides)"
sudo install -m644 "$FILES/nvidia/nvidia-gpe10-fix.service" /etc/systemd/system/
sudo restorecon /etc/systemd/system/nvidia-gpe10-fix.service 2>/dev/null || true
sudo systemctl daemon-reload
sudo systemctl enable --now nvidia-gpe10-fix.service
