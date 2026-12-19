# Journey of Light — Peta Rencana (Bigplan Dream Game)

Status: **Rencana dulu, belum dibangun.** Dibuat 2026-12-19 WITA dari brief + referensi visual pemilik proyek.
Brief lengkap: `PROJECT_BRIEF.md` · Referensi: `references/` (4 gambar unik)

## Arah yang sudah dicatat

- **Judul sementara:** Journey of Light / Petualangan di Zaman Para Nabi (tema edukasi Ramadan)
- **Genre:** 2D side-scrolling action-adventure & platformer, rasa arcade 16-bit
- **Platform:** Android, Godot 4.x / GDScript, data level & dialog dari JSON, APK via GitHub Actions *(jalur build Godot ini belum terbukti untuk proyek ini — harus dibuktikan di prototipe, bukan dijanjikan)*
- **Adab:** Sosok/wajah Nabi tidak digambarkan. Pemain = pengembara muda fiktif bersorban + unta pembawa perbekalan. Misi sosial/penyelamatan, hikmah dari masyarakat sekitar. Dialog tidak mengatasnamakan Nabi; bedakan fakta sejarah, inspirasi, dan fiksi.
- **Ikon game:** Pasangan pengembara + unta. Sekali lihat harus langsung dikenali.
- **HUD arcade:** WATER, SCORE, nama misi. CREDIT dipertimbangkan diganti nyawa/checkpoint agar ramah pemain mobile.

## Style visual dari 4 referensi (diusulkan jadi patokan, menunggu konfirmasi pemilik)

| Misi | Suasana | Ciri khas |
|---|---|---|
| 1 — Oasis Journey | Kota oasis, senja keemasan | Pasar tenda kain, kurma, bata batu pasir, warga |
| 2 — Canyon Passage | Ngarai malam, bulan sabit | Jembatan kayu, gua berlentera hangat, langit berbintang |
| 3 — Valley of Life | Lembah hijau → ngarai air terjun | Sungai jernih, kincir air kuno, jembatan saluran batu, jembatan gantung rusak |

Palet menyatu di semua misi: pasir, batu, kayu, kurma, langit hangat. Tiap misi beda suasana, tapi terasa satu dunia.

**Catatan jujur:** Referensi itu key art/mockup, bukan aset siap pakai. Latar, karakter, unta, properti, dan HUD masih menyatu; perspektifnya agak miring/dalam sehingga jalur pijakan belum tegas. Terjemahan ke game = lapisan parallax terpisah + platform side-view yang jelas + sprite konsisten + HUD ringkas untuk HP. Ukuran karakter, palet, dan jumlah frame animasi dikunci sebelum produksi aset.

## Mekanik inti (dari brief)

Jalan & lompat (jurang/jembatan rusak), memanjat, stealth melewati patroli penjaga, membebaskan tawanan/warga tertindas, mengumpulkan air (WATER) & perbekalan/skor, menunggang unta/kuda, dialog cutscene awal/akhir misi + chatter saat melewati titik pemicu di peta. Peta misi panjang ±6.000–10.000 piksel — **tujuan akhir, bukan langkah pertama.**

## Tim 5 agen (usulan: koordinator = Agen 1)

1. **Koordinator / Game Director & Narrative** — MASTER_SPEC.md, alur cerita, katalog entitas/item, standar nama aset, kontrak JSON, bagi tugas, gabung hasil, jaga build. *(Satu pintu ide dari pemilik proyek.)*
2. **Level & Mission Architect** — `mission_X_layout.json`: platform, jembatan, rintangan, penjaga, tawanan, pemicu dialog.
3. **Gameplay Programmer** — GDScript modular: kontrol + tombol sentuh, AI penjaga, pembaca JSON, dialog, save/load.
4. **Pixel Art & Animation** — prompt konsisten, sprite sheet (pengembara, unta, warga, penjaga, cuaca/air), parallax, skrip pemotong latar.
5. **QA, Audio & Integrator** — gabung aset/kode, SFX retro + musik Timur Tengah, auto-build APK bebas error.

Aturan anti-tabrakan: tiap agen pegang file/folder sendiri, tugas tertulis di papan tugas repo, perintah pemicu ke akun Muse lain cukup "cek tugas".

Paket peran satu-satu sudah disiapkan di `tim/` pada 2026-12-19 WITA atas pertanyaan pemilik: README, draf papan tugas berstatus `BELUM AKTIF`, dan kartu peran Agen 1-5. Total 5 termasuk koordinator, jadi akun lain yang dibutuhkan 4. Pemilik kemudian memilih tahap latihan memakai empat obrolan selingan dalam akun yang sama (JoL Agen 2 Level, Agen 3 Gameplay, Agen 4 Pixel Art, Agen 5 QA & Audio), masing-masing dikirimi kartu perannya untuk pengenalan saja dan tetap berhenti selama belum aktif. Repo publik kosong `Mrunited22/Journey-of-light` sudah dibuat pemilik pada 2026-12-19 WITA dan terverifikasi publik, branch utama `main`, belum ada commit/file; akses tulis Muse belum terbukti. Pemilik memilih repo publik karena kelebihannya dan kemungkinan ditutup menjadi private nanti, dengan catatan salinan/fork yang sudah diambil saat publik tidak ikut tertutup. Akun lain baru dipertimbangkan bila skala/kuota membutuhkan tenaga terpisah.

## Langkah pertama nanti (kalau pemilik bilang gas)

Bukan peta 10.000 piksel. Satu **potongan kecil Mission 1** yang membuktikan: gerak + tombol sentuh enak, unta mengikuti, satu dialog, satu penyelamatan tawanan, parallax jalan, dan APK benar-benar ter-build. Fondasi enak → baru diperpanjang per misi.

## Keputusan yang masih terbuka

- **Nada aksi** (ditanya 2026-12-19, belum dijawab): non-kekerasan (pengalihan/tongkat/lempar batu pengalih, penyelamatan sebagai aksi utama — rekomendasi koordinator) vs aksi pedang ringan vs tembak arcade. Brief menyebut combat, tapi mekaniknya stealth/penyelamatan.
- Nama final game, dan apakah CREDIT dipertahankan atau diganti nyawa/checkpoint.
