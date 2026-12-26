# Sawitmon

Game monster-raising portrait (Godot 4.6, renderer Compatibility).
MVP offline: tanpa login, main scene langsung home.

## Menjalankan
Buka folder ini di Godot 4.6 lalu Run. Data monster/latihan/trait/
evolusi dibaca dari `data/*.json` di dalam proyek.

## Status jujur
- Sprite final per monster belum ada; yang tampil dummy fallback
  `assets/characters/monster_dummy_sawitmon_20260518.png`.
- Tombol Inventory/Shop/Quest/Evolution/Clean belum berfungsi dan
  menampilkan status "belum tersedia" di UI.
- Auth Google/OTP masih mock dan dilewati untuk MVP offline
  (file-nya tetap ada di `scenes/auth_scene/` dan `systems/auth_system.gd`).
- Belum ada export preset Android/signing; belum siap Play Store.
- Provenance aset mockup/dummy (bertanggal 20260518) belum terdokumentasi;
  pastikan hak pakainya sebelum rilis komersial.

Lihat `AUDIT-ROADMAP.md` untuk audit dan `CHANGELOG-DEV.md` untuk
perubahan pengembangan.
