<?php
declare(strict_types=1);

$cfg['blowfish_secret'] = file_get_contents(__DIR__ . '/../phpmyadmin-cookie.key');
$cfg['AllowArbitraryServer'] = false;
$cfg['Servers'][1] = [
    'verbose' => 'Aula · MySQL local',
    'host' => '127.0.0.1',
    'port' => (string) getenv('AULA_PMA_PORT'),
    'auth_type' => 'cookie',
    'AllowNoPassword' => false,
    'only_db' => (string) getenv('AULA_PMA_DATABASE'),
];
