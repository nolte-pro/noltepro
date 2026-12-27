<?php
// Прокси текстового чата к ИИ-консультанту.
// Браузер шлёт сообщения и вложения сюда, сервер передаёт их
// в ИИ-сервис с ключом из config.php — ключ не попадает в браузер.

header('Content-Type: application/json; charset=utf-8');

require __DIR__ . '/config.php';

if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    http_response_code(405);
    echo json_encode(['ok' => false, 'error' => 'Метод не поддерживается']);
    exit;
}

$payload = file_get_contents('php://input');

// TODO: передача payload в ИИ-сервис с AI_API_KEY,
// подстановка system-промпта из agents/prompts/text-consultant.md
// и базы знаний agents/knowledge/Nolte_baza_znaniy_2026.md.

echo json_encode([
    'ok'      => true,
    'message' => 'Прокси подключается: впишите параметры ИИ-сервиса в config.php.',
]);
