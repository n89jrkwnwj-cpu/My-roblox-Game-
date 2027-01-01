# Dropfall

Team-Shooter für Roblox (bis 16 Spieler): **Blau gegen Rot**, drei Punkte A, B und C einnehmen und halten. Fehlende Spieler ersetzt der Computer, die Bots sehen aus wie echte Spieler.

| Ordner | Inhalt |
|---|---|
| `Spiel/` | **`Dropfall 2.4.rbxl` = das neue Spiel** (ältere Nummern sind alte Fassungen) |
| `Veröffentlichen.md` | **Schritte, Beschreibung und Fragebogen** |
| `Bilder/` | Icon und 3 Vorschaubilder zu Version 2.2 (Icon und Bild 1 mit ChatGPT, Bild 2 und 3 direkt aus dem Spiel), ältere liegen in den `Alt`-Ordnern |
| `Video/` | `Vorschauvideo.mp4` für die Roblox-Seite (28 Sekunden, Version 2.2), ältere in den `Alt`-Ordnern |
| `Quellcode/` | alle Skripte, Bauwerkzeuge und die Werkstatt-Datei |

## Eine Runde
Karte ansehen, Einsatzort wählen, abspringen, im Kreis stehen bleiben, bis der Punkt eurem Team gehört. Jeder gehaltene Punkt bringt laufend Punkte. Wer zuerst 600 hat, gewinnt, spätestens nach 12 Minuten ist Schluss. Danach kommt die nächste Karte, über die man abstimmen kann.

- **PORT MERIDIAN**: Hafenstadt mit Flugplatz, Innenstadt, Containerhafen und Dorf
- **DUST CANYON**: Wüste mit Schluchten

## Neu in 2.4 (27.12.2026, Rückmeldung eines Freundes nach 20 Minuten Spiel)
- **Karten aufgeräumt:** nackte Klötze, schwarze Pfosten und schwebende Teile ersetzt oder entfernt (Trümmerplatten, verbrannte Bäume, Kisten, Felsen)
- **Bots fairer:** weniger Leben, Schaden und Treffsicherheit, langsamere Reaktion, höchstens 2 statt 3 schießen gleichzeitig auf einen Spieler. Dazu passen sie sich an: nach jedem Ausfall milder, nach jedem Abschuss schärfer (`BotEase` in Config)
- **Zielfernrohre:** VX-9 Ranger 2x, Trident 3x, Mammoth 2,5x, Big Iron 2,5x (`optic` in Config)
- **Panzer:** 1000 statt 1300 Leben, Explosion 28 statt 20 Einheiten weit; Hubschrauber unverändert
- Werkzeuge: `k8_reparatur.luau` nach k7 und vor k9, nur einmal pro frisch gebauter Karte; `visiere.luau` nach zusammenbau

## Neu in 2.3 (27.12.2026)

- Fahrzeuge: laufende Panzerketten, viele neue Anbauteile, komplett verkohlte Wracks
- Neue Explosionen mit Feuerball, Rauchsäule und Trümmern, echtes Granatenmodell mit Blinklicht
- Neues Licht auf beiden Karten: tiefe Sonne, schwere Wolken, richtige Schatten
- Behoben: Helikopter hob bei wenig Bildern pro Sekunde nicht ab, man blieb nach der Landung auf Sandsäcken im Fallen hängen, Belohnung ging beim Verlassen verloren, dreifacher Sprung und viele kleine Fehler

## Neu in 2.2

- Fahrzeuge: Scheinwerfer, Bremslichter, Teamfarbe mit Nummer, wippende Antennen, Kanister, Ersatzrad, Raketenbehälter am Heli, Staub, Reifenspuren, Auspuffrauch, verkohlte Wracks
- Karten: eingerichtete Zimmer, Klimageräte, Ampeln, Bänke, Lichterketten, Strommasten, Zelte, Fässer, Schutt, Landeplätze, Risse und Flicken in den Straßen
- Auf dem Handy wird der kleinste Zierkram weggelassen, damit es flüssig bleibt

## Fahrzeuge (neu in 2.1, alle mit Höchstgeschwindigkeit)
| Fahrzeug | Tempo höchstens | Besonderheit |
|---|---|---|
| Jeep | 52 | schnell, wenig Schutz |
| Geschützwagen | 44 | einer fährt, hinten schießt ein Mitspieler oder von selbst ein Soldat |
| Panzer | 25 | Kanone, sehr stabil |
| Helikopter | 68 | fliegt, Bordkanone und Raketen, man kann abspringen |

Zerstörte Fahrzeuge kommen nach 25 bis 70 Sekunden wieder. Die Bots fahren selbst nicht.

## Steuerung
**PC:** W A S D laufen, Umschalt rennen, Maus zielen, Linksklick schießen, Rechtsklick genau zielen, Leertaste springen, C rutschen, R nachladen, G Granate, Q Luftschlag, F Waffe wechseln, E ins Fahrzeug und raus, F im Fahrzeug den Platz wechseln, **M große Karte**, Tab Punktetafel, P Pause (Empfindlichkeit, BACK TO HOME).
**Helikopter:** Leertaste steigt, C sinkt, er fliegt dahin, wo du hinschaust, Linksklick Bordkanone, Rechtsklick Raketen.
**Handy:** links laufen, rechts umschauen, beschriftete Knöpfe, schießt von selbst (abschaltbar).

## Für Änderungen (Claude)
`Quellcode/Werkstatt/Dropfall Werkstatt.rbxl` öffnen, Skripte mit `werkzeuge/sync.py` übertragen, `werkzeuge/pruefen.sh` prüft den Code. Karten: `k0` bis `k6` bauen (`k6_krieg` = Bunker, Ruinen, Wracks), `fahrzeuge.luau` baut die Fahrzeuge, `k9_packen.luau` packt sie nach `ServerStorage.Karten`. `chat_neu.py quelle ziel` macht daraus die fertige Datei (Chat, 16 Spieler). `src/client/Bot.luau` ist ein Testspieler, nur in Studio. `mehrspieler.luau` startet zusätzliche Studio-Fenster und macht das MacBook heiß: nur einmal und nur, wenn nötig.

## Noch nicht geprüft (Stand 27.12.2026)
Neue Fahrzeugknöpfe am Handy, Geschützwagen mit zwei echten Spielern, echtes Handy, Android, Gamepad, viele echte Menschen gleichzeitig (nur 2 Testspieler in Studio), Speichern im veröffentlichten Spiel.
