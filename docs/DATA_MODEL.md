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
| coat_colors | json | 化身用 |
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
| body_part | enum | `mouth_incisors`、`eyes`、`perineum`、`tail`、`skin`、`whole_body`、`feces`、`shell`、`beak` 等 |
| file_path | text | App 私有目錄內的加密檔 |
| sha256 | text | |
| quality_flags | json | W2 Q1 的結果 |
| donated | bool | 是否已同意貢獻給資料集（預設 false） |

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
所有可出現在時間軸上的項目用 `type` 加 `ref_id` 指向來源表：`checkin`、`photo`、`alert`、`triage`、`visit`、`medication`、`note`。

### ClinicVisit
`id, pet_id, clinic_id?, visited_at, vet_name?, reason, owner_reported_diagnosis（飼主轉述）, vet_confirmed（獸醫是否透過平台確認）, attachments`

### MedicationRecord（只記錄，不建議）
`id, pet_id, visit_id?, name_as_prescribed, instructions_as_given, start, end`
App 只顯示使用者輸入的內容與提醒，不提供任何藥物資訊。

### Clinic（醫院資料，隨 App 打包並可更新）
| 欄位 | 說明 |
| --- | --- |
| id, name, address, lat, lng, phone | |
| species_seen | 看哪些物種 |
| emergency_night | 是否有夜間急診 |
| hours | 營業時間 |
| source_urls | 必填，至少一個 |
| last_verified_at | 必填 |
| verification_status | `unverified`、`public_source_checked`、`clinic_confirmed` |

### ConsentRecord
`id, purpose（例如 photo_donation、case_sharing、cloud_backup、llm_cloud）, granted, granted_at, revoked_at, policy_version`

### AvatarState
`pet_id, base_species, palette, ear_type, life_stage, current_state（normal、attention、unwell、recovering）, state_reason_ref`

### WorkflowRun（除錯與追查）
`id, workflow, version, started_at, finished_at, step_log（json）, error?`
