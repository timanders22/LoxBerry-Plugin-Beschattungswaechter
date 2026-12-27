#!/bin/bash
# Beschattungswaechter - preupgrade
# command <ZUFALLSKENNUNG> <NAME> <FOLDER> <VERSION> <BASEFOLDER>
#
# Reihenfolge des Installers:
#   preupgrade -> config/* aus dem Archiv -> postinstall -> postupgrade
# Wer eine Konfiguration ueber das Upgrade retten will, muss das VOR dem
# Kopierschritt tun, also hier - und nicht nach /tmp, das fluechtig ist.
# [upgrade_daten] Argumente des Installers festhalten - unten sichert der gemeinsame Baustein
# [upgrade_daten] upgrade_daten.sh (neben diesem Skript) den ganzen Datenordner.
UPGD_ORDNER="$3"; UPGD_WURZEL="$5"
[ -f "$(dirname "$0")/upgrade_daten.sh" ] || { echo "<FAIL> Der Baustein upgrade_daten.sh fehlt neben $(basename "$0") - das Paket ist unvollstaendig, nichts angefasst."; exit 2; }
# [upgrade_daten] Einstellungen und Dienstmerker festhalten; nach einem abgebrochenen Update zuerst dessen Stand herstellen.
. "$(dirname "$0")/upgrade_daten.sh" && upgrade_daten_anfang "$UPGD_ORDNER" "$UPGD_WURZEL" "$(dirname "$0")"

ARGV3=$3
ARGV5=$5
ARGV6=$6
PFOLDER="${ARGV3:-beschattungswaechter}"
# 05.11.2026: ein Ordnername mit "/" oder "." waere ein Pfad hinaus (dieselbe Formel wie MGiSmart und Govee).
case "$PFOLDER" in
    ''|.|..|*/*) echo "<FAIL> Unbrauchbarer Ordnername '$PFOLDER' - nichts angefasst."; exit 2 ;;
esac
BASE="${ARGV5:-$LBHOMEDIR}"
# Die LoxBerry-Wurzel. Der Installer uebergibt sie als fuenftes Argument;
# $LBHOMEDIR gilt nur mit config/plugins UND data/plugins darunter. Sonst wird
# vom eigenen Ablageort aufwaerts gesucht, und Wurzel ist nur, was
# config/plugins, data/plugins UND config/system/general.json traegt
# (Regeln/06). Ohne Wurzel wird gewarnt und nichts getan.
#
# Bis 0.9.19 stand hier ein fester Rueckfall ohne jede Pruefung ($SELF/../..,
# in uninstall/uninstall $SELF/../../.. und der Ordnername aus $SELF/..). Aus
# einem fremden Baum heraus sicherte preupgrade.sh dessen Konfiguration ueber
# dessen Sicherung, postinstall.sh legte dort Ordner an, postupgrade.sh
# loeschte dort Dateien, und uninstall/uninstall rechnete sich den Ordnernamen
# "system" aus (in WSL gemessen, Pruefung-Beschattungswaechter-0.9.20, Faelle
# W1-W6).
bw_wurzel_suchen() {
    bw_v=$(cd "$(dirname "$(readlink -f "$0")")" 2>/dev/null && pwd)
    bw_i=0
    while [ -n "$bw_v" ] && [ "$bw_v" != "/" ] && [ $bw_i -lt 8 ]; do
        if [ -d "$bw_v/config/plugins" ] && [ -d "$bw_v/data/plugins" ] \
           && [ -f "$bw_v/config/system/general.json" ]; then
            echo "$bw_v"; return 0
        fi
        bw_v=$(dirname "$bw_v"); bw_i=$((bw_i + 1))
    done
    return 1
}
if [ -z "$BASE" ] || [ ! -d "$BASE/config/plugins" ] || [ ! -d "$BASE/data/plugins" ]; then
    BASE=$(bw_wurzel_suchen) || BASE=""
fi
if [ -z "$BASE" ]; then
    echo "<WARNING> Es wurde kein LoxBerry-Wurzelverzeichnis gefunden: weder als"
    echo "<WARNING> fuenftes Argument noch in \$LBHOMEDIR, und oberhalb dieses Skripts"
    echo "<WARNING> traegt kein Verzeichnis config/plugins, data/plugins und"
    echo "<WARNING> config/system/general.json. Es wurde nichts gesichert."
    exit 2
fi
CF="$BASE/config/plugins/$PFOLDER/beschattung.json"
BK="$BASE/config/plugins/$PFOLDER.backup.json"
MARKE="$BASE/data/plugins/$PFOLDER.upgrade_laeuft"

# ---------------------------------------------------------------------------
# ZUERST die Marke "Aktualisierung laeuft" - vor jeder Sicherung (I1,
# Entscheidung 1 vom 29.09.2026; Bauform AudiConnect 0.9.22).
#
# Sie ist das einzige Zeichen, an dem preinstall.sh und postinstall.sh ein
# Update von einer Neuinstallation unterscheiden - kein Altersvergleich. Bei
# einer Neuinstallation legt preinstall.sh eine liegengebliebene Zweitschrift
# beiseite; bei einem Update spielt postinstall.sh sie zurueck. Die Marke liegt
# NEBEN dem Datenordner: purge_installation loescht den Ordner, nicht den
# Nachbarn mit dem Punkt. Solange sie liegt, meldet der Healthcheck einen
# Hinweis statt eines Fehlers (I4). postinstall.sh raeumt sie ab; ohne sie
# hielte die Installation das Update fuer eine Neuinstallation - deshalb ist
# ein Fehlschlag hier ein Abbruchgrund.
# ---------------------------------------------------------------------------
mkdir -p "$BASE/data/plugins" 2>/dev/null
date +%s > "$MARKE" 2>/dev/null
if [ -s "$MARKE" ]; then
    echo "<OK> Marke fuer die Aktualisierung gesetzt."
else
    echo "<FAIL> Die Marke $MARKE liess sich nicht anlegen."
    echo "<FAIL> Ohne sie hielte die Installation das Update fuer eine Neuinstallation und"
    echo "<FAIL> legte die Einstellungen beiseite. Das Upgrade wird abgebrochen."
    exit 2
fi
# ---------- Update-Schutz (05.11.2026, Bauart Govee 0.9.34) ----------
# plugininstall.pl bricht nur bei Rueckgabewert >1 vor purge_installation ab. Die Kopie entsteht als <Ziel>.neu.<pid>, traegt 0600,
# BEVOR Inhalt hineinkommt, wird mit cmp verglichen und erst dann per mv an ihren Platz gestellt: eine heile Sicherung bleibt heil.
ZS_FEHL=""
zs_hinlegen() {   # $1 Quelle, $2 Ziel
    [ -d "$2" ] && return 1
    zs_neu="$2.neu.$$"
    rm -f "$zs_neu" 2>/dev/null
    if { : > "$zs_neu"; } 2>/dev/null && chmod 600 "$zs_neu" 2>/dev/null \
       && cp "$1" "$zs_neu" 2>/dev/null && cmp -s "$1" "$zs_neu" \
       && mv -f "$zs_neu" "$2" 2>/dev/null; then
        return 0
    fi
    rm -f "$zs_neu" 2>/dev/null
    return 1
}
zs_schluss() {   # Fehlschlag gesammelt: Marke weg, Abbruch vor purge_installation
    [ -n "$ZS_FEHL" ] || return 0
    echo "<FAIL> Nicht gesichert:$ZS_FEHL - die Aktualisierung wird abgebrochen, damit der Purge die Originale nicht loescht."
    echo "<FAIL> Die bisherige Fassung bleibt installiert. Bitte Platz und Rechte unter config/plugins und data/plugins pruefen."
    rm -f "$MARKE" 2>/dev/null
    exit 2
}

# Gruppe 23 (0.9.31, V1): die Befehlsbruecke vor dem Austausch der Dateien anhalten. Die Marke liegt schon - der Waechter
# im Fuenfminutentakt startet sie bis postinstall.sh nicht neu. Bis 0.9.30 gab es keine Bruecke (dann fehlt die Datei).
BBSH="$BASE/bin/plugins/$PFOLDER/befehlsbruecke.sh"
if [ -f "$BBSH" ]; then
    echo "<INFO> Befehlsbruecke: $(timeout 40 bash "$BBSH" stop 2>&1 | head -n 1)"
fi

# DIE KONFIGURATION WIRD MIT DEM JSON-LESER GEPRUEFT, nicht mit grep (I2,
# Durchgang 30.09.2026). Bis 0.9.21 stand hier eine Textsuche nach "uuid" und
# "aktionstoken": eine abgeschnittene Datei, in der beide noch standen, galt
# als Konfiguration mit Inhalt, ueberschrieb die heile Zweitschrift, und nach
# dem Update war der Waechter ohne Konfiguration und ohne Merkwort - bei
# zweimal "<OK>" im Protokoll (gemessen, Pruefbericht Installer I2).
# Geprueft wird mit bw_hat_inhalt() aus der Bibliothek - dieselbe Regel wie in
# der Oberflaeche, an EINER Stelle: zuerst die Bibliothek DIESES Archivs (der
# Installer uebergibt den Auspackordner als sechstes Argument), sonst die
# installierte.
# Rueckgabe von bw_lage: 0 lesbar mit Kennung oder Merkwort, 1 lesbar ohne,
# 2 fehlt oder unlesbar, 3 nicht pruefbar (keine Bibliothek oder kein php).
BW_LIB=""
for bw_k in "${ARGV6:+$ARGV6/webfrontend/html/bw_lib.php}" "$BASE/webfrontend/html/plugins/$PFOLDER/bw_lib.php"; do
    if [ -n "$bw_k" ] && [ -f "$bw_k" ]; then
        BW_LIB="$bw_k"
        break
    fi
done
bw_lage() {
    [ -f "$1" ] || return 2
    if [ -z "$BW_LIB" ] || ! command -v php >/dev/null 2>&1; then
        return 3
    fi
    php -r 'require $argv[1]; $d = json_decode((string) @file_get_contents($argv[2]), true); if (!is_array($d)) { exit(2); } exit(bw_hat_inhalt($d) ? 0 : 1);' "$BW_LIB" "$1" >/dev/null 2>&1
    bw_rc=$?
    case "$bw_rc" in
        0|1|2) return "$bw_rc" ;;
        *) return 3 ;;
    esac
}

# Gesichert wird nach INHALT, und die Sicherung entsteht neben ihrem Platz,
# wird geprueft und erst dann umbenannt (Regeln/06). Die Sicherung ist
# zugleich die Zweitschrift, aus der bw_lib.php heilt. Ein Rest aus einem
# frueheren, abgebrochenen Lauf faellt zuerst (Entscheidung 1: "preupgrade.sh
# raeumt einen alten Bestand weg, bevor es einen neuen anlegt"). Die Kopie
# entsteht mit umask 077 - sie traegt das Merkwort und ist von Anfang an 0600.
rm -f "$BK.neu" 2>/dev/null
bw_lage "$CF"
LAGE_CF=$?
case "$LAGE_CF" in
    0)
        if ( umask 077 && cp "$CF" "$BK.neu" ) 2>/dev/null && chmod 600 "$BK.neu" 2>/dev/null \
           && cmp -s "$CF" "$BK.neu" && { bw_lage "$BK.neu"; [ $? -eq 0 ]; } \
           && mv -f "$BK.neu" "$BK"; then
            echo "<OK> Konfiguration gesichert (nachgelesen: lesbar, mit Kennung oder Merkwort)."
        else
            rm -f "$BK.neu"
            ZS_FEHL="$ZS_FEHL beschattung.json"
            echo "<WARNING> Die Konfiguration liess sich nicht sichern; eine vorhandene Sicherung bleibt unveraendert."
        fi
        ;;
    1)
        bw_lage "$BK"
        if [ $? -eq 0 ]; then
            echo "<WARNING> Die Konfiguration traegt weder Kennung noch Merkwort. Die Sicherung"
            echo "<WARNING> $BK traegt Inhalt und bleibt unveraendert."
        else
            echo "<INFO> Die Konfiguration traegt weder Kennung noch Merkwort - nichts zu sichern."
        fi
        ;;
    2)
        if [ -f "$CF" ]; then
            # UNLESBAR: sie ueberschreibt NIE die Zweitschrift. Sie geht als
            # .kaputt NEBEN den Konfigordner - im Ordner raeumte der Installer
            # sie gleich mit ab. Die Bibliothek liest diese Datei nie.
            ( umask 077 && cp "$CF" "$BK.kaputt" ) 2>/dev/null && chmod 600 "$BK.kaputt" 2>/dev/null
            echo "<WARNING> Die Konfiguration ist kein lesbares JSON. Die Sicherung $BK bleibt"
            echo "<WARNING> unveraendert; die unlesbare Datei liegt als $BK.kaputt daneben."
        else
            echo "<INFO> Es gibt keine Konfiguration - nichts zu sichern."
        fi
        ;;
    *)
        echo "<WARNING> Die Konfiguration liess sich nicht pruefen (php oder bw_lib.php fehlt)."
        echo "<WARNING> Die Sicherung $BK bleibt unveraendert."
        ;;
esac
# Gruppe 23 (0.9.31, E-E12): neue Anlagen senden ab Werk ueber MQTT; eine bestehende behaelt ihren Wert. Ist MQTT in
# dieser Anlage aus (Schluessel 0 - oder er fehlt in einer Datei mit Inhalt: Lese-Regel bw_uebergang()), ein Hinweis.
if [ -f "$CF" ] && [ -n "$BW_LIB" ] && command -v php >/dev/null 2>&1; then
    php -r 'require $argv[1]; $d = json_decode((string) @file_get_contents($argv[2]), true); if (!is_array($d)) { exit(1); } $m = array_key_exists("mqtt_ein", $d) ? (string) $d["mqtt_ein"] : (bw_hat_inhalt($d) ? "0" : "1"); exit($m === "0" ? 0 : 1);' "$BW_LIB" "$CF" >/dev/null 2>&1
    if [ $? -eq 0 ]; then
        echo "<INFO> MQTT ist in dieser Anlage aus. Neue Anlagen senden ab 0.9.31 ab Werk ueber MQTT - einschalten im Reiter MQTT (empfohlen; der HTTP-Endpunkt bleibt)."
    fi
fi
zs_schluss
echo "<OK> preupgrade abgeschlossen."
# befehle/ ueberlebt das Update bewusst nicht: die Befehlsbruecke legt den Ordner samt Optionsdatei beim
# Start neu an (Regeln/06, Entscheidung des Hausherrn 15.11.2026). Alles andere im Datenordner traegt der
# Baustein unten ueber das Update.
UPGD_OHNE="befehle"
# [upgrade_daten] Gemeinsamer Baustein (Werkzeuge/gemeinsam/upgrade_daten.sh): den ganzen Datenordner
# [upgrade_daten] neben den Ordner sichern; misslingt das, bricht die Aktualisierung mit Rueckgabe 2 ab.
if [ -f "$(dirname "$0")/upgrade_daten.sh" ] && . "$(dirname "$0")/upgrade_daten.sh"; then
    upgrade_daten_sichern "$UPGD_ORDNER" "$UPGD_WURZEL" || exit 2
else
    echo "<FAIL> Der Baustein upgrade_daten.sh fehlt neben $(basename "$0") - die Aktualisierung wird abgebrochen,"
    echo "<FAIL> die bisherige Fassung bleibt installiert."
    exit 2
fi
exit 0
