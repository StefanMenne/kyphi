# Kyphi

Ein klassisches **2D-Point-and-Click-Adventure**. Der Spieler steuert den Restaurator Martin Kessler, untersucht
Schauplätze, sammelt Gegenstände, kombiniert sie und führt Gespräche. 

## Story und Entwicklungsstand

Das Spiel besteht aus 5 Arealen (Änderungen möglich), verbunden durch einen Hochgeschwindigkeitszug:

- **Museum** (Teil 1, „Der Zugang“): fertig und spielbar; Änderungen sind möglich, um andere Orte anzubinden.
- **Antarktis:** weitgehend fertig, aber mit offenen Fäden, z. B. Gegenständen, die noch nicht platziert sind.
- **ABC GmbH:** fertig und spielbar.
- **Innenerde:** fertig und spielbar.
- **Area 52:** fertig und spielbar bis zur purpurnen Karte; enthält einen abgegrenzten Bereich, der nur mit der purpurnen
  Karte betreten werden kann (Teil 3, Konzept fertig, noch nicht gebaut).

Das Areal Museum bildet den ersten Teil. Am Ende von Teil 1 hat der Spieler den verborgenen Zugang zu einem unterirdischen Tunnelsystem gefunden. Eine mächtige **Sekte** hat es gebaut und nutzt es im Verborgenen. Alle Areale sind dann zugänglich bis auf den unterirdischen
Teil von Area 52, der den dritten abschließenden Teil bildet.
Die Geschichte darf lustig sein, soll aber vor allem spannend bleiben und überraschende Wendungen bieten.
Harte Grenzen zwischen den Teilen gibt es nicht. Das Museum bleibt jederzeit betretbar.

Alles Weitere zur Geschichte und zu den Rätseln steht in den Konzeptdateien, eine je Ort. Einen etwas genaueren 
Überblick und Ideen für den Fortgang der Story befindet sich im Repo kyphi-assets in `concept/story.md`. 
Gebaute Orte und fertige Konzepte liegen im Spiel-Repo (`concept/museum.md`, `concept/antarctica.md`,
`concept/abc_gmbh.md`, `concept/inner_earth.md`, `concept/area_52.md`, `concept/part_3.md`); Entwürfe und Ideen
entstehen in kyphi-assets unter `concept/`. Bei Bedarf lesen und anpassen, sobald sich der Spielablauf ändert. Ist ein Konzept
fertig, wandert seine Datei nach `concept/`.

## Martin Kessler (Spielfigur)

Martin ist Restaurator, Mitte 30, gründlich und trocken-ironisch. Seit drei Wochen restauriert er einen altägyptischen Opferaltar im für die Öffentlichkeit gesperrten Flügel des Museums.

## Technische Regeln

### Bildformat

- **Referenzauflösung: 1344×864.** Davon sind **1344×768 das Spielbild**, darunter liegt die Inventarleiste mit
  96 px. Auf anderen Bildschirmen skaliert Godot das Ganze mit gleichem Seitenverhältnis und füllt den Rest mit
  Schwarz (`stretch/mode=canvas_items`, `aspect=keep`).
- **Videos (Zwischensequenzen) sind 1344×768** und laufen im Spielbild. Zeigt ein Video einen Raum, sind seine
  Schlüsselbilder genau der Ausschnitt, den der Spieler in diesem Moment sieht, damit Raum und Video nahtlos
  ineinander übergehen.
- **Vollbild-Ansichten** (Nahansichten, Tafeln, Fernrohr) sind 1344×768.
- Abweichende Größen nur für Teilbilder, die in eine Szene eingesetzt werden (Sprites, Edit-Ausschnitte), und für
  Icons (Gegenstände 512×512, im Inventar 128×128; Verben 96×96).

### 3D-Räume

- Alle Schauplätze sind 3D-Räume (`Room3D`, siehe `README.md`). Zielstil ist die
  Werkstatt: realistisch, passend zu Martin, detailliert, aber nicht überfrachtet; Licht auf Martin weich von vorn.
- Neue Räume auf einfacher Intel-Grafik messen (`tests/room3d_check.tscn` gibt Bilder/s aus).

### Sonstiges

- Das Spiel ist deutsch (Texte, Dialoge, Sprachausgabe); Verzeichnisse, Dateinamen und Code sind englisch.
- Figuren sprechen in ganzen, natürlich klingenden Sätzen. Telegrammstil nur, wenn er im Konzept der Figur ausdrücklich
  steht oder die Situation ihn verlangt (Ausrufe, Gefahr).
- Gespräche mit Auswahl: Nach jeder Antwort kommt die Auswahl wieder, auch gleich nach der Begrüßung. Ein Gespräch endet nur,
  wenn der Spieler sich verabschiedet (letzte Auswahl, Martin spricht sie) oder die Figur sichtbar etwas anderes tut.
- Jede Konzeptdatei beginnt in Zeile 1 mit einer Überschrift `# Kyphi – <Ort>`; Dokumente, die keinen Ort
  beschreiben, entsprechend `# Kyphi – <Thema>` (`story.md`, `part_3.md`).
- `AGENTS.md` ist die einzige Instruktionsdatei, `CLAUDE.md` nur ein Symlink darauf — Inhalte immer hier editieren.
  Auf Windows-Checkouts braucht der Symlink `core.symlinks=true`; sonst liegt dort eine Textdatei mit dem
  Inhalt `AGENTS.md`.

## Assets (Sprites, Animationen usw.)

- Fertige Assets, die das Spiel tatsächlich verwendet, liegen in `assets/` (dazu `assets/catalog.json`). Sonst
  enthält dieses Repo nichts zur Erzeugung.
- Erzeugt werden sie in eigenen Repos, die neben diesem liegen und nur in eine Richtung übergeben (sie schreiben nach
  `assets/`; dieses Repo verweist nicht auf sie):
  - `kyphi-assets` (`git@github.com:StefanMenne/kyphi-assets.git`, privat, z. B. `~/dev/kyphi-assets`): alle
    Bilder, Videos, Stimmen und 2D-Figuren, ihre Herkunft (`provenance.json`, Altbestand `provenance_old.json`),
    Fixpunkte, Skripte, Werkzeuge (`run.sh anim`) und die Konzepte noch nicht gebauter Orte. Regeln dort in
    `AGENTS.md` und `assets.md`.
  - `kyphi-3d` (`git@github.com:StefanMenne/kyphi-3d.git`, privat): Martin in 3D. Übergabe nach
    `assets/characters/martin3d/` mit `export.sh`, dort mit einer Übergabe-Info `README.md` (Animationen, Lizenzen).
- 3D-Räume (`assets/rooms3d/`) entstehen in kyphi-assets unter `rooms3d/`. Ihre GLBs werden **nicht** committet, sondern
  liegen im Release `room-data`; hier steht nur `rooms.json`. Ablauf und Regeln für Versionen: `README.md`, „3D-Räume“.
- Ein neues Asset braucht deshalb meist zwei Commits: das Asset hier, Herkunft und Quellen im Asset-Repo.
- Dateien in `assets/` nicht von Hand ändern, sondern im Asset-Repo neu erzeugen.
