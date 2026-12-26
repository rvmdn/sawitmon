# Audit & Roadmap Sawitmon

Tanggal audit: 27 Desember 2026. Metode: membaca seluruh 14 file `.gd`
(864 baris), 6 `.tscn`, 4 file JSON data, `project.godot`, dan inventaris
aset. Game **tidak dijalankan** (Godot tidak terpasang di mesin audit),
jadi status tertinggi yang bisa diberikan adalah *Implemented but Not
Verified*; tidak ada klaim *Implemented & Verified* untuk perilaku runtime.

## Ringkasan status per area

| Area | Status | Alasan singkat |
|---|---|---|
| Arsitektur sistem (8 autoload) | Partially Implemented | Struktur rapi, tapi database kosong di luar PC pengembang |
| Auth (Google/OTP) | Partially Implemented (mock) | Semua simulasi; OTP statis `1234` |
| Loop gameplay home | Partially Implemented | Feed/sleep/clean/status jalan; train gagal karena DB kosong; 4 tombol placeholder |
| Training | Blocked | `GameManager.train("boxing")` selalu gagal: training_db kosong |
| Evolusi | Blocked | `current_monster_id` tidak pernah diisi; tidak disimpan di save |
| Trait | Partially Implemented | Mesin multiplier ada, tidak ada jalur mendapatkan trait |
| Save/load | Implemented but Not Verified | Manual saja, tanpa versi, tanpa monster |
| Data/konten | Partially Implemented | 5 monster, 3 evolusi, 3 training, 3 trait; sprite tidak ada |
| Aset visual | Partially Implemented | Background final-ish; ikon & monster masih mockup/dummy |
| Android/Play Store | Blocked | Tidak ada export preset, signing, atau konfigurasi Android |
| Dokumentasi | Blocked | Tidak ada README di repo |

## Temuan berbukti

### Kritis

1. **Database menunjuk path absolut Windows** —
   `systems/database_system.gd:3`:
   `ENCYCLOPEDIA_PATH = "F:/Project/Android/Sawitmon Encyclopedia/"`.
   Folder `data/` di repo tidak pernah dibaca. Di mesin mana pun selain PC
   pengembang (termasuk Android), keempat database kosong, tetapi
   `database_system.gd:25` tetap mencetak "Database Loaded Successfully".
   Akibat berantai: training selalu "Training ID not found"
   (`game_manager.gd:40-43`), evolusi tidak pernah punya aturan, trait
   multiplier selalu 1.0. Perbaikan satu baris: `res://data/`.
2. **Evolusi tidak akan pernah terjadi.** `evolution_system.gd:6`
   `current_monster_id = ""` dan tidak ada satu pun kode yang mengisinya;
   `check_evolution()` langsung return di baris 9-10. ID monster juga tidak
   ikut disimpan (`save_system.gd:9-14` hanya stats/mood/traits/time).
3. **Monster tidak pernah ditampilkan sebagai scene.**
   `home_scene.gd:50-52` `_on_game_started` hanya print + komentar
   "Instantiate monster scene here". Yang tampil gambar dummy statis
   `MonsterMockup` (`home_scene.tscn:82-97`). `monster_scene.tscn` dan
   `training_menu.tscn` tidak di-instance di mana pun; tombol Train
   langsung memanggil `GameManager.train("boxing")` (`home_scene.gd:66-70`)
   melewati menu yang sudah dibuat.
4. **Energi adalah sumber daya sekali pakai.** Training mengonsumsi energi
   (`game_manager.gd:45-48`), tetapi tidak ada regenerasi: Sleep hanya
   mengurangi tiredness (`home_scene.gd:61-64`), Feed hanya hunger.
   Setelah ±5x boxing (20 energi), pemain terkunci permanen dari training
   tanpa jalan pulih — soft-lock desain.
5. **Auth sepenuhnya mock dan tidak aman untuk dirilis.**
   OTP statis `"1234"` (`auth_system.gd:41`), Google login simulasi timer
   (`auth_system.gd:31-36`), sesi plaintext tanpa kedaluwarsa
   (`auth_system.gd:60-65`), validasi email hanya cek kosong
   (`auth_scene.gd:59-62`). Untuk game raising offline, auth ini gesekan
   tanpa manfaat: tidak ada backend, cloud save, atau multiplayer yang
   dilindunginya. Rekomendasi: hapus gerbang login untuk MVP; tambahkan
   Play Games Services nanti bila butuh cloud save/achievement.

### Mayor

6. **Empat dari sepuluh tombol home adalah placeholder** yang hanya print:
   Inventory, Shop, Quest, Evolution (`home_scene.gd:27-30, 76-77`).
   Clean salah fungsi: memanggil `MoodSystem.rest(10)`
   (`home_scene.gd:72-74`) — tidak ada sistem kebersihan.
7. **Feed gratis dan tanpa batas** (`home_scene.gd:57-59`): +10 hunger per
   klik, tanpa biaya, inventori, cooldown, atau waktu berlalu. Mood HAPPY
   bisa dipertahankan selamanya dengan spam klik.
8. **Waktu hanya maju lewat training/sleep** (`game_manager.gd:27-37`);
   tidak ada tick real-time atau offline progression. Modulo
   `current_time % 120 == 0` rapuh: hanya tepat bila lompatan waktu selalu
   kelipatan 60 — benar hari ini, pecah begitu ada aksi 30/90 menit.
9. **Save manual, tanpa versi, tanpa autosave.** Pemain harus membuka
   Options → Save (`options_menu.gd:16-18`); tutup aplikasi tanpa save =
   progres hilang. Delete save tidak mereset state berjalan
   (`options_menu.gd:26-28`, diakui komentarnya sendiri). `logout()`
   (`auth_system.gd:69-74`) dead code, tidak ada pemanggil UI.
10. **Trait tidak bisa didapat.** `add_trait()` (`trait_system.gd:10-12`)
    tidak pernah dipanggil; `trait_database` (`trait_system.gd:4`) dan
    `_ready()` kosong (`trait_system.gd:6-8`) dead code. Syarat trait di
    evolusi (`evolution_system.gd:34-36`) saat ini tidak terpenuhi selamanya.
11. **Sprite monster tidak ada.** `data/monsters.json` menunjuk
    `res://assets/sprites/*.png` — folder `assets/sprites/` tidak ada di
    repo. Satu-satunya gambar monster adalah
    `assets/characters/monster_dummy_sawitmon_20260518.png` (8 KB).
12. **Renderer Forward Plus untuk game 2D mobile**
    (`project.godot:20`). Untuk portrait 2D, renderer Compatibility lebih
    ringan dan kompatibel dengan HP kelas bawah; Forward Plus membuang
    jangkauan perangkat tanpa manfaat visual di game ini.

### Minor / kualitas kode

13. Hasil training tidak melaporkan stat tersier dan kunci dictionary bisa
    bertabrakan bila `primary_stat == secondary_stat` (`game_manager.gd:71-80`).
14. `advance_time` mengecek evolusi tiap jam in-game tetapi evolusi tidak
    mengubah sprite/stat — hanya mengganti string ID dan emit signal yang
    didengar scene yang tidak pernah di-instance
    (`evolution_system.gd:44-47`, `monster_scene.gd:29-32`).
15. `monster_scene.gd:13-23` menerima data Dictionary/Object dan mencari
    `idle_texture`, padahal data monster JSON berisi `sprite_path` string —
    kontrak data tidak nyambung. `_on_evolved(new_data)` menerima String ID
    lalu meneruskannya ke `setup()` yang mengharapkan Dictionary/Object.
16. Duplikasi aset background: PNG 2,2 MB + OGV 949 KB + WebM 1,2 MB untuk
    gambar yang sama (`assets/backgrounds/`); WebM tidak dipakai kode
    (Godot memakai OGV). `assets/login/login_bg_placeholder...png` dan
    file placeholder video login tidak dirujuk scene mana pun.
17. Ikon aksi adalah file bernama `*_mockup_20260518.png` yang dipakai
    langsung sebagai `texture_normal` tombol (`home_scene.tscn:131-199`) —
    berfungsi, tetapi ini mockup, bukan ikon final; tidak ada state
    pressed/disabled.
18. Tidak ada test, tidak ada README, tidak ada lisensi di repo. Bahasa UI
    Inggris penuh; belum ada lokalisasi Indonesia untuk pasar utama.
19. Nama file aset bertanggal `20260518` (Mei 2026) — provenance aset
    (AI-generated?) tidak terdokumentasi; perlu dipastikan hak pakainya
    sebelum rilis komersial.

## Data/konten saat ini

- **Monster: 5** — 2 garis: FAUNA Egg → Horn Calf → Power Bull;
  FLORA Seed → Palm Sprout. Hanya nama/kingdom/stage/sprite_path; tidak ada
  deskripsi, stat dasar, atau variasi.
- **Evolusi: 3 aturan**, semua syarat trait/mood kosong; syarat stat
  (mis. strength 80 untuk Power Bull) belum diuji terhadap laju gain
  training 3-5/sesi dan cap stat 100 (`stat_system.gd:4`).
- **Training: 3** (boxing/running/study) — cukup untuk MVP.
- **Trait: 3** (brave/lazy/alpha_gene) — mesinnya siap, jalur perolehan nol.
- Ensiklopedia yang disebut commit awal belum terwujud sebagai konten;
  yang ada kerangka skema yang sehat untuk diperluas.

## Kesiapan Android / Play Store

- **Export preset: tidak ada** (`export_presets.cfg` bahkan di-gitignore).
  Belum ada konfigurasi package name, version code, target API, signing key,
  atau ikon adaptif Android. `icon.svg` adalah satu-satunya ikon.
- **Target API**: belum ditentukan di proyek; aplikasi baru di Play wajib
  target API level terbaru yang disyaratkan Google saat pengajuan
  (per 2026: Android 16/API 36 untuk aplikasi baru) — Godot 4.6 mendukungnya
  lewat export template, tetapi harus dikonfigurasi dan diuji di perangkat.
- **Auth**: seperti temuan 5 — hapus untuk MVP offline; login mock dengan
  OTP statis akan gagal review dan membingungkan tester.
- **Closed test**: akun personal yang dibuat setelah 13 Nov 2023 wajib
  closed test **12 tester opt-in terus-menerus 14 hari** sebelum akses
  produksi — berlaku untuk Sawitmon sama seperti NGIRit. Rencanakan
  rekrutmen tester sejak build pertama stabil, bukan di akhir.
- **Data safety & privasi**: game offline tanpa akun = deklarasi paling
  sederhana. Mempertahankan auth email/OTP menambah kewajiban deklarasi
  pengumpulan data tanpa manfaat.
- **Ukuran**: aset background ±4,3 MB untuk satu layar; kompres sebelum rilis.

## Risiko IP/desain

- Nama "Sawitmon" + pola telur → evolusi bertahap → monster adalah formula
  yang sangat diasosiasikan dengan Pokémon/Digimon. Nama berakhiran "-mon"
  dan struktur stage 1-2-3 mengundang perbandingan; yang membedakan adalah
  tema sawit/flora-fauna lokal — itu harus jadi identitas utama (nama
  monster, visual, mekanik kebun), bukan sekadar ganti kulit. Hindari
  istilah khas franchise lain (Pokédex, trainer, gym, dsb.) di UI/listing.
- Desain saat ini murni raising tanpa tujuan: tidak ada quest, battle,
  koleksi, atau akhir. Retention game raising bergantung pada tujuan
  (evolusi cabang, koleksi, event) — roadmap harus memilih satu pilar
  tujuan sebelum menambah konten.
- Provenance aset mockup/dummy perlu dicatat (buatan sendiri/AI/lisensi)
  sebelum dipakai di listing publik.

## Roadmap bertahap

Estimasi usaha relatif: S = hitungan jam, M = beberapa hari, L = 1-2 minggu+
kerja fokus satu orang/agent. Bukan janji kalender.

### Tahap 0 — Perbaikan fondasi (S)
- `ENCYCLOPEDIA_PATH` → `res://data/`; gagal muat harus terlihat, bukan
  print sukses palsu.
- Isi `current_monster_id` awal (pilihan starter) + simpan di save.
- Regenerasi energi saat sleep; feed memakai waktu/biaya.
- Hapus gerbang auth untuk MVP (main scene langsung home) atau jadikan
  opsional; hapus OTP statis dari build rilis.
- Renderer → Compatibility.
- README + lisensi + catatan provenance aset.

### Tahap 1 — MVP playable (M)
- Instance `monster_scene` di home; sprite berganti mengikuti evolusi
  (perbaiki kontrak `sprite_path` → texture).
- Sambungkan `training_menu` (populate dari DatabaseSystem) menggantikan
  train langsung "boxing"; tampilkan hasil training ke pemain.
- Autosave + versi save; delete save mereset state.
- Jalur perolehan trait pertama (mis. acak saat evolusi / hadiah quest).
- Tombol placeholder: sembunyikan sampai fiturnya ada, jangan tampilkan
  tombol mati.
- Umpan balik visual feed/sleep/clean + ikon mood nyata.
- Keputusan pengguna: pilar tujuan game (koleksi evolusi / quest kebun /
  battle ringan) dan apakah auth dipertahankan.

### Tahap 2 — Konten (M-L, tergantung jumlah monster)
- Perluas garis evolusi bercabang (syarat trait/mood mulai dipakai),
  deskripsi ensiklopedia, stat dasar per spesies.
- Sprite final per monster + ikon aksi final (ganti mockup).
- Lokalisasi Indonesia (UI saat ini Inggris).
- Balancing: laju gain vs syarat evolusi vs energi/hari.

### Tahap 3 — Android build (M)
- Export preset Android: package name, versioning, target API sesuai
  syarat Play saat itu, signing key (simpan di luar repo), ikon adaptif.
- Uji di perangkat fisik kelas bawah; kompres aset background.
- Listing Play: deskripsi, screenshot, data safety (offline), rating usia.

### Tahap 4 — Closed test (14 hari kalender + rekrutmen)
- Rekrut 15-20 tester (cadangan di atas minimum 12), tracker opt-in.
- Perbaiki bug dari tester; engagement nyata, bukan sekadar opt-in.
- Ajukan akses produksi dengan jawaban berbasis data tes sebenarnya.

### Tahap 5 — Rilis & iterasi
- Rilis bertahap (staged rollout), pantau crash/ANR.
- Konten pasca-rilis mengikuti pilar tujuan Tahap 1.

## Keputusan yang butuh pengguna

1. Auth: hapus untuk MVP offline (rekomendasi audit) atau pertahankan
   dengan backend sungguhan?
2. Pilar tujuan game: koleksi/evolusi, quest, atau battle?
3. Identitas IP: seberapa jauh tema sawit didorong sebagai pembeda dari
   formula monster-raising yang sudah dikenal?
4. Target rilis: Play Store saja, atau web (itch.io/PlayDrop) lebih dulu
   untuk validasi loop tanpa syarat closed test?
