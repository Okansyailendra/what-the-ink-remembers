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

```text
res://
├── assets/
│   ├── art/        
│   ├── audio/      
│   ├── fonts/      
│   └── shaders/    
├── data/           
│   ├── body_parts/
│   ├── abilities/
│   ├── weapons/
│   ├── bosses/
│   ├── items/
│   ├── dialogue/
│   └── letters/
├── scenes/
│   ├── player/
│   ├── enemies/
│   ├── bosses/
│   ├── world/      
│   ├── ui/
│   └── fx/
├── scripts/
│   ├── core/       
│   ├── player/
│   ├── combat/
│   ├── bosses/
│   ├── enemies/
│   ├── npcs/
│   ├── world/
│   ├── fx/
│   ├── ui/
│   └── systems/    
├── tests/          
└── docs/         
```

## Autoload Aktif

- `EventBus` (`res://scripts/core/event_bus.gd`)
- `GameState` (`res://scripts/core/game_state.gd`)
- `SaveSystem` (`res://scripts/systems/save_system.gd`)
- `SceneRouter` (`res://scripts/core/scene_router.gd`)
- `AudioManager` (`res://scripts/systems/audio_manager.gd`)
- `BodyPartManager` (`res://scripts/systems/body_part_manager.gd`)
- `MCPRuntimeServer` (`res://addons/godot_mcp_toolkit/runtime/mcp_runtime_server.gd`, tooling runtime/editor)
