# Gameplay — Journey of Light (Agen 3, Gelombang 1)

Fondasi Godot 4.x/GDScript untuk vertical slice Mission 1.
Scene masuk: `game/scenes/gameplay/main.tscn` (root `Main`, skrip
`scripts/main.gd`). Semua dunia dibangun dari JSON kontrak v1.

## Cara memeriksa

1. Buka folder `game/` sebagai proyek Godot 4.x, jalankan scene utama
   (F5/F6). Viewport dasar 640×360, stretch `canvas_items`.
2. Atau headless dari folder `game/`:
   `godot --headless --path . --quit-after 120`
   (hanya membuktikan proyek termuat dan berjalan beberapa frame;
   bukan bukti APK).
3. Mainkan alurnya: dialog Tetua Aka → ambil air → beri ke anak kecil →
   Layl menunggu di tikar / ikut lagi → lewati penjaga lewat atap
   (tangga) atau pedang ringan → bebaskan tawanan → buka gerbang sumur
   → jalan ke lengkung kurma di kanan → catatan perjalanan → selesai.

## Kontrol

- HP: tombol besar ◀ ▶, Tunduk (menyusup / turun tangga), ▲ Panjat
  (muncul di dekat tangga), Lompat, Layl Tunggu/Ikut, dan tombol
  **Aksi kontekstual** yang berubah label: Bicara, Ambil Air, Beri Air,
  Bebaskan, Buka Gerbang, Pedang, Lanjut dialog.
- Keyboard: A/D atau ←/→ jalan, W/S atau ↑/↓ panjat/tunduk,
  Space/K lompat, E aksi/dialog, X/J pedang, C/L panggil Layl,
  P/Esc pengaturan.

## Struktur skrip

| File | Isi |
|---|---|
| `main.gd` | Perakit dunia dari JSON, interaksi, tujuan, checkpoint, kamera |
| `player.gd` | Hamza: gerak/lompat/panjat/tunduk/pedang ringan |
| `layl.gd` | Layl mengikuti/menunggu/dipanggil, reaksi kecil |
| `guard.gd` | Patroli, curiga `?`, mengejar `!`, pingsan/kabur tanpa darah |
| `interactable.gd` | NPC, tawanan, air, kurma, gerbang, checkpoint, tikar Layl |
| `dialog_system.gd` | Kotak dialog dari `data/dialog/mission_1_dialog.json` |
| `touch_controls.gd` | Tombol sentuh HP besar + label aksi kontekstual |
| `hud.gd` | HUD minimal, tujuan, toast, pengaturan kesulitan & suara |
| `level_loader.gd` | Pembaca kontrak JSON v1 + layout bawaan bila file Agen 2 belum ada |
| `story_state.gd` | Bendera cerita, air, hati, kesulitan, mode suara |
| `save_system.gd` | Simpan/muat progres ke `user://` |
| `sprite_visual.gd` | Sprite Agen 4 (idle/walk/lompat/panjat/duduk) bila aset ada |
| `audio_director.gd` | Suara Agen 5: angin/air/oud/ney/langkah/lonceng, mode & redam dialog |
| `effects.gd` | Debu, kilau, hati, teks melayang — pool maks ±90 partikel |
| `ambient_environment.gd` | Environment hidup: awan/burung/daun/debu/api/asap/cahaya/kain/rumput, anggaran kualitas |
| `placeholder_figure.gd` | Visual bentuk/warna cadangan bila sprite belum ada |
| `platform_view.gd` / `background_layer.gd` | Platform, tangga, parallax oasis placeholder |
| `input_setup.gd` | Aksi keyboard didaftarkan saat runtime |

## Kontrak yang dipakai

- Level: `data/levels/mission_1_layout.json` (Agen 2). Bila belum ada
  atau belum valid, `level_loader.gd` memakai layout bawaan Agen 3
  selebar 3200px dengan alur slice yang sama.
- Posisi entitas JSON adalah titik kaki; pembaca menempelkannya ke
  permukaan platform terdekat di bawahnya (contoh kontrak memakai
  y=288 untuk tanah y=320). Gerbang y=256 berarti dasarnya di y=320.
- Bendera cerita: `amanah_received`, `child_helped`, `captive_freed`,
  `well_open`. Tujuan keluar membaca `goal.requires`.
- Mode suara (`alam` / `alam_musik` / `musik`) disimpan dan langsung
  diterapkan `audio_director.gd` ke file Agen 5 di `assets/audio/`
  (fade antar-mode, air menguat dekat sumur, latar diredam saat dialog,
  langkah selaras gerak, lonceng saat Layl dipanggil). Bila file audio
  belum ada, gameplay tetap berjalan tanpa bunyi.

## Sprite, parallax, dan placeholder

Sprite Agen 4 sudah terhubung lewat `sprite_visual.gd` mengikuti
`art-source/ASSET_MANIFEST.md` (sheet horizontal, baseline kaki):
Hamza idle/walk/lompat/panjat, Layl idle/walk/duduk, NPC/penjaga/
tawanan idle/walk, prop sumur/kendi/kurma/gerbang/lentera, parallax
langit/bukit/bangunan, dan tile tanah/platform/dinding. Lapisan
parallax 4–5 Agen 4 tidak dipakai karena tanahnya di y=304 dan akan
mendahului platform JSON y=320. Bila aset belum ada saat koordinator
menggabung, `placeholder_figure.gd` + `background_layer.gd` mengambil
alih otomatis dengan jangkar titik kaki yang sama.

## Audit & poles standar maksimal (2026-12-19 WITA)

Bagian paling kasar yang ditemukan dan diperbaiki:

- **Game feel:** gravitasi asimetris (naik lembut, jatuh tegas, melayang
  di puncak), squash saat lompat/mendarat, skid berbalik arah, langkah
  kecil + hitstop sangat singkat saat pedang mengenai penjaga, guncangan
  kamera kecil saat kena/mendarat keras/membuka gerbang.
- **Kamera:** penghalusan eksponensial stabil frame-rate, pandang depan
  mengikuti kecepatan Hamza.
- **Umpan balik:** debu langkah/lompat/mendarat/skid, bayangan kontak di
  semua sprite, kilau air/checkpoint/tawanan, hati saat anak dibantu,
  vignette merah saat terluka, pop HUD saat hati/air berubah, tombol
  sentuh mengecil saat ditekan dan label aksi memantul saat berubah,
  panel dialog meluncur masuk dengan warna nama per pembicara dan
  perlindungan dobel-ketuk, respawn checkpoint memakai fade.
- **Layl sahabat:** histeresis ikut (tidak gelisah maju-mundur), jeda
  berdiri dari duduk, menyapa ♥ bila Hamza diam lama di dekatnya,
  bereaksi saat Hamza terluka dan saat momen penyelamatan.
- **Penjaga adil & hidup:** jeda menoleh di ujung patroli, investigasi
  titik terakhir terlihat, tali kekang pengejaran, ancang-ancang
  serangan terbaca ±0,38 detik sebelum memukul (pemain bisa menghindar),
  kilat putih + squash saat kena pedang.
- **Animasi:** kecepatan animasi jalan mengikuti kecepatan gerak
  (kaki tidak meluncur) untuk Hamza, Layl, dan penjaga.
- **Performa:** partikel terpool maks ±90, total ±183 node dan ±126
  draw call pada tangkapan layar desktop; tanpa alokasi besar per-frame.
- **Kesiapan v3:** sheet Hamza/Layl v3 (sel 96×128 / 176×128, idle4,
  jalan8, lompat/panjat, duduk/transisi) dan parallax v3 1280×720 sudah
  terkonfigurasi di `sprite_visual.gd`/`main.gd` di belakang saklar
  ProjectSettings `journey/visual_v3` (bawaan mati). Koordinator
  menyalakannya setelah pemilik menerima bukti v3; skala 0.375 membuat
  Hamza tampil ±36×48 di dunia 640×360 dengan baseline kaki yang sama.
  Karakter pendukung v3 belum ada, jadi mereka tetap memakai sheet
  gelombang 1 sampai Agen 4 menggambarnya ulang.

## Koreksi animasi jalan (2026-12-19 WITA)

Pemilik menilai jalan Hamza/Layl v3.1 belum natural/smooth; Agen 4
membuat siklus v3.2. Integrasi gameplay disiapkan agar siklus berapa
pun (8 atau 12–16 frame) terasa natural:

- **Sinkron tanah:** `sprite_visual.set_ground_speed()` mengubah
  kecepatan tanah menjadi laju animasi dari jarak siklus langkah
  (Hamza v3 96px, Layl v3 104px, penjaga 76px per siklus), jadi kaki
  menapak tidak meluncur. Kecepatan jalan Hamza diturunkan 172→148
  px/detik agar selaras langkah v3 (96px × 12fps ÷ 8 frame = 144).
- **Mulai/berhenti halus:** sumbu input dihaluskan (±70ms), akselerasi
  dan pengereman eksponensial, berbalik arah mengerem lebih tegas,
  kendali udara lebih lembut. Transisi tunduk↔jalan berbaur (kecepatan
  dan postur), masuk animasi jalan pada frame sesuai fase gait, bukan
  selalu frame 0.
- **Kontak kaki:** frame tumpuan siklus memicu sinyal `footstep` —
  debu kecil di posisi kaki dan bunyi langkah tepat saat menapak,
  menggantikan timer lama. Fase placeholder juga maju per jarak.
- **Bayangan:** tetap di permukaan tanah saat melompat, mengecil dan
  memudar mengikuti ketinggian; bob hanya dari sprite (tidak dobel).
- **Layl tenang:** jelajah ≤128, mengejar maks 176 px/detik (sebelumnya
  238 terasa sprint), kecepatan tujuan sebanding jarak sehingga
  mendekat melambat halus dan berhenti tanpa overshoot.

Bukti simulasi: akselerasi ke 90% kecepatan dalam 19 frame, jalan
442,8px/3 detik dengan 10 kontak kaki, berhenti meluncur 22px,
Layl mengejar dari 460px dengan maks 172 px/detik dan berhenti
87px di belakang Hamza. Rasa akhir tetap menunggu siklus v3.2
Agen 4 dan uji HP pemilik.

## Environment hidup (2026-12-19 WITA)

Sistem `ambient_environment.gd` satu node gambar-sendiri (tanpa node
per partikel), fase tiap elemen berbeda, hanya elemen dekat kamera
yang digambar, laju update dibatasi kualitas:

- Awan melayang pelan + burung mengepak melintas (parallax alami).
- Daun tertiup angin, debu emas melayang, rumput bergoyang.
- Api unggun di dekat Tetua Aka & tempat istirahat unta: api berlapis
  bergoyang, asap naik, percik, cahaya berdenyut; lentera checkpoint
  berdenyut lembut.
- Kain/pennant tenda pasar berkibar bergelombang.
- Warga ambient (5 NPC villager): diam, berjalan pendek ±42px dari
  rumahnya, sesekali "berbicara" (…), tanpa menyentuh
  collision/jalur/dialog.
- Pengaturan pemain **Environment hidup: Ringan/Seimbang/Maksimal**
  (tersimpan di save): partikel ambient 6/40/71, anggaran efek
  36/64/90, update 15/24/40 Hz. Bawaan Seimbang.
- Jangkar diambil dari entitas level JSON (checkpoint, supplies,
  camel_rest, tetua), jadi misi berikutnya tinggal menyediakan
  entitas yang sama. Lapisan animasi Agen 4 dapat menggantikan
  gambar prosedural ini tanpa mengubah gameplay.

Bukti: 600 update ambient kualitas maksimal terukur ±26ms total di
headless desktop; screenshot 1280×720 diperiksa (pennant digeser agar
menggantung di tepi tenda, bukan melayang). Performa FPS HP pemilik
tetap belum teruji.

## Soundscape dinamis (2026-12-19 WITA)

`audio_director.gd` menghubungkan seluruh lapisan Agen 5
(audio_modes.json v4), bukan hanya angin/air/oud/ney:

- **Lapisan lingkungan posisional** (volume + pan stereo mengikuti
  jarak/posisi sumber, fade eksponensial ±0,5–1 detik antar-area):
  air sumur, api unggun, pasar/warga, kain angin, napas Layl.
  Angin oasis konstan lembut; desis daun bernapas sefase goyangan
  ambient; burung hidup di oasis/pasar dan mereda di area penjaga.
- **Mode pemain:** Alam saja (oud/ney mati), Oud/ney + alam,
  Musik saja (lingkungan alam mati, napas Layl & SFX aksi tetap).
- **Dialog:** latar diredam ±6 dB, pasar/napas ekstra −3 dB, kembali
  halus setelah dialog; blip dialog sangat lembut.
- **Langkah permukaan:** kontak kaki animasi memicu langkah pasir di
  tanah dan langkah batu di atap/saluran/tangga, volume mengikuti
  kecepatan; langkah Layl mengikuti gait-nya, lonceng saat dipanggil.
- **SFX momen:** ayunan pedang, penjaga pingsan/kabur, percik air
  (ambil/beri), gerbang sumur, momen kurma, checkpoint lentera.
- **Anti menumpuk:** cooldown per kelompok bunyi, bunyi sejenis tidak
  dobel, momen besar boleh mengambil alih slot; pitch bervariasi
  ±3% agar tidak terasa loop. Ujung loop WAV dipotong tepat di
  sampel terakhir agar tidak klik/patah.
- File WAV yang belum ter-import editor dibaca parser WAV cadangan,
  jadi lapisan baru Agen 5 langsung berbunyi tanpa menunggu import.

Bukti headless: 10 lapisan loop termuat, api jelas saat dekat dan
pasar hening saat jauh, dialog meredam, kedua mode mematikan lapisan
yang benar, pan mengikuti posisi, percik beruntun tidak menumpuk.
Keseimbangan volume akhir wajib didengar di HP pemilik (speaker &
earphone) sebelum dinyatakan pas.

## Koreksi environment menyatu (2026-12-19 WITA)

Pemilik menilai environment belum menyatu seperti Metal Slug; pohon
kurma tinggi ketara tempelan. Aturan integrasi gameplay:

- Sprite pohon utuh tidak pernah digerakkan/dirotasi (termasuk aset
  `palm_v1.png` Agen 4 dengan rotasi utuh — tidak dipakai). Hanya
  pelepah yang boleh berayun ±0,6° di mahkota bila Agen 4 menyediakan
  aset pelepah terpisah (`register_frond_anchor`); batang milik latar.
- Satu fase angin bersama (`wind_strength()`) menggerakkan rumput,
  kain, pelepah, dan volume desis daun audio — sefase, amplitudo
  kecil, tidak berlebihan.
- Elemen prosedural memakai warna palet adegan yang diredam, alpha
  berkabut hangat untuk awan/burung, dan bayangan kontak di api &
  rumput agar duduk di kedalaman latar yang sama.
- Fallback: `journey/ambient_overlay=false` atau kualitas Ringan
  mematikan elemen overlay (kain/rumput/pelepah) yang belum menyatu,
  tanpa mematikan awan/burung/debu/cahaya.
- Warga ambient berjalan lebih pelan (14px/detik) agar tidak terasa
  meluncur tempelan.

## Koreksi karakter menyatu (2026-12-19 WITA)

Hamza/Layl/NPC tidak boleh terlihat stiker di atas latar:

- Bayangan kontak dua lapis lunak berwarna tanah hangat mengikuti
  kaki dan permukaan; saat melompat tetap di tanah, mengecil/memudar.
- Tint cahaya fajar pada semua sprite karakter; dekat api/lentera
  badan menghangat halus mengikuti jarak dan denyut cahaya ambient
  (Hamza, Layl, penjaga, NPC, tawanan).
- Sprite v3 yang diskala turun memakai filter linear+mipmap agar
  tepi tidak halo dan tidak lebih tajam dari latar; pixel-art v1
  tetap nearest. Kilat kena pedang mempertahankan tint cahaya.
- Foreground occlusion tipis (`foreground_occlusion.gd`): rumpun
  rumput/batu rendah tembus pandang di tepi bawah, parallax depan
  kecil, sesekali menutupi kaki untuk kedalaman; mati di kualitas
  Ringan dan tidak pernah menutupi jalur/aksi.
- Skala konsisten dari sheet: manusia tampil ±48px dan Layl ±48px
  tinggi di dunia 640×360 (v3 skala 0,375 dari sel 128px), baseline
  kaki sama untuk semua karakter.
- Debu langkah tepat pada kontak kaki (sudah dari koreksi gait).

## Jalur v4 & audit tempelan integrasi (2026-12-19 WITA)

Pemilik menolak bukti terpadu v3 — masih tempelan. Visual v3 TIDAK
dikunci final. Jalur menerima v4 Agen 4 tanpa mengubah gameplay:

- `journey/visual_version` = `v1` (bawaan) | `v3` | `v4`; saklar lama
  `journey/visual_v3` tetap dihormati. Per karakter dan per lapisan
  parallax, file versi terpilih yang belum ada otomatis turun ke
  versi di bawahnya (v4→v3→v1), jadi integrasi bisa bertahap.
- Konvensi v4: `assets/sprites_v4/<karakter>_v4_sheet.png` dan
  `assets/parallax_v4/oasis_v4_0X_*.png`. Skala karakter dihitung
  dari tinggi tampil target (manusia 48, anak 40, Layl 52 di dunia
  640×360), bukan skala tetap, jadi sel v4 berapa pun ukurannya
  tampil konsisten dengan tanah/bangunan.

Audit faktor integrasi yang membuat tempelan:

- **Skala render:** dunia 640×360 stretch canvas_items; aset detail
  1280 diskala 0,5. Karakter 48px dunia = 96px render, konsisten.
- **Filter:** lapisan detail & sprite detail kini linear+mipmap;
  sebelumnya parallax detail memakai nearest pada downscale —
  tepi berkilau/halo, penyumbang kesan tempelan. Pixel-art v1
  tetap nearest.
- **Outline:** tidak ada outline prosedural dari gameplay; bila
  sprite v4 ber-outline keras, itu wilayah aset Agen 4.
- **Tint:** tint fajar + kehangatan api/lentera (sudah terpasang).
- **Bayangan:** kontak dua lapis lunak mengikuti kaki/permukaan.
- **Foreground:** occlusion tipis tepi bawah, mati di Ringan.
- **Parallax:** faktor dilembutkan 0,25/0,55 → 0,18/0,42 agar
  lapisan jauh/tengah tidak terasa pisah dari tanah permainan.

## Patokan langkah pemilik (2026-12-19 WITA)

Pemilik menyukai cara jalan hero Permata Zamrud (game pertamanya) dan
meminta langkah Hamza natural seperti itu. Prinsipnya dijaga di
gameplay Journey of Light — tanpa menyalin aset/karakter Permata:

- Ritme frame konsisten: laju animasi diturunkan dari kecepatan
  tanah dan jarak siklus langkah, bukan timer bebas.
- Kecepatan tanah cocok panjang langkah: Hamza 148px/detik selaras
  siklus 96px; kaki menapak tidak meluncur.
- Akselerasi/berhenti halus: sumbu input dihaluskan, akselerasi dan
  pengereman eksponensial, berhenti meluncur pendek.
- Kontak kaki frame tumpuan memicu debu di kaki dan bunyi langkah
  sesuai permukaan, sefase animasi.
- Transisi idle↔jalan masuk pada fase gait berjalan dan tunduk
  berbaur, tidak patah.

Regresi gait diuji headless setiap perubahan: akselerasi, jumlah
kontak kaki per jarak, dan jarak berhenti.

## Penerimaan gait v5 & audit timing (2026-12-19 WITA)

Hasil pemilik: visual v4 menyatu diterima, langkah belum natural.
Agen 4 membuat gait v5 dari pose kunci tegas. Gameplay menyiapkan
penerimaannya tanpa mengubah visual menyatu v4:

- `journey/visual_version` kini menerima `v5`; sheet v5→v4→v3→v1
  fallback bertahap seperti sebelumnya.
- Sheet jalan v5 terpisah: `assets/sprites_v5/hamza_walk_v5_sheet.png`
  dan `layl_walk_v5_sheet.png`, timing di
  `assets/sprites_v5/gait_timing_v5.json`:
  `frames`, `cell`, `fps`, `cycle_distance_world_px`,
  `contact_frames`, dan `frame_durations` relatif — pose kunci
  boleh ditahan lebih lama agar terbaca tegas seperti Permata,
  bukan semua frame sama rata.
- Kontak kaki debu/bunyi mengikuti `contact_frames` timing, bukan
  lagi tebakan awal/tengah siklus.
- Skala gait mengikuti tinggi tampil target sama dengan sheet
  (Hamza 48, Layl 52), baseline kaki tetap.

Audit timing/kecepatan tanah:

- Kecepatan jalan gameplay Hamza 148px/detik dunia, siklus acuan
  96px → ritme ±1,54 siklus/detik. Laju animasi selalu diturunkan
  dari kecepatan tanah (`set_ground_speed`), jadi akselerasi,
  berhenti, dan menyusup tetap sefase pose.
- Timing walk14 v4 Agen 4 menyebut kecepatan tanah 96px/detik pada
  tinggi 124px (skala render) = ±48px/detik dunia — jauh di bawah
  kecepatan jalan gameplay; memaksakannya apa adanya membuat kaki
  meluncur ±3x atau animasi berlari. Karena itu walk14 tidak
  diaktifkan di gameplay; v5 wajib menyatakan
  `cycle_distance_world_px` pada skala dunia 640×360 agar ritme
  pose dan kecepatan tanah benar-benar cocok.
- Transisi idle↔jalan masuk pada fase gait berjalan; berhenti
  meluncur 22px; akselerasi 19 frame (regresi gait teruji).

## APK pertama: v4 + gait v5 bawaan (2026-12-19 WITA)

Keputusan pemilik: jadikan APK dulu, lihat di HP, lalu koreksi.
Integrasi aset aktual Agen 4 (bukan konvensi lama):

- `project.godot`: `journey/visual_version="v5"` bawaan,
  `journey/ambient_overlay=false` (kain/rumput sudah di lukisan).
- Latar: `environment_v1/oasis_plate_v4_unified.png` satu lapisan
  utuh, gerak 0,7x kamera, cermin bergantian tiap 640px dunia
  anti-seam. Tanah platform tidak digambar di atas plat; atap/
  aqueduct garis kayu tipis transparan; tangga tetap terlihat.
- Karakter: PNG tunggal v4 untuk idle/NPC (Hamza 56, Layl 60,
  penjaga 56, warga/Aka/tawanan 54, anak 44 px dunia), sheet
  `hamza_walk8key_sheet.png`/`layl_walk8key_sheet.png` untuk jalan,
  timing `sprites_v4/walk_timing_v5.json`.
- Kecepatan tanah diselaraskan: Hamza 148→112px/detik, menyusup 56,
  Layl maks 140; siklus dunia Hamza 68px/Layl 84px, kontak kaki
  frame 0 & 4 memicu debu/bunyi.
- Wajib langkah import editor sebelum export (`--import`), aset
  baru tanpa `.import` tidak terbaca ResourceLoader.

Aset biner wajib paket APK (±3,05MB visual + ±5,71MB audio):
plat v4, 8 PNG tunggal v4, 2 sheet 8key, walk_timing_v5.json,
audio_modes.json + 23 WAV (tanpa preview_soundscape).
Bisa dibuang dari paket: parallax/, parallax_v2/, parallax_v3/,
sprites/, sprites_v2/, sprites_v3/, tiles/, palette/, frame
walk14/walk8key satuan, environment_v1 selain plat, preview audio.

## Koreksi pemilik APK pertama (2026-12-19 WITA)

Pemilik kecewa latar memakai gambar kirimannya, bukan gambar ulang.
Plat referensi TIDAK dipertahankan sebagai latar final:

- Latar final = oasis orisinal berlapis Agen 4 di
  `assets/oasis_original/` dengan `manifest.json`
  (`layers: [{file, factor, y}]`) atau nama baku
  `01_sky/02_far/03_mid/04_near/05_ground.png` (faktor
  0/0,18/0,42/0,7/1,0). Begitu lapisan masuk, builder memakainya
  otomatis; plat referensi hanya cadangan sementara ber-warning.
- HUD/tombol diaudit dan dikecilkan kembali sangat minimal:
  panel status 196x38→132x24 alpha 0,28, objektif 328x40→300x26
  alpha 0,30, tombol Atur 72x38→ikon 32x26, panah 64→48,
  Tunduk 58x50→▼42, Layl 64x58→48x36, Lompat 72x64→56x48,
  Aksi 90x80→72x56, latar tombol alpha 0,42→0,30.

## Rapikan & sesuaikan: oasis_original (2026-12-19 WITA)

Pemilik: tinggal rapikan dan sesuaikan. Integrasi aset aktual
Agen 4 `assets/oasis_original/` (lapisan peta 3200x720 sky/far/
mid/platform/foreground, manifest oasis-original-v1, tanpa piksel
referensi, tanpa figur lukisan): diskala 0,5 ke dunia 1600x360,
faktor 0/0,18/0,42/0,85/1,0, diulang sepanjang level 3200.
Plat gambar pemilik tidak lagi tampil bila lapisan orisinal ada.
Kerangka platform/collision tetap JSON Agen 2 (tanah y=320,
atap/aqueduct one-way, tangga); katalog aset gratis hanya kerangka
tile/prop, tidak tampil mentah. Panel dialog dikecilkan
512x102→420x78 font 15, melengkapi HUD/tombol sangat minimal.
Batas jujur: partisi pita kedalaman lapisan menimbulkan ghosting
bangunan tembus pandang; penyelarasan collision landmark
(sumur/pasar/gerbang) dengan layout Agen 2 masih perlu penyesuaian
visual Agen 4/2.

## Audit ketajaman render (2026-12-19 WITA)

Pemilik: tajam tapi soft, enak dilihat mata. Temuan & perbaikan:

- Akar shimmer: `.import` lapisan `mipmaps/generate=false`,
  sehingga downscale 3200px tanpa mipmap beraliasing saat parallax
  bergerak. Default import proyek kini mipmap + lossless +
  fix_alpha_border; `.import` lama lapisan/karakter dibuat ulang.
- Lapisan latar: filter linear mipmap anisotropic; karakter detail
  linear+mipmap; pixel-art lama nearest. Tanpa nearest pada
  downscale (halo/berkilau) dan tanpa blur berlebih.
- Scaling: viewport 640x360 canvas_items aspect keep. Layar
  1280x720 skala 2x, lapisan skala 0,5 -> neto 1:1 texel, crisp.
  HP 2400x1080 skala 3x (bar samping), neto 1,5x upscale lembut;
  mipmap+anisotropic menjaga tepi stabil, bukan tajam kasar.
- Snap vertex 2D ke piksel render mengurangi shimmer tepi;
  transform karakter tidak dikunci agar gait tetap halus.
- Ukuran bukti: varians Laplacian screenshot 1259->1128, aliasing
  berkurang sementara detail lukisan tetap terbaca (tajam soft).

## NPC seru versi orisinal (2026-12-19 WITA)

Pemilik ingin NPC seperti tawanan Metal Slug yang dibebaskan dan
memberi hadiah, versi orisinal Journey of Light:

- Urutan tawanan: dibebaskan (kilau+hati, Layl merayakan) ->
  dialog terima kasih -> hadiah berguna sesuai kebutuhan pemain
  (kurma pulih tenaga / air / minyak lentera) -> petunjuk gerbang
  sumur -> berjalan sendiri ke warga di sumur dan bertemu mereka.
- Warga lain: interaksi kecil sekali per NPC dengan hadiah/reaksi
  khas (kurma bekal, air, minyak lentera, atau petunjuk jalan
  atap pasar), hati kecil, tanpa mengganggu rasa tenang.
- Inventaris baru tersimpan: `lantern_oil` dan `dates` di save.

## Bukti uji Agen 3 (2026-12-19 WITA)

- Godot 4.3 headless: proyek termuat dan berjalan tanpa script error.
- Simulasi headless alur penuh lulus: spawn berpijak, dialog intro →
  amanah, ambil/beri air, Layl menunggu/ikut, panjat tangga atap
  menyusup dan turun tangga belakang patroli, pedang ringan membuat
  penjaga 1 kabur dan penjaga 2 pingsan, bebaskan tawanan, buka
  gerbang, respawn checkpoint, ganti kesulitan/mode suara, goal selesai,
  ancang-ancang penjaga tanpa pukulan instan, batas partikel, dan
  pemuatan sheet/skala v3 di belakang saklar.
- Tangkapan layar desktop 1280×720 diperiksa mata: oasis, sprite,
  HUD, dan tombol sentuh terbaca; panel tujuan tidak lagi menimpa status.

## Belum terbukti

- Belum dimainkan di HP pemilik; rasa kontrol sentuh, performa HP
  lemah, keseimbangan volume, dan keterbacaan di layar kecil belum
  teruji di perangkat.
- Jalur build APK Godot/GitHub Actions wilayah Agen 5; tidak ada klaim
  APK dari fondasi ini. `export_presets.cfg` tidak dibuat di sini
  (file itu di-`.gitignore` dan keystore tidak boleh masuk repo publik).
