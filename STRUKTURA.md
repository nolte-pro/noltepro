# noltepro.ru — полная структура внутренних папок

Собрано по эталонной странице «Nolte Küchen — комплектация объектов под ключ | Нольте Сервис».
Эталон не меняется: структура ниже только раскладывает его содержимое по папкам.

```
noltepro.ru/
│
├── index.html                          # Главная страница (все секции одностраничника)
│
├── css/                                # Стили
│   ├── main.css                        # Общие стили, переменные, шрифты
│   ├── header.css                      # Шапка и навигация
│   ├── hero.css                        # Первый экран «Living in the kitchen»
│   ├── ai-consultants.css              # Блок ИИ-консультантов (чат/голос/Алиса)
│   ├── entry.css                       # Вход и категории, форма авторизации
│   ├── catalog.css                     # Новинки 2027, фасады и декоры, таблица ЦГ
│   ├── matrix800.css                   # Блок Matrix800
│   ├── equipment.css                   # Оснащение, ниши под технику
│   ├── led.css                         # LED-подсветка
│   ├── living.css                      # LIVING (гостиные, прихожие, гардероб)
│   ├── warranty.css                    # Гарантии и производство
│   ├── calculator.css                  # Калькулятор объёма по-квартирно
│   ├── projects.css                    # Реализованные объекты
│   ├── workflow.css                    # Шесть шагов «от заявки до монтажа»
│   ├── request-form.css                # Форма заявки
│   ├── contacts.css                    # Контакты и реквизиты
│   ├── footer.css                      # Подвал
│   └── panel/                          # Единая панель помощников
│       ├── panel.css                   # Каркас панели (кнопка, окно, вкладки)
│       ├── dialog.css                  # Вкладка «Диалог»
│       ├── voice.css                   # Вкладка «Голос»
│       ├── images.css                  # Вкладка «Картинки»
│       ├── files.css                   # Вкладка «Файлы»
│       └── project.css                 # Вкладка «Проект» (параметры)
│
├── js/                                 # Скрипты
│   ├── main.js                         # Общая логика, меню, якоря
│   ├── nav.js                          # Навигация, плавный скролл, активные пункты
│   ├── calculator/
│   │   ├── calculator.js               # Расчёт объёма по-квартирно
│   │   ├── object-types.js             # Справочник типов объекта (5 вариантов)
│   │   └── price-groups.js             # Справочник ценовых групп 1–7
│   ├── forms/
│   │   ├── entry-form.js               # Форма авторизации категории (3 варианта)
│   │   ├── request-form.js             # Форма заявки «Пришлите проект»
│   │   ├── validation.js               # Валидация полей (ИНН, телефон, e-mail)
│   │   └── submit.js                   # Отправка на бэкенд, статусы запроса
│   ├── copy-button.js                  # Кнопка «Скопировать» (фраза для Алисы)
│   └── panel/                          # Единая панель помощников
│       ├── panel.js                    # Открытие/закрытие, сворачивание без разрыва
│       ├── tabs.js                     # Переключение вкладок
│       ├── dialog.js                   # Чат с консультантом, история в браузере
│       ├── mode-auto.js                # Режим «Авто» — определение специалиста
│       ├── voice.js                    # Голосовой режим, доступ к микрофону
│       ├── images.js                   # Приём картинок от консультанта, превью
│       ├── files.js                    # Приём чертежей и дизайн-проектов
│       ├── project.js                  # Параметры проекта, подстановка в чат
│       └── site-chat.js                # Мост со штатным чатом сайта
│
├── img/                                # Изображения
│   ├── logo/                           # Логотипы Nolte Küchen и Нольте Сервис
│   ├── hero/                           # Первый экран
│   ├── catalog/                        # Фасады и декоры по коллекциям
│   │   ├── artwood/                    # ARTWOOD (акция 2027)
│   │   ├── perfect-plus/               # PERFECT PLUS Anti-Fingerprint 2.0
│   │   ├── lack/                       # Матовые лаки 22 мм, палитра 2027
│   │   ├── chester/                    # Chester
│   │   ├── pearl/                      # Pearl
│   │   ├── leaf/                       # Leaf
│   │   ├── manhattan/                  # Manhattan
│   │   └── lack-2027/                  # Soft Lack Caramel и др.
│   ├── matrix800/                      # Система высот Matrix800
│   ├── equipment/                      # Полки, MotionLINE, PremiumLINE, мойки
│   ├── led/                            # LED-подсветка, акция «Сила света»
│   ├── living/                         # LIVING: гостиная, прихожая, гардероб
│   ├── factory/                        # Производство, EuroCucina 2024
│   │   ├── eurocucina/                 # Cantera, neoCHALET, neoLEAF, neoLODGE
│   │   └── living-eurocucina/          # HWR, LIVING, FEEL, Lugano Lack
│   ├── projects/                       # Шесть реализованных объектов
│   │   ├── barkli-residence/           # Баркли Residence · 155 кухонь
│   │   ├── ilove/                      # ЖК ILOVE · 120 кухонь
│   │   ├── vnukovo-country-club/       # Vnukovo Country Club · 24 кухни
│   │   ├── akademicheskiy/             # Академический · 500+ кухонь
│   │   ├── lokomotiv/                  # База «Локомотива» · 43 кухни
│   │   └── severnyy-kvartal/           # Северный квартал · 75 кухонь
│   ├── icons/                          # Иконки интерфейса и счётчики
│   └── favicon/                        # Favicon, apple-touch, OG-картинки
│
├── assets/                             # Прочие ресурсы
│   ├── fonts/                          # Веб-шрифты
│   └── docs/                           # Передаваемые с кухней документы
│       ├── instrukciya-ekspluatacii.pdf
│       ├── instrukciya-montazha.pdf
│       └── garantii.pdf
│
├── agents/                             # ИИ-консультанты (закрытая зона, не публиковать)
│   ├── knowledge/
│   │   └── Nolte_baza_znaniy_2026.md   # База знаний агента — главный источник
│   ├── prompts/
│   │   ├── text-consultant.md          # Промпт текстового консультанта
│   │   ├── voice-consultant.md         # Промпт голосового консультанта
│   │   └── alisa-skill.md              # Настройки навыка «Нольте»
│   ├── catalog/                        # Каталог 2027 (цены категорий 0–3)
│   │   ├── price-groups.md             # Ценовые группы фасадов 1–7
│   │   ├── niches.md                   # Ниша под технику, мм
│   │   └── collections/                # Описания коллекций по каталогу
│   └── spec-templates/                 # Шаблоны спецификаций в Excel
│
├── api/                                # Серверная часть
│   ├── entry-request.php               # Обработка запроса категории менеджеру
│   ├── request.php                     # Обработка заявки «Пришлите проект»
│   ├── chat-proxy.php                  # Прокси к ИИ-консультанту
│   ├── voice-proxy.php                 # Прокси голосового канала
│   └── config.php                      # Ключи и адреса (вне git)
│
├── audio/                              # Звук голосового консультанта
│   └── tts-cache/                      # Кэш озвученных ответов
│
├── uploads/                            # Файлы от пользователей
│   ├── drawings/                       # Чертежи и дизайн-проекты
│   └── temp/                           # Временные загрузки
│
└── system/                             # Служебное
    ├── robots.txt
    ├── sitemap.xml
    ├── .htaccess
    └── analytics/                      # Счётчики и метрики
```

## Соответствие разделов эталона и кода

| Раздел эталона | Код | Папка изображений |
|---|---|---|
| Шапка и навигация | header.css, nav.js | img/logo |
| «Living in the kitchen» | hero.css | img/hero |
| ИИ-консультанты: чат, голос, Алиса | ai-consultants.css, js/panel, copy-button.js | — |
| Вход и цены, 3 категории, форма | entry.css, forms/entry-form.js, api/entry-request.php | — |
| Новинки и акции 2027 | catalog.css | img/catalog |
| Фасады и декоры, 7 ценовых групп | catalog.css, price-groups.js | img/catalog |
| Matrix800 | matrix800.css | img/matrix800 |
| Оснащение и ниши под технику | equipment.css | img/equipment |
| LED-подсветка | led.css | img/led |
| LIVING | living.css | img/living |
| Гарантии и производство | warranty.css | img/factory |
| Калькулятор объёма | calculator.css, js/calculator | — |
| Проекты (6 объектов) | projects.css | img/projects |
| Шесть шагов работы | workflow.css | — |
| Заявка | request-form.css, forms/request-form.js, api/request.php | — |
| Контакты и реквизиты | contacts.css | — |
| Единая панель помощников (5 вкладок) | css/panel, js/panel | — |

## Примечания

1. Сайт — одностраничник: все разделы живут в `index.html` секциями, навигация — якорями.
2. Папка `agents/` — внутренняя: в неё уходят база знаний, промпты и каталог с ценами категорий 0–3. В веб-доступ её не открывать.
3. Внешние ссылки эталона (nolte-kuechen.ru, nolte-kuechen.com) остаются как есть — в структуре не дублируются.
4. В `api/config.php` держать ключи; в git не коммитить.
