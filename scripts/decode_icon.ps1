$base64 = Get-Content -Raw "$(Split-Path -Parent $MyInvocation.MyCommand.Definition)\..\assets\icon.png.base64"
[IO.File]::WriteAllBytes("$(Split-Path -Parent $MyInvocation.MyCommand.Definition)\..\assets\icon.png", [Convert]::FromBase64String($base64))
Write-Host "Decoded assets\icon.png (1x1 PNG placeholder)."