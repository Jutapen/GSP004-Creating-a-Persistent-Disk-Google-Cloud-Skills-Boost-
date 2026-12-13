# GSP004 - Creating a Persistent Disk

Script otomatis untuk lab Google Cloud Skills Boost **GSP004: Creating a Persistent Disk**.

Credit: **Jutapen** — https://github.com/Jutapen

## Cara pakai (satu baris)

Buka **Cloud Shell** di project lab (akun student), lalu jalankan:

```bash
curl -fsSL https://raw.githubusercontent.com/Jutapen/GSP004-CREATING-A-PERSISTENT-DISK/main/gsp004.sh | bash
```

Kalau Zone, Region, atau Debian image ID belum terisi di Cloud Shell, script akan menanyakannya. Isi sesuai nilai yang tertera di halaman lab.

Script berhenti satu kali setelah Task 3. Pada jeda itu klik **Check my progress** untuk Task 1, 2, dan 3, lalu tekan ENTER untuk melihat penutup.

## Yang dikerjakan script

| Task | Hasil |
|------|-------|
| 1 | VM `gcelab` (e2-standard-2, image Debian dari `debian-cloud`) |
| 2 | Persistent disk `mydisk` 200GB |
| 3 | `mydisk` di-attach ke `gcelab`, diformat ext4, di-mount ke `/mnt/mydisk`, dan ditambahkan ke `/etc/fstab` |

Task 4 hanya kuis dan Task 5 hanya teori Local SSD, jadi tidak ada yang dijalankan.

## Langkah manual (GUI)

1. **Task 1**: Navigation menu > Compute Engine > VM instances > Create instance. Nama `gcelab`, pilih Region/Zone sesuai lab, machine type `e2-standard-2`, boot disk Debian sesuai lab. Klik Create.
2. **Task 2**: Compute Engine > Disks > Create disk. Nama `mydisk`, tipe Standard persistent disk, ukuran 200 GB, Zone sama dengan `gcelab`. Klik Create.
3. **Task 3 (attach)**: Compute Engine > VM instances > `gcelab` > Edit > Additional disks > Attach existing disk > pilih `mydisk` > Save.
4. **Task 3 (format dan mount)**: klik **SSH** pada `gcelab`, lalu jalankan:

```bash
ls -l /dev/disk/by-id/
sudo mkdir /mnt/mydisk
sudo mkfs.ext4 -F -E lazy_itable_init=0,lazy_journal_init=0,discard /dev/disk/by-id/scsi-0Google_PersistentDisk_persistent-disk-1
sudo mount -o discard,defaults /dev/disk/by-id/scsi-0Google_PersistentDisk_persistent-disk-1 /mnt/mydisk
sudo nano /etc/fstab
```

Tambahkan baris ini di bawah baris `PARTUUID=...`:

```
/dev/disk/by-id/scsi-0Google_PersistentDisk_persistent-disk-1 /mnt/mydisk ext4 defaults 1 1
```

Simpan dengan CTRL+O, ENTER, CTRL+X.

## Yang normal terjadi

- Pembuatan SSH key tidak menampilkan prompt, karena script memakai `--quiet` (passphrase kosong).
- Output `ls -l /dev/disk/by-id/` menampilkan `scsi-0Google_PersistentDisk_persistent-disk-1`.
- Proses `mkfs.ext4` berakhir dengan baris "Writing superblocks and filesystem accounting information: done".
- Menjalankan script lagi aman: langkah yang sudah ada dilewati dengan pesan "dilewati" dan tidak ada resource baru.
- Warna dan efek ketik hanya muncul kalau output adalah terminal.
- Tidak ada resource yang dihapus oleh script.

## Disclaimer

Repo ini dibuat untuk tujuan edukasi dan tidak berafiliasi dengan Google. Gunakan hanya dengan akun student dari lab, jangan dengan akun Google Cloud pribadi, dan baca instruksi lab sebelum menjalankan script.

## Lisensi

MIT. Lihat file `LICENSE`.
