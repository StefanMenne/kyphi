# Kyphi – Innenerde

## Hintergrund

Eine riesige Halle mit den rotierenden Scheiben der Sekte, tief unter der Erde, gespeist mit Unmengen an Strom aus
der Antarktis. Die Scheiben bilden ein Gyroskop und können die Erdrotation abbremsen. Die Sekte will den Tag
verlängern und so die Menschheit auslöschen.

## Rolle im Spiel

Martin macht hier aus seiner grauen Karte eine schwarze. Dafür braucht er drei Dinge:

| Was | Woher | Rätsel |
|---|---|---|
| Bindemittel (Walnussöl) | Küche | am Koch vorbei über den Essenslift hinausschmuggeln |
| Pigment (Kohlestaub) | Maschinenraum, Kohlebürsten | Weg durch den Luftschacht, an der Küche vorbei nur bei Dunst |
| Gewicht der schwarzen Karte | Essenslift, eingebaute Waage | Lift blockieren, Kantinengast bestellen lassen, im Vorbeifahren ablesen |

Die umgearbeitete Karte hat weiter den grauen Chip. Sie besteht nur dort, wo jemand hinsieht (und beim Koch die
Waage), nicht an Kartenlesern.

**Belohnung:** Das bessere Menü der schwarzen Karte enthält eine **Thermoskanne mit Tee** (Antarktis, Fernrohr).
Das **Salz** (Antarktis, falsche Fährte; ABC GmbH, Tonversuch) steht auf den Tischen der Kantine.

## Lage der Räume

Kantine, Hydroponik und Küche liegen als **Versorgungsblock** übereinander hinter der Rückwand des Bahnhofs. Der
Maschinenraum schließt auf Bahnsteigebene rechts an die Küche an, dahinter liegt die Scheibenhalle. Schnitt durch
den Block (links der Bahnhof):

```
 Bahnhof          Versorgungsblock                           Maschinenraum
               ┌──────────────────────────────┐
 Terr. 2 ─Tür─▶│ Kantine      [Automat]       │
 Gitter ▒══════╪═════════════════╤═══════╗    │   oberer Lauf, unter der Decke der Hydroponik
               │               Klappe    ║    │
 Terr. 1 ─Tür─▶│ Hydroponik   [Luke]     ║    │   Steigschacht in der hinteren rechten Ecke
               ├─────────────────────────╫────┴──────────────┬──────────────────────┐
               │                         ╚═▒▒▒ Haube ▒▒▒═════╪════▒ Endgitter       │
 Bahnsteig─Tür▶│ Küche        [Luke]         Herd, Koch      │       Werkbank       │
               └─────────────────────────────────────────────┴──────────────────────┘
                              ▲ Liftschacht                    unterer Lauf, unter der Decke der Küche
```

Der Schnitt zeigt die Höhen und die Reihenfolge am Schacht. Auch der Maschinenraum hat seine Tür zum Bahnhof, sie
ist im Schnitt nicht eingezeichnet.

Feste Regeln, damit die Bilder zueinander passen:

- **Tür zum Bahnhof:** in allen vier Räumen in der **linken Seitenwand**.
- **Essenslift:** in Kantine, Hydroponik und Küche an derselben Stelle, **links an der Rückwand** nahe der Tür.
  Breitere Räume wachsen nur nach rechts.
- **Luftschacht:** überall derselbe **blassgelbe Blechkanal** (im Bergbau sind Lutten gelb), in den Räumen offen
  unter der Decke verlegt. So sieht der Spieler in jedem Raum, wo der Schacht verläuft.
- **Türleuchten:** über jeder Tür am Bahnhof eine kleine runde Leuchte, grün oder rot (Wetteralarm).

## Räume

| Raum | Code | Größe | Bildschirme | Martin (Rückwand / vorn) |
|---|---|---|---|---|
| Bahnhof | `inner_earth_station` | 3D | – | – |
| Kantine | `inner_earth_canteen` | 3D | – | – |
| Hydroponik (mit Nahansicht der Liftluke) | `inner_earth_hydroponics` | 3D | – | – |
| Küche | `inner_earth_kitchen` | 3D | – | – |
| Maschinenraum (mit Nahansicht des Schleifrings) | `inner_earth_machine_room` | 3D | – | – |
| Luftschacht | `inner_earth_air_shaft` | 3D | aus Martins Sicht | nicht zu sehen |
| Scheibenhalle (mit Nahansicht der Zeitkammer) | `inner_earth_disc_hall` | 3D | – | – |

### Bahnhof

Hohe Halle im Fels, in 3D (`rooms3d/inner_earth_station/` in kyphi-assets). Hier kommt der Zug an. Der Versorgungsblock
ist gebaut wie der Terrassentempel der Hatschepsut: drei Ebenen aus dunklem Stein, jede 2,89 m hoch und 4,4 m weiter hinten
als die darunter. So ist von unten zu sehen, dass Küche, Hydroponik und Kantine übereinanderliegen, und jeder Punkt im
Grundriss hat nur eine Bodenhöhe.

- **Links:** die Vakuumröhre aus Ringsegmenten, davor die Schleuse mit dem Zug wie in „Museum Bahn“.
- **Hinten:** drei gleiche Stahltüren in ägyptischen Portalen genau übereinander: **Küche** (Bahnsteig), **Hydroponik**
  (erste Terrasse, außen keine Klinke), **Kantine** (zweite Terrasse).
- **Treppe:** links der Terrassen, gerade, mit einem Absatz auf Höhe der ersten Terrasse.
- **Zweite Tür oben:** auf der zweiten Terrasse rechts, wie die anderen mit grüner Leuchte. Sie ist verschlossen
  („Abgeschlossen.“) und vorerst ohne Funktion; Platz für später.
- **Luftschachtgitter:** auf der zweiten Terrasse rechts neben der Kantinentür, in Bodenhöhe, mit gelbem Rahmen. Es lässt
  sich ohne Hilfsmittel öffnen (zwei Flügelmuttern).
- **Rechts:** Tür zum Maschinenraum mit Hochspannungszeichen, Steuerkasten, Wetterschleuse (siehe unten).
- **Vorn** (hinter dem Betrachter): eine Scheintür wie in einem Grab, nur Schmuck.

### Wetterschleuse

Zwei große **Rolltore** hintereinander in der rechten Wand des Bahnhofs, dazwischen eine Schleusenkammer, so tief wie
ein Transportwagen. Tor 1 liegt am Bahnhof, Tor 2 an der Anlage. Beide Tore rollen sich nach oben in einen Kasten
über der Öffnung auf.
Eines muss immer geschlossen sein, sonst entsteht ein **Wetterkurzschluss** (so heißt das im Bergbau wirklich): Die
Luft nimmt den kurzen Weg durch die offenen Tore und zieht nicht mehr durch die Räume ab.

Der Bahnhof steht unter leichtem Überdruck, die Anlage unter Unterdruck. Dieser Druckunterschied zieht die Luft
vom Bahnhof durch die Räume und den Luftschacht in den Maschinenraum und von dort in die Anlage. Stehen beide Tore
offen, bricht er zusammen.

- **Steuerkasten** links neben Tor 1: Taster „Tor 1“ und „Tor 2“, je eine Meldeleuchte „geschlossen“.
- **Endlage unten:** Die alte Steuerung hat unten keinen Endschalter. Sie hält ein Tor für geschlossen, sobald
  sein Antrieb beim Herunterfahren auf Widerstand stößt (Kraftabschaltung). Normalerweise ist das der Boden.
- **Manipulation:** Tor 1 öffnen (erlaubt, Tor 2 ist zu). Die **Malerleiter** (Teil 1) aufgeklappt in die
  Toröffnung stellen und Taster „Tor 1“ drücken: Das Tor fährt herunter, setzt auf der Leiter auf und bleibt
  stehen. Die Leuchte „Tor 1 geschlossen“ geht an, obwohl unter dem Tor ein mannshoher Spalt bleibt. Taster
  „Tor 2“: Das zweite Tor fährt auf. Martin: *„Die Leiter hält mehr aus als die Steuerung denkt.“*
- **Folge 1:** Der Abzug in der Küche zieht nicht mehr, der Dunst sammelt sich.
- **Folge 2:** Die Türsteuerung misst den Druckunterschied selbst und löst **Wetteralarm** aus: Alle Türleuchten
  werden rot, alle Türen am Bahnhof sind gesperrt, auch von innen. Es bleibt nur der Luftschacht, der keine Tür
  braucht. So ist die Schleuse immer nur kurz ganz offen, der Spieler öffnet sie nicht wahllos, und es gibt keine
  Abkürzungen (z. B. das Öl im Dunst einfach zur Küchentür hinaustragen).
- **Rückgängig:** Taster „Tor 2“: Tor 2 schließt. Dann zieht der Dunst ab, die Leuchten werden grün, und die
  Türen gehen wieder. Taster „Tor 1“: Tor 1 fährt hoch, Martin nimmt die Leiter wieder mit und schließt das Tor.
  Solange die Leiter unter Tor 1 steht, hat Martin sie nicht im Inventar.

### Kantine

Dunkler Saal wie ein Grab bei Nacht: Schieferwände mit einem Fries feiernder Ägypter, bemalte Papyrussäulen, blaue
Sternendecke, warme Strahler.

- Tür zur oberen Terrasse in der Rückwand, darüber die Uhr.
- **Essensautomat:** kein Verkaufsautomat mit Fächern, sondern eine **Ausgabe aus Edelstahl** in der linken Wand. Sie ist
  die oberste Station des Essenslifts: dieselbe **Liftluke** mit Glasfenster wie in Hydroponik und Küche, aber **ohne
  Knöpfe**, darunter eine Ablage, davor eine Säule mit Kartenschlitz und der defekten Menüanzeige (dunkel, Sprung im
  Glas). Die Luke öffnet nur der Automat; von Hand geht sie nicht auf.
- Direkt neben der Säule ein kleiner Tisch: Hier sitzt der **Gast mit schwarzer Karte** und wartet.
- Rechts und vorn links lange Tische mit Salzstreuern.

### Hydroponik

Tempelgarten aus hellem Sandstein, die Wände ein gemaltes Papyrusdickicht. In der Mitte ein flaches Wasserbecken, auf dem
Salat auf Schilfflößen schwimmt, darüber eine Lichtdecke statt Himmel (eine Platte ist ausgefallen). Martin geht hinten um
das Becken herum. Tür und Lift liegen wie in der Küche darunter. Von links nach rechts:

- Tür zum Bahnhof (linke Wand) mit Drehknauf innen. Sie ist verschlossen, lässt sich aber **von innen
  entriegeln**. Beim ersten Mal kommt Martin von oben durch den Luftschacht, danach durch die Tür.
- **Liftluke** mit Glasfenster links an der Rückwand, daneben die drei Lift-Knöpfe. Hier stört niemand: Das ist
  Martins Platz, um den Lift zu bedienen und Dinge in der Kabine zu wiegen (Nahansicht).
- **Pikiertisch** in der Mitte der Rückwand: Hier mischt Martin die Farbe, streicht die Karte und lässt sie unter
  der Pflanzenlampe trocknen (Licht und Wärme lassen Öl wirklich schneller trocknen).
- Pflanzregale mit rosaviolettem Licht an Rückwand und rechter Wand, dazu zwei weiß leuchtende Pflanzentürme. Gebaut für
  Hunderte, geerntet hat hier länger keiner.
- **Luftschacht:** Der gelbe Kanal kommt oben aus der linken Wand, läuft unter der Decke die Rückwand entlang und
  führt in der hinteren rechten Ecke senkrecht durch den Boden. An seiner Unterseite hängt eine Gitterklappe
  offen herab, direkt über dem ersten Pflanzregal. Dessen Seitenteil hat Sprossen: Martin klettert darüber hinab
  und wieder hinauf.

### Küche

In 3D (`rooms3d/inner_earth_kitchen/` in kyphi-assets), heller Alabaster und Edelstahl. Der Kühlschrank verdeckt die
Liftluke links vom Herd rechts aus. Von links nach rechts:

- Tür zum Bahnhof (linke Wand).
- **Liftluke** links an der Rückwand, daneben dieselben drei Lift-Knöpfe wie in der Hydroponik, darüber die
  Anzeige „Nicht betriebsbereit“. Von hier lässt sich das Öl nicht wegschicken: Ist irgendwo eine andere Luke
  offen, öffnet Martin die Küchenluke zwar ohne Warnton, aber die Knöpfe tun nichts. Sind alle anderen Luken
  zu, ertönt beim Öffnen das Warnsignal, der Koch wird aufmerksam, und Martin kommt nicht weiter.
- **Kühlschrank**, raumhoch, rechts neben der Luke. Er ragt weit in den Raum und **verdeckt die Luke vom Herd aus**
  wirklich: Der Koch merkt dort nichts, solange kein Warnsignal ertönt. Die Tür in der linken Wand sieht er.
- **Tafel** mit dem, was gerade gekocht wird.
- Arbeitsfläche, darüber ein Bord mit mehreren **Ölflaschen**. Nur trocknende Öle binden Farbe: Martin braucht das
  **Walnussöl**, Olivenöl trocknet nie. Leinöl steht nicht dabei. Er kann die Flasche nehmen, aber der Koch
  lässt ihn damit nicht aus der Küche. Die Regel des Kochs: „Hier drin kannst du dran riechen, so viel du willst.
  Raus geht nichts.“ Einmal hinausgeschmuggeltes Öl bemerkt er nicht mehr (sonst wäre es verloren).
- **Herd** mit Abzugshaube, davor der **Koch**. Der gelbe Kanal kommt links von der Haube aus der Decke (der
  Steigschacht aus der Hydroponik), läuft unter der Decke nach rechts in die Haube und weiter durch die rechte
  Wand zum Maschinenraum. Über dem Herd ist der Boden des Kanals ein offener Gitterrost.
- Zeigt der Lift „Nicht betriebsbereit“, schimpft der Koch („Das Ding spinnt, sobald irgendwo eine Klappe
  offen ist“). So lernt der Spieler die Liftregel.
- **Weitere Hinweise im Gespräch mit dem Koch**, ohne die Lösung zu nennen:
  - Dunst: „Wenn die am Bahnhof die Schleuse verstellen, zieht die Haube nicht. Dann sehe ich meine eigenen Töpfe
    nicht.“
  - Gewicht: „Ich schaue mir jede Karte an. Und die Waage schaut mit.“
  - Haupthandlung (Tageslänge in der Zeitkammer): „Schichtende ist Mitternacht. Und Mitternacht kommt jeden Tag ein
    bisschen später.“
- **Kein Dunst im Raum:** Im Wetteralarm sind alle Türen gesperrt, Martin sieht die Küche dann nie. Der Dunst ist nur
  im Luftschacht über dem Haubenrost zu sehen.
- **Stimmung:** Stil der Anlage, altägyptisch und High Tech, gebaut für Hunderte. Ein einziger Koch kocht für einen
  einzigen Gast.

### Maschinenraum

Türkise Fayencekacheln über schwarzem Granit, Säulen aus Bronze. Raum bei den Drehlagern und Antrieben der Scheiben; die
Scheibenhalle liegt hinter der Rückwand. Der Raum gehört zur Unterdruckseite, seine Tür zum Bahnhof ist deshalb verschlossen und lässt sich wie in
der Hydroponik **von innen entriegeln**. Beim ersten Mal kommt Martin nur durch den Luftschacht hinein, also nur
bei Dunst. Danach kann er die Wetterschleuse wieder in Ordnung bringen. Von links nach rechts:

- Tür zum Bahnhof (linke Wand) mit Drehknauf innen.
- **Luftschacht:** Der gelbe Kanal läuft oben an der Rückwand entlang und endet mit einem Gitter über dem rechten
  Ende der Werkbank. Martin steigt dort hinab und wieder hinauf.
- **Werkbank** mit Schublade (**Ersatzbürsten**) und einer Rolle **Schleifleinen**, daneben ein Abfalleimer mit
  gebrauchten Streifen.
- Drei **Scheibenantriebe** nebeneinander an der Rückwand (von 72, die übrigen Maschinenräume sieht man nicht): Aus der Wand kommt je ein Wellenende mit einem
  radgroßen kupfernen Schleifring, davor **Kohlebürsten** (Kupfergraphit), darum ein Gehäuse wie ein ägyptischer Schrein mit Tür
  und Rundfenster. Der Abrieb der Bürsten ist ein echtes schwarzes Pigment. Der linke und der rechte Antrieb laufen,
  ihre Türen sind verriegelt.
- Der mittlere Antrieb steht. Am Gehäuse hängt ein Anhänger: „Scheibe 3 – Revision. Techniker nach Area 52 versetzt.“ Das
  erklärt, warum hier niemand arbeitet (wie die leere Kantine). Seine Tür steht offen, die Bürstenhalter sind leer. Er hat
  eine **Drehvorrichtung** mit Taster, die die Welle langsam dreht (Nahansicht).
- Rechts ein Schaltschrank; gegenüber den Antrieben ein Relief: drei Ringe um eine Sonne, wie ein Kreisel.
- Vor und unter den Antrieben Gitterrost, unter jedem Ring eine Wanne mit altem Staub, verklebt mit Lagerfett.

### Scheibenhalle

Riesige runde Halle aus schwarzem Granit mit haushohen Papyrussäulen, Türkisbändern und einer Sternenkuppel. 72 **Scheiben** von
300 m Durchmesser stehen dicht an dicht auf einer Welle, die sich zum Kreis schließt; Tragarme mit Stegen halten sie an der Hallenwand.
Ihre Ränder flimmern blau. Nur **Scheibe 3** steht dunkel dazwischen (Revision, siehe Maschinenraum).

- Martin steht auf einem kleinen **Podest** hoch an der Wand. Beim ersten Betreten zeigt die Kamera es von weitem.
- Hinter dem Podest ein Vorbau wie ein ägyptischer Schrein. Rechts die **Stahltür**: Vorerst erreicht Martin die Halle nur im
  **Wetterkurzschluss**, rechts an der Leiter vorbei durch die Schleusenkammer und das offene Tor 2; die Tür führt dorthin zurück.
- Links die **Zeitkammer**: ein großes Fenster und daneben eine Holztür mit purpurnem Kartenleser, darüber die geflügelte Sonne vor
  purpurnem Licht. Nur mit purpurner Karte zu öffnen (Teil 3). Der Blick durchs Fenster ist eine Nahansicht.
- In der Zeitkammer: ein **Foucault-Pendel** über einem Zifferblatt, der **Hauptschalter** der Scheiben (Epilog von Teil 3) und die
  **Anzeige**: „Tageslänge heute 86.400,0064 s, Summe seit Beginn +00:00:47“. Der Tag ist also erst um 6,4 Millisekunden länger, das fällt oben
  niemandem auf; in rund 20 Jahren sind so 47 Sekunden zusammengekommen. Martin schließt beim ersten Blick daraus:
  Die Scheiben bremsen die Erde.

## Essenslift

Ein **Speiseaufzug**, kein Personenaufzug: Die Kabine ist ein Edelstahlkasten von etwa 60 × 60 × 70 cm, die Luke
sitzt in Brusthöhe und ist nicht größer als eine Backofentür. Martin passt nicht hinein. Der Lift verbindet
**Kantine (oben) ↔ Hydroponik (Mitte) ↔ Küche (unten)**. Auf dem Weg zwischen Kantine und Küche fährt die Kabine am
Glasfenster der Hydroponik vorbei. Der Kabinenboden ist eine Waage; ihre Anzeige (auf Zehntelgramm) sitzt als
Leiste unter der Kabinenöffnung und ist durch das Fenster und bei offener Luke zu lesen.

| Station | Luke | Bedienung |
|---|---|---|
| Kantine | Klapptür mit Glasfenster in der Ausgabe, ohne Knöpfe | nur der Automat |
| Hydroponik | Klapptür mit Glasfenster | drei Knöpfe (Symbole: Besteck, Blatt, Topf), Martin |
| Küche | Klapptür mit Glasfenster, links neben dem Kühlschrank | drei Knöpfe wie in der Hydroponik; der Koch, für Martin nutzlos (siehe Küche) |

Regeln:

- Der Lift fährt nur, wenn alle drei Luken geschlossen sind. Dann funktionieren die drei Knöpfe (Kantine,
  Hydroponik, Küche).
- Wird eine Luke geöffnet, während der Lift betriebsbereit ist, ertönt an dieser Luke ein dezentes, anhaltendes
  Warnsignal, und der ganze Lift ist gesperrt.
- An den anderen Stationen zeigt der Lift dann „Nicht betriebsbereit“. Öffnet man dort eine Luke, ertönt **kein**
  Warnton.
- Während der Fahrt sind alle Luken verriegelt. Eine vorbeifahrende Kabine lässt sich nicht anhalten; Martin
  kommt also nicht an die Karte eines anderen.
- Steht die Kabine an einer anderen Station, blickt man durch Fenster oder offene Luke in den leeren Schacht.

Ablauf einer Bestellung am Automaten in der Kantine:

1. Der Automat nimmt die Karte entgegen.
2. Er holt den Lift und wartet, bis er da ist.
3. Er räumt alles aus dem Lift.
4. Er stellt ein Tablett hinein und legt die Karte darauf.
5. Er schickt den Lift in die Küche.
6. Der Koch prüft die Karte mit einem Blick und ihr Gewicht an der Waage, bereitet das Essen zu, stellt es aufs
   Tablett und schickt den Lift in die Kantine.
7. Der Automat gibt Essen und Karte aus.

Mit der grauen Karte gibt es das Standardmenü, mit der schwarzen das bessere (mit Thermoskanne Tee).

## Luftschacht

Verbindet **Bahnhof ↔ Hydroponik ↔ Küche ↔ Maschinenraum**. Man kommt nur kriechend voran. Der Spieler sieht den Schacht
**aus Martins Sicht**: ein enger, gelber Kanal aus genieteten Blechtafeln, staubig und dunkel. Aus jeder Öffnung fällt das
Licht des Raums dahinter, so erkennt der Spieler die Ausgänge. Er besteht aus oberem Lauf, Steigschacht und unterem Lauf. Der
Reihe nach:

| Stelle | Im Kanal | Licht | Führt nach |
|---|---|---|---|
| Gitter Bahnhof | Gitter am Anfang des oberen Laufs | kaltweiß | Bahnhof, obere Terrasse |
| Klappe Hydroponik | Öffnung im Boden des oberen Laufs | rosaviolett | Hydroponik, über das Regal hinab |
| Steigschacht | senkrecht mit Sprossen, ein Stockwerk tief | – | verbindet oberen und unteren Lauf |
| Haubenrost | langer Gitterrost im Boden des unteren Laufs, gleich hinter dem Steigschacht | warmgelb, Dampf | kein Ausgang (fest, darunter der heiße Herd) |
| Endgitter | Gitter am Ende des unteren Laufs | blauweißes Flackern | Maschinenraum, über die Werkbank hinab |

Am Haubenrost geht es nicht weiter zum Maschinenraum: Martin müsste über den offenen Rost kriechen, direkt über
dem Herd, an dem der Koch steht, und der würde ihn sehen. Es sei denn, in der Küche steht eine **Dunstwolke**
(Wetterschleuse manipuliert): Dann quillt Dampf durch den Rost, und Martin kriecht ungesehen hinüber.

## Rätsel

### Öl hinausschmuggeln

1. Hydroponik: Lift in die Küche schicken, dann die Liftluke öffnen (Warnton, den hier niemand hört). Der Lift ist
   gesperrt.
2. Küche: Walnussöl vom Bord nehmen. An der Tür hält der Koch Martin auf.
3. Küche: Liftluke öffnen. Kein Warnton, der Koch am Herd merkt nichts.
4. Walnussöl in die Kabine stellen, Luke schließen. Mehr tut Martin in der Küche nicht.
5. Hydroponik: Luke schließen, „Lift nach Hydroponik“ wählen, Luke öffnen, Öl herausnehmen.

### Gewicht der schwarzen Karte

1. Hydroponik: Liftluke öffnen, der Lift ist blockiert.
2. Kantine: den Gast dazu bringen, Essen zu bestellen (siehe unten). Der Automat nimmt seine Karte und wartet auf
   den Lift.
3. Hydroponik: Luke schließen. Der Lift fährt in die Kantine, wird beladen und fährt zur Küche.
4. Im Vorbeifahren durch das Glasfenster ablesen: **Tablett + schwarze Karte**.
5. Dasselbe noch einmal mit der eigenen Karte, grau oder schon gestrichen: **Tablett + eigene Karte**. Die Differenz
   (1 g) ist das, was ihr fehlt. Auf diese Messung muss der Spieler selbst kommen.
6. Die eigene Karte allein in der Liftkabine der Hydroponik wiegen: 5,6 g.

Die Reihenfolge ist egal. Hat Martin alle drei Messungen, sagt er das Ergebnis selbst: ein Gramm mehr, also 6,6 g.

**Kantinengast:** Die Menüanzeige ist defekt, er wartet auf sein Lieblingsgericht und bestellt vorher nicht.
Martin liest in der Küche an der Tafel, was gekocht wird, und sagt es ihm. Das muss in den Dialogen stecken:

- Gast, erstes Gespräch: nennt sein Leibgericht (Linseneintopf mit Würstchen), auf das er wartet, und schimpft über die kaputte Anzeige („Ich
  bestelle doch nicht blind.“).
- Tafel in der Küche: was es heute gibt. Der Koch verweist nur auf die Tafel, nur das Lesen zählt.
- Im Gespräch mit dem Gast stehen immer mehrere Gerichte zur Wahl.
- Gast, wenn Martin es ihm sagt: steht auf und steckt seine Karte in den Automaten.
- Sagt Martin es ihm, ohne die Tafel gelesen zu haben, fragt er nach („Woher wollen Sie das wissen?“) und bleibt
  sitzen, ebenso beim falschen Gericht.
- Haupthandlung: Fragt Martin, warum so wenig los ist, erzählt der Gast vom „großen Tag“: Eines Tages endet die Nacht, dann
  bleibt es hell. So lernt man es bei Schwarz; mehr weiß nur Purpur.

### Dunst in der Küche

1. Bahnhof: Tor 1 der Wetterschleuse öffnen, die Leiter in die Öffnung stellen, Tor 1 auf die Leiter herunterfahren,
   Tor 2 öffnen. Alle Türen sind gesperrt, in der Küche sammelt sich Dunst.
2. Obere Terrasse: durch das Gitter in den Luftschacht, den Steigschacht hinab und über den Haubenrost an der Küche
   vorbei in den Maschinenraum.
3. Kohlestaub holen (siehe „Pigment abschleifen“), Tür von innen entriegeln. Sie bleibt gesperrt, solange der
   Wetteralarm anhält.
4. Durch den Schacht zurück zum Bahnhof, Tor 2 schließen. Der Dunst zieht ab, die Türen gehen wieder, auch die
   zum Maschinenraum. Tor 1 hochfahren und die Leiter wieder einpacken.

### Pigment abschleifen

Die Maschine schleift selbst. So werden neue Kohlebürsten wirklich „eingeschliffen“: Schleifleinen um den
Schleifring kleben und den Ring drehen, bis die Bürste dessen Rundung hat.

Geometrie in der Nahansicht: Der Ring ist von schräg vorn zu sehen, sodass seine breite Lauffläche sichtbar ist.
Der Bürstenhalter sitzt unten rechts am Ring („5 Uhr“), eine Handbreit über dem Gitterrost; was abfällt, fällt
gerade nach unten. Unter dem Rost steht die Wanne.

1. **Von Hand geht es nicht.** Mit dem Spatel bekommt Martin von einer Ersatzbürste nur Krümel, mit Schleifleinen
   kaum mehr: „So schleife ich bis morgen.“
2. **Der alte Staub in der Wanne taugt nicht.** Reichlich, aber fettig; Fett trocknet nicht, die Karte würde
   schmieren (derselbe Grund wie beim Ruß).
3. **Hinweis:** Die gebrauchten Streifen im Abfalleimer sind so lang wie der Ringumfang, in einer Spur schwarz und
   haben Klebebandreste an beiden Enden. Martin beschreibt nur, was er sieht.
4. **Lösung** am stehenden Antrieb:
   - Schleifleinen mit **Kreppband** um den Schleifring kleben, Körnung nach außen.
   - Eine Ersatzbürste in den Halter stecken; die Feder drückt sie auf den Ring.
   - Ein **Fundtütchen** unter den Halter auf den Rost legen.
   - Drehvorrichtung einschalten: Der Ring dreht sich, der Staub rieselt ins Tütchen.
5. **Ohne Tütchen** fällt der Staub durch den Rost in die fettige Wanne. Martin benennt das Problem, der Spieler
   wiederholt es. Ersatzbürsten gibt es genug (keine Sackgasse).

Die Einsicht für den Spieler: nicht selbst schleifen, sondern den Ring arbeiten lassen, und zwar den stehenden.

### Karte umarbeiten

Martins Arbeitsplatz ist der Pikiertisch in der Hydroponik.

1. Die rote **666** mit **Kreppband** abkleben. Ohne Nummer weist der Koch die Karte ab.
2. Kohlestaub und Walnussöl zu Farbe mischen und die Karte streichen.
3. **Gewicht:** Die Farbe wiegt nichts. Das fehlende Gramm ist **Kupferlitze** von einer Ersatzkohlebürste (Schublade im
   Maschinenraum): Ersatzbürste auf den Pikiertisch, sobald Martin alle drei Messungen hat (siehe „Gewicht der schwarzen
   Karte“). Er öffnet die Karte mit dem Spatel am Rand, legt die feinen Drähte flach hinein (1 g Kupfer, auf der Fläche
   verteilt, ist rund 0,03 mm dick), wiegt nach und schließt den Rand unter der Lampe. Das geht vor oder nach dem Streichen.
4. **Trocknen:** dauert. Karte unter der Pflanzenlampe liegen lassen, anderswo weitermachen, später abholen (wie
   beim Akku).
5. In der Kantine mit der Karte bestellen: besseres Menü mit Thermoskanne.

### Falsche Fährte: Ruß

Der Spieler kennt Ruß aus Teil 1 und wird ihn als Pigment versuchen. Das ist erlaubt, scheitert aber aus einem
echten Grund:

- Lampenschwarz ist unter Malern als das am langsamsten trocknende Pigment bekannt; in Öl bleibt es wochenlang
  klebrig. Martin kann die Karte mit Ruß und Walnussöl schwärzen, aber sie schmiert, und der Koch weist sie ab.
  Martin wischt sie wieder sauber (keine Sackgasse).
- Der Kohlestaub ist aus einem echten Grund richtig: Kohlebürsten für hohe Ströme enthalten Kupfer, und Metalle
  beschleunigen das Trocknen von Öl.
- Martin benennt nach dem Fehlversuch nur das Problem (die Farbe trocknet nicht), nicht die Lösung.

## Stand im Spiel

- **Bahnhof** (`game/rooms/inner_earth_station.gd`), seit 25.12.2026 in 3D: Bahnsteig, zwei Terrassen und Treppe als eine
  Lauffläche; Wetterschleuse mit Rolltoren, Leiter und Wetteralarm (rote
  Türleuchten, alle Türen gesperrt).
- **Hydroponik** (`inner_earth_hydroponics.gd`), seit 25.12.2026 in 3D. Die Liftluke ist eine Nahansicht im selben Raum
  (kein Raumwechsel, die Karte trocknet dabei also nicht). Die Kabine fährt sichtbar am Fenster vorbei, mit Tablett, Karte
  und Gewicht auf der Anzeige; Martin nennt das Gewicht der schwarzen, seiner grauen und seiner gestrichenen Karte.
  Gegenstände lassen sich in die Kabine legen und wiegen. Angerührte Farbe und trocknende Karte liegen auf dem Tisch.
- **Essenslift** (`inner_earth_lift.gd`, Klasse `Lift`): gemeinsames Modell für Hydroponik, Kantine und Küche.
- **Luftschacht** (`inner_earth_air_shaft.gd`), in 3D aus Martins Sicht: Die Kamera kriecht zwischen vier Haltepunkten (`shaft_pos`),
  dort kann man sich frei umsehen; ein Klick überspringt eine Strecke. Durch den Haubenrost sieht man den Koch am Herd. Über den
  Rost geht es nur bei Dunst (Wetteralarm), hin wie zurück; der Dampf verdeckt dann den Koch.
- **Maschinenraum** (`inner_earth_machine_room.gd`), seit 25.12.2026 in 3D. Der stehende Antrieb ist eine Nahansicht im selben
  Raum: Pigment abschleifen wie oben, mit Fehlversuch ohne Tütchen. Der Ring dreht sich sichtbar, die Bürste wird kürzer, der
  Staub rieselt ins Tütchen oder durch den Rost. Danach steckt ein Stummel im Halter; für einen neuen Versuch braucht es eine
  neue Ersatzbürste. Ist die Gehäusetür zu, öffnet Martin sie, bevor er einen Gegenstand benutzt. Der Streifen Schleifleinen
  ist so lang wie die im Abfalleimer (Ringumfang gut zwei Meter). Die Tür zum Bahnhof entriegelt Martin von innen; im
  Wetteralarm bleibt sie zu, die Leuchte darüber blinkt rot.
- **Fundtütchen:** Martin hat aus der Werkstatt einen ganzen Stapel. Das Haar im Altarraum kommt in ein eigenes
  Tütchen, die leeren bleiben im Inventar (für den Kohlestaub).
- **Küche** (`inner_earth_kitchen.gd`), seit 25.12.2026 in 3D: Der Koch (`assets/characters/cook3d/`) rührt im Topf,
  kostet ab und zu und wendet sich zum Reden Martin zu. Auf der Tafel steht das Gericht als Bild (`DISH` im Skript muss
  dazu passen), Walnussöl als Gegenstand. Öl hinausschmuggeln wie oben; der Koch nimmt die Flasche an der Tür ab
  (geschmuggeltes Öl nicht mehr), die Küchenluke piept bei betriebsbereitem Lift, und er schickt Martin weg. Der
  Kühlschrank verdeckt die Luke vom Herd aus.
- **Kantine** (`inner_earth_canteen.gd`), seit 25.12.2026 in 3D: Der Gast (`assets/characters/guest3d/`) sitzt am
  kleinen Tisch, steht zum Bestellen auf, geht zum Automaten, holt sein Tablett und isst sichtbar (`guest_state`). Er
  nennt sein Leibgericht; drei Gerichte stehen zur Wahl. Er bestellt nur, wenn Martin das richtige nennt und die Tafel
  gelesen hat, sonst fragt er, ob Martin rät. Während er isst, bestellt er nicht nach („Ja, sehr
  lecker.“); verlässt Martin die Kantine, ist er danach fertig und lässt sich erneut zum Bestellen bringen. Bestellungen laufen über das Liftmodell (`Lift.order`,
  `Lift.run_order`): Ist eine Luke offen, wartet der Automat; wird die Luke in der Hydroponik geschlossen, fährt die
  Kabine am Fenster vorbei, die Anzeige zeigt Tablett und Karte (Tablett 412,3 g: schwarz 418,9 g, grau 417,9 g).
  Nach ein paar Sekunden in der Küche fährt sie wieder hinauf, mit dem Gewicht samt Essen; das kommentiert Martin nicht.
  Drei Messungen (`weighed_black`, `weighed_own`, `weighed_card`), Reihenfolge egal; bei der dritten nennt Martin das eine
  Gramm Unterschied (`Lift.weight_known()`). Martins Karte: grau gibt das
  Standardmenü, schwarz mit richtigem Gewicht das bessere mit Thermoskanne, falsches Gewicht weist der Koch ab. Der
  Automat liest keine Karten, er reicht sie nur weiter (deshalb stört der graue Chip nicht). Eine
  Ablehnung schadet nicht, er darf es beliebig oft versuchen. Was in der Kabine lag, liegt sichtbar auf der Ablage. Es gibt immer nur
  eine Bestellung: Solange Martins Karte im Automaten steckt oder sein Tablett in der Ausgabe steht, bleibt der Gast
  sitzen. Salzstreuer zum Mitnehmen.
  - Der Gast sagt, warum er nicht selbst nachsieht (zwei Treppen), dass man mit der schwarzen Karte auch in Area 52
    am Posten vorbeikommt, und warum die Kantine leer ist: Die meisten wurden nach Area 52 verlegt, „für den großen
    Tag“, geschrieben hat noch keiner. (In Area 52 und Teil 3 trifft Martin deshalb kaum jemanden.)
  - Die Uhr hat nach der Zwölf noch einen kurzen Strich mehr (die 47 Sekunden auf der Anzeige der Zeitkammer).
- **Karte umarbeiten** (Hydroponik, Pikiertisch): Walnussöl und Kohlestaub (oder Ruß, falsche Fährte) auf dem
  Tisch zu Farbe anrühren; Karte mit Pinsel und Kreppband (666 abkleben) streichen, sie trocknet unter der Lampe
  und ist fertig, wenn Martin den Raum verlassen hat und wiederkommt. Ruß bleibt klebrig, Martin wischt ab und muss
  neue Farbe anrühren. Eine
  Schicht reicht, sie wiegt nichts. Die graue Karte wiegt 5,6 g, die schwarze 6,6 g (`Lift.GREY_CARD`, `BLACK_CARD`); das
  Gramm bringt die Kupferlitze einer Ersatzbürste (Ersatzbürste + Pikiertisch, `card_weighted`). Die
  gestrichene Karte öffnet weiter die Stahltür im Museum (grauer Chip).
- **Karte grau:** Hollmanns Karte ist jetzt auch im Spiel grau (Text); Icon und die zwei vertonten Sätze („Eine
  graue Karte …“ im Inventar und im Depot) müssen noch neu entstehen, das alte schwarze Icon ist jetzt das der
  gestrichenen Karte.

## Offen

- **Gericht des Tages:** vorläufig „Linseneintopf mit Würstchen“ (Konstante `DISH` in der Küche). Die Tafel bleibt
  im Hintergrundbild leer, das Spiel setzt die Schrift.

## Ideen

- **Gitter am Luftschacht:** evtl. nur mit Werkzeug zu öffnen; nicht mit dem Akkuschrauber, dessen Akku für die
  Antarktis gebraucht wird (Spatel oder Flügelmuttern).
- **Untere Sohle mit Grubenwehrstation:** Treppe eine Ebene tiefer, Station der Grubenwehr (Erste Hilfe, Tragen,
  Atemschutzgeräte). Der Lüfter dieser Ebene steht, die Lutte hängt abgekoppelt an der Wand.
- **Wohnmodul** mit Spind.

## Abhängigkeiten zu anderen Orten

- Thermoskanne mit heißem Tee (Antarktis, Fernrohr auftauen): besseres Menü.
- Salz (Antarktis, falsche Fährte am Tor; ABC GmbH, Tonversuch): Tische der Kantine.
- Kreppband aus Teil 1: 666 abkleben, Schleifleinen am Schleifring.
- Malerleiter aus Teil 1: Tor 1 der Wetterschleuse blockieren.
- Fundtütchen aus Teil 1: Kohlestaub auffangen.

## Verworfen

- Küche und Kantine nur durch den Luftschacht sichtbar, nie betretbar.
- Koch mit drei zurückgeschickten Tabletts ablenken.
- Wetterschleuse als eigener Gang: jetzt die beiden Tore im Bahnhof.
- Schiebetore mit Endschalter, den Martin mit Kreppband festklebt (mit Nahansicht): jetzt Rolltore und die Leiter.
- Essensautomat als Verkaufsautomat mit Fächern, Essenslift als Personenaufzug, Zug auf offenem Gleis ohne
  Vakuumröhre, Luftschacht als Innenansicht mit Rohren (erste Bildentwürfe).
