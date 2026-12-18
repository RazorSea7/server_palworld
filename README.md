# Panduan Server Palworld Dedicated (Docker + Playit.gg)

Dokumentasi ini berisi panduan lengkap untuk **menjalankan server**, **install ulang dari awal**, serta **tutorial membuat server Palworld Dedicated + Playit.gg baru dari nol** menggunakan Docker tanpa perlu port forwarding router.

---

## 1. Struktur File & Folder Repository

| File / Folder | Fungsi |
| :--- | :--- |
| `compose.yaml` | Konfigurasi Docker Compose untuk menjalankan container **Palworld Server** (`ghcr.io/pocketpairjp/palserver:v1.0.5.102999`) dan **Playit.gg Agent** (`ghcr.io/playit-cloud/playit-agent:1.0`). |
| `server-compose.yaml` | Salinan/cadangan template konfigurasi `compose.yaml`. |
| `helper.sh` | Script entrypoint di dalam container untuk mengatur kepemilikan folder `Saved` (`chown 999:999`) sebelum menjalankan `PalServer.sh`. |
| `example_env` | Contoh template environment variable. Salin menjadi `.env` lalu isi `PLAYIT_SECRET_KEY`. |
| `.gitattributes` | Memastikan file shell (`helper.sh` / `*.sh`) memakai line-ending **LF** agar berjalan normal di Linux container. |
| `.gitignore` | Mengecualikan isi folder `Saved/*` agar data dunia/save game tidak ikut ter-upload ke Git. |
| `lazydocker.exe` | UI terminal (TUI) untuk memantau status container, resource, dan log Docker di Windows secara interaktif. |
| `PalSyncPlayer.exe` | Tool bantu untuk menyinkronkan/memindahkan GUID player pada file save (`.sav`). |
| `Saved/` | Folder lokal (dibuat otomatis saat server jalan) untuk konfigurasi `Saved/Config/LinuxServer/PalWorldSettings.ini` dan data dunia `Saved/SaveGames/`. |

---

## 2. Cara Menjalankan Server Sehari-hari

Pastikan **Docker Desktop** sudah berjalan, lalu buka terminal (CMD / PowerShell) di dalam folder `palworld-playitgg`:

```powershell
# Menyalakan server Palworld dan Playit.gg di background
docker compose up -d

# Melihat log server secara langsung (tekan Ctrl+C untuk keluar)
docker logs palworld-playitgg-palworld-server-1 --tail 50 -f

# Melihat log Playit.gg tunnel
docker logs palworld-playitgg-playit-1 --tail 30 -f

# Mematikan server dengan aman (save tersimpan sebelum container berhenti)
docker compose down
```

### Memantau dengan `lazydocker.exe` (Opsional)
Jalankan `.\lazydocker.exe` di terminal pada folder ini untuk melihat status container, penggunaan CPU/RAM, restart container, dan log secara visual di terminal.

---

## 3. Cara Install Ulang Server Ini dari Awal (Reinstall / Pindah PC)

Gunakan langkah ini jika Anda memformat Windows, pindah ke PC baru, atau menginstal ulang environment Docker dari awal.

### Langkah 1: Siapkan Kebutuhan Sistem (Windows)
1. Pastikan **Virtualization (VT-x / AMD-V)** aktif di BIOS.
2. Aktifkan **WSL2** (buka PowerShell sebagai Administrator, lalu jalankan):
   ```powershell
   wsl --install
   ```
   Restart komputer jika diminta.
3. Download dan install **Docker Desktop for Windows** dari [https://www.docker.com/products/docker-desktop/](https://www.docker.com/products/docker-desktop/).
4. Buka **Docker Desktop** dan tunggu hingga status Docker Engine **Running**.

### Langkah 2: Clone / Siapkan File & Environment
1. Clone repository ini atau salin folder proyek ke PC tujuan:
   ```powershell
   git clone https://github.com/RazorSea7/server_palworld.git
   cd server_palworld
   ```
2. Jika Anda memindahkan data dunia lama, salin folder **`Saved/`** ke dalam folder proyek.
3. Buat file **`.env`** dari template **`example_env`**:
   ```powershell
   copy example_env .env
   ```
4. Buka `.env` lalu isi Secret Key dari Playit.gg:
   ```env
   PLAYIT_SECRET_KEY=ISI_SECRET_KEY_PLAYIT_ANDA
   ```
5. Pastikan file `helper.sh` tetap berformat line-ending **LF (Unix)**, bukan CRLF.

### Langkah 3: Tarik Image & Jalankan Server
```powershell
# Download image server Palworld dan Playit Agent
docker compose pull

# Jalankan server
docker compose up -d
```

### Langkah 4: Verifikasi Server Siap Dimainkan
Cek log server dengan perintah:
```powershell
docker logs palworld-playitgg-palworld-server-1 --tail 30
```
Server siap dimasuki pemain apabila muncul baris:
```text
Game version is v1.0.5.102999
Running Palworld dedicated server on :8211
```

---

## 4. Tutorial Membuat Server Palworld + Playit.gg Baru dari Nol

Bagian ini ditujukan bagi siapa saja yang ingin **membuat server Palworld sendiri dari awal** menggunakan Docker dan Playit.gg (tanpa IP publik dan tanpa setting port forwarding di router).

### Tahap A: Menyiapkan Docker Desktop
1. Install **Docker Desktop** di Windows dengan backend **WSL2**.
2. Disarankan PC memiliki minimal **RAM 16 GB** (terutama jika host juga bermain Palworld di PC yang sama).

### Tahap B: Membuat Agent & Tunnel di Playit.gg
1. Daftar / login di [https://playit.gg](https://playit.gg).
2. Buka menu **Agents** -> **Create Agent** / **Add Agent** -> pilih tipe **Docker** (Linux).
3. Salin **Agent Secret Key** yang diberikan.
4. Buka menu **Tunnels** -> **Add Tunnel**:
   - **Region**: Pilih region terdekat.
   - **Tunnel Type**: Pilih **Palworld** atau **Custom UDP**.
   - **Local Port**: Isi **`8211`**.
   - **Local IP / Target**: Arahkan ke container `palworld-server` port `8211` (atau `127.0.0.1` sesuai setup agent di dashboard Playit).
5. Catat alamat publik (**Domain** atau **IP:Port**) yang diberikan Playit.gg (contoh: `contoh-tunnel.at.ply.gg:12345`). Alamat ini yang digunakan pemain untuk join.

### Tahap C: Membuat File Proyek Baru
Buat folder baru (misalnya `D:\palworld-server\`), lalu siapkan file berikut:

#### 1. File `.env`
```env
PLAYIT_SECRET_KEY=isi_dengan_secret_key_dari_playit
```

#### 2. File `helper.sh` *(wajib simpan dengan Line Ending LF)*
```sh
#!/bin/sh
chown -R 999:999 /pal/Package/Pal/Saved 2>/dev/null || true
exec /bin/sh /pal/Package/PalServer.sh "$@"
```

#### 3. File `compose.yaml`
```yaml
services:
  palworld-server:
    image: ghcr.io/pocketpairjp/palserver:v1.0.5.102999
    entrypoint: /pal/helper.sh
    command:
      - -port=8211
      - -useperfthreads
      - -NoAsyncLoadingThread
      - -UseMultithreadForDS
    ports:
      - "8211:8211/udp"
    volumes:
      - ./helper.sh:/pal/helper.sh:ro
      - ./Saved:/pal/Package/Pal/Saved
    networks:
      - game
    depends_on:
      - playit

  playit:
    image: ghcr.io/playit-cloud/playit-agent:1.0
    networks:
      - game
    environment:
      - SECRET_KEY=${PLAYIT_SECRET_KEY}

networks:
  game:
```
*(Untuk versi server lain, ubah tag versi pada `image:` sesuai rilis di GitHub Container Registry `ghcr.io/pocketpairjp/palserver`.)*

### Tahap D: Generate Folder `Saved/` Pertama Kali
1. Jalankan server di folder proyek:
   ```powershell
   docker compose up -d
   ```
2. Tunggu 15–30 detik hingga folder `Saved/` terbentuk, lalu matikan sementara sebelum mengedit konfigurasi:
   ```powershell
   docker compose down
   ```

### Tahap E: Mengatur Dunia (`PalWorldSettings.ini`)
1. Buka `Saved/Config/LinuxServer/PalWorldSettings.ini`.
2. Jika masih kosong, salin template default langsung dari image Docker:
   ```powershell
   docker run --rm --entrypoint cat ghcr.io/pocketpairjp/palserver:v1.0.5.102999 /pal/Package/DefaultPalWorldSettings.ini > Saved\Config\LinuxServer\PalWorldSettings.ini
   ```
   *(Pastikan file tersimpan dalam UTF-8 tanpa BOM, diawali bagian `[/Script/Pal.PalGameWorldSettings]` dan `OptionSettings=(...)`.)*
3. Beberapa opsi penting di dalam `OptionSettings=(...)`:
   - `ServerName="Nama Server Anda"` — Nama server.
   - `ServerPassword=""` — Password masuk server (kosongkan jika tanpa password).
   - `AdminPassword="PasswordAdmin"` — Password admin in-game (`/AdminLogin <password>`).
   - `CoopPlayerMaxNum=4` / `ServerPlayerMaxNum=32` — Batas maksimal pemain.
   - `CrossplayPlatforms=(Steam,Xbox,PS5,Mac)` — Platform yang diizinkan join.
   - `bAllowGlobalPalboxExport=True` — Mengizinkan upload Pal ke Global Palbox.
   - `bAllowGlobalPalboxImport=True` — Mengizinkan download/reconstruct Pal dari Global Palbox.
   - `ExpRate=1.000000`, `PalCaptureRate=1.000000`, `WorkSpeedRate=1.000000`, `PalEggDefaultHatchingTime=1.000000` (`0.000000` untuk menetas instan).
   - `DeathPenalty=Item` — Penalti mati (`None`, `Item`, `ItemAndEquipment`, atau `All`).
4. Simpan file, lalu nyalakan server kembali:
   ```powershell
   docker compose up -d
   ```

### Tahap F: Cara Pemain Bergabung (Join Server)
1. Buka game **Palworld** -> pilih **Join Multiplayer Game**.
2. Pada kolom alamat IP di bagian bawah, masukkan **Domain** atau **IP:Port** dari Playit.gg (contoh: `contoh-tunnel.at.ply.gg:12345`).
3. Jika server memakai password, centang **Enter Password**, lalu klik **Connect**.

---

## 5. Backup & Sinkronisasi Player

### Backup Data Save
Sebelum update image atau mengubah pengaturan besar:
1. Matikan server terlebih dahulu dengan `docker compose down`.
2. Salin seluruh folder **`Saved/`** ke lokasi backup yang aman.

### Sinkronisasi GUID Player (`PalSyncPlayer.exe`)
Jika pemain masuk dengan akun/karakter baru sehingga muncul `Player id` baru di log server dan ingin memindahkan progres dari GUID lama:
1. Matikan server (`docker compose down`).
2. Catat **GUID lama** dan **GUID baru** (32 karakter hex tanpa tanda `-`).
3. Jalankan:
   ```powershell
   .\PalSyncPlayer.exe <GUID_LAMA> <GUID_BARU>
   ```
   *(Catatan: Tool ini membutuhkan akses ke folder `Saved\SaveGames\0\<WorldID>` sesuai path build-nya dan library `oo2core_9_win64.dll`.)*

---

## 6. Troubleshooting (Mengatasi Masalah Umum)

| Masalah | Penyebab Umum | Solusi |
| :--- | :--- | :--- |
| **Container langsung mati (`exec /pal/helper.sh: no such file or directory`)** | `helper.sh` tersimpan dengan line-ending Windows (`CRLF`). | Ubah line-ending `helper.sh` ke **LF (Unix)**, lalu jalankan `docker compose up -d`. |
| **Perubahan `PalWorldSettings.ini` kembali seperti semula** | File diedit saat server masih hidup sehingga tertimpa saat server save/shutdown. | Jalankan `docker compose down` dulu, edit & simpan `PalWorldSettings.ini`, baru `docker compose up -d`. |
| **Server tiba-tiba `Killed` saat loading world** | Memori WSL2 / Docker penuh (OOM). | Tutup aplikasi berat lain atau atur batas RAM WSL2 di `C:\Users\<User>\.wslconfig`, lalu nyalakan ulang server. |
| **Pemain luar tidak bisa connect lewat Playit** | `PLAYIT_SECRET_KEY` di `.env` salah, atau container `playit` tidak terhubung ke network yang sama. | Cek `.env` dan pastikan `compose.yaml` memakai `SECRET_KEY=${PLAYIT_SECRET_KEY}`. Cek log dengan `docker logs palworld-playitgg-playit-1`. |
| **Error `FailedInvalidLoginPlayerCharacterHandle`** | File `.sav` di `Saved/SaveGames/0/<WorldID>/Players/` belum cocok dengan `Player id` akun yang login. | Cek `Player id` pada log/error, lalu sinkronkan `.sav` dan `Level.sav` ke GUID tersebut. |
