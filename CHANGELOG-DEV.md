# Changelog Pengembangan Sawitmon

## 27 Desember 2026 — Tahap 0 + perbaikan loop inti

Berdasarkan `AUDIT-ROADMAP.md`. Status keseluruhan: **Implemented but
Not Verified** — Godot tidak terpasang di mesin pengembangan, jadi game
belum dijalankan. Verifikasi yang dilakukan: parse sintaks semua
GDScript (gdtoolkit `gdparse`, 14 file lolos), JSON data valid, semua
path `res://` di kode/scene menunjuk file yang ada, referensi node
home/training menu cocok dengan `.tscn`, dan simulasi aritmetika
energi dari data nyata. Perilaku runtime tetap harus diuji di Godot.

### Perubahan

1. **Database dari proyek sendiri** (`systems/database_system.gd`):
   path `F:/Project/Android/Sawitmon Encyclopedia/` diganti `res://data/`.
   Log jujur: sukses mencetak jumlah entri per database; gagal/kosong
   mencetak `printerr` nama file yang gagal, bukan "Loaded Successfully"
   palsu. File yang tidak bisa dibuka ditangani tanpa crash.
2. **Monster aktif terinisialisasi + tersimpan**
   (`systems/evolution_system.gd`, `systems/save_system.gd`):
   `current_monster_id` default `egg_fauna`; ikut save/load; ID tersimpan
   yang tidak ada di database jatuh kembali ke default dengan peringatan.
   Catatan: stat awal (vitality/strength 10) sudah memenuhi syarat
   evolusi egg_fauna -> horn_calf, jadi evolusi pertama terjadi pada
   `advance_time` pertama (training/sleep pertama). Balancing ini
   keputusan desain yang belum diubah.
3. **Home menampilkan monster aktif + menu training**
   (`scenes/home_scene/home_scene.gd/.tscn`,
   `scenes/monster_scene/monster_scene.gd`,
   `ui/training_menu/training_menu.gd/.tscn`):
   `monster_scene` di-instance di home (mockup statis disembunyikan),
   nama/kingdom/tahap monster tampil dan berubah saat evolusi. Tombol
   Train membuka `training_menu` yang diisi dari DatabaseSystem
   (boxing/running/study + biaya energi), bukan langsung boxing.
   Hasil training, feed, sleep tampil di StatusLabel UI. Tombol
   Inventory/Shop/Quest/Evolution/Clean menampilkan "belum tersedia di
   MVP ini" di UI (Clean tidak lagi menyamar sebagai rest).
   Kegagalan training menampilkan alasan (lelah/energi) di menu.
4. **Energi tidak lagi soft-lock** (`systems/game_manager.gd`,
   `scenes/home_scene/home_scene.gd`): regenerasi pasif 10 energi/jam
   in-game lewat `advance_time`, Sleep memulihkan 50 energi + mengurangi
   lelah. Validasi lelah dipindah sebelum konsumsi energi agar gagal
   validasi tidak menghanguskan energi. Hasil training kini menyertakan
   stat tersier.
5. **Auth mock dilewati untuk MVP offline** (`project.godot`): main scene
   langsung `home_scene`. File auth tidak dihapus; mengembalikan login
   cukup mengarahkan `run/main_scene` ke auth scene lagi. Renderer
   diganti Forward Plus -> Compatibility (GL Compatibility) untuk
   jangkauan HP kelas bawah.
6. **Sprite monster fallback jujur**
   (`scenes/monster_scene/monster_scene.gd`): kontrak data diperbaiki
   (`sprite_path` dari JSON, sinyal evolusi membawa String ID).
   `assets/sprites/*.png` belum ada, jadi yang tampil dummy
   `assets/characters/monster_dummy_sawitmon_20260518.png` dengan
   peringatan di log — bukan aset final.
7. **README.md** ditambah: cara menjalankan + status jujur proyek.

### Belum dikerjakan (tahap berikutnya di roadmap)

Autosave/versi save, jalur perolehan trait, feed berbayar/cooldown,
sprite & ikon final, lokalisasi Indonesia, export preset Android +
signing, rekrutmen closed test 12 tester/14 hari. Tidak ada push ke
GitHub dalam perubahan ini.
