# The newest Souther release, as GitHub names it latest (a pre-release never is):
#
#   bin/latest-release.ps1 [-Sums <file>]
#
# Prints its version, the tag without its v, and with -Sums writes the release's SHA256SUMS there.
# It reads data and runs nothing it downloads. GH_TOKEN, where set, is sent to the GitHub API so a
# runner's shared address is not refused for its rate.
param([string] $Sums)
$ErrorActionPreference = 'Stop'

$headers = @{}
if ($env:GH_TOKEN) { $headers['Authorization'] = "Bearer $env:GH_TOKEN" }
$tag = (Invoke-RestMethod -Uri 'https://api.github.com/repos/souther-lang/souther/releases/latest' -Headers $headers).tag_name
if ($tag -cnotmatch '^v[0-9A-Za-z.+-]+$') { throw "the latest release's tag $tag is not v and a version" }
$version = $tag.Substring(1)
if ($Sums) {
    Invoke-WebRequest -Uri "https://github.com/souther-lang/souther/releases/download/$tag/SHA256SUMS" -OutFile $Sums
}
Write-Output $version
