# Prompt Gemini — Animasi `WALK` & `RUN / CHARGE` Musuh & Bos 1
**Proyek:** *What the Ink Remembers* (Godot 4.8, 2D Action-Platformer gaya Edo Ukiyo-e / Sumi-e)

> **Cara Pakai di Gemini Web (`gemini.google.com`, mode `Gambar` + `Helium Tinggi`):**
> 1. Buat **3 chat terpisah** (atau kirim berurutan per karakter supaya desainnya tidak tercampur):
>    - **Chat A — `KoOni`:** lampirkan [ref_ko_oni.png](file:///home/kannz/Documents/project-game/what-the-ink-remembers/assets/art/concepts/locomotion_refs/ref_ko_oni.png), lalu kirim **Prompt A1** dan **Prompt A2**.
>    - **Chat B — `SkeletonSoldier`:** lampirkan [ref_skeleton.png](file:///home/kannz/Documents/project-game/what-the-ink-remembers/assets/art/concepts/locomotion_refs/ref_skeleton.png), lalu kirim **Prompt B1** dan **Prompt B2**.
>    - **Chat C — `BossOni`:** lampirkan [ref_boss_oni.png](file:///home/kannz/Documents/project-game/what-the-ink-remembers/assets/art/concepts/locomotion_refs/ref_boss_oni.png), lalu kirim **Prompt C1** dan **Prompt C2**.
> 2. Semua 6 gambar harus menghadap **KANAN (`→`)** di atas latar putih polos **`#FFFFFF`**.
> 3. Kirim semua hasil (PNG/JPG) ke chat ini — saya langsung potong transparan (*flood-fill*), rapikan baseline kaki, bersihkan serpihan nyasar di `ko_oni_2.png` & `bosses/oni/frames/idle_0..1.png`, dan pasang ke [ko_oni.gd](file:///home/kannz/Documents/project-game/what-the-ink-remembers/scripts/enemies/ko_oni.gd) serta [boss_base.gd](file:///home/kannz/Documents/project-game/what-the-ink-remembers/scripts/bosses/boss_base.gd).

---

## Ringkasan 6 Strip Animasi

| Kode | Karakter | Referensi Wajib Dilampirkan | Animasi | Kegunaan di Godot |
| --- | --- | --- | --- | --- |
| **A1** | `KoOni` | `ref_ko_oni.png` | `WALK` (4 frame) | State `PATROL` (berjalan santai waspada) |
| **A2** | `KoOni` | `ref_ko_oni.png` | `CHASE / RUN` (4 frame) | State `CHASE` (berlari mengejar pemain) |
| **B1** | `SkeletonSoldier` | `ref_skeleton.png` | `WALK` (4 frame) | State `PATROL` (berbaris/patroli) |
| **B2** | `SkeletonSoldier` | `ref_skeleton.png` | `CHASE / RUN` (4 frame) | State `CHASE` (berlari menerjang pemain) |
| **C1** | `BossOni` | `ref_boss_oni.png` | `WALK` (4 frame) | Langkah berat mendekati pemain |
| **C2** | `BossOni` | `ref_boss_oni.png` | `CHARGE / RUN` (4 frame) | State `CHARGE_DASH` (serbuan kencang) |

---

## Prompt A1 — `KoOni` · Strip `WALK` (4 Frame)
*(Wajib lampirkan `ref_ko_oni.png`!)*

```text
Using the attached Ko-Oni lesser demon character design EXACTLY (keep the exact pale-grey muscular skin, single sharp horn, long wild black hair, glowing red eyes, tattered fur loincloth with rope belt, spiked wooden kanabo club, claws, proportions, and colors identical).

Create ONE wide horizontal 16:9 2D game sprite animation sheet containing exactly 4 evenly spaced side-view frames facing RIGHT in a single row.
Style: Edo-period Japanese ukiyo-e / sumi-e ink-wash painting, smooth hand-drawn brush lineart, matte hand-painted shading, NOT pixel art, NOT 3D render.
Background: pure solid #FFFFFF white background.
Strict rules: NO text, NO labels, NO numbers, NO border boxes, NO grid lines, NO ground shadows, NO floating debris. Keep feet aligned on the exact same horizontal baseline and leave generous white space between all 4 frames so clubs, hair, and limbs NEVER touch or overlap.
Using the attached Chimera Yokai character design EXACTLY (keep every single yokai part, color, proportions, and weapon identical).

Create ONE wide horizontal 16:9 2D game sprite animation sheet containing exactly 4 evenly spaced side-view frames facing RIGHT in a single row.
Style: Edo-period Japanese ukiyo-e / sumi-e ink-wash painting, smooth hand-drawn brush lineart, NOT pixel art.
Background: pure solid #FFFFFF white background.
Strict rules: NO text, NO labels, NO numbers, NO border boxes, NO grid lines, NO ground shadows. Keep all 4 frames roughly aligned around the same horizontal midline with generous white space between frames.

Animation sequence — 4-frame JUMP / FALL cycle:
- Frame 1: upward takeoff, knees tucked tightly pushing off, Tengu wings snapping downward.
- Frame 2: mid-air apex floating lightly, body slightly arched, tattered wings open for balance.
- Frame 3: descending fall, legs extending downward, tattered wings and cloth rags billowing straight upward.
- Frame 4: cushioned landing crouch, knees deeply bent absorbing impact, Oni arm steadying the katana low.
Animation sequence — 4-frame looping heavy stalking WALK cycle (clear alternating legs, contact -> down -> passing -> push-off):
- Frame 1 (contact): right foot planted forward, left foot heel lifting behind, hunched prowling posture, spiked club held low across hip.
- Frame 2 (down): body dipping slightly lower absorbing weight over the bent front right knee, wild black hair settling downward.
- Frame 3 (passing): left leg clearly swinging forward PAST the planted right leg, knee bent high, front arm swinging opposite for balance.
- Frame 4 (contact opposite): left foot planted forward, right leg pushing off behind with heel clearly raised, club swaying gently backward.
```

---

## Prompt A2 — `KoOni` · Strip `CHASE / RUN` (4 Frame)
*(Wajib lampirkan `ref_ko_oni.png`!)*

```text
Using the attached Ko-Oni lesser demon character design EXACTLY (keep the exact pale-grey muscular skin, single horn, wild black hair, glowing red eyes, fur loincloth, spiked wooden club, proportions, and colors identical).

Create ONE wide horizontal 16:9 2D game sprite animation sheet containing exactly 4 evenly spaced side-view frames facing RIGHT in a single row.
Style: Edo-period Japanese ukiyo-e / sumi-e ink-wash painting, smooth hand-drawn brush lineart, matte hand-painted shading, NOT pixel art, NOT 3D render.
Background: pure solid #FFFFFF white background.
Strict rules: NO text, NO labels, NO numbers, NO border boxes, NO grid lines, NO ground shadows, NO speed lines or dust clouds. Keep generous white space between all 4 frames so nothing touches or overlaps.

Animation sequence — 4-frame aggressive forward-leaning beast RUN / CHASE cycle (distinctly faster and lower than walking, clearly alternating front and back legs):
- Frame 1: torso hunched sharply forward, right leg stretched far forward striking the ground, left leg trailing back, club dragged menacingly behind, hair streaming backward.
- Frame 2: low coiled crunch, knees tucked under chest driving momentum forward, clawed left hand reaching ahead toward prey.
- Frame 3: left leg stretched far forward striking the ground, right leg kicking hard off behind, club swinging forward-low beside waist.
- Frame 4: explosive airborne sprint stride with both feet lifted slightly off the baseline, body stretched horizontally chasing hard, wild hair whipping back.
```

---

## Prompt B1 — `SkeletonSoldier` · Strip `WALK` (4 Frame)
*(Wajib lampirkan `ref_skeleton.png`!)*

```text
Using the attached Skeleton Samurai Soldier character design EXACTLY (keep the exact worn iron jingasa conical hat, skull face, ribcage, tattered dark brown samurai lamellar shoulder/waist armor, curved katana, skeletal hands and bony legs/feet, proportions, and colors identical).

Create ONE wide horizontal 16:9 2D game sprite animation sheet containing exactly 4 evenly spaced side-view frames facing RIGHT in a single row.
Style: Edo-period Japanese ukiyo-e / sumi-e ink-wash painting, smooth hand-drawn brush lineart, matte hand-painted shading, NOT pixel art, NOT 3D render.
Background: pure solid #FFFFFF white background.
Strict rules: NO text, NO labels, NO numbers, NO border boxes, NO grid lines, NO ground shadows, NO floating bones or debris. Keep feet aligned on the exact same horizontal baseline and leave generous white space between all 4 frames so katanas and limbs NEVER touch or overlap.

Animation sequence — 4-frame looping eerie disciplined samurai WALK cycle (very clear alternating bony legs):
- Frame 1 (contact): right bony leg forward heel down, left bony leg planted behind, katana held calmly low at hip.
- Frame 2 (down): subtle knee bend over right leg, torso slightly dipped, armor plates hanging lower.
- Frame 3 (passing): left bony leg clearly swinging forward PAST the straight right leg, knee lifted cleanly, slight forward lean.
- Frame 4 (contact opposite): left bony leg planted forward, right heel lifting behind, arms swaying softly in opposite rhythm.
```

---

## Prompt B2 — `SkeletonSoldier` · Strip `CHASE / RUN` (4 Frame)
*(Wajib lampirkan `ref_skeleton.png`!)*

```text
Using the attached Skeleton Samurai Soldier character design EXACTLY (keep the exact worn iron jingasa conical hat, skull face, ribcage, tattered dark brown samurai armor, curved katana, skeletal limbs, proportions, and colors identical).

Create ONE wide horizontal 16:9 2D game sprite animation sheet containing exactly 4 evenly spaced side-view frames facing RIGHT in a single row.
Style: Edo-period Japanese ukiyo-e / sumi-e ink-wash painting, smooth hand-drawn brush lineart, matte hand-painted shading, NOT pixel art, NOT 3D render.
Background: pure solid #FFFFFF white background.
Strict rules: NO text, NO labels, NO numbers, NO border boxes, NO grid lines, NO ground shadows, NO speed lines or dust clouds. Keep generous white space between all 4 frames so katanas NEVER clip or touch adjacent frames.

Animation sequence — 4-frame swift aggressive skeletal samurai RUN / CHASE cycle (leaning strongly forward, katana swept back ready to draw-slash):
- Frame 1: torso pitched sharply forward under the jingasa hat, right leg lunging far forward, left leg extended back pushing off, katana swept low behind hip.
- Frame 2: low gathered passing stride, left knee driving sharply upward under the ribcage, front foot planted bearing weight.
- Frame 3: left leg lunging far forward, right leg extended far behind, free bony hand clawing forward for balance.
- Frame 4: fast airborne stride with both bony feet clearly off the ground line, leaning aggressively forward hunting the player.
```

---

## Prompt C1 — `BossOni` · Strip `WALK` (4 Frame)
*(Wajib lampirkan `ref_boss_oni.png`!)*

```text
Using the attached Boss Oni samurai guardian character design EXACTLY (keep the exact massive muscular grey-ash body, horned fierce mask face, long dark hair, heavy riveted Edo samurai shoulder/waist armor, rope belt, huge spiked iron kanabo club resting over right shoulder, sandals, proportions, and colors identical — NO floating beads or loose debris detached from the body).

Create ONE wide horizontal 16:9 2D game sprite animation sheet containing exactly 4 evenly spaced side-view frames facing RIGHT in a single row.
Style: Edo-period Japanese ukiyo-e / sumi-e ink-wash painting, smooth hand-drawn brush lineart, matte hand-painted shading, NOT pixel art, NOT 3D render.
Background: pure solid #FFFFFF white background.
Strict rules: NO text, NO labels, NO numbers, NO border boxes, NO grid lines, NO ground shadows, NO loose floating dots or charms. Keep feet aligned on the exact same horizontal baseline and leave generous white space between all 4 frames so the huge kanabo club NEVER touches or overlaps adjacent frames.

Animation sequence — 4-frame looping intimidating heavy boss giant WALK cycle (slow, weighty, unmistakable alternating legs):
- Frame 1 (contact): right armored leg stepping heavily forward planting foot, left sandal heel raised behind, massive kanabo resting steadily across right shoulder.
- Frame 2 (down): heavy weight settling onto bent right knee, waist armor plates compressing slightly downward, menacing forward brow tilt.
- Frame 3 (passing): left armored leg lifting and clearly swinging forward PAST the right leg, free left clawed arm swinging back for balance.
- Frame 4 (contact opposite): left armored leg planted solidly forward, right heel lifting back, kanabo shifting slightly with heavy momentum.
```

---

## Prompt C2 — `BossOni` · Strip `CHARGE / RUN` (4 Frame)
*(Wajib lampirkan `ref_boss_oni.png`!)*

```text
Using the attached Boss Oni samurai guardian character design EXACTLY (keep the exact massive muscular grey-ash body, horned fierce face, long dark hair, heavy riveted Edo samurai armor, rope belt, huge spiked iron kanabo club, sandals, proportions, and colors identical — NO floating beads or loose debris).

Create ONE wide horizontal 16:9 2D game sprite animation sheet containing exactly 4 evenly spaced side-view frames facing RIGHT in a single row.
Style: Edo-period Japanese ukiyo-e / sumi-e ink-wash painting, smooth hand-drawn brush lineart, matte hand-painted shading, NOT pixel art, NOT 3D render.
Background: pure solid #FFFFFF white background.
Strict rules: NO text, NO labels, NO numbers, NO border boxes, NO grid lines, NO ground shadows, NO speed lines or dust clouds. Keep generous white space between all 4 frames so the kanabo NEVER touches adjacent frames.

Animation sequence — 4-frame thunderous bull-rushing CHARGE / RUN cycle (leaning violently forward, giant strides, driving kanabo forward-low like a battering ram):
- Frame 1: massive torso lunging sharply forward, right foot slamming forward, left leg driving powerfully behind, kanabo gripped low diagonally forward like a charging battering ram, hair streaming straight back.
- Frame 2: low thunderous passing crouch, left knee driving hard forward under chest, heavy armor shifting forward with momentum.
- Frame 3: left foot slamming far forward, right leg extending straight back pushing off, shoulder lowered ramming ahead.
- Frame 4: terrifying full-power bounding stride with both feet lifted slightly off the baseline, huge forward momentum, fierce roaring expression.
```

---

## Checklist Sebelum Dikirim Balik ke Godot
- [ ] **A1 & A2** memakai `ref_ko_oni.png` yang sama.
- [ ] **B1 & B2** memakai `ref_skeleton.png` yang sama.
- [ ] **C1 & C2** memakai `ref_boss_oni.png` yang sama.
- [ ] Semua menghadap **KANAN (`→`)**, latar **`#FFFFFF` polos**, tanpa garis grid/label/bayangan lantai/debu/serpihan lepas.
- [ ] **Gerakan kaki kiri–kanan terlihat jelas bergantian** di setiap frame (bukan berdiri di tempat).
