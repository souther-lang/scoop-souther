# The text a manifest is committed as: pwsh's JSON with two-space indents, LF line ends and a final
# LF. bucket/souther.json is in this form, so an update changes its three lines and nothing else.
#
#   bin/manifest-text.ps1 <manifest object>
param([Parameter(Mandatory)] $Manifest)
$ErrorActionPreference = 'Stop'
(($Manifest | ConvertTo-Json -Depth 100) -replace "`r`n", "`n") + "`n"
