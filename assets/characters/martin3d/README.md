# Martin 3D: Übergabe an das Spiel

Erzeugt im Repo `kyphi-3d` (git@github.com:StefanMenne/kyphi-3d.git), Commit `551f40a`, am 2026-12-27.
Nicht von Hand ändern: neu erzeugen und mit `export.sh` übergeben. Wie alles entsteht, steht dort in
`martin/rig/README.md` und `martin/model/README.md`.

## Dateien

- `martin.glb`: Modell, Skelett, alle Animationen (glTF 2.0, Godot-Import ohne Einstellungen).
- `suit.glb`: Kälteanzug am selben Skelett, ohne Animationen (Teile unten).
- `martin.json`: Daten je Animation für den Spielcode (Format unten).
- `README.md`: diese Datei.

## Modell

- Martin Kessler, 1,80 m, T-Pose in der Ruhelage (Knöchel 20 cm auseinander), Blick nach +Z (Godot), Füße auf y = 0.
- Mesh `Martin`: etwa 75 000 Dreiecke, drei Texturbilder (Farbe 4096², zwei weitere 4096² und 2048²).
- Mesh `Martin_Mouth`: Mund-Aufkleber zum Sprechen. Sein Material zeigt einen Atlas mit 5 Mundformen nebeneinander:
  0 zu, 1 halb offen, 2 offen (A), 3 rund (O), 4 breit (E). Form wählen: `uv1_offset.x = form / 5.0`.
  Material im Spiel mit Alpha-Transparenz und `render_priority = 1`, ohne Schattenwurf.
- Kälteanzug (`suit.glb`): `Martin_Suit`, `Martin_Suit_Tape` (Gewebeband), `Martin_Suit_Head` (Kopf ohne Material, bekommt
  das von `Martin`). Die Teile an Martins Skelett hängen und `Martin` ausblenden; `Martin_Mouth` bleibt sichtbar.
- Skelett `Martin_Skeleton`: 73 Knochen (Rigify-Exportskelett `DEF-*`, ohne Gesicht). Für Gegenstände in der Hand:
  `DEF-hand.L`, `DEF-hand.R`; Kopf: `DEF-spine.006`.

## Animationen

Alle 60 Animationen laufen auf der Stelle (ohne Fortbewegung im Clip, außer Klettern, Kriechen und
Hochziehen, die sich im Clip bewegen). Die Figur blickt am Anfang nach +Z. „Tempo“: Gehgeschwindigkeit bei
Wiedergabetempo 1, gemessen am Fuß, der auf dem Boden steht; mit diesem Tempo bewegt das Spiel die Figur, damit die
Füße nicht rutschen.

| Name | Art | Sekunden | Im Spiel benutzt | Quelle | Tempo |
|---|---|---|---|---|---|
| `Walk` | Schleife | 1.67 | Gehen (Tempo `speed` aus martin.json) | Quaternius (`walk.glb`) | 0.783 m/s |
| `Walk_Relaxed` | Schleife | 1.38 |  | Mesh2Motion (`walk-relaxed.glb`) | 0.914 m/s |
| `Walk_Formal` | Schleife | 1.62 |  | Quaternius (`walk-formal.glb`) | 0.775 m/s |
| `Walk_Cautious` | Schleife | 1.79 |  | Mesh2Motion (`walk-cautious.glb`) | 0.417 m/s |
| `Walk_Carry` | Schleife | 1.96 |  | Quaternius (`walk-carry.glb`) | 0.659 m/s |
| `Walk_Backwards` | einmal | 0.96 |  | Mesh2Motion (`walk-backwards.glb`) |  |
| `Walk_Injured` | Schleife | 1.62 |  | Mesh2Motion (`walk-injured.glb`) | 0.596 m/s |
| `Jog` | Schleife | 1.17 |  | Quaternius (`jog.glb`) | 4.838 m/s |
| `Crouch_Walk` | Schleife | 2.46 |  | Quaternius (`crouch-walk.glb`) | 0.613 m/s |
| `Turn_Left_90` | einmal | 1.98 |  | Mesh2Motion (mocopi) (`turn-left-90.glb`) |  |
| `Turn_Right_90` | einmal | 1.98 |  | Mesh2Motion (mocopi) (`turn-right-90.glb`) |  |
| `Turn_Left_180` | einmal | 2.48 |  | Mesh2Motion (mocopi) (`turn-left-180.glb`) |  |
| `Turn_Right_180` | einmal | 3.97 |  | Mesh2Motion (mocopi) (`turn-right-180.glb`) |  |
| `Climb_Ladder` | einmal | 3.58 |  | Mesh2Motion (`climb-ladder.glb`) |  |
| `Ladder_Idle` | einmal | 2.46 |  | Mesh2Motion (`ladder-idle.glb`) |  |
| `Ledge_Climb_Up` | einmal | 3.46 |  | Mesh2Motion (`ledge-climb-up.glb`) |  |
| `Crawl` | einmal | 1.67 |  | Mesh2Motion (`crawl.glb`) |  |
| `Idle` | Schleife | 3.08 |  | Quaternius (`idle-a.glb`) |  |
| `Idle_Subtle` | Schleife | 2.54 | Stehen | Mesh2Motion (`idle-subtle.glb`) |  |
| `Idle_Listening` | einmal | 1.62 |  | Mesh2Motion (`idle-listening.glb`) |  |
| `Idle_FoldArms` | Schleife | 2.46 |  | Quaternius (`idle-foldarms.glb`) |  |
| `Idle_Talking` | Schleife | 3.62 |  | Quaternius (`idle-talking.glb`) |  |
| `Idle_TalkingPhone` | Schleife | 2.88 |  | Quaternius (`idle-talkingphone.glb`) |  |
| `Idle_Lantern` | Schleife | 2.46 |  | Quaternius (`idle-lantern.glb`) |  |
| `Idle_ShakeOff` | einmal | 2.46 | nach 30 s Stehen | Quaternius (`idle-shakeoff.glb`) |  |
| `Crouch_Idle` | Schleife | 3.62 |  | Quaternius (`crouch-idle.glb`) |  |
| `Kneel` | einmal | 2.92 |  | Mesh2Motion (`kneel.glb`) |  |
| `Sitting_Enter` | einmal | 1.62 |  | Quaternius (`sitting-enter.glb`) |  |
| `Sitting_Idle` | Schleife | 2.04 |  | Quaternius (`sitting-idle.glb`) |  |
| `Sitting_Talking` | Schleife | 3.62 |  | Quaternius (`sitting-talking.glb`) |  |
| `Sitting_Exit` | einmal | 1.29 |  | Quaternius (`sitting-exit.glb`) |  |
| `Sitting_Writing` | Schleife | 3.96 |  | Mesh2Motion (`sitting-writing.glb`) |  |
| `Sit_Ground_Idle` | Schleife | 2.96 |  | Mesh2Motion (`sit-ground-idle.glb`) |  |
| `Sleeping` | Schleife | 1.58 |  | Mesh2Motion (`sleeping.glb`) |  |
| `Pick_Up` | einmal | 2.33 | Geste `heavy`: Last vom Boden heben; daraus im Spiel `Pick_Small` (`low`) | Mesh2Motion (`pick-up.glb`) |  |
| `PickUp_Table` | einmal | 1.00 | Geste `high`: Nehmen/Benutzen oben | Quaternius (`pickup-table.glb`) |  |
| `Interact` | einmal | 2.46 | Geste `hip`: Benutzen auf Hüfthöhe | Quaternius (`interact.glb`) |  |
| `Open_Door` | einmal | 4.54 |  | Mesh2Motion (`open-door.glb`) |  |
| `Knock` | einmal | 2.88 |  | Mesh2Motion (`knock.glb`) |  |
| `Push` | Schleife | 3.29 |  | Quaternius (`push.glb`) | 0.235 m/s |
| `Chest_Open` | einmal | 1.33 |  | Quaternius (`chest-open.glb`) |  |
| `Fixing_Kneeling` | Schleife | 6.46 |  | Quaternius (`fixing-kneeling.glb`) |  |
| `Consume` | einmal | 1.29 |  | Quaternius (`consume.glb`) |  |
| `Throw_Object` | einmal | 1.83 |  | Mesh2Motion (`throw-ball.glb`) |  |
| `Hammering` | Schleife | 0.96 |  | Mesh2Motion (`hammering.glb`) |  |
| `Rope_Pull` | Schleife | 1.33 |  | Mesh2Motion (`rope-pull.glb`) |  |
| `Shovel_Dig` | Schleife | 4.08 |  | Mesh2Motion (`shovel-dig.glb`) |  |
| `Greeting` | einmal | 4.92 |  | Mesh2Motion (`greeting.glb`) |  |
| `Head_Nod` | einmal | 0.79 |  | Mesh2Motion (`head-nod.glb`) |  |
| `Yes` | einmal | 2.46 |  | Quaternius (`yes.glb`) |  |
| `Reject` | einmal | 3.71 |  | Mesh2Motion (`reject.glb`) |  |
| `Confused` | Schleife | 2.83 |  | Mesh2Motion (`confused.glb`) |  |
| `Shivering` | einmal | 0.17 |  | Mesh2Motion (`shiver.glb`) |  |
| `Tired_Hunched` | einmal | 0.96 |  | Mesh2Motion (`tired-hunched.glb`) |  |
| `Clapping` | Schleife | 1.46 |  | Mesh2Motion (`clapping.glb`) |  |
| `Angry` | Schleife | 0.75 |  | Mesh2Motion (`angry.glb`) |  |
| `Victory_Fist_Pump` | einmal | 2.46 |  | Mesh2Motion (`victory-fist-pump.glb`) |  |
| `Help_One_Arm` | einmal | 2.65 |  | Mesh2Motion (mocopi) (`help-one-arm.glb`) |  |
| `Cheer_One_Arm` | einmal | 2.15 |  | Mesh2Motion (mocopi) (`cheer-one-arms.glb`) |  |
| `Salute` | einmal | 4.37 |  | Mesh2Motion (mocopi) (`salute.glb`) |  |

## `martin.json`

Je Animation ein Eintrag: `loop` (true = Schleife), `seconds`, `origin` (Q Quaternius, M Mesh2Motion von Hand,
C Mesh2Motion-Motion-Capture), `file` (Quelldatei in Mesh2Motion) und bei Gehschleifen `speed` (m/s).

## Lizenzen und Herkunft

- **Modell und Textur, Mundbilder:** selbst erzeugt mit den gb10-assets-Werkzeugen (Qwen-Image-Edit, Pixal3D, Blender), wie die
  übrigen Assets des Spiels.
- **Animationen:** Mesh2Motion (https://mesh2motion.org, github.com/Mesh2Motion), alle **CC0 1.0** (keine Nennung
  nötig). Herkunft je Animation in der Tabelle: Quaternius (Universal Animation Library, CC0), von Hand animiert
  im Projekt Mesh2Motion oder dort selbst mit mocopi aufgenommen. Übertragen auf Martin mit dem Retargeting-Code von
  Mesh2Motion (MIT). Einzelheiten: `sources/mesh2motion/README.md` in kyphi-3d.
- **Rig:** mit Rigify (Blender) erzeugt; im GLB steckt nur das Skelett, kein Code.
- **Nicht verwendet:** Mixamo (Animationen und Figuren dürfen im Projekt nicht verwendet werden).

## Offen

- Lippensynchronisation (zurzeit zufällige Mundformen beim Sprechen).
- Welche der Animationen das Spiel außer den oben benutzten braucht, entscheidet sich beim Spielen.
