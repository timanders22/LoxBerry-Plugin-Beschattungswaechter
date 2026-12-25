<?php
/** Schaubild der Linie: was gezeigt und bedient wird. Zeichnen, Pruefen und Senden macht schaubild.php. */
if (!function_exists('bw_config')) {
    foreach (array(dirname(dirname(dirname(__DIR__))) . '/html/plugins/' . basename(__DIR__) . '/bw_lib.php', dirname(__DIR__) . '/html/bw_lib.php') as $bw_k) {
        if (is_file($bw_k)) { require_once $bw_k; break; }
    }
    unset($bw_k);
}
if (PHP_SAPI !== 'cli' && realpath((string) $_SERVER['SCRIPT_FILENAME']) === realpath(__FILE__)) { http_response_code(403); exit; }

if (!function_exists('bw_schaubild')) {

/** Sonnenstand und Fassaden aus dem letzten Satz der Fensterbilanz. */
function bw_schaubild_kompass(array $c, $jetzt)
{
    $L = array('t' => 'bw_t');
    $teil = array('art' => 'plan', 'id' => 'sonne', 'titel' => bw_t('BILD.T_SONNE'), 'kompass' => 1, 'punkte' => array(), 'flaechen' => array(),
        'leer' => bw_t(empty($c['sonne_ein']) ? 'BILD.LEER_SONNE_AUS' : 'BILD.LEER_SONNE'));
    if (empty($c['sonne_ein'])) { return $teil; }
    $e = bw_sonne_bewerten(bw_sonne_lesen(), $jetzt);
    if ($e['lage'] !== 'frisch' || $e['azimut'] === null || $e['elevation'] === null) { return $teil; }
    $je = array();
    foreach (bw_ziele($c) as $z) { foreach (bw_sonne_fassaden_von($c, $z['nr']) as $az) { $je[$az][] = $z['nr']; } }
    $alle = array_unique(array_merge(is_array($e['fassaden']) ? $e['fassaden'] : array(), array_keys($e['wirkt']), array_keys($je)));
    sort($alle);
    foreach ($alle as $az) {
        $w = isset($e['wirkt'][$az]) ? $e['wirkt'][$az] : null;
        $ecken = array();
        for ($i = -18; $i <= 18; $i += 3) { $ecken[] = array($az + $i, 1); }
        for ($i = 18; $i >= -18; $i -= 3) { $ecken[] = array($az + $i, 0.86); }
        $teil['flaechen'][] = array('art' => $w === 1 ? 'warn' : ($w === 0 ? 'grau' : 'plan'), 'ecken' => $ecken, 'ort' => array($az, 0.76),
            'name' => $az . '°' . (isset($je[$az]) ? "\u{00A0}·\u{00A0}" . str_replace(' ', "\u{00A0}", sprintf(bw_t('BILD.ZIEL'), implode(', ', $je[$az]))) : ''));
        $teil['punkte'][] = array('name' => sprintf(bw_t('BILD.FASSADE'), $az), 'x' => null, 'y' => null,
            'text' => bw_t($w === 1 ? 'BILD.FASSADE_SONNE' : ($w === 0 ? 'BILD.FASSADE_SCHATTEN' : 'BILD.FASSADE_OHNE'))
                . (isset($je[$az]) ? ' (' . sprintf(bw_t('BILD.ZIEL'), implode(', ', $je[$az])) . ')' : ''));
    }
    $oben = $e['elevation'] > 0;
    array_unshift($teil['punkte'], array('name' => bw_t('BILD.SONNE'), 'x' => $oben ? $e['azimut'] : null, 'y' => $oben ? 1 - $e['elevation'] / 90 : null, 'sonne' => 1,
        'text' => sprintf(bw_t($oben ? 'BILD.SONNE_TEXT' : 'BILD.SONNE_UNTEN'), schaubild_zahl($e['azimut'], 0, $L), schaubild_zahl($e['elevation'], 0, $L))));
    $teil['text'] = $oben ? sprintf(bw_t('BILD.X_SONNE'), schaubild_zahl($e['azimut'], 0, $L), schaubild_zahl($e['elevation'], 0, $L)) : bw_t('BILD.X_NACHT');
    return $teil;
}

/** Zeitfenster, letzter Befehl und Abstand je Ziel fuer heute. */
function bw_schaubild_tag(array $c, array $s, $jetzt)
{
    $heute = strtotime('today 00:00', $jetzt);
    $ende = strtotime('tomorrow 00:00', $jetzt);
    $von = strtotime(date('Y-m-d ', $jetzt) . $c['von']);
    $bis = strtotime(date('Y-m-d ', $jetzt) . $c['bis']);
    $fenster = $von <= $bis ? array(array($von, $bis)) : array(array($heute, $bis), array($von, $ende));
    $letzte = isset($s['letzte']) ? (int) $s['letzte'] : 0;
    $takt = bw_sonne_takt_stand($s);
    $weg = $takt !== null ? $takt['offen'] : array();
    $spuren = array();
    foreach (bw_ziele($c) as $z) {
        $strecken = array();
        foreach ($fenster as $f) { $strecken[] = array('von' => $f[0], 'bis' => $f[1], 'art' => 'plan', 'text' => sprintf(bw_t('BILD.FENSTER_TEXT'), $c['von'], $c['bis'])); }
        $aus = in_array($z['nr'], $weg, true);
        if ($letzte > 0 && $letzte + 60 * (int) $c['abstand'] > $heute && $letzte <= $jetzt) {
            $strecken[] = array('von' => max($heute, $letzte), 'bis' => min($ende, $letzte + 60 * (int) $c['abstand']), 'art' => $aus ? 'grau' : (empty($s['fehler']) ? 'gut' : 'schlecht'),
                'text' => sprintf(bw_t($aus ? 'BILD.WEG_TEXT' : (empty($s['fehler']) ? 'BILD.BEFEHL_TEXT' : 'BILD.FEHLER_TEXT')), date('H:i', $letzte), date('H:i', $letzte + 60 * (int) $c['abstand'])));
        }
        $fa = bw_sonne_fassaden_von($c, $z['nr']);
        $spuren[] = array('name' => sprintf(bw_t('BILD.ZIEL'), $z['nr']), 'unter' => $fa ? implode('°, ', $fa) . '°' : '', 'strecken' => $strecken);
    }
    return array('art' => 'zeitleiste', 'id' => 'tag', 'titel' => bw_t('BILD.T_TAG'), 'text' => bw_t('BILD.X_TAG'), 'von' => $heute, 'bis' => $ende, 'jetzt' => $jetzt, 'spuren' => $spuren,
        'legende' => array('plan' => bw_t('BILD.L_FENSTER'), 'gut' => bw_t('BILD.L_BEFEHL'), 'grau' => bw_t('BILD.L_WEG'), 'schlecht' => bw_t('BILD.L_FEHLER')), 'leer' => bw_t('BILD.LEER_ZIEL'));
}

function bw_schaubild()
{
    $c = bw_config(false);
    $s = bw_stand_lesen();
    $w = bw_werte($c, $s);
    $L = array('t' => 'bw_t');
    $jetzt = time();
    $lauf = bw_lauf_lesen();
    $letzte = isset($s['letzte']) ? (int) $s['letzte'] : 0;
    $regler = array(
        array('id' => 'jetzt', 'befehl' => 'jetzt', 'name' => bw_t('BILD.B_JETZT'), 'hilfe' => bw_t('BILD.H_JETZT'), 'knopf' => bw_t('BILD.K_JETZT'), 'frage' => bw_t('BILD.F_JETZT'), 'http' => bw_schaubild_http($c, 'jetzt')),
        array('id' => 'abstand', 'einstellung' => true, 'art' => 'ganz', 'name' => bw_t('BILD.B_ABSTAND'), 'hilfe' => bw_t('BILD.H_ABSTAND'), 'min' => 5, 'max' => 720, 'schritt' => 5, 'einheit' => 'min', 'wert' => (int) $c['abstand']),
        array('id' => 'pruefen', 'befehl' => 'pruefen', 'name' => bw_t('BILD.B_PRUEFEN'), 'hilfe' => bw_t('BILD.H_PRUEFEN'), 'knopf' => bw_t('BILD.K_PRUEFEN'), 'http' => bw_schaubild_http($c, 'pruefen')),
    );
    $karten = array(
        array('name' => bw_t('BILD.N_WAECHTER'), 'text' => bw_t(empty($c['aktiv']) ? 'BILD.AUS' : ($w['FENSTER'] ? 'BILD.IM_FENSTER' : 'BILD.AUSSER_FENSTER')),
            'lage' => empty($c['aktiv']) ? 'aus' : ($w['FEHLER'] > 0 ? 'fehler' : 'an'),
            'werte' => array(array(bw_t('BILD.LETZTER'), $letzte > 0 ? schaubild_wochentag($letzte, $L) . ' ' . date('H:i', $letzte) : '–'),
                array(bw_t('BILD.ANTWORT'), $w['CODE'] > 0 ? 'HTTP ' . $w['CODE'] : '–'),
                array(bw_t('BILD.GESENDET'), (string) $w['GESENDET']), array(bw_t('BILD.FEHLER'), (string) $w['FEHLER'])),
            'regler' => array('jetzt', 'abstand')),
        array('name' => bw_t('BILD.N_WIRKUNG'), 'text' => $w['SCHARF'] < 0 ? '' : sprintf(bw_t('BILD.SCHARF'), $w['SCHARF'], $w['AUTOMATIKEN']),
            'lage' => $w['SCHARF'] < 0 ? 'aus' : ($w['SCHARF'] === $w['AUTOMATIKEN'] ? 'an' : 'warn'),
            'werte' => array(array(bw_t('BILD.GEZAEHLT'), !empty($s['scharf_ts']) && $w['SCHARF'] >= 0 ? schaubild_wochentag((int) $s['scharf_ts'], $L) . ' ' . date('H:i', (int) $s['scharf_ts']) : '–')),
            'anteil' => $w['AUTOMATIKEN'] > 0 ? 100 * $w['SCHARF'] / $w['AUTOMATIKEN'] : null,
            'regler' => array('pruefen')),
    );
    if (!empty($c['wetter_ein'])) {
        $e = bw_wetter_bewerten($c, bw_wetter_lesen(), $jetzt);
        $regler[] = array('id' => 'sonne_min', 'einstellung' => true, 'art' => 'ganz', 'name' => bw_t('BILD.B_SONNE_MIN'), 'hilfe' => bw_t('BILD.H_NULL'), 'min' => 0, 'max' => 1500, 'schritt' => 10, 'einheit' => 'W/m²', 'wert' => (int) $c['sonne_min']);
        $regler[] = array('id' => 'wind_max', 'einstellung' => true, 'art' => 'ganz', 'name' => bw_t('BILD.B_WIND_MAX'), 'hilfe' => bw_t('BILD.H_NULL'), 'min' => 0, 'max' => 60, 'einheit' => 'm/s', 'wert' => (int) $c['wind_max']);
        $karten[] = array('name' => bw_t('BILD.N_WETTER'), 'text' => bw_t($e['lage'] === 'ausgefallen' ? 'BILD.W_OHNE' : ($e['sperrt'] === '' ? 'BILD.W_FREI' : 'BILD.W_HAELT')),
            'lage' => $e['lage'] === 'ausgefallen' ? 'weg' : ($e['sperrt'] === '' ? 'an' : 'warn'),
            'werte' => array(array(bw_t('BILD.STRAHLUNG'), $e['sonne'] === null ? '–' : schaubild_zahl($e['sonne'], 0, $L) . ' W/m²'), array(bw_t('BILD.WIND'), $e['wind'] === null ? '–' : schaubild_zahl($e['wind'], 1, $L) . ' m/s')),
            'regler' => array('sonne_min', 'wind_max'));
    }
    return array('stand' => $lauf['ts'] > 0 ? $lauf['ts'] : null, 'alt_ab' => bw_ok_grenze(), 'hinweis' => empty($c['aktiv']) ? bw_t('BILD.X_AUS') : '',
        'teile' => array(bw_schaubild_kompass($c, $jetzt), bw_schaubild_tag($c, $s, $jetzt), array('art' => 'karten', 'id' => 'lage', 'titel' => bw_t('BILD.T_LAGE'), 'karten' => $karten)),
        'regler' => $regler);
}

function bw_schaubild_http(array $c, $aktion)
{
    return trim((string) $c['aktionstoken']) === '' ? '' : 'http://' . bw_wirtsname() . bw_endpunkt_pfad(array('aktion' => $aktion, 'token' => $c['aktionstoken']));
}

/** Eine Einstellung aus dem Schaubild: dieselbe Pruefung und derselbe Speicherweg wie im Formular. */
function bw_schaubild_einstellen($id, $wert)
{
    if (!in_array($id, array('abstand', 'sonne_min', 'wind_max'), true) || !bw_wert_pruefen($id, $wert)) { return bw_t('BILD.F_WERT'); }
    $c = bw_config();
    $c[$id] = (int) $wert;
    return bw_config_speichern($c) ? true : bw_t('TEXT.SICH_SCHREIBFEHLER');
}

function bw_schaubild_linie()
{
    static $L = null;
    if ($L !== null) { return $L; }
    $L = array(
        't' => 'bw_t',
        'titel' => 'Beschattungswächter',
        'bild' => 'bw_schaubild',
        'cfg' => function () { return bw_config(false); },
        'speichern' => function ($block) {
            $c = bw_config();
            $c['schaubild'] = $block;
            return bw_config_speichern($c) ? true : bw_t('TEXT.SICH_SCHREIBFEHLER');
        },
        'einstellen' => 'bw_schaubild_einstellen',
        'befehle' => function () {
            foreach (array(dirname(dirname(dirname(dirname(__DIR__)))) . '/bin/plugins/' . basename(__DIR__), dirname(dirname(__DIR__)) . '/bin') as $o) {
                if (is_file($o . '/befehle_zuordnung.php')) { return require $o . '/befehle_zuordnung.php'; }
            }
            return null;
        },
        'sperre' => function ($befehl, $wert) {
            $c = bw_config(false);
            if ($befehl === 'pruefen') { return empty($c['pruefen_ein']) ? bw_t('BILD.G_PRUEFEN') : ''; }
            if (empty($c['aktiv'])) { return bw_t('BILD.G_AUS'); }
            return bw_ziele($c) ? '' : bw_t('BILD.LEER_ZIEL');
        },
    );
    return $L;
}

}
return bw_schaubild_linie();
