# Moves bucket/souther.json to the newest Souther release and holds it there
# (bin/verify-manifest.ps1). It commits nothing: the update workflow runs this in a job that can
# only read, and a job that runs nothing it downloaded commits the result
# (bin/check-manifest-change.ps1). A release that is already there is left alone.
#
# The newest release is the one bin/latest-release.ps1 reads, the same the committing job reads.
# Scoop's checkver and autoupdate write the version, the URL and the hash; a manifest they leave at
# another version is an error here rather than a quiet run that changes nothing.
# Scoop has to be installed and on the path (bin/install-scoop.ps1).
$ErrorActionPreference = 'Stop'

$bucket = Join-Path $PSScriptRoot '..\bucket'
$file = Join-Path $bucket 'souther.json'
$current = (Get-Content $file -Raw | ConvertFrom-Json).version

$latest = & (Join-Path $PSScriptRoot 'latest-release.ps1')
if ($latest -ceq $current) {
    Write-Output "the bucket is at $current, the latest release"
    return
}

$checkver = Join-Path (scoop prefix scoop) 'bin\checkver.ps1'
& $checkver souther -Dir $bucket -Update -Version $latest -ThrowError
$written = (Get-Content $file -Raw | ConvertFrom-Json).version
if ($written -cne $latest) {
    throw "checkver left the manifest at $written, and the latest release is $latest"
}

& (Join-Path $PSScriptRoot 'verify-manifest.ps1')
