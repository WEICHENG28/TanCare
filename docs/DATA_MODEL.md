# 資料模型（本機資料庫）

資料庫：drift（SQLite）＋ SQLCipher 整庫加密；金鑰存在 Keychain／Keystore。所有時間用 UTC 儲存、依裝置時區顯示。主鍵用 UUID v7（可依時間排序）。每張表都有 `created_at`、`updated_at`；需要刪除時採實體刪除（使用者要求刪除時必須真的刪掉）。

Schema 變更必須寫 drift migration 與 migration 測試。

## 實體

### Pet（寵物檔案）
| 欄位 | 型別 | 說明 |
| --- | --- | --- |
| id | uuid | |
| name | text | |
| species | enum | `rabbit`、`hamster`、`guinea_pig`、`tortoise`、`parrot`、`other` |
| subspecies_or_breed | text? | 例如 `syrian`、`campbell`、`roborovski`、`holland_lop` |
| size_class | enum? | `small`、`medium`、`large`；兔子壽命與生命階段會用到 |
| birth_date | date? | |
| birth_date_estimated | bool | |
| sex | enum | `male`、`female`、`unknown` |
| neutered | enum | `yes`、`no`、`unknown` |
| ear_type | enum? | `erect`、`lop`；化身與兔子風險會用到 |
| coat_colors | json | 化身用：1–2 個 `#RRGGBB`，主色與斑紋顏色（ADR 0008）；空陣列表示用物種預設色 |
| chronic_conditions | json | 獸醫告知的慢性病標籤 |
| allergies | text? | |
| usual_clinic_id | uuid? | |
| archived | bool | 寵物過世或送養時可封存，資料保留 |

### CheckIn（打卡）
| 欄位 | 型別 | 說明 |
| --- | --- | --- |
| id, pet_id | uuid | |
| observed_at | datetime | 觀察時間 |
| is_backfilled | bool | 補登 |
| items | — | 拆成多筆 `Observation` |

### Observation（單項觀察）
| 欄位 | 型別 | 說明 |
| --- | --- | --- |
| id, checkin_id, pet_id | uuid | |
| kind | enum | `food_intake`、`feces_count`、`feces_form`、`water`、`activity`、`weight_g`、`urine`、`custom` |
| value_num | real? | 數值（公克、次數、三段式 0/1/2 等） |
| value_code | text? | 參考圖代碼，例如 `rabbit_feces.small_dry` |
| unit | text? | |
| photo_id | uuid? | |
| note | text? | |

### Photo
| 欄位 | 型別 | 說明 |
| --- | --- | --- |
| id, pet_id | uuid | |
| visit_id | uuid? | 屬於哪次就醫；刪除就醫紀錄時一起刪除 |
| taken_at | datetime | |
| bytes | blob | 照片本身，存在 SQLCipher 資料庫內，因此一併加密（S8）。存入前重新編碼為 JPEG、套用旋轉、清除全部 EXIF（含 GPS），最長邊 1600 px（ADR 0007） |
| mime_type | text | `image/jpeg`；匯出時另存為 `photos/<id>.jpg` |
| caption | text? | 飼主寫的說明 |
| created_at | datetime | |

Phase 1 影像模組加入時再新增：`body_part`（`mouth_incisors`、`eyes`、`perineum`、`tail`、`skin`、`whole_body`、`feces`、`shell`、`beak` 等）、`sha256`、`quality_flags`（W2 Q1 的結果）。是否貢獻改由 `PhotoContribution` 記錄（M0.10）。

### PhotoContribution（照片貢獻，M0.10，ADR 0010）
| 欄位 | 型別 | 說明 |
| --- | --- | --- |
| id | uuid | 也是照片在貢獻包裡的檔名 |
| photo_id | uuid | 唯一；刪除照片時一起刪除 |
| pet_id | uuid | |
| visit_id | uuid? | 獸醫說法來自哪次就醫；刪除就醫紀錄時設為 null |
| vet_said | text? | 飼主轉述的獸醫說法，存入前移除 Email、網址、LINE ID、地址與電話，最長 500 字 |
| label_quality | text | 一律 `weak_label`：不得當作金標準（ML_PIPELINE） |
| status | text | `queued`（等待送出）或 `sent`（已打包分享） |
| package_id | uuid? | 送出時所在的貢獻包，飼主憑此要求刪除 |
| sent_at | datetime? | |
| created_at, updated_at | datetime | |

需要 `photo_donation` 同意。撤回同意時刪除所有 `queued` 項目；`sent` 項目保留紀錄，不能再修改。貢獻者編號（隨機 UUID）存在 `AppSettings` 的 `contributor_id`。

### Baseline（個體基準線）
| 欄位 | 型別 | 說明 |
| --- | --- | --- |
| pet_id, kind, unit | 複合鍵 | 不同單位不混算（ADR 0005）；沒有單位時存空字串 |
| status | enum | `building`、`ready` |
| median, low, high | real? | 建立中為 null；low、high 為第 10、90 百分位 |
| latest_sample_at | datetime? | 用到的最新資料時間，判斷基準線是否過舊 |
| window_days, sample_count | int | |
| computed_at | datetime | |
| algorithm_version | text | |

### Alert
| 欄位 | 型別 | 說明 |
| --- | --- | --- |
| id, pet_id | uuid | |
| rule_id, rule_version | text | S7 |
| engine_version | text | 評估這條規則的引擎版本（S7） |
| level | enum | `emergency`、`urgent`、`monitor` |
| triggered_at | datetime | |
| acknowledged_at | datetime? | |
| triage_session_id | uuid? | 若使用者因此進入問診 |

### TriageSession（每次分級，S7）
| 欄位 | 型別 | 說明 |
| --- | --- | --- |
| id, pet_id | uuid | |
| workflow_version | text | |
| engine_version | text | 產生等級的 `triage_engine` 版本（S7） |
| entry | enum | `red_flag`、`alert`、`manual`、`follow_up` |
| steps | json | 每步的輸入與輸出摘要 |
| result_level | enum | 含 `unable` |
| candidates | json | 可能狀況與可信程度 |
| rule_refs | json | `[{id, version}]`，必填 |
| module_refs | json | `[{id, version}]` |
| follow_up_at | datetime? | `monitor` 時必填（資料庫約束） |
| follow_up_provisional | bool | 複查間隔是暫定值（獸醫尚未核可，只會出現在 debug build；ADR 0006） |
| outcome | json? | 之後回填：複查回覆（`improved`、`same`、`worse`、`dismissed`）；之後加上是否就醫、獸醫怎麼說 |

### Event（時間軸）
不是資料表，而是從來源表即時組出的檢視（ADR 0007）：`checkin`、`photo`（不屬於任何就醫的照片）、`alert`、`triage`、`visit`，依時間由新到舊。處方顯示在所屬的就醫紀錄內。`note` 等之後有來源表時再加入。

### ClinicVisit
`id, pet_id, visited_at, clinic_id?（從醫院清單選的才有；改打醫院名稱就清除）, clinic_name?, vet_name?, reason?, vet_explanation?, owner_reported_diagnosis?（飼主照獸醫說的填）, vet_confirmed（獸醫是否透過平台確認，目前一律 false）, created_at, updated_at`
附件就是 `Photo.visit_id` 指向這筆的照片。

### MedicationRecord（只記錄，不建議）
`id, pet_id, visit_id?, name_as_prescribed, instructions_as_given?, position（同一次就醫內的輸入順序）, start?, end?, created_at, updated_at`
App 只顯示使用者輸入的內容與提醒，不提供任何藥物資訊。

### Clinic（醫院資料，隨 App 打包並可更新）
| 欄位 | 說明 |
| --- | --- |
| id, name, address, phone | id 格式 `tw.<縣市>.<代號>` |
| county | 縣市代碼（22 個），App 依此篩選，不需要定位權限 |
| lat, lng | 可為 null；目前導航用名稱與地址搜尋 |
| species_seen | 看哪些物種；`rodent` 表示來源只寫「鼠類」 |
| emergency_night | 是否有夜間急診；`null` 表示來源沒有寫 |
| emergency_note, note | 選填，來源寫的補充說明 |
| hours | `text`（照來源寫的文字）與 `weekly`（每週時段，用來算「現在是否營業」，台灣時間）；來源不清楚時 `weekly` 為 null |
| source_urls | 必填，至少一個 |
| last_verified_at | 必填 |
| verification_status | `unverified`、`public_source_checked`、`clinic_confirmed` |

原始檔在 `clinics/tw.clinics.json`，schema 在 `clinics/schema/clinics.schema.json`，CI 用 `scripts/check_clinics.py` 檢查，再由 `scripts/bundle_clinical.py` 打包進 App。

### ConsentRecord
`id, purpose（例如 photo_donation、case_sharing、cloud_backup、llm_cloud）, granted, granted_at, revoked_at, policy_version`

### AvatarState（推導，不儲存）
不建資料表，由 `AvatarStatus` 從 `Alert`、`TriageSession`、`ClinicVisit` 即時推導（ADR 0008）：
- 外觀：`Pet.species`、`coat_colors`、`ear_type`，加上由生命階段表算出的 `life_stage`。
- 狀態：`normal`、`recovering`、`attention`、`unwell`、`emergency`。`emergency` 時不畫角色（S5）。
- 依據：`alert`、`session` 或 `visit`，就是規劃中的 `state_reason_ref`。

### WorkflowRun（除錯與追查）
`id, workflow, version, started_at, finished_at, step_log（json）, error?`
