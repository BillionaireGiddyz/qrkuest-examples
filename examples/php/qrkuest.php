<?php
// PHP 8.2+ CLI with ext-curl. Keep this script outside the web root.
declare(strict_types=1);

if (PHP_SAPI !== 'cli') {
    http_response_code(404);
    exit;
}
ini_set('display_errors', '0');
umask(0077);

const HOST = 'custom-qr-code-generator-with-logo-qrkuest1.p.rapidapi.com';

function stop(string $message): never
{
    fwrite(STDERR, $message . PHP_EOL);
    exit(1);
}

function runExample(array $args): void
{
    $recipes = json_decode(file_get_contents(__DIR__ . '/../requests.json'), true, 32, JSON_THROW_ON_ERROR);
    $name = $args[1] ?? '';
    if (!isset($recipes[$name]) || count($args) > 3) {
        stop('Choose one example: ' . implode(', ', array_keys($recipes)));
    }
    $sample = $recipes[$name];
    $file = $sample['file'];
    if (isset($args[2]) && !isset($sample['upload'])) {
        stop('Only logo, decode and validate accept a file.');
    }
    if (file_exists($file)) {
        stop('Move the existing output before making another call.');
    }

    $key = getenv('RAPIDAPI_KEY');
    if ($key === false || !preg_match('/\A[!-~]+\z/', $key)) {
        stop('Set RAPIDAPI_KEY in the server environment.');
    }
    $body = $sample['body'] ?? null;
    if (isset($sample['upload'])) {
        $logo = $name === 'logo';
        $path = realpath($args[2] ?? ($logo ? __DIR__ . '/../../gallery/mark.png' : 'qr.png'));
        $limit = ($logo ? 1 : 4) * 1024 * 1024;
        if (!$path || !is_file($path) || filesize($path) > $limit) {
            stop('Use a local logo up to 1 MiB or a scan image up to 4 MiB.');
        }
        $image = file_get_contents($path, false, null, 0, $limit + 1);
        if ($image === false || $image === '' || strlen($image) > $limit) {
            stop('Check the image size and permissions.');
        }
        $body[$sample['upload']] = base64_encode($image);
    }

    $headers = ['X-RapidAPI-Host: ' . HOST, 'X-RapidAPI-Key: ' . $key];
    $received = [];
    $curl = curl_init('https://' . HOST . $sample['path']);
    if ($body !== null) {
        $headers[] = 'Content-Type: application/json';
        curl_setopt($curl, CURLOPT_POSTFIELDS, json_encode($body, JSON_THROW_ON_ERROR));
    }
    curl_setopt_array($curl, [
        CURLOPT_HTTPHEADER => $headers,
        CURLOPT_RETURNTRANSFER => true,
        CURLOPT_FOLLOWLOCATION => false,
        CURLOPT_TIMEOUT => 90,
        CURLOPT_HEADERFUNCTION => static function ($handle, string $line) use (&$received): int {
            $pair = explode(':', $line, 2);
            if (count($pair) === 2) {
                $received[strtolower(trim($pair[0]))] = trim($pair[1]);
            }
            return strlen($line);
        },
    ]);
    $data = curl_exec($curl);
    $status = curl_getinfo($curl, CURLINFO_RESPONSE_CODE);
    if (!is_string($data)) {
        stop('Transport failed. Check usage before retrying.');
    }
    if ($status !== 200) {
        $hint = match ($status) {
            401 => 'Check your key and application.',
            403 => 'Check access, size and format.',
            422 => 'Review your upload, fields or contrast.',
            429 => 'Check remaining quotas and reset times before another request.',
            default => 'Check usage before retrying.',
        };
        stop("HTTP $status. $hint");
    }

    if ($data === '' || strlen($data) > 6 * 1024 * 1024) {
        stop('Unexpected response length.');
    }
    $mime = explode(';', $received['content-type'] ?? '')[0];
    $mismatch = false;
    if (str_ends_with($file, '.json')) {
        $value = json_decode($data, false, 32, JSON_THROW_ON_ERROR);
        if ($mime !== 'application/json' || !is_object($value)) {
            stop('Expected a JSON object.');
        }
        if ($name === 'decode' && !is_string($value->data ?? null)) {
            stop('Expected decoded text.');
        }
        if ($name === 'validate') {
            if (!is_bool($value->verified ?? null)) {
                stop('Expected a verification result.');
            }
            $mismatch = !$value->verified;
        }
    } else {
        $format = $body['format'] ?? 'png';
        $expected = $format === 'svg' ? 'image/svg+xml' : 'image/' . $format;
        if ($mime !== $expected || ($received['x-qr-verified'] ?? '') !== 'true') {
            stop('Expected a verified image of the requested type.');
        }
        if ($name === 'logo' && ($received['x-qr-error-correction'] ?? '') !== 'H') {
            stop('Expected high error correction.');
        }
    }
    $out = fopen($file, 'xb');
    if (!$out || fwrite($out, $data) !== strlen($data) || !fclose($out)) {
        stop('Cannot write the new output file.');
    }
    echo "Saved $file", PHP_EOL;
    if ($mismatch) {
        stop('No readable QR matched the expected text.');
    }
}

try {
    runExample($argv);
} catch (Throwable) {
    stop('Check the local files, PHP curl extension and usage before retrying.');
}
