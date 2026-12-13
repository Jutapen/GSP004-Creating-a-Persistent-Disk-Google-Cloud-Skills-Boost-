#!/bin/bash
# ==============================================================
#  GSP004 - Creating a Persistent Disk
#  Credit : Jutapen
#  GitHub : https://github.com/Jutapen
#  Jalankan di Cloud Shell dengan akun student lab.
# ==============================================================
set -e

# ---------- warna (nonaktif kalau output bukan terminal) ----------
if [ -t 1 ]; then C=1; else C=0; fi
col() { if [ "$C" = 1 ]; then printf '\033[38;5;%sm' "$1"; fi; }
rst() { if [ "$C" = 1 ]; then printf '\033[0m'; fi; }
info() { col 45;  printf '[INFO] %s\n' "$*"; rst; }
ok()   { col 82;  printf '[ OK ] %s\n' "$*"; rst; }
warn() { col 220; printf '[WARN] %s\n' "$*"; rst; }
err()  { col 196; printf '[FAIL] %s\n' "$*" >&2; rst; }

typeit() {
  local s="$1" i
  if [ "$C" = 1 ]; then
    for ((i=0; i<${#s}; i++)); do printf '%s' "${s:i:1}"; sleep 0.02; done
    printf '\n'
  else
    printf '%s\n' "$s"
  fi
}

# ---------- input dari terminal (tetap jalan lewat curl | bash) ----------
ask() {
  # ask NAMA_VAR "Pertanyaan" "default"
  local __var="$1" __q="$2" __def="$3" __ans=""
  if [ -n "$__def" ]; then
    printf '%s [%s]: ' "$__q" "$__def" >/dev/tty
  else
    printf '%s: ' "$__q" >/dev/tty
  fi
  read -r __ans </dev/tty
  __ans="${__ans:-$__def}"
  if [ -z "$__ans" ]; then
    err "Nilai tidak boleh kosong."
    exit 1
  fi
  printf -v "$__var" '%s' "$__ans"
}

pause() {
  printf '%s' "$1" >/dev/tty
  read -r _ </dev/tty
}

# ---------- header ----------
echo
col 51; echo "=== GSP004 - Creating a Persistent Disk ==="; rst
col 245; echo "    Credit: Jutapen | https://github.com/Jutapen"; rst
echo

# ---------- nilai lab (dari environment / gcloud config / tanya) ----------
ZONE="${ZONE:-$(gcloud config get-value compute/zone 2>/dev/null || true)}"
REGION="${REGION:-$(gcloud config get-value compute/region 2>/dev/null || true)}"
IMAGE_FAMILY="${IMAGE_FAMILY:-}"

if [ -z "$ZONE" ]; then
  warn "Zone belum terisi. Lihat nilai Zone di halaman lab."
  ask ZONE "Masukkan Zone (contoh: us-central1-c)" ""
fi
if [ -z "$REGION" ]; then
  warn "Region belum terisi. Lihat nilai Region di halaman lab."
  ask REGION "Masukkan Region" "${ZONE%-*}"
fi
if [ -z "$IMAGE_FAMILY" ]; then
  warn "Debian image ID belum diketahui. Lihat nilainya di langkah Task 1 pada lab."
  ask IMAGE_FAMILY "Masukkan Debian image ID" "debian-12"
fi

info "Zone=$ZONE  Region=$REGION  Image=$IMAGE_FAMILY"

# ---------- set region & zone ----------
gcloud config set compute/zone "$ZONE"
gcloud config set compute/region "$REGION"
export REGION ZONE

# ---------- Task 1: buat instance ----------
info "Task 1: membuat VM gcelab"
if gcloud compute instances describe gcelab --zone "$ZONE" >/dev/null 2>&1; then
  ok "VM gcelab sudah ada, dilewati."
else
  gcloud compute instances create gcelab \
    --zone="$ZONE" \
    --machine-type=e2-standard-2 \
    --image-family="$IMAGE_FAMILY" \
    --image-project=debian-cloud
  ok "VM gcelab dibuat."
fi

# ---------- Task 2: buat persistent disk ----------
info "Task 2: membuat disk mydisk"
if gcloud compute disks describe mydisk --zone "$ZONE" >/dev/null 2>&1; then
  ok "Disk mydisk sudah ada, dilewati."
else
  gcloud compute disks create mydisk --size=200GB \
    --zone "$ZONE"
  ok "Disk mydisk dibuat."
fi

# ---------- Task 3: attach, format, mount, fstab ----------
info "Task 3: attach mydisk ke gcelab"
USERS=$(gcloud compute disks describe mydisk --zone "$ZONE" --format='value(users)')
if [ -n "$USERS" ]; then
  ok "mydisk sudah ter-attach, dilewati."
else
  gcloud compute instances attach-disk gcelab --disk mydisk --zone "$ZONE"
  ok "mydisk ter-attach."
fi

info "Task 3: format, mount, dan fstab di dalam VM (via SSH)"
REMOTE=$(cat <<'EOF'
DEV=/dev/disk/by-id/scsi-0Google_PersistentDisk_persistent-disk-1
ls -l /dev/disk/by-id/
sudo mkdir -p /mnt/mydisk
if ! sudo blkid "$DEV" >/dev/null 2>&1; then
  sudo mkfs.ext4 -F -E lazy_itable_init=0,lazy_journal_init=0,discard "$DEV"
else
  echo "Disk sudah berformat, mkfs dilewati."
fi
if ! mountpoint -q /mnt/mydisk; then
  sudo mount -o discard,defaults "$DEV" /mnt/mydisk
else
  echo "Sudah ter-mount, dilewati."
fi
if ! grep -qs "$DEV /mnt/mydisk" /etc/fstab; then
  echo "$DEV /mnt/mydisk ext4 defaults 1 1" | sudo tee -a /etc/fstab >/dev/null
else
  echo "Entri fstab sudah ada, dilewati."
fi
echo "--- /etc/fstab ---"
cat /etc/fstab
echo "--- df ---"
df -h /mnt/mydisk
EOF
)
# --quiet: SSH key dibuat otomatis tanpa passphrase (setara menekan Y + ENTER)
gcloud compute ssh gcelab --zone "$ZONE" --quiet --command "$REMOTE"
ok "Disk diformat, di-mount ke /mnt/mydisk, dan fstab diperbarui."

# ---------- jeda Check my progress ----------
echo
warn "Klik 'Check my progress' untuk Task 1, Task 2, dan Task 3."
warn "(Task 4 hanya kuis, Task 5 hanya teori.)"
pause "Tekan ENTER setelah selesai mengecek progres... "

# ---------- penutup ----------
echo
if [ "$C" = 1 ]; then
  art=(
' ____   ___  _   _ _____ '
'|  _ \ / _ \| \ | | ____|'
'| | | | | | |  \| |  _|  '
'| |_| | |_| | |\  | |___ '
'|____/ \___/|_| \_|_____|'
  )
  cols=(46 82 118 154 190)
  for i in "${!art[@]}"; do
    printf '\033[38;5;%sm%s\033[0m\n' "${cols[$i]}" "${art[$i]}"
  done
else
  echo ' ____   ___  _   _ _____ '
  echo '|  _ \ / _ \| \ | | ____|'
  echo '| | | | | | |  \| |  _|  '
  echo '| |_| | |_| | |\  | |___ '
  echo '|____/ \___/|_| \_|_____|'
fi
echo
col 51; echo "GSP004 - Creating a Persistent Disk"; rst
echo
col 82
echo " ✔ VM gcelab dibuat (e2-standard-2, $IMAGE_FAMILY, $ZONE)"
echo " ✔ Persistent disk mydisk 200GB dibuat"
echo " ✔ mydisk di-attach ke gcelab"
echo " ✔ Disk diformat ext4 dan di-mount ke /mnt/mydisk"
echo " ✔ Entri /etc/fstab ditambahkan (auto-mount saat restart)"
rst
echo
col 220; echo "Hasil penting:"; rst
echo "  Disk  : mydisk (200GB, pd-standard) -> /mnt/mydisk"
echo "  Device: /dev/disk/by-id/scsi-0Google_PersistentDisk_persistent-disk-1"
echo
col 213
typeit "Jangan lupa mampir ke GitHub: https://github.com/Jutapen"
rst
col 245; echo "Credit: Jutapen"; rst
