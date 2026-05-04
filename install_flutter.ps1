[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
$ProgressPreference = 'SilentlyContinue'

$flutterUrl = 'https://storage.googleapis.com/flutter_infra_release/releases/stable/windows/flutter_windows_3.27.1-stable.zip'
$zipPath = "$env:USERPROFILE\flutter_windows.zip"
$installPath = "$env:USERPROFILE\flutter"

Write-Host 'Flutter SDK indiriliyor...'
Invoke-WebRequest -Uri $flutterUrl -OutFile $zipPath -UseBasicParsing
$size = (Get-Item $zipPath).Length / 1MB
Write-Host "Indirme tamamlandi. Boyut: $size MB"

Write-Host 'Aciliyor...'
Expand-Archive -Path $zipPath -DestinationPath $env:USERPROFILE -Force
Write-Host "Flutter su konuma kuruldu: $installPath"

# PATH'e ekle
$currentPath = [Environment]::GetEnvironmentVariable('Path', 'User')
if ($currentPath -notlike "*$installPath\bin*") {
    [Environment]::SetEnvironmentVariable("Path", "$currentPath;$installPath\bin", 'User')
    Write-Host 'PATH guncellendi.'
}

# Temizlik
Remove-Item $zipPath -Force
Write-Host 'Kurulum tamamlandi! Terminali yeniden acin ve "flutter doctor" calistirin.'
