# Генерирует content/manifest.json — список картинок для лент (ui/ux/art).
# Страница читает его при загрузке и не шлёт сотни лишних запросов,
# выясняя, какие файлы лежат в папках.
# Потом коммитит и пушит всё на сайт.

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $MyInvocation.MyCommand.Path
Set-Location $root

$manifest = [ordered]@{}
foreach ($key in 'ui', 'ux', 'art') {
    $dir = Join-Path 'content' $key
    if (Test-Path $dir) {
        $files = Get-ChildItem -Path $dir -File |
            Where-Object { $_.Extension -in '.png', '.jpg', '.jpeg', '.webp' } |
            Sort-Object { [int]($_.BaseName -replace '\D', '') } |
            ForEach-Object { $_.Name }
        $manifest[$key] = $files
    } else {
        $manifest[$key] = @()
    }
}

$json = (($manifest | ConvertTo-Json) -replace '\\', '/')
[System.IO.File]::WriteAllText("$root\content\manifest.json", $json, (New-Object System.Text.UTF8Encoding $false))
Write-Host "manifest.json обновлён:"
$manifest.GetEnumerator() | ForEach-Object { Write-Host ("  " + $_.Key + ": " + ($_.Value -join ', ')) }

git add -A
git commit -m "Обновление контента (manifest)"
git push
Write-Host ""
Write-Host "Готово, сайт обновляется (минута-две на пересборку)."
