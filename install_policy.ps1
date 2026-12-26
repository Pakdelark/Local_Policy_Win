# создание исключения выполнения скриптов на время процесса PS
Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass -Force

$configRoot = "C:\LGPO_30\Config"
$lgpoExe = "C:\LGPO_30\LGPO.exe"
$logFile = "C:\LGPO_30\Logs\install.log"
$ErrorActionPreference = "Stop"

try {
	# Проверка прав администратора
	$identity = [Security.Principal.WindowsIdentity]::GetCurrent()
	$principal = New-Object Security.Principal.WindowsPrincipal($identity)

	if (-not $principal.Is.InRole(
		[Security.Principal.WindowsBuiltInRole]::Administrator
	)) {
		throw "Run as administrator."
	}
	

	# 1. Копируем файлы для расширения политики в назначенные дирректории
	cp $configRoot\Xfile1.admx C:\Windows\PolicyDefinitions
	cp $configRoot\Xfile2.adml C:\Windows\PolicyDefinitions\en-US

	# 2. Находим созданную папку конфигурации (самую свежую с GUID)
	$latestConfig = Get-ChildItem -Path $configRoot -Directory | 
                	Where-Object { $_.Name -match '^\{[0-9A-F\-]+\}$' } | 
                	Sort-Object CreationTime -Descending | 
                	Select-Object -First 1
	Write-Host $latestConfig.FullName
	& $lgpoExe /e audit
	& $lgpoExe /g $latestConfig.FullName /v
}
