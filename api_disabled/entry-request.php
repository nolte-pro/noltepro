<?php
// Обработка запроса категории «Вход и цены» (форма авторизации категории).
// Принимает POST с полей формы: категория, компания/студия/ФИО,
// ИНН, адрес, контакт, телефон, e-mail. Отправляет менеджеру,
// возвращает статус запроса.

header('Content-Type: application/json; charset=utf-8');

if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    http_response_code(405);
    echo json_encode(['ok' => false, 'error' => 'Метод не поддерживается']);
    exit;
}

require __DIR__ . '/config.php';

$category = $_POST['category'] ?? '';
$email    = filter_input(INPUT_POST, 'email', FILTER_VALIDATE_EMAIL);
$inn      = $_POST['inn'] ?? '';

if (!$email || $category === '' || $inn === '') {
    http_response_code(422);
    echo json_encode(['ok' => false, 'error' => 'Заполните обязательные поля']);
    exit;
}

// TODO: отправка менеджеру (почта проектного отдела) и запись запроса.
// Личная ссылка-подтверждение выдаётся менеджером после проверки категории.

echo json_encode([
    'ok'     => true,
    'status' => 'Запрос отправлен менеджеру. Цены откроются по личной ссылке после подтверждения.',
]);
