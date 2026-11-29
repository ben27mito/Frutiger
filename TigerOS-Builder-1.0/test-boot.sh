#!/bin/bash
set -euo pipefail
iso=$(realpath "${1:?Informe a ISO}")
for mode in bios uefi; do
  log="boot-${mode}.log"; : > "$log"
  args=()
  if [[ $mode == uefi ]]; then
    fw=/usr/share/OVMF/OVMF_CODE_4M.fd
    [[ -f $fw ]] || fw=/usr/share/OVMF/OVMF_CODE.fd
    args=(-bios "$fw")
  fi
  qemu-system-x86_64 -machine pc,accel=tcg -m 2048 -smp 2 -cdrom "$iso" -boot d -display none -serial "file:$log" -monitor none -no-reboot "${args[@]}" &
  pid=$!
  ok=0
  for ((i=0;i<240;i++)); do
    if grep -q TIGEROS_BOOT_OK "$log"; then ok=1; break; fi
    kill -0 "$pid" 2>/dev/null || break
    sleep 2
  done
  kill "$pid" 2>/dev/null || true; wait "$pid" 2>/dev/null || true
  [[ $ok == 1 ]] || { echo "Falha no teste $mode"; exit 1; }
  echo "Boot $mode OK"
done
