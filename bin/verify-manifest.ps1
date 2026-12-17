# Holds bucket/souther.json to the release it names, as a user meets it. Each of these has to hold,
# and the first that does not ends this with an error:
#   - its hash is the line for its zip in that release's SHA256SUMS. Scoop checks a download against
#     the manifest's hash, so that hash is the release's published one and not one taken of whatever
#     was downloaded;
#   - Scoop installs it;
#   - the souther it puts on the path names that version, as a whole word.
# Scoop has to be installed and on the path (bin/install-scoop.ps1).
$ErrorActionPreference = 'Stop'

$bucket = Join-Path $PSScriptRoot '..\bucket\souther.json'
$manifest = Get-Content $bucket -Raw | ConvertFrom-Json
$version = $manifest.version
$url = $manifest.architecture.'64bit'.url
$hash = $manifest.architecture.'64bit'.hash

$release = "https://github.com/souther-lang/souther/releases/download/v$version/"
if (-not $url.StartsWith($release)) {
    throw "the manifest names $version and downloads $url, which is not of that release"
}
$zip = $url.Substring($release.Length)

$sums = Join-Path ([IO.Path]::GetTempPath()) "SHA256SUMS-$version"
Invoke-WebRequest -Uri "${release}SHA256SUMS" -OutFile $sums
$lines = @(Get-Content $sums | Where-Object { ($_ -split '\s+')[-1].TrimStart('*') -ceq $zip })
if ($lines.Count -ne 1) {
    throw "SHA256SUMS of v$version has $($lines.Count) lines for $zip, and one is what the hash is read from"
}
$published = ($lines[0] -split '\s+')[0]
if ($hash -ne $published) {
    throw "the manifest's hash of $zip is $hash and the release published $published"
}
Write-Output "hash of $zip is the one v$version published"

scoop install $bucket
if ($LASTEXITCODE -ne 0) { throw "scoop install ended with $LASTEXITCODE" }

$said = (souther --version 2>&1 | Out-String)
if ($LASTEXITCODE -ne 0) { throw "souther --version ended with ${LASTEXITCODE}: $said" }
if ($said -notmatch "(?<![\w.-])$([regex]::Escape($version))(?![\w.-])") {
    throw "installed $version and souther --version says: $said"
}
Write-Output $said
