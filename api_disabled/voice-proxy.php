<?php
// Прокси голосового канала: аудио из браузера в ИИ-сервис и обратно
// (распознавание речи, ответ консультанта, синтез речи).

header('Content-Type: application/json; charset=utf-8');

require __DIR__ . '/config.php';

if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    http_response_code(405);
    echo json_encode(['ok' => false, 'error' => 'Метод не поддерживается']);
    exit;
}

// TODO: приём аудио, STT, вызов консультанта (промпт
// agents/prompts/voice-consultant.md), TTS с кэшем в audio/tts-cache.

echo json_encode([
    'ok'      => true,
    'message' => 'Голосовой прокси подключается: впишите параметры ИИ-сервиса в config.php.',
]);
