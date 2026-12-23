# What the Ink Remembers

Game 2D Metroidvania Action-Platformer bergaya *ukiyo-e* / lukisan tinta Jepang zaman Edo di **Godot 4.8** (GDScript dengan *static typing*).

## Struktur Proyek

```text
res://
├── assets/
│   ├── art/        # Konsep, cut-out Skeleton2D, latar parallax, item, dan UI
│   ├── audio/      # Musik & SFX (dikerjakan terpisah)
│   ├── fonts/      # Font UI & dialog
│   └── shaders/    # Shader tinta, aura, dan efek visual
├── data/           # Resource data-driven (.tres)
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
│   ├── world/      # Level, ruangan, & scene uji kamera
│   ├── ui/
│   └── fx/
├── scripts/
│   ├── core/       # EventBus, GameState, SceneRouter
│   ├── player/
│   ├── combat/
│   ├── bosses/
│   ├── world/
│   ├── ui/
│   └── systems/    # SaveSystem, AudioManager
├── tests/          # Scene dan skrip pengujian
└── docs/           # Dokumen desain & catatan teknis
```

## Autoload Aktif

- `EventBus` (`res://scripts/core/event_bus.gd`)
- `GameState` (`res://scripts/core/game_state.gd`)
- `SaveSystem` (`res://scripts/systems/save_system.gd`)
- `SceneRouter` (`res://scripts/core/scene_router.gd`)
- `AudioManager` (`res://scripts/systems/audio_manager.gd`)

## Konfigurasi Tampilan & Fisika

- Resolusi dasar `1920x1080`, stretch `canvas_items`, aspect `keep`
- Default Texture Filter `Linear`, `MSAA 2D = 2x`, *pixel snap* nonaktif
- `physics_interpolation = true`, `60` ticks/detik
- Physics layers (`2d_physics` 1–9): `world`, `player`, `player_hitbox`, `enemy`, `enemy_hitbox`, `hurtbox`, `hazard`, `interactable`, `projectile`
