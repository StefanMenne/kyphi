# Martin 3D: Übergabe an das Spiel

Erzeugt im Repo `kyphi-3d` (git@github.com:StefanMenne/kyphi-3d.git), Commit `c243606`, am 2026-12-16.
Nicht von Hand ändern: neu erzeugen und mit `export.sh` übergeben. Wie alles entsteht, steht dort in
`martin/rig/README.md` und `martin/model/README.md`.

## Dateien

- `martin.glb`: Modell, Skelett, alle Animationen (glTF 2.0, Godot-Import ohne Einstellungen).
- `martin.json`: Daten je Animation für den Spielcode (Format unten).
- `README.md`: diese Datei.

## Modell

- Martin Kessler, 1,80 m, T-Pose in der Ruhelage, Blick nach +Z (Godot), Füße auf y = 0.
- Mesh `Martin`: etwa 75 000 Dreiecke, eine Textur 4096 × 4096.
- Mesh `Martin_Mouth`: Mund-Aufkleber zum Sprechen. Sein Material zeigt einen Atlas mit 5 Mundformen nebeneinander:
  0 zu, 1 halb offen, 2 offen (A), 3 rund (O), 4 breit (E). Form wählen: `uv1_offset.x = form / 5.0`.
  Material im Spiel mit Alpha-Transparenz und `render_priority = 1`, ohne Schattenwurf.
- Skelett `Martin_Skeleton`: 71 Knochen (Rigify-Exportskelett `DEF-*`). Für Gegenstände in der Hand:
  `DEF-hand.L`, `DEF-hand.R`; Kopf: `DEF-spine.006`.

## Animationen

Einmal-Aktionen stehen auf der Stelle: Die Mitte zwischen den Füßen bleibt dort, wo sie im `Idle` ist. Ausnahmen
mit Ortswechsel haben „Ende versetzt [x, y, z]“ (Meter, Modellkoordinaten: x, y oben, z vorn): Dort stehen die Füße am
Ende. „Drehung a → b“: Blickrichtung der Hüfte am Anfang und Ende (Grad, positiv links herum); die Figur zu Beginn um
−a drehen und am Ende um b weiterdrehen, dann passt der Übergang ins `Idle`.

| Name | Art | Sekunden | Zweck | Quelle (CMU-Aufnahme) | Hinweise |
|---|---|---|---|---|---|
| `Idle` | Schleife | 8.00 | Stehen, dezentes Atmen und Gewichtsverlagern | eigenes Idle auf CMU 143_39 Standpose |  |
| `Idle_Stretch` | einmal | 5.33 | Strecken nach langem Stehen | 143_30 @60 fps, Frames 49–369 | Drehung 5.9° → 2.8° |
| `Walk` | Schleife | 1.12 | Gehen (Standard, Kopie von Walk_143_32) | 143_32 @60 fps, Frames 609–676 | 1.237 m/s |
| `Walk_07_01` | Schleife | 1.08 | – | 07_01 @120 fps, Frames 97–227 | 1.429 m/s |
| `Walk_07_04` | Schleife | 1.50 | – | 07_04 @120 fps, Frames 18–198 | 0.928 m/s |
| `Walk_104_19` | Schleife | 1.23 | – | 104_19 @120 fps, Frames 364–512 | 1.188 m/s |
| `Walk_143_32` | Schleife | 1.12 | – | 143_32 @60 fps, Frames 609–676 | 1.237 m/s |
| `Walk_91_29` | Schleife | 1.28 | – | 91_29 @120 fps, Frames 600–754 | 0.946 m/s |
| `Walk_UAL` | Schleife |  | Gehen, Universal Animation Library (Vergleich) | UAL Walk_Loop | 0.962 m/s |
| `Climb_Ladder` | einmal | 7.75 | Leiter hinauf und hinunter (3) | 143_37 @60 fps, Frames 30–495 |  |
| `Climb_Ladder_B` | einmal | 12.48 | Leiter, Variante (Umschalt+3) | 13_33 @120 fps, Frames 0–1498 | Drehung 67.9° → 10.4° |
| `Crawl` | einmal | 7.00 | hinknien, kriechen, aufstehen (9) | 133_01 @120 fps, Frames 280–1120 | Ende versetzt [-0.091, 0.032, 2.734], Drehung -0.8° → -5.6° |
| `Crawl_B` | einmal | 7.58 | Kriechen, Variante (Umschalt+9) | 133_02 @120 fps, Frames 240–1150 | Ende versetzt [-0.308, 0.061, 2.624], Drehung -15.0° → -11.6° |
| `Give` | einmal | 9.33 | Geben (7) | 79_16 @60 fps, Frames 100–660 |  |
| `Hammer` | einmal | 8.00 | Hämmern (Umschalt+6) | 62_07 @60 fps, Frames 220–700 |  |
| `Lie_Down` | einmal | 15.37 | hinlegen und aufstehen (0) | 113_08 @120 fps, Frames 0–1844 | Ende versetzt [-0.206, 0.14, -0.037], Drehung -10.7° → -3.0° |
| `Lie_Down_B` | einmal | 10.00 | nur hinlegen, bleibt liegen (Umschalt+0) | 111_12 @120 fps, Frames 0–1200 | Ende versetzt [-0.019, 0.066, 0.403], Drehung 42.3° → -4.2° |
| `Pick_Floor` | einmal | 1.73 | Nehmen/Benutzen am Boden (1) | 143_10 @60 fps, Frames 366–470 |  |
| `Shake_Hands` | einmal | 6.17 | Hand geben (Umschalt+7) | 79_06 @60 fps, Frames 130–500 | Drehung -15.1° → -16.9° |
| `Shrug` | einmal | 1.75 | Achselzucken (8) | 141_21 @120 fps, Frames 20–230 |  |
| `Shrug_B` | einmal | 2.42 | Achselzucken, dezent (Umschalt+8) | 111_25 @120 fps, Frames 0–290 |  |
| `Sit_Think` | einmal | 8.50 | hinsetzen, Kinn in die Hand, aufstehen (E) | 13_04 @120 fps, Frames 1230–2250 | Drehung -11.2° → 5.2° |
| `Stairs_Down` | einmal | 2.33 | Treppe hinunter (4) | 113_19 @120 fps, Frames 380–660 | Ende versetzt [0.185, 0.003, 1.206], Drehung 42.8° → -3.9° |
| `Stairs_Down_B` | einmal | 3.33 | Treppe hinunter, Variante (Umschalt+4) | 114_07 @120 fps, Frames 930–1330 | Ende versetzt [0.041, 0.022, 1.879] |
| `Stairs_Up` | einmal | 2.83 | Treppe hinauf, 2 Stufen (2) | 143_17 @60 fps, Frames 0–170 | Ende versetzt [0.064, 0.448, 0.98] |
| `Stairs_Up_B` | einmal | 2.83 | Treppe hinauf, Variante (Umschalt+2) | 113_19 @120 fps, Frames 60–400 | Ende versetzt [0.73, 0.283, 1.276], Drehung 33.5° → -127.3° |
| `Take_High` | einmal | 4.00 | Nehmen/Benutzen oben (5) | 79_20 @60 fps, Frames 100–340 |  |
| `Take_High_B` | einmal | 3.50 | nach oben greifen, Zehenspitzen (Umschalt+5) | 15_07 @120 fps, Frames 60–480 | Drehung -0.6° → -6.1° |
| `Talk_Explain` | einmal | 6.67 | Erklären beim Sprechen (Q) | 80_14 @60 fps, Frames 800–1200 | Drehung -1.5° → -10.2° |
| `Turn` | einmal | 1.83 | auf der Stelle etwa 100° rechts herum (W) | 69_18 @120 fps, Frames 120–340 | Drehung 54.3° → -44.0° |
| `Turn_B` | einmal | 3.67 | auf der Stelle etwa 165° links herum (Umschalt+W) | 69_16 @120 fps, Frames 0–440 | Drehung -97.7° → 68.4° |
| `Use_Hip` | einmal | 1.47 | Benutzen auf Brusthöhe, Tasten drücken (6) | eigene Geste auf CMU 143_39 Standpose |  |
| `Idle_UAL` | Schleife | | Stehen, Universal Animation Library (nicht benutzt) | UAL Idle_Loop | |

## `martin.json`

Je Animation ein Eintrag: `clip`, `source_fps`, `cycle` (Quell-Frames), `seconds`, `gesture` (true = einmal),
`speed` (m/s, Gehtempo bei Wiedergabetempo 1; nur Gehschleifen), `end_offset`, `yaw_start`, `yaw_end` (siehe oben),
dazu Werte der Erzeugung (`K`, `toe_fix`, `dz`, …), die das Spiel nicht braucht.

## Lizenzen und Herkunft

- **Modell und Textur, Mundbilder:** selbst erzeugt mit den gb10-assets-Werkzeugen (Qwen-Image-Edit, Pixal3D,
  Blender), wie die übrigen Assets des Spiels.
- **Bewegungen (alle außer `*_UAL` und `Idle`):** CMU Graphics Lab Motion Capture Database, mocap.cs.cmu.edu.
  Laut FAQ: „The motion capture data may be copied, modified, or redistributed without permission.“
  Erwünschte Nennung (z. B. im Abspann): „The data used in this project was obtained from mocap.cs.cmu.edu. The
  database was created with funding from NSF EIA-0196217.“
- **`Idle`:** selbst gebaut auf einer CMU-Standpose (143_39).
- **`Walk_UAL`, `Idle_UAL`:** Universal Animation Library von Quaternius, CC0.
- **Rig:** mit Rigify (Blender) erzeugt; im GLB steckt nur das Skelett, kein Code.
- **Nicht verwendet:** Mixamo (Animationen und Figuren dürfen im Projekt nicht verwendet werden).

## Offen

- Kälteanzug (Antarktis), Nehmen auf Hüfthöhe, Sprech-Schleife im Stehen, Pumpen.
- Die Gesten außer Gehen, Stehen, Strecken und Nehmen am Boden sind eine erste Fassung; welche das Spiel braucht,
  entscheidet sich beim Spielen.
