# ============================================================
#  NOLTEPRO SEO SETUP — полный прогон с обработкой ошибок
#  Запускается как файл: ничего не сломает, всё откатит сам
# ============================================================
$ErrorActionPreference = 'Continue'
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
$enc = New-Object System.Text.UTF8Encoding($false)
$repo = 'D:\NoltePro'

function Step { param($m) Write-Host "`n=== $m ===" -ForegroundColor Cyan }
function Ok   { param($m) Write-Host "  OK: $m" -ForegroundColor Green }
function Warn { param($m) Write-Host "  ВНИМАНИЕ: $m" -ForegroundColor Yellow }
function Fail { param($m) Write-Host "  ОШИБКА: $m" -ForegroundColor Red }

# ---------- 0. Окружение ----------
Step '0. Проверка окружения'
if (-not (Test-Path "$repo\.git"))            { Fail "Папка $repo — не git-репозиторий. Остановка."; return }
if (-not (Get-Command git -ErrorAction SilentlyContinue)) { Fail 'git не найден. Установите Git for Windows и запустите снова. Остановка.'; return }
if (-not (Test-Path "$repo\index.html"))      { Fail 'index.html не найден в папке репозитория. Остановка.'; return }
Set-Location $repo
Ok 'Репозиторий, git и index.html на месте'

# ---------- 1. Живой сайт ----------
Step '1. Проверка живого сайта'
foreach ($u in @('https://noltepro.ru/robots.txt','https://noltepro.ru/yandex_005501b632fa5e9b.html')) {
    try {
        $r = Invoke-WebRequest -Uri "${u}?t=$(Get-Date -Format yyyyMMddHHmmss)" -UseBasicParsing -TimeoutSec 15
        Ok "$u отвечает (HTTP $($r.StatusCode))"
    } catch {
        Warn "$u пока недоступен — вероятно, GitHub Pages ещё пересобирается"
    }
}

# ---------- 2. Синхронизация с GitHub ----------
Step '2. Синхронизация с GitHub'
git fetch origin
if ($LASTEXITCODE -ne 0) { Fail 'git fetch не прошёл — проверьте интернет и запустите скрипт ещё раз. Остановка.'; return }

$status  = @(git status --porcelain | Where-Object { $_ })
$dirty   = $status.Count -gt 0
$stashed = $false
if ($dirty) {
    git stash push -u -m 'seo-setup autostash' | Out-Null
    if ($LASTEXITCODE -eq 0) { $stashed = $true; Ok ('Несохранённые изменения отложены в stash (файлов: ' + $status.Count + ')') }
    else { Warn 'Stash не удался — продолжаем как есть' }
} else { Ok 'Незавершённых изменений нет' }

$behind = [int](git rev-list --count HEAD..origin/main 2>$null)
if ($behind -gt 0) {
    Ok "На GitHub $behind новых коммитов — подтягиваем"
    git pull origin main --rebase
    if ($LASTEXITCODE -ne 0) {
        Fail 'Rebase наткнулся на конфликт. Откатываю всё как было.'
        git rebase --abort
        if ($stashed) { git stash pop | Out-Null; Ok 'Отложенные изменения возвращены на место' }
        Fail 'Пришлите мне вывод скрипта — разберём конфликт вручную. Остановка.'
        return
    }
    Ok 'Rebase прошёл'
} else { Ok 'Локальная ветка актуальна' }

if ($stashed) {
    git stash pop | Out-Null
    if ($LASTEXITCODE -eq 0) { Ok 'Отложенные изменения возвращены на место' }
    else {
        Fail 'Stash pop вызвал конфликт. Ничего не потеряно: изменения остались в stash (посмотреть: git stash list).'
        Fail 'Пришлите вывод скрипта — вернём отложенное аккуратно. Остановка.'
        return
    }
}

# ---------- 3. .gitignore ----------
Step '3. .gitignore'
$gi = Join-Path $repo '.gitignore'
if (-not (Test-Path $gi)) { [System.IO.File]::WriteAllText($gi, '', $enc) }
$cur  = @(Get-Content $gi | ForEach-Object { $_.Trim() } | Where-Object { $_ })
$need = @('ssh-keys.txt','user-data.txt','panel_code.txt','index_backup_*.html','.aider*','agents_disabled','api_disabled')
$added = @()
foreach ($n in $need) {
    if ($cur -notcontains $n) { Add-Content -Path $gi -Value $n -Encoding UTF8; $added += $n }
}
if ($added.Count -gt 0) { Ok ('Закрыто от случайного коммита: ' + ($added -join ', ')) } else { Ok '.gitignore уже полный' }

# ---------- 4. Служебные файлы ----------
Step '4. robots.txt, sitemap.xml, файл подтверждения'
if (-not (Test-Path "$repo\robots.txt")) {
    [System.IO.File]::WriteAllText("$repo\robots.txt", "User-agent: *`nAllow: /`n`nSitemap: https://noltepro.ru/sitemap.xml`n", $enc)
    Ok 'robots.txt создан'
} else { Ok 'robots.txt уже есть' }
if (-not (Test-Path "$repo\sitemap.xml")) {
    [System.IO.File]::WriteAllText("$repo\sitemap.xml", "<?xml version=`"1.0`" encoding=`"UTF-8`"?>`n<urlset xmlns=`"http://www.sitemaps.org/schemas/sitemap/0.9`">`n  <url>`n    <loc>https://noltepro.ru/</loc>`n  </url>`n</urlset>`n", $enc)
    Ok 'sitemap.xml создан'
} else { Ok 'sitemap.xml уже есть' }
if (-not (Test-Path "$repo\yandex_005501b632fa5e9b.html")) {
    [System.IO.File]::WriteAllText("$repo\yandex_005501b632fa5e9b.html", "<html>`n    <head>`n        <meta http-equiv=`"Content-Type`" content=`"text/html; charset=UTF-8`">`n    </head>`n    <body>Verification: 005501b632fa5e9b</body>`n</html>", $enc)
    Ok 'Файл подтверждения создан'
} else { Ok 'Файл подтверждения уже есть' }

# ---------- 5. Мета-теги index.html ----------
Step '5. Мета-теги index.html'
$htmlPath = "$repo\index.html"
Copy-Item $htmlPath "$repo\index_backup_seo.html" -Force
$html = [System.IO.File]::ReadAllText($htmlPath, $enc)

$hasTitle = $html -match '(?i)<title[^>]*>[^<]+</title>'
$hasDesc  = $html -match '(?i)<meta[^>]+name=["'']description["'']'
$hasIcon  = $html -match '(?i)<link[^>]+rel=["''](?:shortcut\s+icon|icon)["'']'
$hasOg    = $html -match '(?i)<meta[^>]+property=["'']og:title["'']'
$hasLd    = $html -match '(?i)application/ld\+json'
Write-Host ('  title: ' + $(if ($hasTitle) {'есть'} else {'НЕТ'}) + ' | description: ' + $(if ($hasDesc) {'есть'} else {'НЕТ'}) + ' | favicon: ' + $(if ($hasIcon) {'есть'} else {'НЕТ'}) + ' | Open Graph: ' + $(if ($hasOg) {'есть'} else {'НЕТ'}) + ' | JSON-LD: ' + $(if ($hasLd) {'есть'} else {'НЕТ'}))

$insert = New-Object System.Collections.Generic.List[string]
if (-not $hasTitle) { $insert.Add('    <title>Nolte Küchen — комплектация объектов под ключ | Нольте Сервис</title>') }
if (-not $hasDesc)  { $insert.Add('    <meta name="description" content="Nolte Küchen — комплектация объектов под ключ: кухни для новостроек и ЖК, проектная работа, доставка и монтаж. ООО «Нольте Сервис», Москва.">') }
$fav = Get-ChildItem $repo -File -Filter 'favicon.*' | Select-Object -First 1
if ($fav -and -not $hasIcon) {
    $insert.Add(('    <link rel="icon" href="/' + $fav.Name + '" type="image/x-icon">'))
    Ok ('Фавиконка найдена и подключается: ' + $fav.Name)
} elseif (-not $fav) { Warn 'favicon.* в корне нет — фавиконку добавим отдельно позже' }
if (-not $hasOg) {
    foreach ($l in @(
        '    <meta property="og:title" content="Nolte Küchen — комплектация объектов под ключ">',
        '    <meta property="og:description" content="Кухни Nolte Küchen для новостроек и ЖК: проектная работа, доставка, монтаж. Москва.">',
        '    <meta property="og:url" content="https://noltepro.ru/">',
        '    <meta property="og:type" content="website">',
        '    <meta property="og:locale" content="ru_RU">'
    )) { $insert.Add($l) }
}

if ($insert.Count -gt 0) {
    $idx = $html.IndexOf('<head', [System.StringComparison]::OrdinalIgnoreCase)
    if ($idx -lt 0) {
        Fail 'Тег <head> не найден — мета-теги не вставлены. Пришлите первые 30 строк index.html.'
    } else {
        $end  = $html.IndexOf('>', $idx) + 1
        $html = $html.Insert($end, "`r`n" + ($insert -join "`r`n"))
        Ok ('В <head> добавлено тегов: ' + $insert.Count)
    }
} else { Ok 'Основные мета-теги уже есть' }

# ---------- 6. JSON-LD и Метрика ----------
Step '6. Микроразметка и Яндекс Метрика'
$tail = New-Object System.Collections.Generic.List[string]
if (-not $hasLd) {
    foreach ($l in @(
        '    <script type="application/ld+json">',
        '    {',
        '      "@context": "https://schema.org",',
        '      "@type": "Organization",',
        '      "name": "Nolte Küchen",',
        '      "url": "https://noltepro.ru/",',
        '      "address": { "@type": "PostalAddress", "addressLocality": "Москва", "addressCountry": "RU" },',
        '      "parentOrganization": { "@type": "Organization", "name": "ООО «Нольте Сервис»" }',
        '    }',
        '    </script>'
    )) { $tail.Add($l) }
    Ok 'JSON-LD подготовлен'
}

$ym = Read-Host 'Номер счётчика Яндекс.Метрики (создать на metrika.yandex.ru; Enter — пропустить)'
if ($ym -match '^\d+$') {
    foreach ($l in @(
        '    <script type="text/javascript">',
        '      (function(m,e,t,r,i,k,a){m[i]=m[i]||function(){(m[i].a=m[i].a||[]).push(arguments)};',
        '      m[i].l=1*new Date();k=e.createElement(t),a=e.getElementsByTagName(t)[0],k.async=1,k.src=r,a.parentNode.insertBefore(k,a)})',
        '      (window, document, "script", "https://mc.yandex.ru/metrika/tag.js", "ym");',
        "      ym($ym, `"init`", { clickmap:true, trackLinks:true, accurateTrackBounce:true });",
        '    </script>',
        "    <noscript><div><img src=`"https://mc.yandex.ru/watch/$ym`" style=`"position:absolute; left:-9999px;`" alt=`"`"></div></noscript>"
    )) { $tail.Add($l) }
    Ok 'Код Метрики добавлен'
} else { Warn 'Метрика пропущена — добавим позже отдельной командой' }

if ($tail.Count -gt 0) {
    $hIdx = $html.LastIndexOf('</head', [System.StringComparison]::OrdinalIgnoreCase)
    if ($hIdx -lt 0) {
        Fail 'Закрывающий </head> не найден — блок не вставлен. Пришлите мне начало файла.'
    } else {
        $html = $html.Insert($hIdx, ($tail -join "`r`n") + "`r`n")
        Ok ('Перед </head> вставлено строк: ' + $tail.Count)
    }
}
[System.IO.File]::WriteAllText($htmlPath, $html, $enc)
Ok 'index.html сохранён (страховочная копия: index_backup_seo.html)'

# ---------- 7. Коммит и пуш ----------
Step '7. Коммит и пуш'
git add .gitignore index.html robots.txt sitemap.xml yandex_005501b632fa5e9b.html
git diff --cached --quiet
if ($LASTEXITCODE -eq 1) {
    git commit -m 'SEO: robots, sitemap, verification, meta, OG, JSON-LD, Metrika, gitignore'
    if ($LASTEXITCODE -ne 0) { Fail 'Коммит не прошёл (обычно не заданы имя/email в git: git config --global user.name / user.email). Пришлите вывод. Остановка.'; return }
    Ok 'Коммит создан'
} else { Ok 'Новых изменений для коммита нет — всё уже в репозитории' }

git push origin main
if ($LASTEXITCODE -ne 0) {
    Warn 'Пуш отклонён — подтягиваем и повторяем'
    git pull origin main --rebase
    if ($LASTEXITCODE -ne 0) {
        git rebase --abort
        Fail 'Конфликт при повторном rebase, откатил. Пришлите вывод. Остановка.'
        return
    }
    git push origin main
    if ($LASTEXITCODE -eq 0) { Ok 'Повторный пуш прошёл' } else { Fail 'Пуш не прошёл и со второй попытки. Пришлите вывод. Остановка.'; return }
} else { Ok 'Пуш прошёл с первого раза' }

# ---------- 8. Финальная проверка ----------
Step '8. Финальная проверка сайта (до 3 попыток, пауза 45 сек)'
$ready = $false
for ($i = 1; $i -le 3; $i++) {
    Start-Sleep -Seconds 45
    try {
        Invoke-WebRequest -Uri "https://noltepro.ru/robots.txt?t=$(Get-Date -Format yyyyMMddHHmmss)" -UseBasicParsing -TimeoutSec 20 | Out-Null
        Ok 'robots.txt открылся — сборка Pages прошла!'
        $ready = $true
        break
    } catch { Warn "Попытка $i из 3: robots.txt ещё 404 — ждём" }
}

Step '9. Что сделать руками в браузере'
if ($ready) {
    Write-Host '  1. Вебмастер -> кнопка «Подтвердить»' -ForegroundColor Yellow
    Write-Host '  2. Индексирование -> Файлы Sitemap -> https://noltepro.ru/sitemap.xml' -ForegroundColor Yellow
    Write-Host '  3. Индексирование -> Переобход страниц -> https://noltepro.ru/' -ForegroundColor Yellow
} else {
    Write-Host '  Сборка ещё идёт: через 5 минут обновите https://noltepro.ru/robots.txt' -ForegroundColor Yellow
    Write-Host '  затем те же 3 шага в Вебмастере. Статус сборки: вкладка Actions на github.com' -ForegroundColor Yellow
}
Write-Host "`nСкрипт завершён." -ForegroundColor Green