[CmdletBinding()]
param(
    [Parameter(Mandatory)][string] $Version,
    [Parameter(Mandatory)][string] $Commit,
    [Parameter(Mandatory)][string] $Package
)
. (Join-Path $PSScriptRoot 'Registry.ps1')
. (Join-Path $PSScriptRoot 'GitHub.ps1')
if ((Get-RegistryReleaseVersion $Version) -cne 'stable') { throw 'A stable version is required.' }
if ($Commit -cnotmatch '\A[a-f0-9]{40}\z') { throw 'A full commit SHA is required.' }
$tag = "bysun-pdf-v$Version"
$name = "bysun-pdf-$Version.zip"
$packagePath = (Resolve-Path -LiteralPath $Package).Path
if ([IO.Path]::GetFileName($packagePath) -cne $name) { throw 'Package name does not match version.' }
$app = Get-App 'bysun-pdf'
$stats = & (Join-Path $PSScriptRoot 'Get-PackageHash.ps1') -Package $packagePath -EntryPoint $app.entryPoint
$notes = (Get-Content -LiteralPath (Join-Path $script:RegistryRoot "apps/bysun-pdf/notes/$Version.md") -Raw).Trim()
if (!$notes -or $notes.Length -gt 32768) { throw 'Missing or oversized release notes.' }
$body = "$notes`n`n<!-- BYSUN-REGISTRY-v1 commit=$Commit sha256=$($stats.sha256) -->"
$release = Get-ExistingRelease $tag
if (!$release) {
    if (Invoke-RegistryGitHub GET "/git/ref/tags/$tag" -AllowMissing) { throw 'The tag is already in use.' }
    $release = Invoke-RegistryGitHub POST '/releases' -Body @{
        tag_name = $tag; target_commitish = $Commit; name = $tag; body = $body
        draft = $true; prerelease = $false; make_latest = 'false'
    }
}
if (!$release.draft -or $release.tag_name -cne $tag -or $release.body -cne $body) {
    throw 'The existing Release does not match this draft.'
}
$id = [long]$release.id
$assets = Invoke-RegistryGitHub GET "/releases/$id/assets?per_page=100"
if ($assets.Count -eq 0) {
    $encoded = [uri]::EscapeDataString($name)
    $null = Invoke-RegistryGitHub POST "/releases/$id/assets?name=$encoded" -File $packagePath
}
$null = Get-VerifiedAssets $id $name '' $stats
$stats
