[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)] [string] $FfdecJar,
    [Parameter(Mandatory = $true)] [string] $SwfPath,
    [string] $QuarantineDir = "reference/quarantine/ffdec"
)

$ErrorActionPreference = "Stop"
$expectedHash = "E1FD511CB525D499143B407A700C3D8CB4D768CA1CA50F1557F44B0AF2AB1934"
$resolvedJar = (Resolve-Path -LiteralPath $FfdecJar).Path
$resolvedSwf = (Resolve-Path -LiteralPath $SwfPath).Path
$actualHash = (Get-FileHash -Algorithm SHA256 -LiteralPath $resolvedSwf).Hash
if ($actualHash -ne $expectedHash) {
    throw "SWF hash mismatch. Expected $expectedHash but found $actualHash"
}
if ([IO.Path]::GetExtension($resolvedJar) -ne ".jar") {
    throw "FFDec must be supplied as a local .jar file"
}

$target = [IO.Path]::GetFullPath((Join-Path $PSScriptRoot "..\$QuarantineDir"))
$repo = [IO.Path]::GetFullPath((Join-Path $PSScriptRoot ".."))
if (-not $target.StartsWith($repo, [StringComparison]::OrdinalIgnoreCase)) {
    throw "Quarantine directory must remain inside the repository"
}
New-Item -ItemType Directory -Force -Path $target | Out-Null

# This command performs local static export only. Keep the machine disconnected
# while running it; never open or execute exported scripts.
& java -jar $resolvedJar -config check.updates.enabled=false -cli -export script,image,sound,font,frame $target $resolvedSwf
if ($LASTEXITCODE -ne 0) {
    throw "FFDec export failed with exit code $LASTEXITCODE"
}

$audit = Join-Path $repo "reference\manifests\extraction-audit.json"
python (Join-Path $PSScriptRoot "audit_extraction.py") $target $audit
if ($LASTEXITCODE -ne 0) {
    throw "Extraction audit failed. Output remains quarantined. See $audit"
}
Write-Output "Export passed audit and remains in quarantine: $target"
