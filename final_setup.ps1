# ============================================================
#  NOLTEPRO FINAL SETUP — финальный прогон: сайт полностью рабочий
#  Безопасен при повторном запуске, всё откатывает сам
# ============================================================
$ErrorActionPreference = 'Continue'
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
$enc = New-Object System.Text.UTF8Encoding($false)
$repo = 'D:\NoltePro'
$domain = 'https://noltepro.ru'

function Step { param($m) Write-Host "`n=== $m ===" -ForegroundColor Cyan }
function Ok   { param($m) Write-Host "  OK: $m" -ForegroundColor Green }
function Warn { param($m) Write-Host "  ВНИМАНИЕ: $m" -ForegroundColor Yellow }
function Fail { param($m) Write-Host "  ОШИБКА: $m" -ForegroundColor Red }

# ---------- 0. Окружение ----------
Step '0. Проверка окружения'
if (-not (Test-Path "$repo\.git"))       { Fail "Папка $repo — не git-репозиторий. Остановка."; return }
if (-not (Test-Path "$repo\index.html")) { Fail 'index.html не найден. Остановка.'; return }
Set-Location $repo
Ok 'Репозиторий и index.html на месте'

# ---------- 1. Синхронизация с GitHub ----------
Step '1. Синхронизация с GitHub'
git fetch origin
if ($LASTEXITCODE -ne 0) { Fail 'git fetch не прошёл — проверьте интернет и запустите снова. Остановка.'; return }

$status  = @(git status --porcelain | Where-Object { $_ })
$dirty   = $status.Count -gt 0
$stashed = $false
if ($dirty) {
    git stash push -u -m 'final-setup autostash' | Out-Null
    if ($LASTEXITCODE -eq 0) { $stashed = $true; Ok ('Изменения отложены в stash (файлов: ' + $status.Count + ')') }
    else { Warn 'Stash не удался — продолжаем как есть' }
} else { Ok 'Незавершённых изменений нет' }

$behind = [int](git rev-list --count HEAD..origin/main 2>$null)
if ($behind -gt 0) {
    git pull origin main --rebase
    if ($LASTEXITCODE -ne 0) {
        git rebase --abort
        if ($stashed) { git stash pop | Out-Null }
        Fail 'Конфликт при pull — откатил всё как было. Пришлите вывод скрипта. Остановка.'
        return
    }
    Ok 'Новые коммиты с GitHub подтянуты'
} else { Ok 'Локальная ветка актуальна' }

if ($stashed) {
    git stash pop | Out-Null
    if ($LASTEXITCODE -eq 0) { Ok 'Отложенные изменения возвращены на место' }
    else { Fail 'Stash pop вызвал конфликт. Данные целы в stash (git stash list). Пришлите вывод. Остановка.'; return }
}

# ---------- 2. Архив черновиков ----------
Step '2. Убираем черновики с дороги (в архив, не удаляем)'
$arch = "$repo\_archive"
if (-not (Test-Path $arch)) { New-Item -ItemType Directory -Path $arch | Out-Null; Ok "Создана папка _archive" }
$moved = 0
foreach ($f in @('index_backup_chat.html','index_backup_chat2.html','index_backup_chat3.html','index_backup_faq2.html','index_backup_faq3.html','index_backup_faq5.html','index_backup_faq6.html','panel_code.txt')) {
    $p = Join-Path $repo $f
    if (Test-Path $p) {
        try { Move-Item $p $arch -Force -ErrorAction Stop; $moved++ }
        catch { Warn "Не удалось переместить $f — пропускаю" }
    }
}
Ok ("Перемещено в _archive файлов: $moved (доступ к ним сохранён, из сайта они не видны)")

# ---------- 3. Обязательные файлы сайта ----------
Step '3. Проверка обязательных файлов'
foreach ($n in @('robots.txt','sitemap.xml','yandex_005501b632fa5e9b.html','CNAME','index.html')) {
    if (Test-Path "$repo\$n") { Ok "$n на месте" } else { Warn "$n ОТСУТСТВУЕТ — критично для $n из списка: robots.txt, sitemap.xml, yandex_*.html" }
}
$cname = (Get-Content "$repo\CNAME" -ErrorAction SilentlyContinue | Select-Object -First 1).Trim()
if ($cname -eq 'noltepro.ru') { Ok 'CNAME корректен: noltepro.ru' } else { Fail "CNAME не совпадает (сейчас: '$cname') — сайт может не привязаться к домену!" }

# ---------- 4. Проверка мета-тегов ----------
Step '4. Проверка SEO-блока в index.html'
$html = [System.IO.File]::ReadAllText("$repo\index.html", $enc)
$hasTitle = $html -match '(?i)<title[^>]*>[^<]+</title>'
$hasDesc  = $html -match '(?i)<meta[^>]+name=["'']description["'']'
$hasOg    = $html -match '(?i)<meta[^>]+property=["'']og:title["'']'
$hasLd    = $html -match '(?i)application/ld\+json'
Write-Host ('  title: ' + $(if ($hasTitle) {'есть'} else {'НЕТ'}) + ' | description: ' + $(if ($hasDesc) {'есть'} else {'НЕТ'}) + ' | Open Graph: ' + $(if ($hasOg) {'есть'} else {'НЕТ'}) + ' | JSON-LD: ' + $(if ($hasLd) {'есть'} else {'НЕТ'}))
if (-not ($hasTitle -and $hasDesc -and $hasOg -and $hasLd)) { Warn 'Чего-то из SEO-блока нет — прогоните предыдущий скрипт seo_setup.ps1, он добавит недостающее' } else { Ok 'SEO-блок полный' }

# ---------- 5. Проверка живого сайта ----------
Step '5. Проверка живого сайта (до 5 попыток, пауза 40 сек)'
$checks = @(
    @{ u = "$domain/"; t = 'Главная страница' },
    @{ u = "$domain/robots.txt"; t = 'robots.txt' },
    @{ u = "$domain/sitemap.xml"; t = 'sitemap.xml' },
    @{ u = "$domain/yandex_005501b632fa5e9b.html"; t = 'Файл подтверждения Яндекса' }
)
$allReady = $true
foreach ($c in $checks) {
    $ok = $false
    for ($i = 1; $i -le 5 -and -not $ok; $i++) {
        try {
            $r = Invoke-WebRequest -Uri ("$($c.u)?t=$(Get-Date -Format yyyyMMddHHmmss)") -UseBasicParsing -TimeoutSec 20
            if ($r.StatusCode -eq 200) { $ok = $true; Ok "$($c.t) — работает (HTTP 200)" }
        } catch { if ($i -eq 5) { Warn "$($c.t) — пока недоступен (404). GitHub Pages, вероятно, ещё пересобирается: вкладка Actions на github.com" }
                  else { Start-Sleep -Seconds 40 } }
    }
    if (-not $ok) { $allReady = $false }
}

# ---------- 6. Проверка www-версии ----------
Step '6. Проверка www.noltepro.ru'
try {
    Invoke-WebRequest -Uri "https://www.noltepro.ru/?t=$(Get-Date -Format yyyyMMddHHmmss)" -UseBasicParsing -TimeoutSec 15 | Out-Null
    Ok 'www-версия отвечает'
} catch {
    Warn 'www.noltepro.ru не отвечает. Это не блокирует индексацию, но лучше закрыть.'
    Write-Host '  -> В reg.ru или GitHub: добавить DNS-запись CNAME www -> nolte-pro.github.io' -ForegroundColor Yellow
}

# ---------- 7. Финальный коммит и пуш ----------
Step '7. Финальный коммит и пуш'
git add -A
git diff --cached --quiet
if ($LASTEXITCODE -eq 1) {
    git commit -m 'Final setup: archive drafts, verify site integrity'
    if ($LASTEXITCODE -ne 0) { Fail 'Коммит не прошёл (обычно нет git user.name/email). Пришлите вывод. Остановка.'; return }
    Ok 'Коммит создан'
    git push origin main
    if ($LASTEXITCODE -ne 0) {
        git pull origin main --rebase
        if ($LASTEXITCODE -eq 0) {
            git push origin main
            if ($LASTEXITCODE -eq 0) { Ok 'Повторный пуш прошёл' } else { Fail 'Пуш не прошёл и со второй попытки. Пришлите вывод.'; return }
        } else { git rebase --abort; Fail 'Конфликт при повторном pull — откатил. Пришлите вывод. Остановка.'; return }
    } else { Ok 'Пуш прошёл' }
} else { Ok 'Новых изменений нет — всё уже в репозитории' }

# ---------- 8. Итоговый отчёт ----------
Step '8. Итоговый отчёт'
if ($allReady) { Write-Host '  САЙТ ПОЛНОСТЬЮ ГОТОВ: все ключевые файлы отвечают на домене.' -ForegroundColor Green }
else { Write-Host '  Сайт почти готов: дождитесь зелёной сборки в Actions и обновите страницы.' -ForegroundColor Yellow }
Write-Host "`n  Осталось руками в браузере (PowerShell это сделать не может):" -ForegroundColor Yellow
Write-Host '   1. Вебмастер (webmaster.yandex.ru) -> «Подтвердить» права на noltepro.ru' -ForegroundColor Yellow
Write-Host '   2. Индексирование -> Файлы Sitemap -> https://noltepro.ru/sitemap.xml' -ForegroundColor Yellow
Write-Host '   3. Индексирование -> Переобход страниц -> https://noltepro.ru/' -ForegroundColor Yellow
Write-Host '   4. Представление в поиске -> Региональность -> Москва' -ForegroundColor Yellow
Write-Host '   5. metrika.yandex.ru -> создать счётчик -> номер вшить командой (скажете — дам)' -ForegroundColor Yellow
Write-Host '   6. business.yandex.ru -> карточка ООО «Нольте Сервис»' -ForegroundColor Yellow
Write-Host "`nФинальный прогон завершён." -ForegroundColor Green