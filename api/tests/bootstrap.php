<?php

declare(strict_types=1);

require __DIR__ . '/../vendor/autoload.php';

// Load index.php as a library (pure functions + WORDS) without handling a request.
const FLATZHARE_NO_MAIN = true;
require __DIR__ . '/../index.php';
