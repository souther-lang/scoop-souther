# Moves bucket/souther.json to the newest Souther release, holds it there (bin/verify-manifest.ps1),
# and only then, with -Commit, commits and pushes it to main. main is the bucket users read, so
# nothing reaches it that has not installed. A release that is already there is left alone.
#
# The newest release is GitHub's latest, which a pre-release never is. Scoop's checkver and
# autoupdate write the version, the URL and the hash; a manifest they leave at another version is an
# error here rather than a quiet run that changes nothing.
# Scoop has to be installed and on the path (bin/install-scoop.ps1). GH_TOKEN, where set, is sent to
# the GitHub API so a runner's shared address is not refused for its rate.
param([switch] $Commit)
$ErrorActionPreference = 'Stop'

$bucket = Join-Path $PSScriptRoot '..\bucket'
$file = Join-Path $bucket 'souther.json'
$current = (Get-Content $file -Raw | ConvertFrom-Json).version

$headers = @{}
if ($env:GH_TOKEN) { $headers['Authorization'] = "Bearer $env:GH_TOKEN" }
$tag = (Invoke-RestMethod -Uri 'https://api.github.com/repos/souther-lang/souther/releases/latest' -Headers $headers).tag_name
if (-not $tag.StartsWith('v')) { throw "the latest release's tag $tag does not start with v" }
$latest = $tag.Substring(1)
if ($latest -eq $current) {
    Write-Output "the bucket is at $current, the latest release"
    return
}

$checkver = Join-Path (scoop prefix scoop) 'bin\checkver.ps1'
& $checkver souther -Dir $bucket -Update -Version $latest -ThrowError
$written = (Get-Content $file -Raw | ConvertFrom-Json).version
if ($written -ne $latest) {
    throw "checkver left the manifest at $written, and the latest release is $latest"
}

& (Join-Path $PSScriptRoot 'verify-manifest.ps1')

if ($Commit) {
    git config user.name 'github-actions[bot]'
    git config user.email '41898282+github-actions[bot]@users.noreply.github.com'
    git add $file
    git commit -m "souther $latest"
    if ($LASTEXITCODE -ne 0) { throw "git commit ended with $LASTEXITCODE" }
    git push origin HEAD:main
    if ($LASTEXITCODE -ne 0) { throw "git push ended with $LASTEXITCODE" }
}
