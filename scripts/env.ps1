# Usage (in a terminal outside VS Code):  . .\scripts\env.ps1
# Affects only the current PowerShell session. Never changes system or user-level environment variables.
$root = "D:\TanCare_app"

$env:PET_APP_ROOT          = $root
$env:PUB_CACHE             = "$root\cache\pub"
$env:GRADLE_USER_HOME      = "$root\cache\gradle"
$env:ANDROID_HOME          = "$root\tools\android-sdk"
$env:ANDROID_SDK_ROOT      = "$root\tools\android-sdk"
$env:ANDROID_USER_HOME     = "$root\cache\android"
$env:ANDROID_AVD_HOME      = "$root\cache\android\avd"
$env:JAVA_HOME             = "$root\tools\jdk"
$env:PIP_CACHE_DIR         = "$root\cache\pip"
$env:UV_CACHE_DIR          = "$root\cache\uv"
$env:UV_PYTHON_INSTALL_DIR = "$root\tools\python"
$env:UV_PYTHON_BIN_DIR     = "$root\tools\python\bin"   # default would be %USERPROFILE%\.local\bin
$env:UV_TOOL_DIR           = "$root\tools\uv-tools"
$env:UV_TOOL_BIN_DIR       = "$root\tools\uv-tools\bin"
$env:npm_config_cache      = "$root\cache\npm"
$env:HF_HOME               = "$root\cache\huggingface"
$env:TORCH_HOME            = "$root\cache\torch"
$env:KERAS_HOME            = "$root\cache\keras"   # Keras would otherwise download weights to ~/.keras (M0.10)
$env:TF_CPP_MIN_LOG_LEVEL  = "2"
$env:XDG_CACHE_HOME        = "$root\cache\xdg"
$env:TEMP                  = "$root\cache\tmp"
$env:TMP                   = "$root\cache\tmp"
# A system proxy must not intercept `dart test`'s local VM-service connection (coverage runs).
if ($env:NO_PROXY -notmatch '127\.0\.0\.1') {
  $env:NO_PROXY = (@("127.0.0.1", "localhost", $env:NO_PROXY) | Where-Object { $_ }) -join ","
}
# uv ignores a foreign VIRTUAL_ENV (e.g. a global conda env) but warns on every call.
$env:VIRTUAL_ENV           = $null

$paths = @(
  "$root\tancare\scripts\bin",   # flutter/dart shims that keep APPDATA writes on D: (ADR 0002)
  "$root\tools\flutter\bin",
  "$root\tools\jdk\bin",
  "$root\tools\android-sdk\platform-tools",
  "$root\tools\android-sdk\cmdline-tools\latest\bin",
  "$root\tools\uv"
)
$env:PATH = ($paths -join ";") + ";" + $env:PATH

$dirs = @(
  "data", "research\papers", "research\web", "models", "tools",
  "cache\tmp", "cache\pub", "cache\gradle", "cache\android\avd", "cache\pip",
  "cache\uv", "cache\npm", "cache\huggingface", "cache\torch", "cache\xdg",
  "cache\appdata\Roaming", "cache\appdata\Local"
)
foreach ($d in $dirs) { New-Item -ItemType Directory -Force -Path "$root\$d" | Out-Null }

Write-Host "TanCare environment ready. Tools and caches live under $root"
