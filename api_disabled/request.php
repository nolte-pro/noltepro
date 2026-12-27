<?php
// Обработка заявки «Пришлите проект — вернёмся со сметой».
// Принимает: тип объекта и объём, имя/компанию, телефон, e-mail,
// комментарий; сохраняет вложения чертежей в uploads/drawings.

header('Content-Type: application/json; charset=utf-8');

if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    http_response_code(405);
    echo json_encode(['ok' => false, 'error' => 'Метод не поддерживается']);
    exit;
}

require __DIR__ . '/config.php';

$email = filter_input(INPUT_POST, 'email', FILTER_VALIDATE_EMAIL);
$phone = $_POST['phone'] ?? '';
$name  = trim($_POST['name'] ?? '');

if (!$email || $phone === '' || $name === '') {
    http_response_code(422);
    echo json_encode(['ok' => false, 'error' => 'Заполните имя, телефон и e-mail']);
    exit;
}

// TODO: сохранение вложений (чертежи, дизайн-проекты) в uploads/drawings
// с проверкой типов файлов и отправка уведомления менеджеру.

echo json_encode([
    'ok'     => true,
    'status' => 'Заявка принята. Вернёмся со сметой.',
]);
