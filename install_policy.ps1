# создание исключения выполнения скриптов на время процесса PS
Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass -Force

$configRoot = "C:\LGPO_30\Config"
$lgpoExe = "C:\LGPO_30\LGPO.exe"

# 1. Копируем файлы для расширения политики в назначенные дирректории
cp $configRoot\Xfile1.admx C:\Windows\PolicyDefinitions
cp $configRoot\Xfile2.adml C:\Windows\PolicyDefinitions\en-US

# 2. Находим созданную папку конфигурации (самую свежую с GUID)
$latestConfig = Get-ChildItem -Path $configRoot -Directory | 
                Where-Object { $_.Name -match '^\{[0-9A-F\-]+\}$' } | 
                Sort-Object CreationTime -Descending | 
                Select-Object -First 1
Write-Host "Configure folger" $latestConfig.FullName -ForegroundColor Green
& $lgpoExe /e audit
& $lgpoExe /g $latestConfig.FullName /v

