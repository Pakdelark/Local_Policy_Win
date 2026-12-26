$configRoot = "C:\LGPO_30\Config"
$lgpoExe = "C:\LGPO_30\LGPO.exe"

cp $configRoot\Xfile1.admx C:\Windows\PolicyDefinitions
cp $configRoot\Xfile2.adml C:\Windows\PolicyDefinitions\en-US
# 2. Находим созданную папку конфигурации (самую свежую с GUID)
$latestСonfig = Get-ChildItem -Path $configRoot -Directory | 
                Where-Object { $_.Name -match '^\{[0-9A-F\-]+\}$' } | 
                Sort-Object CreationTime -Descending | 
                Select-Object -First 
Write-Host "$latestСonfig.FullName" 
$lgpoExe /e audit
#$lgpoExe /g 'C:\LGPO_30\Backup\{0D1F4B6_name_policy}\' /v