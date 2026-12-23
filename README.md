# What the Ink Remembers

Game 2D Metroidvania Action-Platformer bergaya *ukiyo-e* / lukisan tinta Jepang (sumi-e) era Edo di **Godot 4.8** (GDScript dengan *static typing*).

## Tentang Game

Kau terbangun tanpa nama dan ingatan di tubuh chimera yang dijahit dari sepuluh yokai. Sepuluh Penjaga mengunci tiap bagian tubuh manusiamu, dan satu-satunya jalan untuk kembali utuh adalah menaklukkan mereka satu per satu.

Petualangan dimulai di **Prolog Gubuk Pegunungan Sōjirō**, tempat mentor tua menempa gerak dan insting tempurmu, lalu berlanjut ke **Bab I Desa Terbakar**. Seluruh dunia, karakter, dan efek visual memakai bahasa visual Edo: sapuan tinta, kertas washi, dan cahaya lampion.

## Fitur & Gameplay Utama

### Prolog & Mentor Sōjirō

- Latihan dasar pada boneka jerami dengan kombo ringan dan serangan berat.
- Prasasti lore **sekihi** yang bisa dibaca untuk membuka sedikit rahasia dunia.
- **Sasaran udara** berayun di atas platform; tebasan tepat memberi bonus `+25 Tenaga`.
- **Latih tanding Sōjirō** dengan telegraf serangan emas (parry) dan merah (dash). Hadiah pertama berupa `+1 Hyōtan` dan HP pulih penuh.
- Setelah sesi tanding selesai, Sōjirō bisa diajak bicara atau ditantang **latih tanding ulang**.
- Gerbang torii di ujung jalur membawa pemain masuk ke Bab I Desa Terbakar.

### Tempur & Kontrol

| Aksi | Tombol default | Catatan |
| --- | --- | --- |
| Gerak | `A` / `D` atau `←` / `→` | |
| Lompat | `Space` / `Z` | Lepas lebih awal untuk lompatan pendek |
| Dash | `Shift` / `C` | Punya i-frame singkat saat meluncur |
| Kombo ringan | `J` / `X` | Kombo tiga pukulan, bisa dipakai di udara |
| Iaijutsu Flash-Dash | Tahan `K` | Lepas otomatis setelah charge penuh; tebasan meluncur dengan stagger |
| Parry Adaptif | `L` / `Q` | Tangkis serangan beraura emas; pose dan efek benturan menyesuaikan jenis serta berat senjata |
| Jurus Tangan Kanan | `F` / `U` | **Ofuda Segel** di mode Pahlawan, **Cakar Oni** di mode Yokai |
| Mode Pahlawan / Yokai | `Tab` / `T` | Cooldown global 3 detik |
| Minum Hyōtan | `H` / `V` | Memulihkan HP dengan jeda 1 detik |
| Interaksi | `E` | Lanjut dialog, baca prasasti, bicara dengan Sōjirō, masuk gerbang |
| Panel Bagian Tubuh | `F1` (atau `I`) | Daftar bagian tubuh, status mode, dan panel debug Kegare |

### Sistem HP, Kegare & Tenaga

- **HP berbasis angka**: pemain `100`, Ko-oni `35`, Skeleton Soldier `50`, dan Bos Oni Penjaga Desa `1500`. HUD sapuan kuas sumi-e menampilkan bar HP, ikon Hyōtan, bar Tenaga, bar Kegare, status mode, checklist prolog, dan slot skill aktif.
- **Tenaga** (maksimal `99`) dipakai untuk jurus mode Pahlawan seperti Ofuda Segel. Sumbernya berasal dari serangan, parry berhasil (`+20`), dan sasaran udara (`+25`).
- **Kegare** (`0–100`) adalah mekanik *risk-reward*. Pemakaian jurus Yokai menaikkannya; di ambang **Gelisah** (`≥50`) damage naik `+10%`, di ambang **Luap** (`≥80`) damage naik `+20%` tetapi damage yang diterima ikut naik `+25%`.
- Saat mode Pahlawan, Kegare turun `6` per detik. Jika mencapai `100`, pemain terkena **Amuk**: HP berkurang `15`, Kegare turun ke `40`, dan jurus mode Pahlawan terkunci selama `6` detik.
- **Hyōtan** default berisi `3` muatan dan memulihkan `35` HP per muatan. Hadiah latih tanding Sōjirō menambah kapasitas muatan secara permanen.

## Galeri Gameplay

| Prolog: Gubuk Sōjirō & Gerbang Torii | Iaijutsu Flash-Dash (Tahan K) |
| --- | --- |
| ![Prolog Gubuk Sōjirō dan gerbang torii](docs/screenshots/01_prolog_gubuk_sojiro_torii.jpg) | ![Iaijutsu Flash-Dash menghantam boneka jerami](docs/screenshots/02_iaijutsu_flash_dash.jpg) |

| Parry Adaptif (L) | Bab I: Desa Terbakar & Oni Penjaga Desa |
| --- | --- |
| ![Parry Adaptif dengan kilau benturan PARRY](docs/screenshots/03_parry_adaptif.jpg) | ![Boss Oni Penjaga Desa di arena Desa Terbakar](docs/screenshots/04_bab1_desa_terbakar_boss_oni.jpg) |

## Fitur Andalan

### Parry Adaptif

Parry hanya butuh satu tombol (`L` / `Q`), tetapi reaksinya mengikuti jenis dan berat senjata lawan:

- **Kayu** memunculkan label `TANGKIS!` dengan benturan ringan dan dorongan kecil.
- **Bilah** memunculkan `PARRY!` dengan kilau benturan dan percikan tinta.
- **Gada berat** memunculkan `TANGKIS BERAT!`, getaran kamera lebih kuat, dan musuh terkena stagger lebih lama (`×1.25`).

Jendela parry default `0,18` detik dan melebar jadi `0,25` detik setelah **Perisai Parry** dari Tangan Kiri terbuka. Warna telegraf konsisten: emas boleh ditangkis, merah wajib di-dash, indigo menandai proyektil dan sihir.

### Dua Wujud: Pahlawan dan Yokai

Tombol `Tab` / `T` mengganti wujud pemain dengan cooldown global `3` detik. Setiap bagian tubuh punya dua jurus: satu untuk mode **Yokai** yang memakai Kegare, satu untuk mode **Pahlawan** yang memakai Tenaga. Contohnya Tangan Kanan: **Cakar Oni** (`55` damage, memecah dinding retak, `+12` Kegare) berganti jadi **Ofuda Segel** (`25` damage, membuat target menerima `+20%` damage selama `4` detik, `15` Tenaga).

Panel bagian tubuh (`F1`) bisa dipakai untuk melihat daftar bagian, mengunci mode per bagian (pin kuil), dan memantau ambang Kegare.

### Arena Bos Interaktif

Bos Oni Penjaga Desa (`1500` HP) punya tiga fase:

| Fase | Ambang HP | Perubahan |
| --- | --- | --- |
| 1 | `100%` | Pola dasar: hantaman kanabo, serangan menerjang, dan lompatan hantam |
| 2 | `≤ 66%` | Kecepatan `×1.15`, arena mendapat zona api berpindah |
| 3 | `≤ 33%` | Kecepatan `×1.28`, kombinasi tiga hantaman ditambah api |

Saat pemain masuk arena, pintu masuk dan keluar terkunci sampai pertarungan selesai. **Pilar Arena** bukan hiasan: memancing bos menabrak pilar yang sama dua kali akan menghancurkannya, membuka kondisinya selama `3` detik dengan titik lemah yang menerima `1.75×` damage. Kuil checkpoint di dekat arena memulihkan HP dan Hyōtan, menyimpan titik respawn, dan mereset arena kalau pemain ingin mengulang.

### Pergerakan Tempur

- **Iaijutsu Flash-Dash**: tahan `K`, lepas otomatis setelah penuh, lalu meluncur dengan tebasan yang memberi stagger.
- **Pogo**: serangan bawah di udara memantul dari musuh atau duri, membuka jalur vertikal dan combo udara.
- **Dash beruntun**: dash dasar punya i-frame singkat; Kaki Kanan menambah Dash Ganda dan Luncur Angin.

## Perjalanan Protagonis: 0/10 → 10/10

Protagonis mulai sebagai chimera yang dijahit dari sepuluh yokai. Setiap Penjaga yang dikalahkan memulihkan satu bagian tubuh manusiawi sekaligus membuka dua jurus barunya. Bab I membuka **Tangan Kanan** dari Oni sebagai bagian pertama.

| # | Bagian Tubuh | Penjaga | Jurus Yokai | Jurus Pahlawan |
| --- | --- | --- | --- | --- |
| 1 | Tangan Kanan | Oni | Cakar Oni | Ofuda Segel |
| 2 | Kaki Kanan | Kappa | Lompat Air | Dash Ganda |
| 3 | Tangan Kiri | Tsuchigumo | Jaring | Perisai Parry |
| 4 | Punggung | Tengu | Sayap Gelap | Luncur Angin |
| 5 | Telinga | Nue | Pendengaran Buas | Baca Pola |
| 6 | Mata | Kitsune | Klon Ilusi | Mata Titik Lemah |
| 7 | Suara | Nure-onna | Jerit Duka | Mantra Penguat |
| 8 | Tulang Rusuk | Gashadokuro | Perisai Tulang | Aura Penjaga |
| 9 | Perut | Orochi | Ledakan Naga | Sihir Terarah |
| 10 | Jantung | Kagetora | Wujud Kegelapan | Jurus Penutup |

Pin mode kuil memungkinkan pemain memaksa bagian tubuh tertentu tetap di wujud Pahlawan atau Yokai, misalnya untuk memakai Perisai Parry tanpa ikut berpindah ke seluruh jurus Yokai.

## Arah Seni & Presentasi

- **Bahasa visual**: sapuan tinta *sumi-e*, tekstur kertas washi, cahaya lampion, dan latar parallax bergaya lukisan Edo.
- **Karakter rig**: sprite cut-out dengan `Skeleton2D`, termasuk pose ancang-ancang dan *squash* saat serangan berat atau penutup mendarat.
- **Efek prosedural**: `VfxSpawner` merakit busur tebasan, afterimage, ledakan benturan, segel Ofuda, cakar Oni, gelombang hantam, asap debu, dan label mengambang langsung dari kode.
- **HUD**: bar HP, ikon Hyōtan, bar Tenaga, bar Kegare, status mode, checklist prolog, dan slot jurus aktif ditampilkan dalam bingkai sapuan kuas.
- **Umpan balik tempur**: kilau benturan parry berbeda per jenis senjata, telegraf emas/merah/indigo, getaran kamera bertingkat, dan label hasil tangkisan.


