# Installs Scoop on a GitHub Actions runner and puts its shims on the path of the steps after this.
$ErrorActionPreference = 'Stop'
$installer = Join-Path ([IO.Path]::GetTempPath()) 'install-scoop.ps1'
Invoke-RestMethod -Uri https://get.scoop.sh -OutFile $installer
& $installer -RunAsAdmin
"$env:USERPROFILE\scoop\shims" | Out-File -FilePath $env:GITHUB_PATH -Append
