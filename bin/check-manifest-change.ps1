# Builds the manifest an update to the latest release has to be, holds the update to it, and writes
# it to be committed:
#
#   bin/check-manifest-change.ps1 -Before <manifest main holds> -After <updated manifest>
#                                 -Latest <version> -Sums <that release's SHA256SUMS> [-Out <file>]
#
# The job that commits runs no program it downloaded, and does not take the update's word for what
# it wrote. This builds the manifest from what it trusts: main's manifest, with the version set to
# <version>, the URL its autoupdate template makes for that version, and the hash the release's
# SHA256SUMS gives the zip of that URL. <After>, read as Scoop reads it, has to mean that manifest
# exactly: the same members with the same types and the same text. <After> is the manifest that
# installed, and only what it means is asked of it; the bytes committed are the ones this writes to
# <file>, in the form bin/manifest-text.ps1 gives, never <After>'s. <version> is the latest release,
# read by the committing job itself (bin/latest-release.ps1), and main's manifest has to be at
# another version, compared as Scoop's checkver compares them. The first of these that does not
# hold ends this with an error.
param(
    [Parameter(Mandatory)] [string] $Before,
    [Parameter(Mandatory)] [string] $After,
    [Parameter(Mandatory)] [string] $Latest,
    [Parameter(Mandatory)] [string] $Sums,
    [string] $Out
)
$ErrorActionPreference = 'Stop'

$expected = Get-Content $Before -Raw | ConvertFrom-Json
if ($expected.version -eq $Latest) { throw "the manifest is at $Latest already" }

$template = $expected.autoupdate.architecture.'64bit'.url
if ($template -isnot [string]) { throw "main's autoupdate URL is not a single URL: $template" }
$url = $template.Replace('$version', $Latest)
$zip = $url.Substring($url.LastIndexOf('/') + 1)
$lines = @(Get-Content $Sums | Where-Object { ($_ -split '\s+')[-1].TrimStart('*') -ceq $zip })
if ($lines.Count -ne 1) {
    throw "SHA256SUMS of $Latest has $($lines.Count) lines for $zip, and one is what the hash is read from"
}
$hash = ($lines[0] -split '\s+')[0]
if ($hash -cnotmatch '^[0-9a-f]{64}$') { throw "SHA256SUMS gives $zip the hash $hash, which is not a SHA-256" }

$expected.version = $Latest
$expected.architecture.'64bit'.url = $url
$expected.architecture.'64bit'.hash = $hash

$want = $expected | ConvertTo-Json -Depth 100 -Compress
$got = Get-Content $After -Raw | ConvertFrom-Json | ConvertTo-Json -Depth 100 -Compress
if ($got -cne $want) {
    throw "the updated manifest is not the one an update to $Latest writes: $got, and it has to be $want"
}
if ($Out) {
    [IO.File]::WriteAllText($Out, (& (Join-Path $PSScriptRoot 'manifest-text.ps1') $expected), [Text.UTF8Encoding]::new($false))
}
Write-Output "the update moves the manifest to $Latest, $url with the hash its release published"
