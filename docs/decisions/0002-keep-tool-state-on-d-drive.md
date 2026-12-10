# 0002：讓工具的使用者層級設定與快取留在 D:\TanCare_app

- 日期：2026-12-10
- 狀態：已接受（使用者可要求改用其他選項）
- 相關：工作區 CLAUDE.md「工作區硬性規則」；ARCHITECTURE 第 5 節

## 背景

工作區規則要求所有檔案只寫在 `D:\TanCare_app` 之內，並規定：會強制寫入 `%APPDATA%` 或 `%LOCALAPPDATA%` 的工具，要先記錄原因與替代方案。M0.1 安裝工具時發現以下預設會寫到 C 槽的行為：

| 工具 | 預設位置 | 能否用設定改變 |
| --- | --- | --- |
| Flutter 工具設定（`.flutter_settings`、`.flutter_tool_state`） | `%APPDATA%` | 原始碼（`flutter_tools/lib/src/base/config.dart`）在 Windows 上只讀 `APPDATA`，沒有專用變數 |
| Dart／Flutter 遙測設定（`.dart-tool\`） | `%APPDATA%` | 同上 |
| Dart analysis server 快取、Kotlin daemon | `%LOCALAPPDATA%` | 只能透過 `LOCALAPPDATA` |
| uv 安裝 Python 時建立的 `python3.13.exe` 捷徑 | `%USERPROFILE%\.local\bin` | 可以：`UV_PYTHON_BIN_DIR` |
| uv tool | `%APPDATA%\uv\tools` | 可以：`UV_TOOL_DIR`、`UV_TOOL_BIN_DIR` |

`APPDATA` 不能在整個終端機裡改掉，因為 `gh`（GitHub 登入資訊）和 Git Credential Manager 也從那裡讀設定；全域改掉會讓推送失效。

## 選項

1. **接受寫入 C 槽**：最簡單，但違反工作區規則，而且檔案散落在使用者目錄。
2. **在整個終端機覆寫 `APPDATA`／`LOCALAPPDATA`**：會讓 `gh` 與 Git 憑證失效。
3. **只在 flutter／dart 指令的 process 內覆寫（shim）**：在 `tancare/scripts/bin/` 放 `flutter.bat`、`dart.bat`，用 `setlocal` 把 `APPDATA`、`LOCALAPPDATA` 指到 `D:\TanCare_app\cache\appdata\`，再呼叫真正的 SDK。這個目錄排在 PATH 最前面。

## 決定

採用選項 3，另外：

- `scripts/env.ps1` 與工作區 `.vscode/settings.json` 都把 `tancare\scripts\bin` 放在 PATH 最前面，並加上 `UV_PYTHON_BIN_DIR`、`UV_TOOL_DIR`、`UV_TOOL_BIN_DIR`。
- VS Code 的 Dart 擴充套件不經過終端機，所以在 `.vscode/settings.json` 用 `dart.env` 設定同樣的變數。
- 驗證方式：記下時間點，執行 `flutter config`、`flutter doctor`、`flutter build apk` 之後，掃描 `C:\Users\<user>` 底下比該時間點新的檔案。M0.1 驗證結果：沒有本專案工具產生的檔案。唯一例外是 uv 第一次安裝 Python 時，在加上 `UV_PYTHON_BIN_DIR` 之前建立了 `%USERPROFILE%\.local\bin\python3.13.exe`，已刪除。

## 影響

- `flutter doctor` 會出現「`flutter` on your path resolves to …\scripts\bin\flutter.bat」的警告。這是預期行為，可以忽略。
- 在 PowerShell 或 cmd 裡請用 `flutter`／`dart`（會找到 shim）。Git Bash 會找到 SDK 內沒有副檔名的 `flutter` shell 腳本，繞過 shim，所以不要在 Git Bash 裡執行 flutter。
- 仍然會寫到 C 槽、但這是工具本身行為的有：VS Code 與其擴充套件的設定、Claude 的設定、Git 全域設定（README_FIRST 已說明）。
- CI（Linux runner）不受影響，shim 只在本機使用。
