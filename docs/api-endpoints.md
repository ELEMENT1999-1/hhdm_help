# HH DM REST API 速查

> Base：`https://hhdm-api.hh-dev.com`  
> 认证头：`ApiKey` + `AccountId`  
> 完整说明：`docs/pages/extensibility__api.md`、`extensibility__api__endpoint-descriptions.md`  
> 字段名：`docs/reverse/entity-fields-full.csv`  
> 版本基线：HH DM **26.2**

## 0. 调用纪律

1. 无 Key → 先走 `SKILL.md`「首次使用 / API 配置」
2. **写操作（POST/PUT/DELETE）必须先向用户确认**
3. Windows 用 `curl.exe --ssl-no-revoke`
4. 常见错误：
   - **404**：实体无 Rule Profile 权限（空列表有时也 404）
   - **405**：HTTP 方法不对
   - **415**：Content-Type 不对（JSON 用 `application/json`）

## 1. 通用请求模板

```bash
curl.exe --ssl-no-revoke -sS \
  -H "ApiKey: $env:HHDM_API_KEY" \
  -H "AccountId: $env:HHDM_ACCOUNT_ID" \
  -H "Content-Type: application/json" \
  "https://hhdm-api.hh-dev.com/<Entity>?parametersToInclude=..."
```

### `parametersToInclude`（GET）

| 写法 | 含义 |
|------|------|
| 省略 / `*` | 当前实体全参数；collections/children/parents 为空壳 |
| `A,B` | 只返回指定参数 |
| `A.B` | 关联实体属性 |
| `(Group)` | 按分组（见官方文档） |

### `ParameterUpdates`（写）

```json
"ParameterUpdates": [
  { "Name": "SomeParam", "Value": "123" }
]
```

- **Value 一律字符串**
- Name 必须是 Definition 上真实参数名（字母数字下划线，字母开头）
- 可写字段先查 `entity-fields-full.csv` 或 `parametersToInclude` 试探

## 2. 认证与账户

| 用途 | 说明 |
|------|------|
| ApiKey | 门户 **Integrations → Add New Api Key** |
| AccountId | 账户 GUID（如响应中的 AccountIds[0]） |
| 权限 | **Permissions → API Rules Profile** 按实体勾选 C/R/U/D |

## 3. 常用只读端点（模式）

> 官方 Swagger 为权威；下表是本环境验证过的**用法模式**，路径以 Swagger 为准。

| 场景 | 典型调用 |
|------|----------|
| 按赛事拉胎套 | `GET /TyreSets?eventId={guid}&parametersToInclude=...` |
| 赛事关联胎 | `GET /Tyres?...`（Search 类可用 POST body，见 §5） |
| Setup / RunSheet | `GET /Setups`、`GET /RunSheets?...` |
| Ambient | `GET /AmbientMeasurements?...` |
| 实体详情 | `GET /{Entity}/{id}?parametersToInclude=*` |

**已验证读通过（本账户）：** TyreSets、Ambient、Setups、RunSheets 等（需 Rule Profile）。

## 4. 写操作模式

| 动作 | 方法 | 注意 |
|------|------|------|
| 新建实体 | POST | body 含必要关联 Id + 可选 ParameterUpdates |
| 改参数 | PUT | `ParameterUpdates`；关联用 `*AssociationsToAdd` 等（以 Swagger 为准） |
| 删除 | DELETE | 确认后；不可逆 |

### TyreSet 写顺序（已验证）

1. `POST /TyreSets` 建套（name）
2. `POST /Tyres` ×4（spec + `CurrentMileage=0`）
3. PUT 每胎 `EventAssociationsToAdd`（EventId）
4. PUT 每胎 `EventCarAssociationsToAdd`（EventId+CarId）— **勿重复加 Event**
5. PUT TyreSet `ParameterUpdates`：`FLTyreId/FRTyreId/RLTyreId/RRTyreId`

绑定顺序错误 → 400 `not valid for this context`。

## 5. Search（GET + body）

用于 Tyres、IssueListIssues、AssemblyIterations 等：

```json
{ "associatedModelSearchMode": 2, "eventId": "<guid>" }
```

| Mode | 范围 | 需带的 Id |
|-----:|------|-----------|
| 0 | Account | — |
| 1 | Championship | championshipId |
| 2 | Event | eventId |
| 3 | Car | carId |
| 4 | Event/Car | eventId + carId |

`GET /Tyres/Search` 等；**纯 GET 无 body → 415**。

## 6. TimingIntegration（DMI 向）

Body 必含：`accountId`, `championshipId`, `eventId`, `sessionId`, `carId`  
可选：`properties[]`（同 ParameterUpdates）、`driverId`、`runIndex`（0 基）、`stintLapNumber`（1 基，出站圈=0）、`sectorId`、`speedTrapId`、`pitIn/OutTime`（扩展 ISO-8601）、`pitIn/OutSessionTime`（秒）、`shouldCreateNextRun`

出处：`extensibility__api__endpoint-descriptions.md`

## 7. Canopy（异步）

| 端点 | 作用 |
|------|------|
| `POST /CanopySimulations/Trigger` | 排队跑仿真：`canopyProfileId`, `setupIds[]`, 可选 `credentials` |
| `POST /CanopySimulations/Reprocess` | 重处理结果 + `parameterNameForStudyId` |
| `GET /CanopySimulations/Status?canopyProfileId=&setupIds=` | 查状态 |

响应 per-setup：`accepted` / `status` / `message`；**只表示入队，不是最终结果**。

## 8. 实体与 reverse 字段对照

| 要改什么 | 查哪里 |
|----------|--------|
| 参数/属性英文名 | `entity-fields-full.csv`（declaring_type + field_name） |
| 根实体导航 | `entity-fields-root-entities.md` |
| TyreSet 四角 | `FLTyreId` `FRTyreId` `RLTyreId` `RRTyreId` |
| 类型在哪个 DLL | `HHDev.*.types.csv` |

## 9. 本机环境变量

```powershell
setx HHDM_API_KEY "<your-key>"
setx HHDM_ACCOUNT_ID "<account-guid>"
```

- 不要把 Key 写入 git / 聊天公开渠道  
- 曾出现在对话中的 Key 应在门户**轮换**  
