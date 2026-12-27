# создание исключения выполнения скриптов на время процесса PS
Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass -Force

$backupRoot = "C:\LGPO_30\Backup"
$lgpoExe    = "C:\LGPO_30\LGPO.exe"

# 1. Запускаем бэкап с указанным именем
& $lgpoExe /b $backupRoot /n "Before Audit"

# 2. Находим только что созданную папку бэкапа (самую свежую с GUID)
$latestBackup = Get-ChildItem -Path $backupRoot -Directory | 
                Where-Object { $_.Name -match '^\{[0-9A-F\-]+\}$' } | 
                Sort-Object CreationTime -Descending | 
                Select-Object -First 1

$auditCsv = Join-Prath $latestBackup.FullName "DomainSysvol\GPO\Machine\microsoft\windows nt\Audit\audit.csv"

if (Test-Path $auditCsv) {
    # 3. Читаем выгруженный файл в системной кодировке (Windows-1251)
    $lines = Get-Content $auditCsv -Encoding Default
    $result = [System.Collections.Generic.List[string]]::new()
    $result.Add("Machine Name,Policy Target,Subcategory,Subcategory GUID,Inclusion Setting,Exclusion Setting,Setting Value")

    foreach ($line in $lines | Select-Object -Skip 1) {
        # Извлекаем GUID и финальное числовое значение (0, 1, 2 или 3) в конце строки
        if ($line -match '(\{0CCE[0-9A-F\-]+\}).*,(\d+)\s*$') {
            $guid = $matches[1]
            $val  = $matches[2]
            
            $inc = switch ($val) {
                "1" { "Success" }
                "2" { "Failure" }
                "3" { "Success and Failure" }
                default { "No Auditing" }
            }
                
            $result.Add(",System,Subcategory,$guid,$inc,,$val")
        }
    }

    # 4. Перезаписываем audit.csv внутри бэкапа в чистом ASCII (без BOM и кириллицы)
    [System.IO.File]::WriteAllLines($auditCsv, $result, [System.Text.Encoding]::ASCII)
    Write-Host "Done! The corrected backup is in: $($latestBackup.FullName)" -ForegroundColor Green
} else {
    Write-Warning "file audit.csv not found inside backup created."
}
