<?php
/* Angaben fuer den Healthcheck (bin/healthcheck, gesund.php). */
return array(
    'name' => 'Beschattungswächter',
    'bibliothek' => 'html/bw_lib.php',
    'lage' => 'bw_gesund_lage',
    'takt' => array('cron.05min'),
    'konfig' => array('beschattung.json' => '.backup.json'),
);
