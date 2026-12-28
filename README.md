# Kyphi

Ein Point-and-Click-Adventure. Der Restaurator Martin Kessler entdeckt im gesperrten Flügel eines Museums
Spuren nächtlicher Rituale und findet den verborgenen Zugang zu einem unterirdischen Tunnelsystem, das eine Sekte
gebaut hat. Das Spiel erscheint in Teilen; in Arbeit ist **Teil 1: Der Zugang**.

## Verzeichnisse

| Pfad | Inhalt | Im Repo |
|---|---|---|
| `concept/` | Story und Rätsel der gebauten Orte (`museum.md`, `antarctica.md`); Überblick und Ideen für die übrigen im Repo kyphi-assets (`concept/`) | ja |
| `assets/` | Fertige Assets: Szenen-Hintergründe mit Ebenen (`scenes/`), Videos (`videos/`, Ogg Theora), Inventar-Icons (`items/`), Verb-Icons (`ui/`), Himmel über der Insel (`outdoor/`), Katalog, Übersicht (`overview.html`); `characters/martin3d/` aus kyphi-3d; `rooms3d/`: Liste der 3D-Räume, ihre GLBs lädt `run.sh` | ja (GLBs der Räume: Release `room-data`) |
| `game/` | Spielcode (Godot 4.7, GDScript): `main.gd`, Oberfläche, Martin, Räume in `rooms/`, Basis der 3D-Räume in `room3d/` | ja |
| `tools/` | `fetch_rooms.gd` lädt und prüft die GLBs der 3D-Räume | ja |
| `tests/` | Automatischer Durchlauf der Handlung, Prüfläufe für 3D-Räume und Laufwege | ja |
| `../kyphi-assets` | Neben diesem Repo: Ideen für noch nicht gebaute Orte (`concept/`), Herkunft, Fixpunkte, Konzeptbilder, Skripte und Werkzeuge der Assets (Regeln in `assets.md`): eigenes privates Repo [kyphi-assets](https://github.com/StefanMenne/kyphi-assets) | nein, eigenes Repo |
| `../kyphi-3d` | Neben diesem Repo: Martin in 3D (Modell, Rig, Animationen): eigenes privates Repo [kyphi-3d](https://github.com/StefanMenne/kyphi-3d) | nein, eigenes Repo |

## Spielen

Das Spiel läuft mit [Godot 4.7](https://godotengine.org/download):

```
./run.sh                            # Spiel starten (lädt vorher fehlende 3D-Räume, importiert neue Assets)
godot --path .                      # Spiel starten, ohne Import
godot --path . -e                   # im Editor öffnen
godot --headless --path . res://tests/walkthrough.tscn   # ganze Handlung automatisch durchspielen (PART=area_52: nur Area 52)
godot --path . res://tests/click_areas.tscn              # 3D-Räume: anklickbar ist genau, was man sieht (PART=1/3 usw. für gleichzeitige Läufe)
godot --path . res://tests/room3d_check.tscn             # 3D-Räume prüfen (Klickflächen, Gesten, Türen)
godot --headless --fixed-fps 30 --path . res://tests/room3d_mouse.tscn   # Mausbedienung der 3D-Räume
godot --headless --path . res://tests/save_slots.tscn    # Speichern und Laden
```

Steuerung: Linksklick auf den Boden geht dorthin, Doppelklick zügig (auch auf Objekte: danach Aktion wählen). Linksklick auf ein Objekt, eine Person oder einen Gegenstand im
Inventar öffnet ein kleines Aktionsmenü (Ansehen, Benutzen, Nehmen, Sprechen), bei Türen geht Martin direkt hindurch (Doppelklick: ohne Laufen sofort); Rechtsklick sieht direkt
an. „Benutzen“ im Inventar nimmt den Gegenstand in die Hand, ein Klick auf etwas anderes wendet ihn darauf an
oder kombiniert; Rechtsklick legt ihn zurück. Esc öffnet das Menü
mit „Spiel speichern“ und „Spiel laden“ (sechs Plätze). Außerdem wird bei jedem Raumwechsel automatisch gespeichert;
diesen Stand nimmt „Fortsetzen“ im Titelmenü.

In 3D-Räumen folgt die Kamera Martin; Pfeiltasten oder Ziehen mit der mittleren Maustaste drehen sie um ihn, das
Mausrad ändert den Abstand. Im Luftschacht sieht man mit Martins Augen; dort drehen dieselben Tasten den Blick.

Cheatmenü (nur in Debug-Builds): **F10** öffnet ein Menü, das an bestimmte Stellen der Handlung springt, z. B. die
Geheimtür im Altarraum öffnen (weiter mit Liftfahrt und Bahnhof), und gibt alle Gegenstände für die Antarktis.

Martin ist eine 3D-Figur: in gemalten Räumen `game/player3d.gd`, in 3D-Räumen `game/room3d/martin3d.gd`. Modell,
Skelett und Animationen kommen aus dem Repo [kyphi-3d](https://github.com/StefanMenne/kyphi-3d) und liegen mit einer
Übergabe-Info (`README.md`: Animationen, Lizenzen) in `assets/characters/martin3d/`; dort nicht von Hand ändern, sondern
in kyphi-3d neu bauen und mit `./export.sh <pfad zu kyphi>` übergeben. Testbilder in sechs Räumen:
`godot --path . res://tests/player3d_shots.tscn`. Pjotr, Frau Ackermann, der Koch, der Gast der Kantine, Kowalke, Siebert, Brenner, Mirko, der Posten von Area 52 und Feddersen
(`assets/characters/pjotr3d/`, `ackermann3d/`, `cook3d/`, `guest3d/`, `kowalke3d/`, `siebert3d/`, `brenner3d/`, `mirko3d/`, `guard3d/`, `feddersen3d/`) kommen aus demselben Repo. Draußen in der Antarktis trägt Martin den Kälteanzug
(`suit.glb`, `Room.suit`, nur in 3D-Räumen). Noch offen: Licht je gemaltem Raum, Lippensynchronisation (der Mund bewegt sich beim Sprechen zufällig).

Entwicklermodus (nur in Debug-Builds, also beim Start aus dem Projekt; nur gemalte Räume): **F9** blendet Lauffläche, Tiefe,
Eingänge, Hotspot-Bereiche, Laufpunkte und verschiebbare Sprites (Leiter) des Raums ein und eine Martin-Silhouette in der Größe an der
Mausposition. Alles lässt sich mit der Maus ziehen; **Strg+S** schreibt die Geometrie nach
`game/rooms/<raum>.json`, **Strg+R** lädt sie neu. Die Hilfe steht oben im Bild.

## 3D-Räume

Die Räume werden nach und nach von gemalten Bildern auf 3D umgestellt; bis dahin laufen beide Arten gemischt
(bisher in 3D: das ganze Museum samt Lobby, Depot und Martins Wohnung, das Zugabteil, die ganze Antarktis und
die ganze Innenerde, die ganze ABC GmbH und von Area 52 Bahnhof, Klippenweg, Vogelwarte und Purpurbucht; noch gemalt: übriges Area 52). Das ganze Spiel läuft mit OpenGL (`gl_compatibility`), weil 3D-Räume damit auf einfacher
Grafik viel schneller sind.

- **Code:** Ein 3D-Raum erweitert `Room3D` (`game/room3d/room3d.gd`), die Spiellogik bleibt wie bei gemalten Räumen.
  Lauffläche, Eingänge und Licht für Martin stehen im Raumskript in Metern, eine `.json` gibt es nicht. Martin geht um
  die Ecken der Lauffläche herum; Treppen beschreiben `ground()`, `ground_step()` und `steps()`
  (`FootIK` setzt die Füße auf die Stufen), Bereiche mit Blick nach oben `camera.lifts`, große Körper für die Kamera `camera.solids`,
  Säulen dagegen `clear_from_inside` (die Kamera bleibt stehen, Martin ist kurz verdeckt).
  Polierter Boden: `mirror_in_floor()`. Licht im Raum ausschalten: `set_dark()`, zeigt das zweite Einbrennen aus `dark()` im Bauskript (Depot). Personen: `add_npc3d()` (`Npc3D`: eigenes Modell an Martins Skelett, Bewegungen aus
  `martin.glb`; bisher Pjotr, Frau Ackermann, der Koch, der Gast der Kantine, Kowalke, Siebert, Brenner, Mirko, der Posten und Feddersen; `talk_hold`: Armhaltung beim Reden, `set_sitting()`, `set_resting()` am Boden, `walk()`). Nahansicht, in der Klicks und Gegenstände wie sonst auf Hotspots wirken: `Room3D.enter_close_up()` (Hollmanns Kiste im Depot, `hollmann_box.gd`; Liftluke der Hydroponik, Schleifring im Maschinenraum, Wartungsklappe in der Kammer); eigene Bedienung dagegen in `HeatingCloseUp` im Kontrollraum der Antarktis. Raum ohne Martin: `show_player = false` und ein eigener Blickpunkt (`train_cabin.gd`).
- **Klickflächen:** `RoomPicker` vergleicht den Sehstrahl mit den gezeichneten Netzen, eigene Klickflächen gibt es nicht. Alles
  Sichtbare verdeckt, was dahinter liegt; Glas lässt durch (geringe Deckkraft oder Kennzeichen `glass` am Knoten). Gehört ein
  weiteres Teil zum Hotspot: `add_parts()`. Offene Regale, Spinde und Gitter, deren Lücken mitzählen: `add_niche()`. Kleine Dinge und
  schmale Lücken gelten auch 10 Bildpunkte daneben. Figuren: ein Quader je Knochen (`FigureShape`).
- **Modell:** `assets/rooms3d/<raum>.glb`, Licht und Material sind in die Texturen eingebrannt. Gebaut wird es im Repo
  kyphi-assets (`rooms3d/`).
- **Ablage:** Die GLBs sind Bauergebnisse und liegen nicht in Git, sondern im Release
  [`room-data`](https://github.com/StefanMenne/kyphi/releases/tag/room-data). `assets/rooms3d/rooms.json` nennt je Raum
  Datei und Prüfsumme; `run.sh`/`run.bat` laden, was fehlt. Die `.import`-Dateien (Importeinstellungen) sind in Git.
- **Laden:** Ein Raum braucht rund 2 s, weil Godot seine Texturen umwandelt. Deshalb lädt `RoomPreloader` die 3D-Räume
  unter den Nachbarn (`entries`) im Hintergrund, sobald Martin einen Raum betritt, und gibt entfernte wieder frei.

**Versionen:** Jeder Raum zählt für sich (`workshop-v1.glb`, `workshop-v2.glb`, …). Dateien im Release werden nie
ersetzt oder gelöscht, deshalb passt zu jedem Commit seine Raumliste. Erst das GLB hochladen, dann die Liste committen.
Der Tag `room-data` sagt nichts über den Code aus. Versionen des Spiels bekommen Tags `v0.1.0`, `v0.2.0`, …; vor dem
Bauen prüfen: `godot --headless --path . --script res://tools/fetch_rooms.gd -- --check`.

**Einen Raum umstellen** (Vorbild: `game/rooms/workshop.gd`):

1. Modell in kyphi-assets bauen und mit `room.py install` hierher kopieren (Ablauf: `rooms3d/README.md` dort). In der neuen
   `.glb.import` `gltf/embedded_image_handling=2` und `import_script/path="res://tools/room_import.gd"` setzen (Dreiecke für die Klicks).
2. Raumskript auf `extends Room3D` umstellen: in `build()` Lauffläche, `camera_box`, `doors`, `entries` und Licht für
   Martin setzen, in `refresh()` Gegenstände mit `show_thing()` zeigen oder verbergen. `game/rooms/<raum>.json` löschen.
3. Tests laufen lassen: `walkthrough`, `click_areas` (mit `VERBOSE=1` auch vergessene Teile), `room3d_check`, `room3d_mouse`; im Spiel ansehen und abnehmen lassen.
4. Veröffentlichen (`room.py publish`), `rooms.json` committen, gemalte Bilder samt Einträgen in `assets/catalog.json`
   und `assets/overview.html` löschen.

**Noch zu entscheiden oder offen:**

- Videos, die nahtlos an einen gemalten Raum anschließen, neu erzeugen, sobald der Raum in 3D ist.
- `Room3D` kann nur eine Bodenhöhe je Punkt (`ground()`), also keine Brücken und Balkone. Stockwerke deshalb als Terrassen
  bauen, jede hinter der darunter (`inner_earth_station.gd`).
- `run.bat` ist mit den 3D-Räumen noch nicht unter Windows getestet.
- Ganz am Ende, wenn alle gemalten Räume weg sind: Git-Historie einmal neu schreiben, damit das Repo klein wird.

## Sprache

Das Spiel ist deutsch: Texte, Dialoge und Sprachausgabe. Verzeichnisse, Dateinamen und Code sind englisch.

## Asset-Erzeugung

Alle Bilder, Stimmen, Videos und 3D-Modelle werden mit [gb10-assets](https://github.com/StefanMenne/gb10-assets)
erzeugt: einer selbst gehosteten Pipeline auf einem NVIDIA-GB10-System, angesteuert über die Kommandozeile
(`gb10-assets`) oder das Claude-Code-Plugin. Es laufen ausschließlich lokal installierte Modelle mit freien
Lizenzen; keine Cloud-Dienste und keine Modelle, deren Lizenz die Nutzung der Ergebnisse einschränkt.

### Verwendete Werkzeuge und Lizenzen

Stand: gb10-assets 1.3.1 (13.11.2026)

| Tool | Modell | Wofür | Lizenz |
|---|---|---|---|
| `qwen-image` | [Qwen-Image-2512](https://huggingface.co/Qwen/Qwen-Image-2512) (Alibaba), 4-Schritt-Lightning-Fassung | Bilder aus Text (`generate_image`), auch lesbare Schrift | Apache-2.0 |
| `qwen-image-edit` | [Qwen-Image-Edit-2511](https://huggingface.co/Qwen/Qwen-Image-Edit-2511) (Alibaba) mit [Lightning-LoRA](https://huggingface.co/lightx2v/Qwen-Image-Edit-2511-Lightning) | Bilder bearbeiten und kombinieren | Apache-2.0 |
| `birefnet` | [BiRefNet-matting](https://huggingface.co/ZhengPeng7/BiRefNet-matting), ausgeführt von ComfyUI | Freistellen (Maske mit weichem Alpha), z. B. für Martins Sprites | MIT; ComfyUI: GPL-3.0 |
| `qwen-tts` | [Qwen3-TTS 1.7B VoiceDesign](https://huggingface.co/Qwen/Qwen3-TTS-12Hz-1.7B-VoiceDesign) und [Base](https://huggingface.co/Qwen/Qwen3-TTS-12Hz-1.7B-Base) (Alibaba) | Stimmen entwerfen, Sprachausgabe | Apache-2.0 |
| `ltx-video` | [LTX-2.5](https://huggingface.co/Lightricks/LTX-2.5) 22B (Lightricks) | Videos mit Ton | [LTX-2.x Community License](https://github.com/Lightricks/LTX-2/blob/main/LICENSE-2_x) |
| `pixal3d` | [Pixal3D](https://huggingface.co/Comfy-Org/Pixal3D) auf TRELLIS.2, ausgeführt von ComfyUI | 3D-Modelle (GLB) aus einem Bild | MIT; Bildencoder DINOv3: [DINOv3 License](https://huggingface.co/facebook/dinov3-vitl16-pretrain-lvd1689m); ComfyUI: GPL-3.0 |
| `blender` | [Blender](https://www.blender.org) 5.2 (bpy) | Riggen, Animieren, Rendern, Texturkorrekturen | GPL-3.0 |

Hinweise zu den Lizenzen, die nicht Apache-2.0 oder MIT sind:

- **LTX-2.x Community License:** keine Open-Source-Lizenz, aber kostenlos und auch kommerziell nutzbar für
  Personen und Unternehmen mit weniger als 10 Mio. US-Dollar Jahresumsatz. Die Lizenz wurde auf Hugging Face
  akzeptiert. Wird diese Grenze je überschritten, sind Videos aus `ltx-video` neu zu bewerten.
- **DINOv3 License (Meta):** gilt für den Bildencoder, den Pixal3D intern nutzt. Sie regelt die Nutzung des
  Modells; die erzeugten 3D-Modelle sind davon nicht eingeschränkt.
- **GPL-3.0 (Blender, ComfyUI):** betrifft nur die Programme selbst. Mit ihnen erzeugte oder bearbeitete Dateien
  (Modelle, Renderings) fallen nicht unter die GPL.

### Herkunft der Assets festhalten

Damit sich für jedes Asset belegen lässt, wie es entstanden ist, wird beim Übernehmen ins Spiel festgehalten:
Tool, Prompt, Seed, Referenzbilder und Datum. gb10-assets liefert diese Angaben pro Job (Job-ID, Parameter).
Fremdmaterial (Fotos, Fonts, Musik, Geräusche aus anderen Quellen) kommt nur mit dokumentierter Lizenz ins Spiel.

Für die Assets in `assets/` stehen diese Angaben im Repo kyphi-assets in `provenance.json` (rekonstruierbare Kette
von Erzeugungsschritten, Schema in `assets.md`), für den Altbestand in `provenance_old.json`; Martin in 3D: Repo
kyphi-3d, Übergabe-Info `assets/characters/martin3d/README.md`.

Bilder entstehen in der Regel in zwei Schritten: ein Entwurf mit `generate_image` (Qwen-Image-2512), danach
Bearbeitung und Angleichung mit `edit_image` (`qwen-image-edit`). Der Altbestand (Figuren Ackermann, Hollmann;
Schauplätze Altarraum, Werkstatt, Wohnung; viele Inventar-Icons) entstand mit `flux2-klein`
(FLUX.2 \[klein\] 4B, Apache-2.0); das Modell ist seit gb10-assets 1.3 nicht mehr auf dem Server, diese
Entwürfe lassen sich also nicht neu erzeugen und werden bei Bedarf mit Qwen-Image neu aufgebaut.

### Urheberrecht an KI-Ergebnissen

Rein KI-generierte Inhalte sind nach deutschem und EU-Recht in der Regel nicht urheberrechtlich geschützt, weil
die menschliche schöpferische Leistung fehlt. Für das Spiel heißt das: Die Nutzung ist frei, Dritte könnten
einzelne unbearbeitete Assets aber ebenfalls verwenden. Schutz entsteht durch eigene Gestaltung: Auswahl,
Bearbeitung, Zusammenstellung im Spiel, Story und Code. Prompts nennen keine geschützten Figuren, Marken oder
lebenden Künstler und Personen, und Stimmen werden entworfen (`design_voice`) statt von fremden Aufnahmen geklont.

Dieser Abschnitt ist eine Dokumentation der Vorgehensweise, keine Rechtsberatung.
