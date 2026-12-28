# LoxBerry-Plugin „Beschattungswächter“

Version 0.9.52

Drückt in einem einstellbaren Abstand das **A** — den Knopf, der in Loxone die
Sonnenstandsautomatik einschaltet und den sonst nur ein Mensch drücken kann.

* Schickt `/dev/sps/io/<Kennung>/auto` an den Miniserver, wie die App.
* Holt die Zugangsdaten aus der **zentralen LoxBerry-Konfiguration** — kein
  Passwort im Plugin, keines in der Loxone-Projektdatei.
* Nur im eingestellten Zeitfenster und höchstens einmal je Abstand.
* Bis zu **sechs Ziele** — ein Zentralbaustein oder einzelne Rollläden.
* **Rückweg nach Loxone über MQTT** (seit 0.9.31 der Hauptweg, bei einer
  Neuinstallation ab Werk an): alle Werte in jedem Fünfminutentakt, mit
  Lebenszeichen. Der Endpunkt mit Merkwort bleibt für bestehende Anlagen.
* **Befehle aus Loxone** über die gemeinsame Befehlsbrücke (ab Werk aus).
* Misst auf Wunsch die **Wirkung** (`autoActive` und die Position danach) statt
  nur des Rückgabewerts.
* Meldet sich beim **Healthcheck** von LoxBerry.
* Entscheidet **nicht**, ob beschattet wird. Das bleibt Sache der Loxone-Logik.
  Auf Wunsch (ab Werk aus) hält es den Befehl zurück, solange die
  **Ecowitt-Weiche** keine Sonne oder starken Wind meldet.

## Neu in 0.9.52

- **Berichtigt – Meldung nach der Installation:** Solange der Wächter ausgeschaltet oder noch nicht eingerichtet ist, legt er keine LoxBerry-Benachrichtigung mehr an. Bisher kam nach einer Neuinstallation sofort eine Störungsmeldung.
- **Berichtigt – eine Störung, eine Meldung:** Dieselbe Störung wird nur noch einmal gemeldet und ein zweites Mal nur, wenn sie von einer Warnung zu einem Fehler wird. Bisher kam bei jedem weiteren gescheiterten Durchgang eine neue Meldung, weil sich die Zahl im Satz geändert hatte.
- **Berichtigt – ein einzelner Fehlversuch:** Scheitert ein Durchgang einmal, steht das nur im Text. Gemeldet wird ab dem zweiten Fehlversuch in Folge, ab dem dritten als Fehler. Meldung und Healthcheck urteilen jetzt gleich.
- **Berichtigt – Meldung alle fünf Minuten:** Ließ sich der Datenordner nicht beschreiben, etwa weil die Speicherkarte voll war, kam dieselbe Störung in jedem Takt neu. Jetzt bleibt es auch dann bei einer Meldung.
- Ein eingeschalteter Wächter ohne Ziel gilt jetzt als Warnung, nicht mehr als Fehler. Nach der Aktualisierung kommt dafür keine zweite Meldung.
- In den ersten 20 Minuten nach einem Start des LoxBerry und während die `general.json` gerade nicht lesbar ist, kommt keine Meldung, dass der Miniserver nicht erreichbar ist oder fehlt.
- Die Meldung einer Störung an SignalBot kommt jetzt auch, wenn die Ansage ausgeschaltet ist. Bisher unterblieb sie dann.
- **Ansagen und SignalBot:** Steht dieselbe Meldung mehrfach in der Warteliste, geht sie nur einmal hinaus. Was während einer laufenden Ansage dazukommt, geht gleich danach hinaus und bleibt nicht liegen. Tritt dieselbe Störung nach einer Entwarnung bald wieder ein und hält an, kommt die zweite Meldung, sobald die eingestellte Sperre („Dieselbe Meldung frühestens wieder nach“) vorbei ist; bisher blieb sie aus. Wer die Ansage ausschaltet, während eine Meldung noch auf das Ende der Sperre wartet, bekommt sie über SignalBot, sofern das eingeschaltet ist. Ist der MQTT-Broker gerade nicht erreichbar, geht die Meldung an SignalBot hinaus, sobald er wieder da ist; bisher ging sie verloren.
- **Healthcheck bei voller oder gesperrter Speicherkarte:** Lassen sich Daten- oder Konfigurationsordner des Plugins nicht beschreiben, nennt der Healthcheck das jetzt als Warnung.
- **LoxBerry-Benachrichtigung geht nicht mehr verloren:** Nimmt der Webserver des LoxBerry sie gerade nicht an, etwa kurz nach einem Stromausfall, versucht es das Plugin später erneut. Sie zählt im LoxBerry jetzt als Meldung dieses Plugins; bisher zählte sie als Meldung des Systems. Danach richtet sich, ob der LoxBerry dazu eine E-Mail schickt.

## Neu in 0.9.51

- **Healthcheck in allen Plugins gleich:** Der Healthcheck läuft jetzt über ein gemeinsames Modul. Die Meldungen gibt es in Deutsch und Englisch, ein Fehler nennt den Namen des Plugins, und bricht die Selbstprüfung ab, steht das da statt eines Fragezeichens. Neu genannt werden beschädigte Einstellungen und, als Hinweis, fehlende Haken im MQTT-Gateway V2. Eine fehlende Kennung ist kein Fehler mehr, sondern eine Warnung, bei ausgeschaltetem Wächter ein Hinweis.
- Fehlt in der `general.json` die Angabe, ob das MQTT-Gateway von selbst startet (LoxBerry 3.0), gilt es jetzt wie bei LoxBerry selbst als eingeschaltet. Bisher meldete das Plugin dort zu Unrecht, das Gateway sei aus.
- **Berichtigt – kein Durchgang nach einer Aktualisierung:** Der Hinweis, dass der erste Durchgang nach einer Aktualisierung noch aussteht, gilt jetzt höchstens eine halbe Stunde. Danach meldet das Plugin, dass der Wächter noch nicht gelaufen ist. Bisher blieb der Hinweis stehen, auch wenn der Durchgang nie kam.
- **Berichtigt – Miniserver nicht erreichbar:** Kommen die Befehle beim Miniserver nicht an, sagt das Plugin genau das. Bisher stand dort „zuletzt HTTP 0“.
- Ist der gewählte Miniserver im LoxBerry nicht mehr eingetragen, sagt der Healthcheck genau das.
- Wird eine abgebrochene Aktualisierung wiederholt, etwa nach einem Stromausfall, kommen Einstellungen und Daten auf den Stand davor zurück.
- Springt die Uhr des LoxBerry während einer Aktualisierung zurück, ruht der Hintergrundlauf trotzdem bis zu ihrem Ende. Bisher konnte er mitten in der Aktualisierung anlaufen.

## Neu in 0.9.50

- Lässt sich der Merker für eine Störungsansage nicht schreiben, wird das jetzt erkannt. Bisher galt er als geschrieben.
- Der gelbe Kasten über den Reitern zeigt bei ungültigen Angaben zur Sprachausgabe jetzt den Stand, der wirklich gilt (die Ansage ist aus).
- **Berichtigt – Entfernen eines anderen Plugins:** LoxBerry ruft beim Entfernen eines Plugins auch die Entfernungsskripte der Plugins auf, deren Name gleich beginnt. Dieses Plugin prüft jetzt, ob es selbst gemeint ist, und tut sonst nichts.
- Das Entfernungsskript erkennt das LoxBerry-Verzeichnis nur noch an, wenn darin `config/system/general.json` liegt.
- **Neuer Reiter „Schaubild“:** Er zeigt den Sonnenstand mit den Fassaden, das Zeitfenster und den letzten Befehl je Ziel und die Lage von Wächter, Automatiken und Wetter; Abstand, Mindeststrahlung und höchster Wind lassen sich dort einstellen. „A jetzt drücken“ und „Automatiken zählen“ wirken erst, wenn „Regler im Schaubild dürfen schalten“ angehakt ist (ab Werk aus); der Probelauf zeigt vorher, was gesendet würde, und darunter stehen die letzten 20 Befehle.
- Beschriftungen sind mit ihrem Eingabefeld verbunden: Ein Klick auf den Text setzt den Cursor in das Feld, und ein Vorleseprogramm nennt es.
- Kommt ein Eingabewert als Liste statt als Text, antwortet das Plugin mit „400“ und einer Erklärung statt mit einer PHP-Meldung.
- **Neu – Zertifikat des Miniservers:** Ist die Verbindung zum Miniserver verschlüsselt, prüft das Plugin jetzt dessen Zertifikat: anerkannte Stelle und Loxone-Name des Miniservers. Lässt es sich nicht prüfen, verbindet das Plugin wie bisher und meldet es im Protokoll und im Reiter *Test*. Wer das nicht will, wählt unter *Einstellungen* → *Verbindung zum Miniserver* „verschlüsselt, nur mit geprüftem Zertifikat“; dann verbindet das Plugin in diesem Fall nicht, und auch der Fahrbefehl geht nicht hinaus.
- Reiter *Test*: Ist ein Eintrag der Sprachausgabe ungültig, nennt die Prüfzeile ihn samt Grund. Bisher stand dort nur, dass die Ansage aus ist.

## Neu in 0.9.49

- Gemeinsames Sprachmodul 1.5.1 (Beitrag von Liver64, AWM-Abfuhr PR #4): Ist das Plugin Sonos4Lox auf demselben LoxBerry installiert und sind dort Zonen eingerichtet, wird die Sonos-Zone (Sprachausgabe und weitere Ausgabeziele) aus einer Liste gewählt statt von Hand eingetippt. Ohne Sonos4Lox bleibt das Eingabefeld. Ein gespeicherter Zonenname, den Sonos4Lox nicht mehr kennt, bleibt erhalten und wählbar.

## Neu in 0.9.47

- **Themen-Präfix auf einem gemeinsamen Bereich (Entscheidung des Hausherrn 23.11.2026 „Nur gemeinsame Bereiche“):** Ein MQTT-Präfix, das einer der gemeinsamen Bereiche unter `haus/` ist oder darin beginnt (`haus/<bereich>` bzw. `haus/<bereich>/…` für abfahrt, abfuhr, alarm, ansage, anwesenheit, energie, fahrzeug, kalender, klima, pv, raumklima, sonne, speicher, strompreis, szene, tag, tuer, usv, wetter), weisen Speichern im Reiter *MQTT* und das Zurückspielen einer Sicherung jetzt mit Namen ab: Dort liefern die Plugins einander Zustände ohne eigenes Präfix. `haus` allein und andere Präfixe unter `haus/` (etwa `haus/fenster`) bleiben erlaubt; Groß und Klein zählen wie bei MQTT. Ist ein solches Präfix schon gespeichert, ändert sich am Betrieb nichts – das Plugin sendet weiter darunter, nennt es einmal im Protokoll, und der Reiter *Test* zeigt die Zeile „Liegt das Themen-Präfix außerhalb der gemeinsamen Bereiche unter haus/?“ rot. Liste und Texte kommen aus dem gemeinsamen Modul `haus_bereiche.php`.
- **Gespeicherte Einstellungen, die beim Laden nicht gelten (Entscheidung des Hausherrn 23./24.11.2026, Regeln/05 „Lade-Beanstandungen“):** Ungültige Werte der Konfigurationsdatei wurden schon bisher verworfen und im Protokoll und im Reiter *Test* genannt. Ein gelber Kasten über den Reitern nennt jetzt jedes Feld mit gespeichertem und verwendetem Wert, die Selbstprüfung im Reiter *Test* zeigt die Zeile „Gelten die gespeicherten Einstellungen beim Laden so, wie sie gespeichert sind?“ rot, und das Protokoll nennt die Namen einmal je Änderung. Bis 0.9.46 schrieb das Vervollständigen fehlender Einstellungen die bereinigte Konfiguration in die Datei; jetzt schreibt es die gespeicherten Werte und die fehlenden Einstellungen. Speichern behält bei einem genannten Feld, das Sie nicht ändern, den gespeicherten Wert, und die angezeigten Werte übernimmt nur der Knopf „Angezeigte Werte übernehmen“ mit gesetztem Haken. Token und Zugangsdaten erscheinen in keiner Meldung mit ihrem Wert, das Protokoll nennt keinen Wert. Gemeinsames Sicherungsmodul 1.3.0.
- **Merkwort in falscher Form und Vervollständigen (Entscheidung des Hausherrn 24.11.2026):** Ein gespeichertes Merkwort, das nicht die übliche Form hat, gilt jetzt weiter – der unangemeldete Endpunkt nimmt es an, und der gelbe Kasten, der Reiter *Test* und das Protokoll nennen es, ohne seinen Wert zu zeigen. Bis 0.9.46 wurde es verworfen, und jede Adresse im Miniserver bekam „kein Merkwort eingerichtet“. Fehlende Einstellungen werden jetzt auch dann ergänzt, wenn ein anderer gespeicherter Wert ungültig ist; der ungültige Wert bleibt dabei in der Datei stehen und wird weiter genannt.
- **Statusmeldungen an SignalBot (Auftrag des Hausherrn 23.11.2026):** Im Reiter *Einstellungen* steht unter den Sprachansagen der neue Block „Meldungen an SignalBot“, ab Werk aus. Eingeschaltet schickt das Plugin dieselben Anlässe, die es ansagen kann – je Anlass eigener Haken, auch ohne eingerichtete Ansage – als Nachricht über MQTT an das Plugin SignalBot (Thema `haus/meldung/<ordner>`, nie retained; SignalBot ab 0.9.44 mit „Meldungen unter haus/meldung annehmen“ und diesem Ordner unter „Meldungen anderer Plugins annehmen von“). Dieselbe Meldung frühestens wieder nach der eingestellten Sperre (Vorgabe 60 Minuten), „wieder da“ nur nach einer gemeldeten Störung, höchstens 10 Nachrichten je Stunde, darüber eine Sammelzeile; die Nachtruhe stellt SignalBot. Ein Text, der wie ein Zugangsdatum aussieht, geht nicht hinaus. Der Knopf „Testmeldung senden“ prüft den Weg mit Quittung, die Zeile darunter nennt die letzte. Gemeinsames Modul `meldung.php`, Texte im Abschnitt `[SIGNALMELDUNG]`.

## Neu in 0.9.46

- Gemeinsames Sprachmodul 1.5.0 (Entscheidung des Hausherrn 22.11.2026): Die Nachtruhe der Ansagen kann an Nicht-Schultagen (Samstag, Sonntag, Feiertage, Ferien) später enden. Neues Feld „Nachtruhe an Nicht-Schultagen bis“ bei „Wann gesprochen wird“, ab Werk leer: Dann gilt die Zeit, die im Plugin Ferien und Feiertage eingestellt ist (MQTT-Thema `haus/ansage/nachtruhe_frei_bis`); ohne sie endet die Nachtruhe wie an Schultagen. Ob heute ein Schultag ist, sagt `haus/kalender/heute/frei` (nur bei `haus/kalender/datum` = heute); ohne diese Aussage zählen nur Samstag und Sonntag. Dringende Ansagen übergehen die Nachtruhe wie bisher. Ohne Vorgabe und ohne eigene Zeit ändert sich nichts.
- Reiter Test: neue Zeile zum Ende der Nachtruhe an Nicht-Schultagen (Quelle der Zeit, Art des heutigen Tages).
- Die wartende Ansage einer Störung kommt an Nicht-Schultagen erst nach dem späteren Ende der Nachtruhe.

## Neu in 0.9.45

- Die Kopfzeile zeigt jetzt die installierte Fassung, einheitlich in allen Plugins.

## Neu in 0.9.44

- **Behoben – Takt lief während des Updates:** Während einer Aktualisierung ruht jetzt der Fünf-Minuten-Takt. Bis 0.9.43 lief er in der Lücke zwischen dem Löschen der alten Fassung und `postinstall.sh` und legte im Datenordner unter anderem `.befund`, `.meld_mqttgw` und `befehle/` neu an. Ist die Marke eine Stunde oder älter, liegt sie in der Zukunft oder enthält sie keine Unixzeit, gilt sie nicht, damit eine abgebrochene Aktualisierung den Takt nicht dauerhaft stilllegt. Alle Plugins dieser Reihe fragen die Marke mit demselben Block ab. Es wirkt schon beim Update auf diese Fassung, denn der Installer legt die Takte der neuen Fassung vor der Lücke an, und das `preupgrade.sh` der neuen Fassung legt die Marke an. Gemessen in einer Nachstellung des Update-Ablaufs auf dem Arbeitsrechner (WSL); am Gerät nicht gemessen.
- **Geändert – Befehlsbrücke 1.0.3:** Während einer Aktualisierung legen Wächter und Start der Befehlsbrücke nichts mehr an. Bis 1.0.2 entstanden in der Lücke `befehle/`, die Optionsdateien und die Sperrdatei, bevor die Marke den Start abwies. Gemessen in einer Nachstellung auf dem Arbeitsrechner (WSL); am Gerät nicht gemessen.
- **Geändert – Prüfung der Sprachausgabe über das gemeinsame Sprachmodul 1.4.4:** Die Einstellungen der Sprachausgabe in der Konfiguration prüft jetzt das gemeinsame Modul. Unbekannte Einträge werden wie bisher verworfen und genannt. Ist die Einstellung der Sprachausgabe ungültig, bleibt die Sprachausgabe jetzt aus; bis 0.9.43 galt dann die Vorgabe (ab Werk an). Protokoll und Reiter „Test“ nennen verworfene und jeden ungültigen Eintrag mit den gemeinsamen Sätzen des Moduls; der Protokollsatz über die Einstellungen, für die die Vorgaben gelten, nennt die Sprachausgabe nicht mehr. Ein Sprachtext, den nur die frühere eigene Prüfung brauchte, ist entfallen. Gemessen mit Handproben auf dem Arbeitsrechner unter PHP 7.4 und 8.4 (gültiger Block, unbekannter Eintrag, ungültiger Wert, beides, ohne Block); am Gerät nicht gemessen.

## Neu in 0.9.43

- **Verhalten geändert – unbekannter Eintrag im Block der Sprachansagen:** Steht in den gespeicherten Einstellungen im Block `tts` ein Eintrag, den diese Fassung nicht kennt (etwa aus einer Bearbeitung von Hand), wird nur dieser Eintrag verworfen und mit seinem Namen gemeldet (im Protokoll und im Reiter „Test“), nie mit seinem Wert. Die übrigen Einstellungen der Sprachansagen gelten weiter, und die hinterlegten Sprechtoken bleiben erhalten, auch beim Zurückspielen einer Sicherung. Bisher wurde in diesem Fall der ganze Block verworfen: Es galt die Werkseinstellung der Sprachansagen, und nach dem Zurückspielen waren die Sprechtoken leer. Beim nächsten Speichern fällt der unbekannte Eintrag aus der Datei weg. Ein ungültiger Wert eines bekannten Eintrags weist den Block weiterhin als Ganzes ab. Steht ein solcher Wert in einer Sicherungsdatei, wird die ganze Datei abgewiesen, die Einstellungen bleiben unverändert, und die Meldung nennt den Eintrag und den Grund; bisher stand dort nur „Die Sprachansagen ließen sich nicht speichern.“ Gemessen auf dem Arbeitsrechner unter PHP 7.4 und 8.4 an einer nachgestellten Konfiguration und Sicherung; am Gerät nicht gemessen.
- **Einstellungen sichern und zurückspielen mit dem gemeinsamen Sicherungsmodul 1.2.11 statt 1.2.9:** Neu in 1.2.10 ist, dass ein leerer Wert auch in einem Teil der Sicherung, der nur aus einem einzelnen Wert besteht (etwa einem Zugangsschlüssel in einer eigenen Datei), einen gesetzten Wert nicht mehr überschreibt; er bleibt stehen und wird in der Meldung genannt. Dieses Plugin führt keinen solchen Teil; an seinem Verhalten ändert sich dadurch nichts. Gemessen mit dem Prüfstand auf dem Arbeitsrechner unter PHP 7.4 und 8.4 (3 Vorfassungen zurückgespielt). Am Gerät nicht gemessen.
- **Sicherungsmodul 1.2.11:** Wandelt ein Plugin beim Zurückspielen eine Sicherung aus einer Textdatei um, sagt die Meldung das jetzt mit einem gemeinsamen Satz, und Mängel darin werden in allen Plugins mit denselben Bezeichnungen genannt. Dieses Plugin wandelt keine Textdateien um; an seinem Verhalten ändert sich dadurch nichts. Gemessen mit dem Prüfstand auf dem Arbeitsrechner unter PHP 7.4 und 8.4. Am Gerät nicht gemessen.

## Neu in 0.9.42

- **Verhalten geändert – Einstellungen sichern und zurückspielen mit dem gemeinsamen Sicherungsmodul 1.2.9 statt 1.2.2:**
  - Eine Sicherungsdatei, die ein Editor mit einer unsichtbaren Markierung am Anfang (UTF-8-BOM) gespeichert hat, wird jetzt gelesen wie ohne sie. Bis 0.9.41 wurde sie als nicht lesbare Sicherung abgewiesen.
  - Einträge der geltenden Einstellungen, die diese Fassung nicht kennt (etwa aus einer Bearbeitung von Hand), fallen beim Zurückspielen weiter weg, werden jetzt aber mit ihrem Namen genannt, nie mit ihrem Wert. Bis 0.9.41 fielen sie still weg.
  - Jede unbekannte Einstellung wird in der Meldung genau einmal genannt.
  - Die übrigen Neuerungen der Modulfassungen bis 1.2.9 betreffen Fähigkeiten, die dieses Plugin nicht nutzt; an ihm ändert sich dadurch nichts.
- **Knopf „Dokumentation“:** `plugin.cfg` nennt jetzt `WEBSITE=` mit diesem Repository; LoxBerry übernimmt die Adresse bei der Installation und zeigt sie in der Plugin-Verwaltung als Knopf.
- Sicherungen der früheren Fassungen werden weiter angenommen wie bisher; gemessen mit dem Prüfstand auf dem Arbeitsrechner unter PHP 7.4 und 8.4, der über einen Webserver die echten Knöpfe drückt und 3 Vorfassungen zurückspielt. Am Gerät nicht gemessen.

## Neu in 0.9.41

- **Verhalten geändert – Einstellungen sichern und zurückspielen nach der gemeinsamen Vorlage:** Die Knöpfe „Einstellungen sichern“ und „Einstellungen zurückspielen“ arbeiten jetzt mit demselben Sicherungsmodul (1.2.2) wie die übrigen Plugins dieser Reihe.
  - Das Kennzeichen `beschattungswaechter` steht seit 0.9.11 im Kopf jeder Sicherung, wurde aber bis 0.9.40 nicht gelesen. Jetzt wird eine Datei eines anderen Plugins und eine Datei ohne Kennzeichen als Ganzes abgewiesen. Sicherungen aus 0.9.10 hatten keinen Kopf; sie wurden schon bisher abgewiesen.
  - Eine Einstellung, die diese Fassung nicht kennt, wird nicht übernommen und mit ihrem Namen gemeldet, nie mit ihrem Wert – oben in der Datei und in den Blöcken der Sprachansagen. Die übrigen Einstellungen werden zurückgespielt. Bisher wies ein unbekannter Name die ganze Datei ab.
  - Ein leerer Wert in der Sicherung überschreibt keinen bestehenden; der bisherige Wert bleibt, und die Meldung nennt den Namen. Bisher galt das nur für das Merkwort.
  - Fehlt einer Sicherung eine Einstellung, die ihre Fassung noch nicht kannte, behält diese ihren geltenden Wert, und die Meldung nennt sie. Bisher galt für die Wetter- und Sonnenstand-Einstellungen (`wetter_ein`, `wetter_token`, `sonne_min`, `wind_max`, `sonne_ein`, `fassade` … `fassade6`) die Vorgabe, und die Sprachansagen behielten ihren Wert ohne Meldung.
- **Verhalten geändert – Zurückspielen nur mit Haken:** Zwischen dem Feld für die Sicherungsdatei und dem Knopf „Einstellungen zurückspielen“ steht ein Haken „Ja, die geltenden Einstellungen durch die Sicherung ersetzen“, ab Werk aus. Ohne ihn wird die Datei nicht gelesen und nichts geändert, und die Meldung sagt es. Haken, Text und die Prüfung der hochgeladenen Datei (über das Formular gekommen, höchstens 256 KB) kommen aus dem gemeinsamen Sicherungsmodul und sind in allen Plugins dieser Reihe gleich.
- Unverändert: Eine Datei mit einem unzulässigen Wert ändert gar nichts, alle Beanstandungen werden genannt. Das Merkwort und das Wortzeichen der Ecowitt-Weiche gehören in die Datei, die Sprechtoken nicht; eine Datei mit Sprechtoken wird abgewiesen. Die Zweitschrift zieht mit, eine geänderte Verbindung zum Miniserver steht im Protokoll, MQTT und die Befehlsbrücke folgen der zurückgespielten Einstellung, und die Meldung sagt, wann der Wächter mit den zurückgespielten Einstellungen arbeitet.
- Berichtigt: Der Reiter *Einbindung in Loxone* sagte, das MQTT-Gateway lege die Virtuellen Eingänge selbst an. Das ist nicht gemessen; der Text sagt jetzt, dass man sie in Loxone Config mit genau dem Namen aus der Tabelle anlegt.
- Am Gerät nicht gemessen. Gemessen wurde mit einem Prüfstand unter PHP 7.4 und 8.4 auf dem Arbeitsrechner, der über einen Webserver die echten Knöpfe drückt, mit den Sicherungen aller Vorfassungen von 0.9.10 bis 0.9.40.

## Neu in 0.9.40

- **Verbindung zum Miniserver wie LoxBerry:** Im Reiter *Einstellungen* steht unter dem Miniserver die Auswahl *Verbindung zum Miniserver* mit *wie LoxBerry*, *unverschlüsselt* und *verschlüsselt (TLS)* (Schlüssel `tls` in `beschattung.json`: `"auto"`, `0`, `1`; jeder andere Wert wird abgewiesen, im Formular wie beim Zurückspielen einer Sicherung). *Wie LoxBerry* verbindet verschlüsselt, wenn `general.json` den Miniserver mit `Preferhttps` 1 oder `Transport` `https` führt, und nimmt dann `Porthttps` (fehlt er oder ist er ungültig: 443), sonst `Port` (fehlt er: 80). Das gilt für den Befehl, die Projektdatei und jeden gelesenen Zustand, weil alle drei seit dieser Fassung über denselben Abrufweg gehen. Verschlüsselt wird die IP-Adresse aus der LoxBerry-Konfiguration angesprochen; das Zertifikat des Miniservers lautet auf einen Namen unter `dyndns.loxonecloud.com` und wird deshalb nicht geprüft (dieselbe Abwägung wie im Dashboard-Plugin 0.9.44).
- Neue Installationen und bestehende Anlagen beginnen mit *wie LoxBerry*: fehlt der Schlüssel, wird die Konfiguration mit `"auto"` vervollständigt. Wer ausdrücklich *unverschlüsselt* wählt (`tls` 0), behält das; führt der LoxBerry den Miniserver mit https, sind die Zeile *Verbindung zum Miniserver* in der Übersicht und die Zeile *Passt die Verbindungsart zum LoxBerry?* im Reiter *Test* rot, mit dem Rat, auf *wie LoxBerry* zu stellen, und das Protokoll nennt den Widerspruch einmal je Lauf, höchstens einmal je Stunde. Eine Sicherung aus 0.9.39 oder früher trägt den Schlüssel nicht; beim Zurückspielen bleibt die geltende Verbindung stehen.
- **Umleitung auf https:** Antwortet der Miniserver mit 301, 302, 307 oder 308 und einer https-Adresse, steht das als eigene Zeile im Protokoll („Der Miniserver verlangt eine verschluesselte Verbindung (HTTP 308, Umleitung auf https) …“), ebenfalls höchstens einmal je Stunde; der Fehler beim Senden und die Zeile im Reiter *Test* nennen die Umleitung statt eines leeren „HTTP 308“. Gefolgt wird ihr nicht. Anlass: seit der Firmware 17.3 leitet ein Miniserver mit Pflicht zu https jede Anfrage an `http://<IP>:80` mit 308 auf eine Adresse unter `dyndns.loxonecloud.com` um; das Plugin baute bis 0.9.39 immer `http://<IP>:<Port>` und bekam nur „HTTP 308“ zurück.
- Der Reiter *Test* fragt beim Öffnen den Miniserver über genau diesen Weg (`jdev/cfg/api`, ohne Zugangsdaten) und zeigt einen Haken nur, wenn er antwortet.
- Geprüft in einem Prüfstand auf dem Arbeitsrechner unter PHP 7.4, 8.4 und 8.5, mit und ohne curl, mit einer `general.json` wie am LoxBerry gemessen; auf einem LoxBerry ist diese Fassung noch nicht installiert.

## Neu in 0.9.39

- Gemeinsames Sprachmodul 1.4.3: Als LoxBerry-Wurzel aus `LBHOMEDIR` gilt für die Sprachausgabe nur noch ein Ordner mit `config/plugins`, `data/plugins` und `config/system/general.json`; bis 1.4.2 genügte `config/system`, und ein Prüfstand oder Rest mit diesem Ordner wurde wie ein LoxBerry gelesen. Auf einem LoxBerry ändert sich nichts.

## Neu in 0.9.38

- Miniserver-Passwort mit Sonderzeichen: Das Plugin meldet sich jetzt mit dem Klartext aus `Admin_raw`/`Pass_raw` der LoxBerry-Einstellungen an. Bisher nahm es die für Adressen kodierte Form (aus `!` wurde `%21`), und der Miniserver antwortete mit HTTP 401 (Issue #2). Fehlen die Klartextfelder, wird die kodierte Form zurückgewandelt.

## Neu in 0.9.37

- Gemeinsames Sprachmodul 1.4.2: Wird eine Ansage bewusst nicht gesprochen (gerade eben schon gesagt, gesperrt oder Ruhezeit), steht das im Protokoll jetzt so – und nicht mehr als Fehler.

## Neu in 0.9.36

- **Update:** Scheitert die Sicherung oder die Marke, bricht das Update ab und die bisherige Fassung bleibt.
- **Sprechtoken:** Ein von Hand eingetragenes Alexa- oder Google-Token wird nicht mehr vom Token des Nachbar-Plugins überschrieben.
- **Formular:** Ein beanstandeter Tafel- oder HomePod-Name bleibt zur Korrektur im Feld stehen.

## Neu in 0.9.35

* **Ansagen auch auf den offenen Dashboard-Tafeln, ab Werk an.** Mit Dashboard ab 0.9.40 und einer offenen Tafel kommt jede Ansage dieses Plugins auch dort an: Gong, Sprache und der Text groß. Ohne Dashboard oder ohne offene Tafel wird das Ziel ohne Fehler übergangen. Ausschalten: Reiter *Einstellungen*, Haken „Auch auf offenen Dashboard-Tafeln ansagen“; ein gespeichertes Aus bleibt. Es gelten dieselben Regeln wie für die Lautsprecher.
* **Berichtigt:** Der Hinweis unter „Nachtruhe einhalten“ sagte das Gegenteil dessen, was das Plugin tut. Es spricht in der Nachtruhe nie, auch keine Störung; sie wird gemerkt und danach angesagt.
* **Berichtigt:** Auf einem englischen LoxBerry steht in den Testzeilen nicht mehr das deutsche „keine Antwort“.
* **Gemeinsame Sprachausgabe 1.4.0.** Einstellungen und ein gespeichertes Aus bleiben, wie sie sind; am Gerät ist nichts einzurichten.

## Neu in 0.9.34

**Ab dieser Fassung sind die Sprachansagen ab Werk an, auch nach einem Update, wenn Sie die Ausgabeart nie gespeichert haben.** Eine gespeicherte Einstellung bleibt, wie sie ist, auch „aus“. **Ausschalten:** Reiter *Einstellungen*, Abschnitt *Sprachansagen*, Ausgabeart **„aus“** wählen und speichern; das bleibt auch nach jedem weiteren Update aus.

* **Was angesagt wird:** die Beschattung ließ sich nicht scharfstellen oder ein Ziel antwortet nicht. Das passiert morgens um 6 Uhr; gesprochen wird erst nach der Nachtruhe und nicht vor 7:30 Uhr (einstellbar). Ist die Störung bis dahin behoben, entfällt die Ansage.
* **Wohin:** ab Werk zugleich Loxone Music Server (braucht seine Adresse), Google-Lautsprecher über Chromecast4lox (braucht dort ein Standardgerät oder hier den Namen) und Amazon Echo über Alexa-NG. Ein Ziel, das nicht bereitsteht, wird ohne Fehler übergangen; der Abschnitt *Sprachansagen* sagt, was ihm fehlt. Das Sprechtoken der beiden Plugins müssen Sie nicht abschreiben: Es wird übernommen, in der Konfiguration gespeichert und nachgezogen; ein von Hand eingetragenes bleibt.
* **Wann nicht:** Nachtruhe 22 bis 7 Uhr (einstellbar, wird nicht nachgeholt), dieselbe Ansage höchstens einmal in 30 Minuten (einstellbar) und solange Loxone das retained MQTT-Thema `haus/ansage/ruhe` auf 1 setzt. Die Testansage spricht immer. Ausgabeart, Ziele und Regeln reisen in der Sicherung mit, das Sprechtoken nie.
* **Der Minutenlauf wartet nicht auf Lautsprecher:** Gesprochen wird in einem eigenen Vorgang.
* **Berichtigt:** Der Leser der Haus-Themen hat jetzt auch beim Lesen eines Pakets eine feste Frist. Meldungen im LoxBerry-Benachrichtigungszentrum gingen aus dem regelmäßigen Lauf verloren, das ist behoben.


## Neu in 0.9.33

Pflegefassung der Nachtwelle (29.10.2026), ohne neue Funktion und ohne Änderung am Verhalten:

* **Befehlsbrücke 1.0.2** (gemeinsame Stammfassung). Die Vorlage der MQTT-Befehle (`VQ_Beschattungswaechter_MQTT.xml`) kommt jetzt wie die Ausfuhren
  der Loxone Config mit Windows-Zeilenenden (CRLF). Titel, Adresse und Befehle sind unverändert, ein
  Neuimport ist nicht nötig.
* **Reiter Test, neue Zeile „Gateway V2: sind alle Datenpunkte der Hakenliste angehakt?“** Unter MQTT-Gateway V2
  liest das Plugin `config/system/subscriptions.json` und nennt jeden Datenpunkt der Hakenliste (Reiter MQTT),
  der dort nicht angehakt ist, und jeden, bei dem „Noncached“ nicht stimmt (`status/ok` und `ziele` brauchen es, die übrigen nicht).
  Unter Gateway V1 und bei ausgeschalteter MQTT-Veröffentlichung heißt die Zeile „trifft nicht zu“.

## Neu in 0.9.32

* **Das A heißt auch am einzelnen Rollladen `auto`.** Gemessen am 26.10.2026 an einem Rollladen: `autoshade/1`
  antwortet mit 200, die Automatik bleibt aber aus; `auto` schaltet sie ein. Die Ziele 2 bis 6 tragen ab Werk
  jetzt `auto`.
* **Übergang:** ein gespeichertes Ziel mit genau `autoshade/1` wird beim Update (Konfiguration und
  Zweitschrift) und beim Zurückspielen einer älteren Sicherung zu `auto`; je Ziel steht einmal eine Zeile im
  Protokoll („Ziel N: Befehl autoshade/1 → auto (gemessen: autoshade/1 wirkt nicht)“). Andere Befehle bleiben,
  wie sie sind.

## Neu in 0.9.31

* **MQTT ist der Hauptweg** (Entscheidung 3): jeder Takt schickt alle Themen, nicht nur nach einem Befehl; neues
  flüchtiges Thema `alter` (Sekunden seit dem letzten Befehl); `scharf`/`automatiken` tragen ohne Zählung **-1**
  statt eines Strichs (das löst die Entscheidung vom 29.09.2026 ab); Namenstabelle mit den Gateway-Namen
  (`beschattung_status_zaehler` …) im Reiter „Einbindung in Loxone“, Hakenliste für Gateway V2 mit „Noncached“ für
  `status/ok` und `ziele`. Bei einer Neuinstallation ist MQTT ab Werk an; eine bestehende Anlage behält ihre
  Einstellung (Hinweis beim Update).
* **HTTP-Lesezweig hinter einem Haken** (`endpunkt_ein`): bei einer Neuinstallation aus, nach einem Update an;
  `jetzt`, `pruefen` und der Selbsttest bleiben hinter dem Merkwort.
* **Befehlsbrücke 1.0.1**: Tasten `beschattung/befehl/jetzt` (das A – wirkt nur bei eingeschaltetem Wächter) und
  `…/pruefen` (Automatiken zählen); Haken „Befehle über MQTT annehmen“ ab Werk aus; neue Abhängigkeit
  `mosquitto-clients`.
* **Zählen im Zeitfenster alle 15 Minuten**, auch ohne Befehl (nur `autoActive`, höchstens 40 Jalousien).
* **Anwesenheit** (ab Werk aus): meldet der BLE-Scanner NG, dass niemand zu Hause ist, drückt der Takt nach einer
  Frist einmal je Abwesenheit das A, ohne den Abstand abzuwarten.
* **Jalousie-Bausteine vorschlagen**: Knopf im Reiter Einstellungen (liest die Projektdatei, speichert nichts).
* Korrekturen: Reiter Test misst nur, wenn er ausdrücklich geöffnet ist; halbe Zielzeilen in beiden Richtungen;
  Wortzeichen der Ecowitt-Weiche als Passwortfeld; Knopf „Protokoll leeren“; eigene Wikiseite; Cron als root gibt an
  loxberry ab, ein root-eigenes `lauf.lock` wird gemeldet; liegengebliebene Aktualisierungsmarke gilt nur 3600 s;
  der Stand wird nach der Sperre frisch gelesen.
* Musterprojekt: Seite „Beschattungswächter“ mit 35 Zeilen – Virtuelle Eingänge des Gateways, Ausfallerkennung am
  Lebenszeichen (Analogwertvalidierung, 1500 s), Befehle am Ausgang „LoxBerry MQTT-Gateway“.
* Der Automatik-Designer der Loxone-App kann „auto“ ebenfalls zeitgesteuert schicken – ohne Zeitfenster, Abstand,
  Wetter, Sonne, Anwesenheit und Wirkungsmessung.

## Neu in 0.9.30

Reiter „Einbindung in Loxone“: Vollausstattung aus dem LoxBerry-Plugins Musterprojekt mit einem Bild und
Schritt-für-Schritt-Anleitung – „Werte, Meldungen und Befehle“ mit 32 statt 12 Zeilen, dazu der Befehl
„BW Automatiken zählen“ (nur mit Haken „Die Wirkung messen“) und der Anlass „Beschattung beginnt“.

## Neu in 0.9.29

Reiter „Einbindung in Loxone“ zeigt ein Bild der Bausteine aus dem gemeinsamen Musterprojekt und
verlinkt die Projektdatei; die Baustein-Liste ist die dort in Loxone Config gebaute.

* Unter der Baustein-Liste (Schritt 5) steht das Bild der Seite „Beschattungswächter“ aus dem
  [LoxBerry-Plugins Musterprojekt](https://github.com/timanders22/LoxBerry-Plugins-Musterprojekt); das Bild liegt im Plugin,
  nachgeladen wird nichts. Config kürzt lange Bausteinnamen, die vollen Namen stehen in der Tabelle.
* **Baustein-Liste neu (12 feste Zeilen):** eine Zeile = ein Baustein, nur die Hauptvariante, so wie
  im Musterprojekt gebaut und verbunden. Bisher stand je Feld der Vorlage „Beschattungswächter“ und
  je Befehl der Vorlage „Beschattungswächter Befehle“ eine Zeile da (ab Werk 22). Jetzt nur die
  Eingänge `BW LAUFALTER`, `BW FEHLER`, `BW AUTOMATIKEN` und `BW SCHARF`, die Meldungen und der
  Befehl `BW Befehl jetzt senden` an der Taste „BW Befehl jetzt“. „BW Automatik abgeschaltet“ ist
  jetzt der Baustein „Größer“ (bisher „Analogkomparator“), dazu ein Hinweis unter der Tabelle.
* Gerendert unter PHP 7.4, 8.4 und 8.5, nicht am Gerät angesehen.

## Neu in 0.9.28

Baustein-Liste in der Schreibweise des Leitungswerkzeugs.

* **Baustein-Liste (Reiter Einbindung in Loxone):** Die Spalte „Eingänge verbinden mit“ nennt die
  Quellen in fester Form: `Ausgang von #13` statt „Eingang = #13 (LAUFALTER)“ (der Feldname steht im
  Namen der Zeile #13), `Ausgang der einzigen Quelle (#18)` an der Benachrichtigung. Der Baustein heißt
  „ODER“ wie in Loxone Config. Der eigene Taster bleibt in Worten. Gleiche Bausteine, gleiche Verbindungen.
* Gerendert unter PHP 7.4, 8.4 und 8.5, nicht am Gerät angesehen.

## Neu in 0.9.27

Kopf wie alle Hausplugins: Statusübersicht über den Reitern, Zusammenfassung oben im ersten Reiter.

* **Statusübersicht über den Reitern:** Wächter ein/aus (das Plugin hat keinen Dienst, ein Cron läuft alle
  5 Minuten), gewählter Miniserver, zuletzt gesendet, zuletzt angenommen, Fehler in Folge – aus der
  Konfiguration und `stand.json`, ohne Anfrage an den Miniserver.
* **Zusammenfassung** des Plugins in einem grünen Kasten oben im Reiter Einstellungen.
* Nur Oberfläche; gerendert unter PHP 7.4, 8.4 und 8.5, nicht am Gerät angesehen.

## Neu in 0.9.26

Baustein-Liste zum Nachbauen (Nachzug B: X-8, Hausregel A4).
Gemessen mit der gerenderten Oberfläche unter PHP 7.4 und 8.5 gegen die mitgelieferten Vorlagen; nicht am Gerät.

* **Baustein-Liste vollständig:** Schritt 5 im Reiter „Einbindung in Loxone“ heißt jetzt „Komplette Baustein-Liste zum
  1:1-Nachbauen“ und führt in einer durchnummerierten Liste (# | Baustein (Typ) | Name (Vorschlag) | Parameter |
  Eingänge verbinden mit) den HTTP-Eingang „Beschattungswächter“ mit allen Feldern (Suchtext, Anzeigename, Min/Max),
  die Meldungen in der Logik wie bisher und den Ausgang „Beschattungswächter Befehle“ mit seinen Befehlen samt Adresse
  und einem Taster als Bedienbeispiel. Die Eingänge der Logik verweisen jetzt auf die Zeilennummer der Felder
  (z. B. „I1 = #12, I2 = #11“). Adresse und Merkwort stehen fertig eingesetzt.
* **In Loxone:** nichts zu tun.

## Neu in 0.9.25

Sonne-1 aus der Verbesserungsliste (`Pruefung-Durchgang-2026-09-29/VERBESSERUNGEN_OFFEN.md`, Abschnitt D, Entscheidungen 16 und 19).
Gemessen mit einer Fensterbilanz- und Broker-Attrappe unter PHP 7.4, 8.3 und 8.5; nicht am Gerät.

* **Sonnenstand aus der Fensterbilanz (ab Werk aus):** Mit dem Haken „Sonnenstand
  nutzen“ und je Ziel den Fassaden-Ausrichtungen (z. B. `90` oder `90,270`) lässt
  der Wächter das „A drücken“ für ein Ziel weg, wenn die Fensterbilanz für keine
  seiner Fassaden Sonne meldet – und holt es nach, sobald Sonne kommt.
  Voraussetzung: Fensterbilanz ab 0.12.12 mit eingeschaltetem „Sonnenstand für
  andere Plugins“ (MQTT `haus/sonne/…`).
* **Quellenausfall:** Fehlt der Satz, ist er älter als 15 Minuten oder kommt aus
  der Zukunft, oder fehlt die Fassade darin, wird wie bisher gedrückt. Der Reiter
  Test zeigt die Quelle und je Ziel, was der Takt täte.
* Ein kleiner Begleitprozess hört die Fensterbilanz mit, erneuert sich mit jedem
  Takt und endet beim Abschalten (spätestens nach 7 Minuten). Ohne Haken läuft er
  nicht.
* `jetzt` (Knopf und Endpunkt) fragt den Sonnenstand nicht. Ältere Sicherungen
  bleiben zurückspielbar.

## Neu in 0.9.24

Verbesserungen aus dem Durchgang (Verbesserungsliste
`Pruefung-Durchgang-2026-09-29/VERBESSERUNGEN_OFFEN.md`, Entscheidungen 16 und 19).
Gemessen unter PHP 7.4 und 8.5; nicht am Gerät. Dienst und Takt sind unverändert.

* Ein **leeres MQTT-Thema** wird beanstandet statt still durch `beschattung`
  ersetzt; gespeichert wird dann nichts, auch nicht der Haken.
* Eine leere oder kaputte **Miniserver-Wahl** wird beanstandet, sofern LoxBerry
  Miniserver kennt.
* Still berichtigt wird nur Leerraum am Rand.
* Beanstandete Felder sind zusätzlich für Bildschirmleser markiert
  (`aria-invalid`).

## Neu in 0.9.23

Verbesserungen aus dem Durchgang vom 30.09.2026 (Verbesserungsliste
`Pruefung-Durchgang-2026-09-29/VERBESSERUNGEN_OFFEN.md`). Gemessen an Attrappen
für Miniserver und Ecowitt-Weiche unter PHP 7.4, 8.3 und 8.5; nicht am Gerät.

* **„Zählen“ nimmt dieselbe Sperre wie der Takt.** Läuft gerade ein Takt, wird
  nicht gezählt, und die Seite sagt es; bis 0.9.22 konnten sich beide in die
  Quere kommen.
* **Die Kachel „zuletzt gesendet“ zeigt die Wirkung** – bei eingeschalteter
  Wirkungsmessung: ob und wann sich die Position der Rollläden danach geändert
  hat (bis 30 min nach dem Befehl).
* **Neu, ab Werk aus: Wetter aus der Ecowitt-Weiche.** Ein fälliger Befehl wird
  zurückgehalten, wenn die Sonne unter der Schwelle (Vorgabe 120 W/m²) liegt oder
  Wind bzw. Böe über `wind_max` (Vorgabe 0 = nicht prüfen). Kommt 10 min lang
  kein brauchbarer Wert, gilt das bisherige Verhalten; der Reiter Test und
  höchstens stündlich das Protokoll sagen es. Gilt nur im Takt, nicht für „jetzt“.
* **Nach einer Beanstandung wird nichts gespeichert** – auch die übrigen Felder
  nicht. Die eingetippten Werte stehen wieder im Formular, das Feld ist markiert.
* „Einstellungen sichern“ warnt, wenn die Sicherung beim Zurückspielen abgewiesen
  würde (`_warnung` mit den Namen). Sicherungen aus 0.9.22 bleiben zurückspielbar.

## Neu in 0.9.22

Durchgang vom 30.09.2026 (Code und MQTT, Oberfläche und Installer). Befunde
mit Datei:Zeile: `Pruefung-Durchgang-2026-09-29/Beschattungswaechter_BEFUNDE_UND_VERBESSERUNGEN.md`.

**Was in Loxone anders ankommt – bitte ansehen, wenn `fenster` oder `aktiv`
verdrahtet sind:**

* `aktiv`, `ziele` und `fenster` gehen jetzt nach jeder Änderung und
  spätestens alle 30 Minuten hinaus – auch nach dem Speichern und außerhalb
  des Zeitfensters (`fenster` dann 0). Bis 0.9.21 gingen sie nur zusammen mit
  einem Befehl hinaus; nachts stand `fenster` in Loxone auf dem letzten Wert,
  und nach „aus“ blieb `aktiv 1` im Broker stehen.
* `scharf` und `automatiken` ohne Messung: `-` statt `-1`.
* Der Endpunkt meldet `OK=0`, sobald der letzte Durchgang älter als 15 Minuten
  ist (neues Feld `LAUFALTER` hinten an der Zeile). `ALTER` zählt weiter die
  Zeit seit dem letzten Befehl und ist nachts regulär lang – die Baustein-Liste
  (B1) hängt die Ausfallerkennung jetzt an `LAUFALTER`, nicht an `ALTER`.
* Vor dem ersten Durchgang antwortet der Endpunkt mit HTTP 503.
* Die Befehlsvorlage trägt `http://` in der Adresse wie alle anderen Vorlagen.

**Weiter**

* Jedes Absenden endet mit einer Umleitung: F5 würfelt kein neues Merkwort und
  schickt keinen zweiten Befehl an den Miniserver.
* Fehlt der eingestellte Miniserver im LoxBerry, sagt die Seite es, und ein
  Speichern stellt nie still auf Miniserver 1 um.
* Der Knopf „jetzt“ nimmt dieselbe Sperre wie der Takt und schreibt denselben
  Stand.
* Beim Präfixwechsel und beim Abschalten von MQTT räumt das Plugin die alten
  Themen ab; die Abodatei `mqtt_subscriptions.cfg` führt es selbst.
* Eine kaputte Konfiguration überschreibt beim Update nicht mehr die heile
  Zweitschrift. Eine Neuinstallation spielt keine alte Zweitschrift ein
  (`preinstall.sh`).
* Die Fehlerausgabe des Takts landet in `cron.err`. Der Healthcheck meldet
  während eines Updates einen Hinweis statt einer Störung.
* PHP 8.5: keine Verfallsmeldungen mehr (`$http_response_header`, `curl_close`).

## Woraus es entstanden ist

Am 24.08.2026 stand in diesem Haus die Sonne im Osten, die Beschattungsfreigabe
war erteilt, alle achtzehn Räume forderten Beschattung — und **keine einzige der
25 Rollladenautomatiken war scharf**. Ein Druck auf das A im Zentralbaustein,
und sechs Rollläden fuhren sofort auf 80 Prozent.

Nachgemessen am Baustein selbst: `Sps` (Start) = Ein, `DisSp` (Sperre) = Aus,
ein frischer `Spr`-Impuls um 12:10 — und um 12:13 immer noch nichts.

## Zwei Eigenarten, die zusammen den Fehler ergeben

**Erstens: die Automatik lässt sich aus der Logik nicht einschalten.** Der
Baustein *Automatische Beschattung* hat `Sps` (Start), `DisSp` (Sperre) und
`Spr` (Reaktivierung nach Handbedienung) — aber keinen Eingang, der eine
abgeschaltete Automatik zurückholt. Das kann nur der Befehl hinter dem A.

**Zweitens: die Schaltuhr schaltet sie jeden Morgen ab.** Sie fährt die
Rollläden über den Eingang `Co` (Complete open) hoch, und eine Bedienung über
`Co` gilt für Loxone als **Handbedienung** — die deaktiviert die
Sonnenstandsautomatik für den Rest des Tages.

Das Haus schaltet sich also täglich seine eigene Beschattung aus. Es fällt nur
nicht auf, solange die Freigabe ohnehin selten kommt.

## Warum auf dem LoxBerry und nicht in Loxone

Derselbe Befehl ließe sich auch mit einem virtuellen Ausgang aus Loxone heraus
schicken. Dann müssten aber **Benutzer und Passwort in der Adresse stehen** —
in der Projektdatei, wo bisher nur Plugin-Tokens liegen.

Der LoxBerry kennt die Zugangsdaten bereits; jedes Plugin greift auf dieselbe
Stelle zu. Dieses Plugin liest sie dort, zeigt sie nicht an und speichert sie
nicht. Das ist der einzige Grund für den Umweg.

## Der Abstand ist eine Abwägung

Der Befehl holt auch eine Automatik zurück, die jemand **absichtlich**
abgeschaltet hat. Wer einen Rollladen in der Sonne hochfährt, hätte ihn sonst
kurz darauf wieder unten.

Sechzig Minuten sind lang genug, dass das im Alltag nicht stört, und kurz
genug, dass eine Fassade, deren Sonne erst mittags kommt, den Tag nicht
verpasst. Die Zahl steht an einer einzigen Stelle und lässt sich zwischen 5 und
720 Minuten setzen.

Der Cron läuft **alle fünf Minuten**; die Entscheidung, ob wirklich gesendet
wird, trifft das Plugin. So muss man beim Ändern des Abstands keine Datei
verschieben.

## Einrichten

1. **Reiter Einstellungen:** Miniserver wählen, Kennung des Bausteins
   eintragen, einschalten. Ab Werk ist das Plugin **aus**.
   Die Kennung ist die UUID des Zentralbausteins *Beschattung* — in der
   Projektdatei das Attribut `U`, in der App Teil der Adresse.
2. **Reiter Test:** *Befehl jetzt senden*. Fahren daraufhin Rollläden oder wird
   das A in der App grün, trägt der Weg.
3. Ab dann übernimmt der Cron.

Der Befehl heißt am Zentralbaustein wie an einem einzelnen Rollladen `auto`;
`noauto` schaltet aus. `autoshade/1` – bis 0.9.31 die Werksvorgabe der Ziele
2 bis 6 – wirkt an einem einzelnen Rollladen nicht (gemessen am 26.10.2026).

## Einstellungen sichern und zurückspielen

Zwei Knöpfe im Reiter *Einstellungen*. Der Zweck ist der **Umzug auf einen
zweiten LoxBerry**, nicht die Sicherung gegen Verlust — dafür legt das Plugin
bei jedem Speichern ohnehin eine Zweitschrift neben seinen Konfigurationsordner,
und die überlebt ein Update.

Die Datei ist JSON, trägt einen lesbaren Kopf mit Datum und Fassung und enthält
**alle** Einstellungen — auch die, die gerade auf ihrem Vorgabewert stehen.

**Sie enthält das Merkwort des Endpunkts** — und das ist Absicht. Ohne dieses
eine Feld wären nach dem Zurückspielen alle Einstellungen richtig und das
Plugin trotzdem unbrauchbar: jede in Loxone eingetragene Adresse trägt das
Merkwort, und der Miniserver bekäme auf jede Abfrage eine 403. Der Preis steht
dafür in der Oberfläche: **wer die Datei weitergibt, gibt den Schlüssel zu
diesem Endpunkt weiter.**

Das Kennwort des **Miniservers** steht nicht darin. Es liegt in der zentralen
LoxBerry-Konfiguration, und dieses Plugin liest es dort, zeigt es nicht an und
schreibt es nirgends hin.

Steht in der gespeicherten Konfiguration ein Wert, den das Zurückspielen
abweisen würde (etwa von Hand eingetragen), warnt der Reiter *Einstellungen*
gelb am Knopf, und die Sicherung trägt den Kopf `_warnung` mit den Namen – nie
den Werten. Geliefert wird sie trotzdem, für diese Einstellung mit der Vorgabe,
mit der das Plugin gerade arbeitet.

Seit 0.9.41 laufen beide Knöpfe über das gemeinsame Sicherungsmodul, das alle
Plugins dieser Reihe gleich behandeln. Zurückgespielt wird nur mit gesetztem
Haken vor dem Knopf und nur eine Datei mit dem Kennzeichen `beschattungswaechter`
im Kopf; eine Datei eines anderen Plugins oder ganz ohne Kopf (0.9.10) wird als
Ganzes abgewiesen. Eine Einstellung, die diese Fassung nicht kennt, wird
verworfen und mit Namen gemeldet. Fehlt eine Einstellung, die die Fassung der
Sicherung noch nicht kannte (etwa Wetter, Sonnenstand, Sprachansagen, die
Verbindung zum Miniserver), behält sie ihren geltenden Wert, und die Meldung
nennt sie. Ein leerer Wert in der Datei überschreibt keinen bestehenden.

**Beim Speichern im Reiter *Einstellungen* oder *MQTT*** gilt: wird ein Feld
beanstandet, wird **nichts** gespeichert, auch nicht die übrigen Felder. Die eingetippten Werte stehen danach wieder im Formular, das
beanstandete Feld ist rot umrandet und trägt `aria-invalid` (Bildschirmleser); ein
zweites Neuladen zeigt die gespeicherten Werte. Das Wortzeichen der Ecowitt-Weiche
reist dabei nicht mit. Still berichtigt wird nur Leerraum am Rand; alles andere
ist eine Beanstandung – auch ein leeres Thema im Reiter *MQTT* (bis 0.9.24 trug
das Plugin dafür still die Vorgabe `beschattung` ein) und ein leerer Miniserver,
obwohl LoxBerry Miniserver kennt.

Beim Zurückspielen gilt: eine halb gültige Datei ändert **gar nichts**.
Unzulässige Werte werden benannt, alle auf einmal, und der bisherige Stand
bleibt unangetastet.

## Der Rückweg: Loxone erfährt, ob der Wächter lebt

Bis 0.9.10 war das Plugin eine **Einbahnstraße**. Es schickte Befehle, und
Loxone erfuhr nie, ob es noch läuft — ein virtueller Eingang behält seinen
letzten Wert, ein toter Wächter sah aus wie ein ruhiges Haus.

Seit 0.9.11 gibt es einen Endpunkt im unangemeldeten Bereich:

```
/plugins/beschattungswaechter/index.php?token=<MERKWORT>&aktion=status
```

Er antwortet mit einer Zeile aus benannten Feldern (`OK`, `AKTIV`, `FENSTER`,
`ZIELE`, `GESENDET`, `FEHLER`, `CODE`, `ALTER`, `ZAEHLER`, `SCHARF`,
`AUTOMATIKEN`). Der Reiter *Einbindung in Loxone* führt in sieben Schritten
durch die Einrichtung, zeigt zu jedem Feld die Befehlserkennung — mit dem
**führenden Semikolon**, ohne das Loxone den falschen Treffer nimmt — und
liefert zwei fertige Vorlagen zum Einlesen.

Die Bausteine der Baustein-Liste aus dem Reiter *Einbindung in Loxone* stehen fertig verbunden auf
der Seite „Beschattungswächter“ im [LoxBerry-Plugins Musterprojekt](https://github.com/timanders22/LoxBerry-Plugins-Musterprojekt),
einer gemeinsamen Projektdatei mit allen Plugin-Seiten und Vorlagen.

Vier Festlegungen, jede aus einem Vorfall dieser Plugin-Sammlung:

1. **Der Endpunkt legt nichts an.** Wer sich nicht ausweisen kann, hinterlässt
   keine Datei — auch keine harmlose.
2. **Der leere Fall wird vor dem Vergleich abgefangen.** `hash_equals('', '')`
   ist in PHP `true`; ohne diese Prüfung stünde der Endpunkt offen, solange
   kein Merkwort gesetzt ist.
3. **Jeder Parameter geht durch `is_string()`.** `?token[]=x` ergäbe sonst
   HTTP 500 mit leerem Rumpf — der Miniserver bekäme gar nichts zu lesen.
4. **Jeder Weg schreibt eine Protokollzeile**, auch die Abweisung. Das Merkwort
   selbst steht nie darin.

Neben `status` kennt er `json`, `jetzt` (setzt den Befehl sofort ab, ohne
Rücksicht auf Zeitfenster und Abstand) und `pruefen`.

## MQTT

Über HTTP *holt* der Miniserver die Werte ab; über MQTT *schickt* das Plugin sie
von sich aus — bei **jedem** Durchgang, auch wenn nichts zu senden war. Sonst
ist ein toter Wächter von einem ruhigen Haus nicht zu unterscheiden.

Der MQTT-Gateway gehört seit LoxBerry 3 zum System. Bis zu seiner Fassung 1 muss
das Abonnement dort von Hand eingetragen werden, ab Fassung 2 trägt der Gateway
es selbst ein und schaltet das Eingabefeld ab. Der Reiter *MQTT* liest die
Fassung aus `config/system/general.json` und zeigt genau den Satz, der zur
gemessenen Fassung gehört — und wenn sie nicht lesbar ist, **beide**.

### Was zurückbehalten wird — und was nicht (ab 0.9.18, zuletzt geändert 0.9.21)

Ein Broker kann den letzten Wert eines Themas festhalten (*retained*). Loxone
hat ihn dann nach einem Neustart des Miniservers oder des Brokers sofort wieder
— statt bis zum nächsten Durchgang leer dazustehen.

Das ist nicht für jedes Thema richtig, und die Entscheidung fällt hier **je
Thema**, nicht je Absendung:

| | Themen | warum |
|---|---|---|
| **zurückbehalten** | `aktiv`, `ziele`, `gesendet`, `scharf`, `automatiken` | Einstellungen und Aussagen über die Anlage, die auch nach dem Ende der Läufe wahr bleiben. `gesendet` zählt die Befehle seit dem letzten Update — ein Verlaufszähler. |
| **flüchtig** | `ok`, `fehler`, `code` | Was der Wächter über **sich selbst** sagt. Zurückbehalten stünde nach seinem Ende für immer „in Ordnung" da. |
| **flüchtig** | `fenster` | Wird allein durch die Uhr falsch: ein Vollversand geht nur im Zeitfenster hinaus, zurückbehalten stand nachts `1` im Broker. |
| **flüchtig** | `zaehler`, `status/zaehler`, `status/ts`, `status/ok` | Das Lebenszeichen. Zurückbehalten stünde es für immer da und sähe aus wie ein laufender Wächter — genau das, was es widerlegen soll. |

**Seit 0.9.19** geht `status/ok` flüchtig hinaus, **seit 0.9.20** auch `ok`,
`fehler`, `code` und `fenster`. Wer in Loxone auf eines davon hört, bekommt den
Wert nach einem Neustart des Miniservers mit dem nächsten Durchgang, nicht mehr
sofort aus dem Broker.

**Die alten Werte räumt der Wächter ab — und fragt den Broker, ob sie weg sind**
(seit 0.9.21). Vor einem Vollversand meldet sich das Plugin mit den
Broker-Zugangsdaten aus der zentralen LoxBerry-Konfiguration beim Broker an und
fragt, ob unter `<präfix>/` noch `status/ok`, `ok`, `fenster`, `fehler` oder
`code` zurückbehalten stehen. Was dort steht, bekommt eine leere Nachricht auf
dem Befehlswort `retain`, unmittelbar gefolgt vom gültigen Wert desselben
Themas. Erst wenn der Broker selbst sagt, dass keines mehr dasteht, legt das
Plugin einen Merker ab und fragt nicht mehr (Protokollzeile „… vom Broker
bestätigt“).

**Die Grenze:** ist der Broker nicht zu fragen — Zugangsdaten fehlen oder
stimmen nicht, er verweigert das Lesen, er antwortet nicht —, gibt es keinen
Merker. Dann räumt **jeder** Vollversand alle fünf Themen unmittelbar vor ihrem
gültigen Wert ab, und das Protokoll sagt es einmal am Tag. Gelöscht wird
weiterhin über den UDP-Eingang des MQTT-Gateways; er bestätigt nichts und
verwirft unter Last Datagramme (am Gerät belegt am 19.09.2026: nach der
einmaligen Löschung der 0.9.19 lag `status/ok 1` weiter im Broker). Bis 0.9.20
galt die Sache nach drei Sendungen als erledigt — gesendet ist nicht gelöscht.
Nachsehen lässt es sich am LoxBerry mit
`mosquitto_sub -t '<präfix>/#' -v --retained-only`; ein Rest geht mit
`mosquitto_pub -r -n -t '<präfix>/<thema>'` (mit den Broker-Zugangsdaten).

**Beim Deinstallieren** fragt das Plugin zuerst den Broker, welche der Themen,
die je zurückbehalten hinausgingen, noch stehen, schickt nur für diese eine
leere Nachricht und liest danach nach — höchstens drei Runden. Die Ausgabe sagt,
was war: „der Broker bestätigt: keines … steht mehr“, eine Warnung mit den
übrig gebliebenen Themen, oder „nicht nachgelesen“, wenn der Broker nicht zu
fragen war (dann gehen alle Themen dreimal hinaus).

Die Spalte *Zurückbehalten* im Reiter *MQTT* fragt dieselbe Funktion, die auch
sendet; eine zweite Liste wäre eine zweite Wahrheit.

Ein Thema mit **leerem** Wert geht immer flüchtig hinaus, auch wenn es in der
Tabelle steht: eine leere Nutzlast *löscht* ein zurückbehaltenes Thema im
Broker.

Das Plugin führt keinen Doppelt-senden-Filter — jeder Durchgang schickt alles.
Nach dem Update steht der Zustand deshalb beim ersten Lauf im Broker; es ist
nichts zu tun. Nachsehen lässt es sich mit
`mosquitto_sub -t '<präfix>/#' --retained-only`.

## Die Wirkung messen, nicht den Rückgabewert

`HTTP 200` heißt nur: der Miniserver hat den Befehl *angenommen*. Ob danach eine
Automatik wirklich scharf ist, steht in einem anderen Zustand — `autoActive`.

Das Plugin kann ihn über `LoxAPP3.json` für jeden Baustein vom Typ *Jalousie*
abfragen und zählen. Am 28.08.2026 an einer Anlage mit 25 Jalousien gemessen:
13 mit `autoActive = 1`, 12 mit `0`. Der Zentralbaustein `CentralJalousie` führt
diesen Zustand **nicht** und wird deshalb nicht mitgezählt.

Die Messung ist ab Werk **aus**: sie fragt je Jalousie Zustände ab, und auf
einer großen Anlage ist das spürbare Last. Eingeschaltet zählt der Takt seit
0.9.31 im Zeitfenster alle 15 Minuten, auch ohne Befehl, und liest dabei nur
`autoActive` (höchstens 40 Jalousien, Abbruch nach drei Fehlschlägen in Folge
oder 60 s); der Knopf im Reiter Test zählt sofort und liest auch den Grund.
Ohne Zählung stehen `SCHARF` und `AUTOMATIKEN` auf -1.

**Hat sich danach etwas bewegt?** Eingeschaltet liest das Plugin außerdem
unmittelbar **vor** jedem Befehl (Takt, `aktion=jetzt`, Knopf im Reiter Test)
den Zustand `position` jeder Jalousie – höchstens 40, wie die Zählung – und der
Fünfminutentakt misst danach dieselben Zustände nach, bis sich eine Position um
mindestens 0,01 geändert hat oder 30 Minuten vorbei sind. Die Kachel *zuletzt
gesendet* im Reiter Test sagt, bei wie vielen Rollläden und wann die Änderung
festgestellt wurde. „Festgestellt“ ist der Zeitpunkt der Nachmessung im Raster
des Takts, nicht der Augenblick der Bewegung; und „danach geändert“ heißt nicht
„vom Befehl bewegt“ – auch eine Hand am Taster ändert die Position. Der Zustand
`position` ist in der Strukturdatei dieser Anlage an allen 25 Jalousien belegt.
Kann ein Zustand nicht gelesen werden, endet die Runde, und der nächste Takt
versucht es wieder.

## Wetter aus der Ecowitt-Weiche (ab Werk aus)

Eingeschaltet (Reiter *Einstellungen*, Abschnitt *Wetter aus der
Ecowitt-Weiche*) hält der Fünfminutentakt einen fälligen Befehl zurück, solange

* die Solarstrahlung (Kennung `0x15`) unter der **Mindeststrahlung** liegt
  (Vorgabe 120 W/m², die Schwelle der WMO für Sonnenschein; die Station misst
  Globalstrahlung, es ist also eine Näherung; 0 = nicht prüfen), oder
* der größere Wert aus Windgeschwindigkeit (`0x0B`) und Böe (`0x0C`) über dem
  **Höchstwert** liegt (Vorgabe 0 = nicht prüfen; Einheiten m/s, km/h, mph,
  Knoten und ft/s werden umgerechnet).

Ohne Sonne holt das A nur Automatiken zurück, die jemand bewusst abgeschaltet
hat. Ein Zurückhalten ist **keine Störung** – `OK` bleibt 1, und der nächste
Takt fragt erneut.

**Die Quelle** ist der Endpunkt der Ecowitt-Weiche auf demselben LoxBerry,
`http://127.0.0.1:<Port des Webservers>/plugins/ecowittweiche/live.php`, mit
ihrem Wortzeichen (steht in der Weiche im Reiter *Einbindung in Loxone* in der
Adresse; leer lassen, wenn dort keines gesetzt ist). Dateien der Weiche liest
dieses Plugin nie. Die Weiche reicht das JSON der Station unverändert durch;
eine Anzeige in Lux oder Beaufort oder die Striche einer Station ohne Funk zum
Außensensor heißen „ohne Aussage“ und halten nichts zurück.

**Fällt die Weiche aus** – zehn Minuten lang kein brauchbarer Wert, weil sie
nicht antwortet, das Wortzeichen nicht passt (403), sie keine Station erreicht
(503) oder nicht installiert ist (404) –, gilt das **bisherige Verhalten**: der
Befehl geht ohne Wetterbedingung hinaus. Das Protokoll sagt es höchstens einmal
je Stunde, und der Reiter Test zeigt in der Zeile *Wetter aus der
Ecowitt-Weiche* den Abruf mit Grund. Im Reiter Test fragt das Plugin die Weiche
dafür selbst, sonst zeigt die Zeile den letzten Abruf des Takts.

*Befehl jetzt senden*, `aktion=jetzt` und `bw_lauf.php --jetzt` fragen kein
Wetter: wer den Befehl schickt, meint ihn – wie bei Zeitfenster und Abstand.
`bw_lauf.php --probe` nennt die Wetterentscheidung mit.

## Sonnenstand aus der Fensterbilanz (ab Werk aus)

Die Fensterbilanz rechnet den Sonnenstand ohnehin. Eingeschaltet (Reiter
*Einstellungen*, Abschnitt *Sonnenstand der Fensterbilanz*, Haken
*Sonnenstand der Fensterbilanz nutzen*) lässt der Fünfminutentakt das A bei
einem Ziel **weg**, solange die Fensterbilanz für **jede** diesem Ziel
zugeordnete Fassade meldet, dass gerade keine direkte Sonne auf ihre Fenster
fällt. Ohne Sonne holt das A nur Automatiken zurück, die jemand bewusst
abgeschaltet hat. Ein Weglassen ist **keine Störung** – `OK` bleibt 1.

**Die Zuordnung:** je Ziel (1 bis 6) die Ausrichtung der Fassade in ganzen
Grad, so wie die Fensterbilanz sie nennt – `90`, mehrere als `90,180` (ohne
Leerzeichen, ohne führende Null, höchstens acht). Für den Zentralbaustein
alle Fassaden eintragen: er wird nur weggelassen, wenn auf keine Sonne fällt.
Ein Ziel ohne Eintrag wird gedrückt wie bisher. Eine andere Schreibweise wird
beanstandet (nichts gespeichert, Eingaben kommen zurück).

**Die Quelle** sind die MQTT-Themen der Fensterbilanz am Broker dieses
LoxBerry – nie ihre Dateien. Dort im Reiter *MQTT* „Sonnenstand für andere
Plugins (Sonne-1)“ einschalten (ab Fensterbilanz 0.12.12, ab Werk aus):

| Thema | gelesen als |
|---|---|
| `haus/sonne/azimut`, `haus/sonne/elevation` | Sonnenstand in Grad (nur Anzeige) |
| `haus/sonne/fassaden` | Liste der Fassaden (`90,150,210` oder `-`) |
| `haus/sonne/fassade/<Grad>/wirkt` | `1` Sonne auf mindestens einem Fenster, `0` keine |
| `haus/sonne/ts` | Zeitpunkt der Rechnung, letztes Thema des Satzes |

Die Themen sind flüchtig (nicht retained). Deshalb hört ein kleiner
Begleitprozess mit (`bw_lauf.php --sonne-hoeren`), den der Takt alle fünf
Minuten neu startet; der vorige endet dabei, spätestens nach sieben Minuten –
steht der Takt, bleibt kein Prozess stehen. Er meldet sich mit `Brokeruser`/
`Brokerpass` aus der LoxBerry-Konfiguration an (das Kennwort steht auf keiner
Kommandozeile) und legt nur `data/plugins/beschattungswaechter/sonne.json` ab.
Mit ausgeschaltetem Haken startet nichts, und der Takt verhält sich wie
bisher.

**Nachholen:** Ein weggelassenes Ziel prüft jeder folgende Takt im Zeitfenster
erneut und drückt es, sobald Sonne darauf fällt (oder die Quelle schweigt).
Der Abstand der übrigen Ziele zählt weiter ab dem regulären Befehl.

**Fällt die Quelle aus** – kein Satz, der letzte Satz älter als **15 Minuten**
(dreimal der Takt der Fensterbilanz; zwei verlorene Sätze in Folge sollen
nicht sofort zurückfallen, und in 15 Minuten wandert die Sonne nur rund 4°),
ein Satz aus der Zukunft, die Fassade fehlt im Satz, die Fensterbilanz ist
nicht installiert oder der Broker weist die Anmeldung ab –, gilt das
**bisherige Verhalten**: das A wird gedrückt. Nie wird aufgrund alter Daten
still weggelassen. Das Protokoll sagt es höchstens einmal je Stunde; der Reiter
Test zeigt in der Zeile *Sonnenstand der Fensterbilanz* den letzten Satz und
in der Zeile darunter je Ziel, was der Takt jetzt täte.

*Befehl jetzt senden*, `aktion=jetzt` und `bw_lauf.php --jetzt` fragen den
Sonnenstand nicht – wer den Befehl schickt, meint ihn. `bw_lauf.php --probe`
nennt die Entscheidung mit und startet nichts. Ins Protokoll kommen zusätzlich
das Weglassen (je Zielmenge höchstens stündlich), der Rückfall auf das
bisherige Verhalten (höchstens stündlich) und jedes Nachholen.

## Das Protokoll

Aufgeschrieben wird der **erste Befehl des Tages** und **jeder Fehler** — nicht
jeder Lauf. Bei einem Fünfminutentakt ergäbe das rund dreihundert Zeilen am Tag,
in denen die eine wichtige untergeht.

`log/plugins` liegt auf einer Ramdisk: das Protokoll übersteht keinen Neustart.

## Voraussetzungen

* LoxBerry ab 3.0.0 mit eingerichtetem Miniserver
* PHP 7.4 oder neuer (geprüft gegen 7.4 und 8.4)

Reines PHP, keine Nachinstallation, keine Internetverbindung. Das Plugin
spricht ausschließlich mit dem Miniserver im eigenen Netz.

## Fassung 0.9.21 — Altwerte gelten erst als gelöscht, wenn der Broker es sagt

* **Kein Merker mehr auf bloßes Senden.** 0.9.20 räumte die früher
  zurückbehaltenen Werte (`status/ok`, `ok`, `fenster`, `fehler`, `code`) in den
  ersten drei Vollversänden über den UDP-Eingang ab und hielt die Sache dann für
  erledigt — ob sie im Broker wirklich weg waren, wusste es nicht. Jetzt fragt
  das Plugin den Broker selbst (eigenes MQTT-3.1.1-Abonnement mit den
  Zugangsdaten aus `general.json`, ohne Zusatzbibliothek), räumt nur ab, was
  dort noch steht, jeweils unmittelbar vor dem gültigen Wert, und setzt den
  Merker erst auf die Antwort des Brokers. Ist er nicht zu fragen, räumt jeder
  Vollversand ab.
* **Die Deinstallation liest nach**, statt dreimal blind zu senden, und meldet,
  was stehen blieb.

Gemessen in WSL gegen einen Nachbau von UDP-Eingang und Broker (Prüfstand
`Pruefung-Beschattungswaechter-0.9.21`, 89 Fälle, darunter verlorene Löschungen,
ein falsches Kennwort und ein Broker, der das Lesen verweigert); nicht am Gerät.

## Fassung 0.9.20 — Nachlese: Wurzel, Archiv, Retain, Zweitschrift

Durchgesehen gegen die zehn Muster, die im Herbst 2026 in fast jeder Linie der
Sammlung Befunde waren. Gemessen in WSL, nicht am Gerät
(Prüfstand `Pruefung-Beschattungswaechter-0.9.20`, 60 Fälle).

* **Die LoxBerry-Wurzel** ist nur ein Verzeichnis mit `config/plugins`,
  `data/plugins` **und** `config/system/general.json`. `preupgrade.sh`,
  `postinstall.sh`, `postupgrade.sh` und die Deinstallation rechneten ohne
  fünftes Argument feste Stufen hinauf und handelten dort ohne jede Prüfung —
  aus einem fremden Baum heraus überschrieben sie dessen Sicherung, legten
  Ordner an und löschten Dateien; die Deinstallation hielt `system` für den
  Ordnernamen und ließ die eigene Sicherung samt Merkwort liegen. Ohne Wurzel
  wird jetzt gewarnt und nichts getan.
* **Ein ausgepacktes Archiv wirkt nicht mehr auf die Anlage.** Lag es unter der
  Wurzel eines LoxBerry oder war `LBHOMEDIR` gesetzt (am Gerät steht es in
  `/etc/environment`), schickte `bin/bw_lauf.php --jetzt` aus dem Archiv den
  Befehl an den Miniserver der Anlage, der Endpunkt nahm deren Merkwort an und
  die Oberfläche schrieb deren Konfiguration. Die Pfade der Anlage gelten nur
  noch, wenn das Plugin dort installiert liegt oder `LBHOMEDIR` **und**
  `LBPPLUGINDIR` ausdrücklich gesetzt sind; sonst bleibt alles im Archiv, und
  `bw_lauf.php` steigt mit einer Meldung aus.
* **Keine Pfade mehr ab der Laufwerkswurzel:** Sprachdateien, die
  Protokollbibliothek für das Benachrichtigungszentrum, die Suchlisten für die
  eigene Bibliothek in Oberfläche, Lauf und Healthcheck, die `plugin.cfg` und
  die Anzeige im Reiter Test fanden aus einem Archiv unter `/` Dateien
  außerhalb des Plugins.
* **Retain nach der Hausregel** (Regeln/07, Abschnitt 3): `ok`, `fehler`, `code`
  und `fenster` gehen flüchtig hinaus, die Altwerte werden abgeräumt, und die
  Deinstallation räumt die zurückbehaltenen Themen ab — Einzelheiten und die
  Grenze des UDP-Wegs im Abschnitt *MQTT* oben.
* **Die Zweitschrift entscheidet nach Inhalt** — eine Kennung oder ein Merkwort
  muss darin stehen. Fehlt die Konfigurationsdatei oder ist sie leer, stellt
  das Plugin sie aus der Zweitschrift wieder her; bis 0.9.19 geschah das nur bei
  einer beschädigten Datei, und der Fünfminutentakt meldete in der Lücke eines
  Updates „kein Ziel eingerichtet“ an das Benachrichtigungszentrum. Eine
  Zweitschrift ohne Inhalt heilt nichts mehr, und `preupgrade.sh` überschreibt
  eine Zweitschrift mit Inhalt nicht mehr mit `{}`.
* **`postinstall.sh` sagt, was war:** „wiederhergestellt“ nur, wenn die
  Sicherung Inhalt trug, und nach einem Update keine Erstanleitung mehr, wenn
  die Einstellungen übernommen sind.

Geprüft und **kein Befund**: Diensterkennung und Knöpfe ohne Dienst (die Linie
hat keinen Dauerdienst, der Endpunkt sendet selbst), Letzter Wille (kein eigener
Brokerweg), `%f` in Zahlen. Die Oberfläche legt in der Lücke eines Updates
nichts an (gemessen).

## Fassung 0.9.14 — die Bausteine heißen jetzt wie Namen

Beim ersten Einlesen der Vorlagen in Loxone Config fiel auf, was an der
Vorlage nie zu sehen war: **der `Comment` einer Importvorlage wird in Loxone
zum Anzeigenamen des Bausteins**, nicht zu seiner Dokumentation. Dort stand
bisher die Erklärung des Feldes — und die ist ein Satz.

An der eingelesenen Projektdatei gemessen (05.09.2026): **8 von 14 Bausteinen
trugen einen Namen über 40 Zeichen**, `BW OK` einen mit **161**. Zum Vergleich
in derselben Datei: 100 Bausteine anderer Linien, Anzeigenamen im Mittel
20 Zeichen lang.

Jedes Feld führt deshalb jetzt **zwei** Texte: einen Namen (`[FELDKURZ]`,
höchstens 30 Zeichen, geht in die Vorlage) und die Erklärung (`[FELD]`,
bleibt in der Feldtabelle des Reiters, in der Themenliste und in der Hilfe).
Der längste Anzeigename ist damit 25 Zeichen lang.

**Nicht betroffen sind die virtuellen Ausgänge.** Dort legt Loxone Config den
Kommentar in das Feld `Comment` und nicht in den Anzeigenamen — an derselben
Datei gemessen: 78 Ausgangsbefehle, 11 mit `Comment`, 2 mit `Desc`; bei den
258 Eingangsbefehlen ist es genau umgekehrt (111 mit `Desc`, keiner mit
`Comment`). Die beiden Befehlserklärungen bleiben deshalb, wie sie waren.

Dazu tragen die drei sichtbaren Namen den **Umlaut**, wie es der Hausstandard
für Fließtext verlangt: `Beschattungswächter`, `Beschattungswächter Befehle`,
`BW Automatiken zählen`. Die Feldnamen (`BW ZAEHLER`) bleiben ASCII — sie sind
Bezeichner, keine Beschriftung. Die Dateinamen der Vorlagen bleiben ebenfalls
ASCII.

**Wer die Vorlagen schon eingelesen hat**, bekommt beim erneuten Import neue
Bausteine neben den alten — Loxone Config meldet das nicht. Die alten
(`Beschattungswaechter`, `BW …`) gehören dann von Hand gelöscht.

Neu sind außerdem die **Symbole** des Plugins.

## Fassung 0.9.13 — was die Durchsicht der 0.9.12 ergeben hat

Vier unabhängige Durchsichten, jede Meldung danach am Code nachgelesen. Was
wirklich zuschlug, in der Reihenfolge der Schwere:

**Die Sicherungsdatei sagte das Gegenteil ihres Inhalts.** Sie trägt das
Merkwort — richtig so, siehe oben —, aber vier Stellen behaupteten, sie
enthalte kein Geheimnis: zwei Kommentare, der lesbare Kopf der Datei selbst
und der Hinweis am Knopf in beiden Sprachen. Alle vier stammten aus 0.9.10,
die noch keinen Endpunkt hatte. Jetzt sagen sie, was drinsteht.

**Eine zurückgespielte Sicherung aus 0.9.9 oder 0.9.10 löschte das Merkwort —
für immer.** Der Schlüssel fehlt in solchen Dateien, also galt die Vorgabe
(leer), und „da und leer“ heißt an dieser Stelle „bewusst abgeschaltet“: es
wuchs nie wieder nach, der Endpunkt antwortete dem Miniserver dauerhaft mit
403, und gemeldet wurde „22 Werte übernommen“. Trägt eine Datei den Schlüssel
nicht, bleibt das geltende Merkwort jetzt stehen, und die Oberfläche sagt es.

**`OK` stand im ungestörten Betrieb meist auf 0.** Ein Durchgang, der
außerhalb des Zeitfensters bewusst nichts tat, schrieb `OK=0`. Mit der
Werkseinstellung waren das 55 von 60 Minuten je Stunde und die ganze Nacht.
`OK` heißt jetzt „der Durchgang endete ohne Störung“ — und `status/ok` trägt
dieselbe Beschreibung wie `OK`, weil es derselbe Wert ist.

**Der Abstand war einen Cron-Takt zu lang.** Der Zeitstempel wird nach dem
Senden gesetzt; der Takt bei genau +60 Minuten sah 3598 Sekunden und
übersprang. Aus 60 Minuten wurden 65, aus dem kleinsten Abstand (5) wurden
10. Jetzt gilt ein halber Takt Toleranz. Umgekehrt wird nach einem
Fehlschlag **früher** wieder angeklopft: solange Fehler in Folge stehen,
gilt die kürzere Frist (höchstens 15 Minuten) statt des vollen Abstands.

**`aktion=jetzt` übergeht den Hauptschalter nicht mehr.** Zeitfenster und
Abstand gelten dort weiterhin bewusst nicht — „abgeschaltet“ war nie gemeint.

**Der eingestellte Miniserver wird nicht mehr stillschweigend getauscht.**
Steht sein Schlüssel nicht mehr in der LoxBerry-Konfiguration, ist das ein
Fehler mit Protokollzeile — kein Rückfall auf das erste Gerät.

Dazu: das Lebenszeichen kommt wieder nur vom Cron-Lauf (Endpunkt und
Testknopf schreiben den Zähler nicht mehr fort); `aktion=pruefen` hält die
zugesagte Viertelstunde jetzt wirklich ein und nimmt dieselbe Sperre wie der
Lauf; eine Abweisung am Endpunkt wird höchstens stündlich protokolliert
(2800 Aufrufe ohne Merkwort hatten das Protokoll leergedrängt); der
HTTP-Code im Stand stammt vom ersten Fehlschlag statt vom letzten Ziel; die
Reiter schalten wieder ohne Seitenwechsel um; ein weiteres Ziel lässt sich
durch Leeren wieder ausräumen; unzulässige Werte in der Konfiguration stehen
im Protokoll statt nur im Reiter Test; und eine Vorlage ohne Merkwort wird
gar nicht erst ausgeliefert.

## Fassung 0.9.12 — der Stat-Zwischenspeicher
Die Protokollkappung (262 144 Byte) stand in
`webfrontend/html/bw_lib.php:505`. PHP merkt sich aber die Antworten von
`stat()`: innerhalb **eines** Prozesses sieht `filesize()` die erste Größe
und danach nie wieder eine neue — `file_put_contents(…, FILE_APPEND)` macht
den Eintrag nicht ungültig. Die Kappung fällt dann still aus.

Gemessen am 29.08.2026, 20 000 Zeilen im selben Prozess:

| | ohne `clearstatcache` | mit |
|---|---|---|
| PHP 7.4.33 | 1 220 000 Byte, **nicht gekappt** | 220 332 Byte, gekappt |
| PHP 8.4.24 | 220 332 Byte, gekappt | 220 332 Byte, gekappt |

Die beiden PHP-Fassungen verhalten sich also verschieden — und LoxBerry 3.x
fährt 7.4. Wer nur unter 8.4 misst, sieht den Fehler nie. Folgen hatte das
hier nicht: die Aufrufer sind kurzlebig, und ein **frischer** Prozess kappt
richtig. Eine Funktion darf aber nicht davon abhängen, wer sie wie oft ruft.

Abhilfe: `clearstatcache(true, …)` **vor** dem Tor; der zweite Parameter
beschränkt das Leeren auf diese eine Datei. Dasselbe Muster tragen Robonect,
Saugroboter, SignalBot, Octopus, Sprachsteuerung und WärmepumpeCloud schon
länger — es ist am 29.08.2026 im ganzen Bestand nachgezogen worden.

## Lizenz

MIT — siehe [LICENSE](LICENSE).
