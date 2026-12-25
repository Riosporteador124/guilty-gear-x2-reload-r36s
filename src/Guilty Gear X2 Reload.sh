#!/usr/bin/env bash
set -euo pipefail

case ":${PATH:-}:" in *:/bin:*) ;; *) PATH="${PATH:+$PATH:}/usr/local/bin:/usr/bin:/bin";; esac
export PATH
export PM_SCRIPTNAME="${PM_SCRIPTNAME:-${0##*/}}"
script_dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd -P) || exit 2
script_real=$0
if command -v readlink >/dev/null 2>&1; then
 script_real=$(readlink -f "$0" 2>/dev/null || printf '%s' "$0")
fi
real_dir=$(CDPATH= cd -- "$(dirname -- "$script_real")" && pwd -P 2>/dev/null || printf '%s' "$script_dir")
parent_dir=$(CDPATH= cd -- "$script_dir/.." && pwd -P 2>/dev/null || true)
grand_dir=$(CDPATH= cd -- "$script_dir/../.." && pwd -P 2>/dev/null || true)
pm_dir=
if [[ -n ${directory:-} ]]; then pm_dir="/${directory#/}"; fi
ggx2_root=
for base in \
 "$script_dir" "$real_dir" \
 "$pm_dir" "${HM_PORTS_DIR:-}" "${PORTS_DIR:-}" "${GAMEDIR:-}" "${TEMP_DATA_DIR:-}" "${EMU_DIR:-}" "${SDCARD_PATH:-}" "${ROM_DIR:-}" \
 "$parent_dir" "$grand_dir" /roms2/ports /roms/ports /roms2/.ports /roms/.ports /opt/roms/ports \
 /userdata/roms/ports /storage/roms/ports /storage/roms2/ports \
 /mnt/union/ports /mnt/sdcard/ports /mnt/mmc/ports /mnt/usb/ports \
 /mnt/union/ROMS/Ports /mnt/sdcard/ROMS/Ports /mnt/mmc/ROMS/Ports /mnt/usb/ROMS/Ports \
 /mnt/mmc/Roms/PORTS /mnt/sdcard/Roms/PORTS /mnt/mmc/Roms/Ports /mnt/sdcard/Roms/Ports \
 /mnt/SDCARD/Data/ports /mnt/SDCARD/Roms/PORTS /mnt/SDCARD/Roms/Ports /mnt/SDCARD/Ports \
 "/mnt/SDCARD/Roms/PORTS (PORTS)" "/mnt/SDCARD/Roms/Ports (PORTS)" \
 "${HOME:-/tmp}/retrodeck/roms/portmaster" "${HOME:-/tmp}/Ports" "${HOME:-/tmp}/ports"; do
 [[ -n $base ]] || continue
 for candidate in \
  "$base/ggx2reload" "$base/.ports/ggx2reload" \
  "$base/ports/ggx2reload" "$base/ports/.ports/ggx2reload" "$base/Ports/.ports/ggx2reload" "$base/PORTS/.ports/ggx2reload" \
  "$base/Ports/ggx2reload" "$base/PORTS/ggx2reload" \
  "$base/Roms/PORTS/ggx2reload" "$base/Roms/Ports/ggx2reload" \
  "$base/ROMS/Ports/ggx2reload" "$base/ROMS/PORTS/ggx2reload" \
  "$base/Data/ports/ggx2reload" "$base/roms/.ports/ggx2reload" "$base/Roms/PORTS (PORTS)/ggx2reload" "$base/roms/ports/ggx2reload" "$base/roms/portmaster/ggx2reload"; do
  if [[ -r "$candidate/runtime/bin/ggx2.bin" && -r "$candidate/compat/portcompat.sh" ]]; then ggx2_root=$(CDPATH= cd -- "$candidate" && pwd -P); break 2; fi
 done
 if [[ ${base##*/} == "ggx2reload" ]] && [[ -r "$base/runtime/bin/ggx2.bin" && -r "$base/compat/portcompat.sh" ]]; then ggx2_root=$(CDPATH= cd -- "$base" && pwd -P); break; fi
done

if [[ -z $ggx2_root ]]; then
    printf '%s\n' 'Falta la carpeta ggx2reload con su motor y sus bibliotecas.' >&2
    exit 4
fi
root=$ggx2_root
if [[ $(uname -m) != aarch64 || ! -x $root/runtime/bin/ggx2.bin ]]; then
    echo "[ggx2reload] Se requiere Linux ARM64 (aarch64) y runtime/bin/ggx2.bin." >&2
    exit 1
fi

mkdir -p "$root/state"
exec > "$root/log.txt" 2>&1
source "$root/compat/portcompat.sh"
source "$root/compat/portlibs.sh"
portcompat_detect
portcompat_load_control N
root=$ggx2_root
cd -- "$root"
portcompat_controls /opt/inttools/gamecontrollerdb.txt
portcompat_apply_backends
firmware_graphics_dir=
pid=
guard_pid=
gg_clocks_run(){
    [[ -f "$root/runtime/port_clocks.py" ]] || return 0
    command -v python3 >/dev/null 2>&1 || return 0
    if [[ $(id -u) -eq 0 ]]; then
        GGX2_GPU_MHZ="${GGX2_GPU_MHZ:-400}" python3 -B "$root/runtime/port_clocks.py" "$@" || true
    elif command -v sudo >/dev/null 2>&1 && sudo -n true 2>/dev/null; then
        sudo -n env GGX2_GPU_MHZ="${GGX2_GPU_MHZ:-400}" python3 -B "$root/runtime/port_clocks.py" "$@" || true
    else
        GGX2_GPU_MHZ="${GGX2_GPU_MHZ:-400}" python3 -B "$root/runtime/port_clocks.py" "$@" || true
    fi
}
gg_cleanup(){
    if [[ -n $guard_pid ]]; then
        wait "$guard_pid" 2>/dev/null || true
        guard_pid=
    fi
    gg_clocks_run restore
    if [[ $firmware_graphics_dir == /tmp/portlandia-graphics.* ]]; then
        rm -f -- "$firmware_graphics_dir"/{libEGL.so.1,libGLESv2.so.2,libgbm.so.1,libMali.so}
        rmdir -- "$firmware_graphics_dir" 2>/dev/null || true
    fi
    portcompat_finish
}
gg_signal(){
    if [[ -n $pid ]]; then kill -TERM "$pid" 2>/dev/null || true; wait "$pid" || true; pid=; fi
    exit 143
}
trap gg_cleanup EXIT
trap gg_signal INT TERM HUP
fail(){
    printf '%s\n' "$1" >&2
    if declare -F pm_message >/dev/null; then pm_message "$1" || true; sleep 4; fi
    exit 4
}
data="$root/gamedata"
if [[ ! -s "$data/ggx2.exe" ]]; then
    for dir in "$root/gamedata/"*/; do
        if [[ -s "$dir/ggx2.exe" ]]; then data=$dir; break; fi
    done
fi
[[ -s "$data/ggx2.exe" ]] || fail 'Copia ggx2.exe, cddata00.bin a cddata06.bin y music/22k de la edición ZOO para PC en gamedata.'
cd -- "$data"
sha(){
 if command -v sha256sum >/dev/null; then sha256sum "$@"; else busybox sha256sum "$@"; fi
}
sha -c "$root/runtime/game.sha256" || fail 'La revisión de ggx2.exe no corresponde al adaptador. Consulta VERSION REQUERIDA.txt.'
while read -r size item; do
    [[ -f "$item" && $(stat -L -c %s "$item") == "$size" ]] || fail "Falta o está incompleto $item en gamedata."
done < "$root/runtime/sizes.txt"
source "$root/compat/native-graphics.sh"
engine="$root/runtime/bin/ggx2.bin"
portlibs_select "$root" "$engine" "${LD_LIBRARY_PATH:-}" || fail 'Revisa EGL, GLES y las bibliotecas ARM64 en log.txt.'
portcompat_before_exec "$engine"
ulimit -c 0
ulimit -s 16384 2>/dev/null || true
unset GG_INPUT GG_SHOTS GG_SHOTS_DIR GG_DX GG_TRACE GG_CHECK GG_VSYNC GG_NO_FBO GG_LEGACY_AUDIO
export GG_STATE="$root/state"
gg_clocks_run start
cd -- "$data"
"${PORTLIBS_RUN[@]}" &
pid=$!
if [[ -f "$root/runtime/port_clocks.py" ]] && command -v python3 >/dev/null 2>&1; then
    if [[ $(id -u) -eq 0 ]]; then
        GGX2_GPU_MHZ="${GGX2_GPU_MHZ:-400}" python3 -B "$root/runtime/port_clocks.py" guard "$pid" &
        guard_pid=$!
    elif command -v sudo >/dev/null 2>&1 && sudo -n true 2>/dev/null; then
        sudo -n env GGX2_GPU_MHZ="${GGX2_GPU_MHZ:-400}" python3 -B "$root/runtime/port_clocks.py" guard "$pid" &
        guard_pid=$!
    else
        GGX2_GPU_MHZ="${GGX2_GPU_MHZ:-400}" python3 -B "$root/runtime/port_clocks.py" guard "$pid" &
        guard_pid=$!
    fi
fi
status=0
wait "$pid" || status=$?
pid=
printf '[ggx2] exit=%d\n' "$status"
exit "$status"
