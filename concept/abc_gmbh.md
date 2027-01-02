# Kyphi – ABC GmbH

## Hintergrund

Ehemals zivile Firma, baut für die Sekte Tunnel und unterirdische Anlagen. Die Antarktis erwartet von hier
Akku-Ladung, Sicherung, neuen Steigschutzläufer (mit „Feder angesägt“) und das Gewebeband und liefert den
Glykol-Kanister.

Die Fäden aus Teil 1 bleiben unberührt (Tonband-Stimmen für Teil 3, Lohnbuchhalter als eigene Figur, Hollmann
hat die Karte gestohlen, Brenner kennt ihn nur von früher).

## Story in Kürze: „Unfallfrei seit 4.012 Tagen“

Ein deutscher Mittelständler mit Stechuhr und Materialschein, der für eine Weltuntergangssekte baut. Vor elf
Tagen ist Stollen 7 eingebrochen. Betriebsleiter Brenner (purpur) ist eingefahren, um den Hauer Mirko zu
holen; ein zweiter Bruch hat beide eingeschlossen, 58 m unter der Maschinenhalle. Sie werden über eine armdicke
Versorgungsbohrung versorgt. Die große Rettungsbohrung frisst sich bei 41 m fest. Offiziell ist das kein Unfall,
sondern ein „Ereignis“. Martin bringt die Bohrung in Gang, fährt als Einziger, der in die Rettungskapsel passt,
selbst ein, befreit Mirko und entdeckt, dass der Einsturz gesprengt war.

Sprechweise: Alle reden in ganzen Sätzen. Kowalke ist bodenständig und hilfsbereit und erklärt gern seine Technik, Siebert
ist förmlich und pedantisch, Brenner direkt und herzlich.

Figuren: Kowalke (Werkmeister), Siebert (Lohnbuchhalter), Brenner (zuerst nur Stimme am
Grubentelefon), Mirko (unten). Running Gag: Niemand weiß mehr, wofür „ABC“ steht,
nur Siebert: Während des Krieges hieß die Firma offiziell „Arbeit, Bohren, Chemie und Elektro GmbH“, was allen zu lang war.
Später meldete sie Insolvenz an; seither arbeitet sie inoffiziell für die Sekte, geblieben ist nur der Name.

## Was Martin mitbringt

| Gegenstand | Woher |
|---|---|
| Messschieber, Fundtütchen, übriges Werkzeug | Teil 1 |
| Akku (leer) | Antarktis, aus dem Akkuschrauber genommen |
| Steigschutzläufer, kaputt | Antarktis, Fuß der Antenne |
| Maß der Sicherung (10 × 38 mm, Wissen) | Antarktis, Kaffeeautomat mit Messschieber gemessen |
| Glykol-Kanister | Antarktis, Wartungsschrank der Schleuse |
| Salzstreuer | Innenerde, Kantinentisch |

## Lage der Räume

```
                  ┌───────────────┐      ┌───────────────┐
                  │ Materiallager │      │ Brenners Büro │
                  └───────▲───────┘      └───────▲───────┘
                  ┌───────┴───────┐      ┌───────┴───────┐
                  │ Werkstatt     │      │ Lohnbüro      │
                  └───────▲───────┘      └───────▲───────┘
 Zug ══ Schleuse ═════════╧══════ Werkstor ══════╧═════ Tor ══▶ Maschinenhalle
                                                                 │ Rettungsbohrung und
                                                                 │ Versorgungsbohrung, 58 m
                                                                 ▼
                                                          Kammer in Stollen 7
```

Feste Regeln, damit die Bilder zueinander passen:

- **Türen:** Die Tür zurück in Richtung Werkstor liegt in jedem Raum in der **linken Seitenwand**, die Tür weiter
  (Materiallager, Betriebsleitung) in der **rechten Seitenwand**. In der Maschinenhalle ist es das Tor in der
  linken Seitenwand.
- **Aussehen:** ein deutscher Betrieb der Siebzigerjahre, in den Berg gebaut. Die Werkstatt ist gelbgrün
  gekachelt, Lager und Halle haben cremeweiße Wände über einem dunkelgrünen Ölsockel, Emaille-Hängelampen und dunkelgrüne Stahltüren mit kleinem
  Drahtglasfenster; die Büros sind holzgetäfelt, die Tür zur Betriebsleitung ist mit Leder gepolstert. Am
  Werkstor steht ein roter Klinkerbau vor dem Fels. Dunkelgrün ist die Farbe des Betriebs (Türen, Tor,
  Bohranlage), Gelb die der Maschinen unter Tage (Bohrwagen).
- **Schrift:** Im Bild steht nur große Schrift („ABC GmbH“ über dem Tor, „HFC“ auf dem Fass, die Tafel in der
  Nahansicht). Alles Kleine (Anhänger, Säcke, Listen, Einträge) liest Martin vor oder setzt das Spiel.

## Räume

| Raum | Code | Größe | Bildschirme | Martin (Rückwand / vorn) |
|---|---|---|---|---|
| Werkstor (Bahnhof) | `abc_station` | 3D-Raum | – | – |
| Werkstatt | `abc_workshop` | 3D-Raum | – | – |
| Materiallager | `abc_store` | 3D-Raum | – | – |
| Lohnbüro | `abc_payroll_office` | 3D-Raum | – | – |
| Maschinenhalle | `abc_machine_hall` | 3D-Raum | – | – |
| Kammer in Stollen 7 | `abc_chamber` | 3D | 13 m breit | normal |
| Brenners Büro, mit Foto als Nahansicht | `abc_manager_office` | 3D-Raum | – | – |

Die englischen Raumbeschreibungen und Bildprompts mit allen Zuständen stehen in
`concept/abc_gmbh_prompts.md` (kyphi-assets).

## Räume: was dort ist und was dort geschieht

### 1. Werkstor (Bahnhof)

3D-Raum in einer Felshöhle, hinten der Betrieb: ein roter Klinkerbau mit Vordach, darauf in Leuchtbuchstaben „ABC GmbH“, links
ein Treppenturm aus Glasbausteinen. Von links nach rechts:

- **Vakuumröhre** und Schleuse mit dem Zug in der linken Wand, wie in der Innenerde. Von dort führt ein Feldbahngleis über
  zwei Drehplatten ins Werkstor; auf dem Abstellgleis stehen zwei Loren.
- **Werkstor:** breites, dunkelgrünes Tor, doppelt so hoch wie eine Tür. Es bleibt zu, Martin geht durch die Schlupftür in die
  Maschinenhalle.
- **Stechuhr** zwischen zwei Kartenregalen, daneben die Türen zu Werkstatt und Lohnbüro. Darüber groß die Tafel „Unfallfrei“,
  rechts der Aushang mit dem Sprengplan.
- **Sprengstofflager:** niedriger Betonbunker mit schwerer Stahltür und Warnraute, daneben die Ausgabeluke, darunter auf einem
  Stahlbord das Sprengstoffbuch an der Kette.

Tafel, Sprengplan und Sprengstoffbuch sind Nahansichten im selben Raum.

| Objekt | Aktion |
|---|---|
| Zug in der Schleuse | Ein- und Aussteigen |
| Tafel „Unfallfrei seit 4.012 Tagen“ | Ansehen (Nahansicht). Solange Martin nichts vom Einsturz weiß: „Elf Jahre. Respekt.“ Am Ende springt sie auf 0. |
| Stechuhr mit Kartenregal | Ansehen: Die Karten von Brenner und Mirko sind bis heute gestempelt (Kowalke stempelt für sie). Nur Kulisse. |
| Aushang „Sprengplan Stollen 7“ | Ansehen (Nahansicht): links die Ortsbrust von vorn mit den Bohrlöchern, rechts der Stollen im Längsschnitt. Bohrlöcher nur in der Ortsbrust, keine in der Firste. Jedes Loch trägt seine Zündstufe, 1 bis 6; eine Stufe 0 kommt im Plan nicht vor. |
| Sprengstofflager: Stahltür, Ausgabeluke zu | Nicht zu öffnen. |
| Sprengstoffbuch an der Kette | Ansehen (Nahansicht): Listen ohne Bedeutung. Zünderdraht mit Stufenschild benutzen: Eintrag „6 Zünder Stufe 0, 412“. Die Einträge setzt das Spiel als Schrift. |
| Türen | Werkstatt, Lohnbüro, Schlupftür im Tor zur Maschinenhalle |

Gegenstände zum Mitnehmen: keine.

### 2. Werkstatt

3D-Raum (Entwurf 70200): gelbgrüne Kacheln, darüber Klinker, grüne Stahlträger unter dem Dach, ein gelber Kettenzug. Linke Wand:
Tür zum Werkstor, Spüle unter Glasbausteinen; Rückwand: Kaffeemaschinen und Becherstapel, Stahlregal mit dem Ladegerät,
Ständerbohrmaschine; rechte Wand: Werkbank mit Schraubstock, darüber die Lochwand mit Werkzeug, Tür zum Materiallager; hinter der
Kamera Spinde. Kowalke steht an der Werkbank. Er nimmt Gegenstände hier und später am Bohrplatz an.

| Objekt | Aktion |
|---|---|
| Kowalke | Reden. Gegenstände geben (siehe unten). Wechselt an den Bohrplatz, sobald die Bohrung wieder läuft. |
| Ladegerät im Regal | Akku (leer) benutzen: steckt, Leuchte rot. Ist geladen (Leuchte grün), sobald Martin die ABC GmbH einmal verlassen hat: Akku (geladen) nehmen. |
| Werkbank | Gewebeband nehmen: erst, wenn Kowalke die leere Rolle hat. „Eine volle Rolle gibt es nur gegen eine leere. Sonst stimmt der Bestand nicht.“ Steht er am Bohrplatz, nimmt Martin es nicht hinter seinem Rücken und kann ihn dort fragen. |
| Kaffeeecke, Becherstapel | Becher nehmen (beliebig oft). |
| Waschbecken | Becher benutzen: Becher mit Wasser. |
| Tür | Materiallager |

An Kowalke geben:

- Steigschutzläufer, kaputt → Steigschutzläufer, neu. „Die Feder ist angesägt. Den habe ich vor sechs
  Wochen geprüft, da war sie heil.“ (Hinweis 1)
- Leere Rolle (aus dem Lohnbüro) → er gibt das Gewebeband auf der Werkbank frei (auch am Bohrplatz).
- Materialschein (unterschrieben) → Hydraulikschlauch (er geht sichtbar ins Lager und kommt mit dem Schlauch zurück).
- Becher mit Tonbrei (solange die Bohrung steht) → „Mit dem Spülungszusatz ist das nie passiert.“ Darin ist Kaliumchlorid, „irgendein
  Salz“, und es ist alle. Hinweis auf Salz.
- Becher mit festem Brocken → er geht zum Werkstor hinaus und kippt Streusalz in den Spültank, man hört die Bohrung anlaufen (nur wenn Martin vorher
  den Brocken in klarem Wasser quellen sah).

### 3. Materiallager

3D-Raum (Entwurf 70300). Tür zur Werkstatt in der linken Wand, hinten links das Regal „Kleinteile“. Die rechten zwei Drittel trennt
das **Gitter** ab (grobes Drahtgitter vom Boden bis zur Decke, Gittertür mit Vorhängeschloss); dahinter links die Schläuche, in der
Mitte das Fass, rechts die Palette. Martin kommt nie hinter das Gitter. Hat Kowalke den Schlauch geholt, ist ein Haken leer; läuft
die Bohrung, fehlen zwei Säcke. Das Fass ist beim Ansehen eine Nahansicht, auf dem Anhänger steht „LEER – Lieferung KW 47“.

| Objekt | Aktion |
|---|---|
| Regal „Kleinteile“, Kiste mit Sicherungen | Ohne Maß: „Ich weiß nicht, welche.“ Mit Maß: Sicherung F7 nehmen. |
| Gitter, verschlossen | Nur ansehen. Dahinter sichtbar: |
| – Schlauchregal | „Dafür brauche ich einen Materialschein.“ |
| – Fass „HFC“, roter Anhänger „LEER – Lieferung KW 47“ | Ansehen. Hinweis auf die fehlende Flüssigkeit. |
| – Palette „Winterdienst – Streusalz“ | Ansehen. „Da komme ich nicht ran.“ Hinweis auf Salz. |

### 4. Lohnbüro

3D-Raum (Entwurf 73201): senfgelbe Tapete über Eichentäfelung, brauner Linoleumboden. Linke Wand: Tür zum Werkstor, Schwarzes
Brett mit der Beitragsliste, daneben der einzelne Aushang. Hinten Sieberts Schalter: Eichentresen mit Glasscheibe, Sprechring und
Durchreiche aus Messing; dahinter sitzt Siebert auf einem Podest am Schreibtisch vor dem Regal mit den Ordnern. Hinten rechts die
gepolsterte Tür „Betriebsleitung“, davor der Gummibaum.

| Objekt | Aktion |
|---|---|
| Siebert | Reden. Stellt den Materialschein aus, sobald Martin von Brenner weiß, dass er den Schlauch braucht: Er tippt ihn, stempelt ihn und legt ihn in die Durchreiche. „Der Betriebsleiter muss noch unterschreiben. Vorschrift ist Vorschrift.“ |
| Stiftehalter auf Sieberts Schreibtisch | Eine leere Rolle Gewebeband. Nehmen: „Und wohin mit den Bleistiften?“ Leeren Becher benutzen (hier oder bei Siebert): „Behältnis gegen Behältnis. Das kann ich verbuchen.“ Martin bekommt die leere Rolle. |
| Beitragsliste an der Wand | Ansehen (Nahansicht): „666 – Rückstand 26 Monate“. Siebert will kassieren (Gag, offen). |
| Aushang „Verschüttetsein: Arbeitszeit oder Bereitschaft?“ | Ansehen (Nahansicht, Gag). |
| Unfallanzeige | Liegt nach der Rettung auf Sieberts Schreibtisch. Ansehen (Nahansicht): am 21., Zünderdrähte in der Firste. Den Durchschlag gibt Siebert, sobald Brenner ihn erwähnt hat. |
| Tür „Betriebsleitung“ | Zu. Nach der Rettung steht sie offen: Brenners Büro. |

### 5. Maschinenhalle

Eine rohe Felshalle mit Laufstegen und Scheinwerfern im Dunst; an der linken Seite steht eine rote Klinkerwand.

- Tor zum Werkstor (in der Klinkerwand), davor eine Drehplatte im Gleis.
- **Dahlbusch-Bombe und Lehrring:** Die Bombe liegt von Anfang an fertig auf zwei Böcken vor der
  Klinkerwand, der rote Lehrring hängt daneben an einem Haken. So sieht der Spieler früh, worauf alles hinausläuft (Kowalke: „Die
  Bombe ist fertig. Jetzt fehlt uns nur noch das Loch.“).
- **Schneidrad:** hinten im Tunnel, 9 m hoch, mit Rollenmeißeln. Man kommt bis davor. Kowalke: Damit wurde die
  Scheibenhalle gegraben.
- **Bohrkernkisten** auf einem Tisch neben dem Tor (Nahansicht): In der Rinne ab 40 m bricht der Kern grau ab.
- **Rettungsbohranlage:** dunkelgrün, auf Rädern, mit Steuerpult und Meldeleuchte; das Gestänge
  dreht sich in das Standrohr im Boden. Kowalkes Platz, sobald die Bohrung läuft.
- **Spültank** rechts daneben, davor liegen die leeren Säcke.
- **Versorgungsbohrung:** ein armdickes Rohr, kniehoch aus dem Boden, darüber ein kleines Dreibein mit Handwinde
  und der Kapsel am Seil. Daneben auf einem Pfosten das **Grubentelefon**; sein Kabel führt in das Rohr.

Ist die Bohrung durch, ist das Gestänge gezogen, und die Bombe hängt am Seil der Bohranlage über dem Standrohr.

| Objekt | Aktion |
|---|---|
| Schneidrad einer Tunnelbohrmaschine, 9 m | Ansehen. Kulisse. |
| Rettungsbohranlage | Ansehen: „Sie steht. Laut Steuerpult bei 41 Metern.“ Läuft später (Leuchte grün); ist durch, sobald Martin den Ort einmal verlassen hat. |
| Bohrkernkisten | Ansehen: Der Kern endet bei 41 m in grauem Bruch. Bohrkernbrocken nehmen (beliebig oft). |
| Spültank | Ansehen: grauer Schlamm, dick wie Pudding. Läuft die Bohrung: dünne braune Brühe. |
| Leere Säcke am Spültank | Ansehen: „Spülungszusatz KCl – Toninhibitor“. Kowalke dazu: „Der ist uns ausgegangen. Die nächste Lieferung kommt in KW 47.“ |
| Versorgungsbohrung mit Winde und Kapsel | Materialschein in die Kapsel legen, Winde benutzen (hinunter, herauf). Schlauch: „Den bringe ich selbst.“ |
| Grubentelefon | Mit Brenner reden. |
| Lehrring an der Wand (38,5 cm) | Benutzen, wenn die Bohrung durch ist: Martin passt hindurch (Schwarzblende mit Geräusch), Kowalke nicht. |
| Dahlbusch-Bombe | Auf den Böcken: nur ansehen. Am Seil der Bohranlage (Bohrung durch): Benutzen: Einfahrt in die Kammer. Kowalke lässt Martin nur mit Schlauch und Glykol einfahren. |

### 6. Kammer in Stollen 7

Martin kommt mit Hydraulikschlauch und Glykol-Kanister an.

Ein kurzes Stück Stollen, 13 m lang, an beiden Enden vom Bruch verschlossen, mit Stahlbögen und Verzugsmatten. Alles steht am
hinteren Stoß, davor bleibt ein breiter Weg mit dem Feldbahngleis frei. Von links nach rechts:

- **Erster Bruch**, daneben das Bohrloch der Rettungsbohrung in der Firste. Darunter steht die Dahlbusch-Bombe am
  Seil.
- **Lager:** Kiste (Brenners Platz), Wasserkanister, Decke, das Rohr der Versorgungsbohrung mit dem Grubentelefon.
  Daneben der **Stapel Kanthölzer** und die **Tropfstelle** mit dem Eimer.
- **Bohrwagen:** niedrig, gelb, von der Seite, Bohrarm nach rechts. Hinten die **Handpumpe** mit langem Hebel
  (die Notpumpe der Hydraulik), an der Seite die Wartungsklappe (Nahansicht: Tank mit Schauglas, gerissener
  Schlauch zwischen zwei Steckkupplungen).
- **Zweiter Bruch** ganz rechts. Ein **Stahlbogen** des Ausbaus ist herabgebrochen: Ein Ende steckt im Bruch, das
  andere liegt oben auf der Lafette des Bohrarms, darunter Mirkos Unterschenkel. Brenner hat versucht, den Bogen mit dem
  Bohrarm anzuheben; dabei ist der Schlauch gerissen, und der Arm ist wieder abgesackt.
- **Zünderdrähte:** Über dem zweiten Bruch hängen fünf dünne gelbe und rote Drähte aus kurzen Bohrlöchern in der
  Firste, jeder mit einem kleinen Stufenschild.

Das Heben: Die Handpumpe hebt den Bohrarm und damit das freie Ende des Bogens um eine Stufe. Unterbaut wird neben
Mirkos Bein, zwischen Sohle und Bogen. Im Spiel drehen sich Bohrarm und Bogen als eigene Teile um ihre Gelenke.

| Objekt | Aktion |
|---|---|
| Brenner, Arm in der Schlinge | Reden. Kann den Schlauch einhändig nicht tauschen. |
| Mirko, Bein unter dem Stahlbogen | Reden. |
| Bohrwagen, Wartungsklappe (Nahansicht) | Gerissener Schlauch: Hydraulikschlauch benutzen: getauscht (Steckkupplungen, ohne Werkzeug). Tank: Glykol-Kanister benutzen: Schauglas halb voll. Eimer mit Tropfwasser benutzen: halb voll. Beides in beliebiger Reihenfolge: voll. |
| Eimer unter der Tropfstelle | Eimer mit Tropfwasser nehmen. |
| Handpumpe | Ohne neuen Schlauch: „Dann pumpe ich alles auf die Sohle.“ Tank nicht voll: „Die Pumpe zieht Luft.“ Sonst: hebt eine Stufe. Zweimal hintereinander ohne Unterbauen: Martin bricht ab („Wenn der Schlauch noch einmal reißt, liegt alles wieder auf seinem Bein.“). |
| Stapel Kanthölzer | Kantholz nehmen (zwei Stück). |
| Stahlbogen | Kantholz benutzen: unterbaut (nur nach einer Stufe Heben). Nach dem ersten ist das Bein locker, aber der Stiefel passt noch nicht unter dem Träger durch. Nach dem zweiten zählt Brenner bis drei, und Mirko schiebt sich selbst rückwärts heraus (Szene). |
| Zünderdrähte in der Firste | Ansehen, dann Zünderdraht mit Stufenschild nehmen. Brenner: „In der Firste hat keiner was zu bohren.“ (Hinweis 2) |
| Dahlbusch-Bombe | Erst wenn Mirko frei ist: Mirko fährt aus, dann Martin, Brenner zuletzt. |

### 7. Brenners Büro (nach der Rettung)

Nussbaumtäfelung unter einem Holzgewölbe mit genieteten Stahlbögen, die Rückwand ist roher Fels mit matten Erzadern. In der
linken Wand die gepolsterte Tür zum Lohnbüro, daneben das gerahmte Foto. In der Mitte Brenners Schreibtisch mit Telefon,
Grubenlampe und Gesteinsproben, dahinter an Stahlseilen das große Grubenbild (Stollen 7 rot schraffiert). Rechts Garderobe
mit weißem Helm und Warnjacke und ein Ledersofa. Brenner sitzt ohne Helm im frischen Hemd, der rechte Arm in der Schlinge.

| Objekt | Aktion |
|---|---|
| Brenner | Reden: gibt die Bürgschaft von Brenner („Ich war mit Ihnen unter Tage.“). Lässt Siebert die Unfallanzeige schreiben (Martin als Retter, Mirko als Zeuge). Tafel am Werkstor: 0. |
| Foto an der Wand | Ansehen (Nahansicht): Brenner und Hollmann mit etwa zwanzig, bei den Pionieren (Bautruppe: Brücken, Bunker), in olivgrüner Arbeitsuniform an einem Flussufer, verblasstes Farbfoto der Siebziger. Hollmann: groß, schmal, runde Drahtbrille, längeres dunkles Haar. Brenner: Hollmann rief vor gut zwei Jahren an und fragte, wie man eine Stahltür unsichtbar in eine Altbauwand setzt. Mehr weiß er nicht. |

## Ablauf mit allen Kombinationen

### A. Besorgungen für die Antarktis (jederzeit)

1. Kiste mit Sicherungen (mit Maß) → Sicherung F7
2. Steigschutzläufer, kaputt → Kowalke → Steigschutzläufer, neu
3. Akku (leer) + Ladegerät → nach Rückkehr Akku (geladen)
4. Becher (leer) → Siebert → leere Rolle → Kowalke → Gewebeband von der Werkbank

### B. Die Bohrung in Gang bringen

5. Bohrkernkisten → Bohrkernbrocken
6. Becher + Waschbecken → Becher mit Wasser
7. Bohrkernbrocken + Becher mit Wasser → Becher mit Tonbrei. Martin: „Bentonit. Trinkt Wasser und wird dreimal
   so dick. Und die spülen ihre Bohrung mit Wasser.“
8. Becher + Waschbecken → zweiter Becher mit Wasser
9. Salzstreuer + Becher mit Wasser → Becher mit Salzwasser (der Streuer bleibt)
10. Bohrkernbrocken + Becher mit Salzwasser → Becher mit festem Brocken
11. Becher mit festem Brocken → Kowalke → Bohrung läuft; Ort verlassen und wiederkommen → Bohrung ist durch

### C. Material für unten

12. Grubentelefon → Brenner sagt, was fehlt: Schlauch gerissen, Flüssigkeit ausgelaufen, Mirkos Bein darunter
13. Siebert → Materialschein
14. Materialschein + Kapsel der Versorgungsbohrung, Winde → Grubentelefon (Brenner unterschreibt) → Winde →
    Materialschein (unterschrieben)
15. Materialschein (unterschrieben) → Kowalke → Hydraulikschlauch
16. Glykol-Kanister aus der Antarktis mitbringen (Fass „HFC“ ist leer; Kowalke: „HFC ist Wasser mit Glykol.
    Öl darf nicht runter, das brennt.“)

### D. Rettung

17. Lehrring benutzen → Dahlbusch-Bombe benutzen → Kammer
18. Wartungsklappe des Bohrwagens: Hydraulikschlauch + gerissener Schlauch
19. Glykol-Kanister + Tank, Eimer mit Tropfwasser + Tank (beliebige Reihenfolge; erst dann ist der Tank voll)
20. Handpumpe, Kantholz + Stahlbogen, zweimal im Wechsel → Mirko frei
21. Zünderdraht mit Stufenschild nehmen
22. Ausfahren

### E. Schluss

23. Brenners Büro → Bürgschaft von Brenner, Unfallanzeige
24. Zünderdraht mit Stufenschild + Sprengstoffbuch → Eintrag 412: Der Novize von der Antenne hat sechs Wochen
    vorher sechs Zünder zu viel geholt. Gezündet hat vor elf Tagen ein anderer. Wer, klärt sich in Area 52.

B und C sind in beliebiger Reihenfolge lösbar, A ist unabhängig vom Rest.

## Gegenstände des Ortes

| Gegenstand | Woher | Wofür | Bleibt |
|---|---|---|---|
| Sicherung F7 | Materiallager | Antarktis | Antarktis |
| Steigschutzläufer, neu | Kowalke | Antarktis | Antarktis |
| Akku (geladen) | Ladegerät | Antarktis | Antarktis |
| Gewebeband | Werkbank, gegen leere Rolle | Antarktis | Antarktis |
| Leere Rolle | Sieberts Stiftehalter, gegen Becher | Gewebeband | im Ort |
| Becher (in vier Zuständen) | Kaffeeecke | Tonversuch; leer: Sieberts Stiftehalter | im Ort |
| Bohrkernbrocken | Bohrkernkisten | Tonversuch | im Ort |
| Materialschein (leer, unterschrieben) | Siebert | Hydraulikschlauch | im Ort |
| Hydraulikschlauch | Kowalke | Bohrwagen | im Ort |
| Eimer mit Tropfwasser | Kammer | Tank des Bohrwagens | im Ort |
| Kantholz (zwei Stück) | Kammer | Stahlbogen unterbauen | im Ort |
| Zünderdraht mit Stufenschild | Kammer | Sprengstoffbuch; Area 52, Anhörung | Area 52 |
| Bürgschaft von Brenner | Brenner | Area 52, Anhörung | Area 52 |
| Unfallanzeige | Siebert | Area 52, Anhörung | Area 52 |

## Warum die Lösungen in der Wirklichkeit stimmen

Quellton klemmt Bohrgestänge, Salzspülungen hemmen das Quellen; Restauratoren kennen Bentonit aus
Entsalzungskompressen. Wasser-Glykol ist die schwer entflammbare Hydraulikflüssigkeit des Bergbaus (HFC). Die
Dahlbusch-Bombe hat 38,5 cm Durchmesser (Lengede 1963). „Einen Zoll heben, einen Zoll unterbauen“ ist eine
Grundregel der technischen Rettung. HFC besteht etwa zur Hälfte aus Wasser: Glykol und Tropfwasser ergeben
zusammen die richtige Flüssigkeit. Hydraulische Maschinen haben eine Handpumpe für den Notbetrieb. In einem
Sprengplan trägt jedes Bohrloch die Zeitstufe seines Zünders; Stufe 0 ist der Momentzünder.

## Umstellung auf 3D (beschlossen am 25.12.2026)

Der Stil bleibt der deutsche Betrieb der Siebzigerjahre, als Kontrast zur Innenerde; nur Röhre und Zug sind von der
Sekte. Fertig: Werkstor, Werkstatt mit Materiallager (Kowalke), Lohnbüro (Siebert), Maschinenhalle, Kammer mit
Einfahrt (Brenner, Mirko). Danach: Brenners Büro. Dabei ändert sich:

- **Schlauch und Versorgungsrohr:** Der Schlauch passt durch das Rohr, aber unten kann ihn keiner einbauen. Martin:
  „Den bringe ich selbst.“
- **Zwei Brüche an einem Tag** (nicht in einer Woche), wie in `concept/area_52.md`.
- **Unfallanzeige** nennt das Datum (21.) und die Zünderdrähte in der Firste.
- **Fünf Drähte** in der Kammer; das Foto im Büro ist dasselbe Bild wie in der Nahansicht.
- **Schneidrad** wirklich 9 m hoch. Kowalke: Damit wurde die Scheibenhalle gegraben.
- **Einfahrt** aus Martins Sicht durch das Bohrloch statt der zwei Videos.
- **Heben:** Bohrarm, Träger und Kanthölzer bewegen sich als Teile des Raums.
- **Nahansichten** (Tafel, Sprengplan, Sprengstoffbuch, Wartungsklappe, Foto) liegen in ihren Räumen.

## Offen / Ideen

- Stollen 7 hält auf einen zweiten Zugang unter Area 52 zu (`concept/area_52.md`); Rolle im Finale offen.
- Wer 666 vorher war (Beitragsliste).
- Akku als Rätsel weiterhin zu einfach.

## Im Spiel (game/rooms/abc_*.gd, gemeinsamer Zustand in game/rooms/abc.gd)

- Einfahrt aus Martins Sicht durch den Sehschlitz der Bombe (`game/room3d/bomb_ride.gd`): Sie sinkt in der Halle ins Standrohr, dann
  „58 Meter tiefer“, dann kommt sie in der Kammer aus der Firste (`arrive()`). Die Ausfahrt ist eine Blende mit Text.
- Der Akku ist geladen, sobald Martin einmal mit dem Zug weg und wieder da war.
- Die Bohrung ist durch, sobald Martin die Halle bei laufender Bohrung einmal verlassen hat. Kowalke steht ab
  dem Anspringen am Bohrplatz.
- Der Tonversuch braucht zwei Becher nacheinander; Becher lassen sich an der Spüle ausleeren.
- Ohne Brenners Unterschrift kommt der Schein leer wieder herauf. Kowalke lässt Martin erst nach dem Lehrring und
  nur mit Schlauch und Glykol einfahren.
- In der Kammer dreht jeder Hub der Handpumpe Bohrarm und Stahlträger eine Stufe weiter (`_pose()`; Winkel aus kyphi-assets
  `rooms3d/abc_chamber/scene.py`, `lifts()`). Die Wartungsklappe ist eine Nahansicht im Raum. Kanthölzer nimmt Martin einzeln.
  Ohne Zünderdraht fährt er nicht aus, sondern erinnert sich an die Drähte (er braucht ihn in der Anhörung).
