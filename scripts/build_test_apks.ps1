# Builds the two Android test packages (M0.9, ADR 0009) into D:\TanCare_app\dist\:
#
#   tancare-<version>-test.apk      For seed owners. Release build, signed with the key in
#                                   D:\TanCare_app\secrets, vet-approved content only (S6):
#                                   draft rules are not even inside the package.
#   tancare-<version>-internal.apk  For the project owner only. Debug build with draft content
#                                   marked "pending vet review"; installs next to the test build.
#
# Usage (from any folder):  D:\TanCare_app\tancare\scripts\build_test_apks.ps1
$ErrorActionPreference = 'Stop'
. "$PSScriptRoot\env.ps1" | Out-Null

$repo = Split-Path $PSScriptRoot -Parent
$app = Join-Path $repo 'app'
$dist = Join-Path $env:PET_APP_ROOT 'dist'
$keyProperties = Join-Path $env:PET_APP_ROOT 'secrets\key.properties'
if (-not (Test-Path $keyProperties)) {
    throw "Signing key not found at $keyProperties. See D:\TanCare_app\secrets\README.txt."
}
$version = (Select-String -Path (Join-Path $app 'pubspec.yaml') -Pattern '^version: (\S+)\+').Matches[0].Groups[1].Value
New-Item -ItemType Directory -Force $dist | Out-Null

function Invoke-Checked([string]$what, [scriptblock]$command) {
    # Tools print progress on stderr; Windows PowerShell would treat that as a
    # failure under 'Stop', so judge by the exit code instead.
    $ErrorActionPreference = 'Continue'
    & $command
    if ($LASTEXITCODE -ne 0) { throw "$what failed (exit $LASTEXITCODE)" }
}

Push-Location $repo
try {
    # Test build: vet-approved content only.
    Invoke-Checked 'approved-only bundle' { uv run python scripts/bundle_clinical.py --approved-only }
    Push-Location $app
    try {
        Invoke-Checked 'release build' { flutter build apk --release }
    } finally {
        Pop-Location
    }
} finally {
    # Always put the normal assets back, so the working tree matches Git again.
    uv run python scripts/bundle_clinical.py | Out-Null
    Pop-Location
}
Copy-Item (Join-Path $app 'build\app\outputs\flutter-apk\app-release.apk') (Join-Path $dist "tancare-$version-test.apk") -Force
Push-Location $repo
try {
    Invoke-Checked 'asset check' { uv run python scripts/bundle_clinical.py --check }
} finally {
    Pop-Location
}

# Internal build: draft content, marked in the app.
Push-Location $app
try {
    Invoke-Checked 'internal build' { flutter build apk --debug }
} finally {
    Pop-Location
}
Copy-Item (Join-Path $app 'build\app\outputs\flutter-apk\app-debug.apk') (Join-Path $dist "tancare-$version-internal.apk") -Force

Get-ChildItem $dist -Filter "tancare-$version-*.apk" | ForEach-Object {
    $hash = (Get-FileHash $_.FullName -Algorithm SHA256).Hash.ToLower()
    '{0}  {1:N1} MB  sha256 {2}' -f $_.Name, ($_.Length / 1MB), $hash
}
