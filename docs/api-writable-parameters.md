# 可写参数与字段速查（API ParameterUpdates）

> 与 `api-endpoints.md` 配套。  
> **重要：** Definition 参数名是**账户可配置的**，不存在全站固定白名单。本文件给的是：**怎么发现可写名** + **官方示例** + **实体关联字段（非 ParameterUpdates）**。

## 1. 两层「可写」不要混

| 层 | 写在哪 | 例子 |
|----|--------|------|
| **A. Definition 参数** | body → `ParameterUpdates[]` | `AirTemperature`、`RunName`、自定义 `TyrePressureFL` |
| **B. 实体关联/系统属性** | body 顶层字段 / Associations API | `FLTyreId`、`EventId`、`Name`、`Order` |

- A 的名字来自 **Admin → Definitions**（或 API 返回的 `Parameters` 键）
- B 的名字可用 `entity-fields-full.csv` 查（元数据/导航字段）

## 2. 如何发现可写参数名（推荐顺序）

1. **读一次实体**  
   `GET /{Entity}/{id}?parametersToInclude=*`  
   看 `Parameters` 里已有哪些键（可读往往也可写，仍受 Rule Profile 限制）
2. **客户端 Definitions**  
   Admin → Definitions → 对应实体类型 → 参数列表（Name 仅字母数字下划线，字母开头）
3. **Custom Columns / Math**  
   列绑定的 FlatModel 路径可提示参数存在，但**列名 ≠ 参数名**
4. **本包 CSV**  
   `docs/reverse/entity-fields-full.csv` → 查 **B 层**关联字段（如 `FLTyreId`）
5. **官方示例**  
   见下表（RunSheet 等）

**不存在**一份跨账户的「全部可写参数」静态表；账户 Definition 会变。

## 3. 官方文档中的 ParameterUpdates 示例

出处：`docs/pages/extensibility__api.md`

| 实体（示例） | 参数名 | Value 形态 |
|--------------|--------|------------|
| RunSheet | `AirTemperature` | Double → `"30.0"` |
| RunSheet | `TrackTemperature` | Double → `"35.0"` |
| RunSheet | `RunName` | Text → `"RUN 3"` |
| 任意 | 自定义 Definition 参数 | 按类型转换（下节） |

GET 侧关联：`parametersToInclude=RunName,Setup.Name` 或 `Setup.*`  
分组：`(FrontSuspension)` 形式见官方文档。

## 4. Value 字符串转换（强制）

| 参数类型 | 发送格式 |
|----------|----------|
| Double | `"3.1416"` |
| Boolean | `"False"` / `"True"` |
| DateTime | UTC 不变式 ISO-8601，最多 9 位小数：`2024-03-27T11:13:27.521068Z` |
| Part | Part ID GUID |
| PartItem | `partId;partItemId`（分号连接） |
| Assembly | Assembly Iteration ID |

```json
"ParameterUpdates": [
  { "Name": "AirTemperature", "Value": "30.0" },
  { "Name": "TrackTemperature", "Value": "35.0" }
]
```

## 5. 常见实体：B 层关联字段（来自 reverse）

这些通常**不**走 `ParameterUpdates`，而是 POST/PUT 顶层属性或 `*AssociationsToAdd`（以 Swagger 为准）。

### TyreSet

| 字段 | 说明 |
|------|------|
| `Name` | 套名 |
| `EventId` / `CarId` | 关联 |
| `FLTyreId` `FRTyreId` `RLTyreId` `RRTyreId` | 四角胎 GUID |
| `Order` | 排序 |

已验证写序见 `api-endpoints.md` §4。

### RunSheet

| 字段 | 说明 |
|------|------|
| `SessionId` `CarId` `SetupId` `TyreSetId` | 关联 |
| `DriverId` `PlannedRunId` | 关联 |
| `FrontBrakeSetId` `RearBrakeSetId` | 刹车 |
| `Order` | 排序 |
| `KpiStatus` | 通常服务端算，慎写 |
| `WeatherCondition` / `TrackCondition` | 枚举相关（见 reverse §9.6） |

参数层另见：`AirTemperature`、`TrackTemperature`、`RunName` 等。

### Setup

| 字段 | 说明 |
|------|------|
| `Name` `Order` | 名称/排序 |
| `EventId` `CarId` | 关联 |
| 悬挂/空力等 | **全部是 Definition 参数** → `ParameterUpdates` |

### Tyre

| 字段 | 说明 |
|------|------|
| `Name` | 胎名 |
| `TyreSpecificationId` | 规格 |
| `Condition` | `eTyreCondition`（见 reverse） |
| 里程 | 多为计算/服务端；初始里程见 help `Set Initial Mileages` |

### Event / Session / Championship / Car

| 字段 | 说明 |
|------|------|
| `Name` | 名称 |
| `TrackId` / `TrackConfigurationId` / `SessionTypeId` | 关联 |
| `ChampionshipId` `EventId` `CarId` … | 层级外键 |
| `Number` | 车号（Car） |

### AmbientMeasurement

| 字段 | 说明 |
|------|------|
| `EventId` | 关联 |
| 气温/湿度等 | Definition 参数 → `ParameterUpdates` |

## 6. POST 创建时的顶层字段

```json
{
  "CopyFromId": "guid",
  "CopyFromLast": true,
  "CopyAll": true,
  "Index": 0,
  "ParameterUpdates": [ { "Name": "...", "Value": "..." } ]
}
```

- `CopyFromId` 与 `CopyFromLast=true` **互斥**，同时给 → 400  
- 复制仅限同上下文（如同一 event/car）

Collections：`POST {id}/Collections/{collectionName}` 同样支持上述结构。

## 7. 与 entity-fields-full.csv 的用法

| 你要… | 查… |
|-------|-----|
| 参数英文名是否存在于实体 | 优先 GET `Parameters` 或 Definitions |
| 关联 GUID 字段名 | `entity-fields-full.csv`（`declaring_type` + `field_name`） |
| 根实体导航 | `entity-fields-root-entities.md` |

CSV 中 `*Id`、`Name`、`Order` 多为 **B 层**；`CustomProperties` 容器内是 **A 层**键空间。

## 8. 写前检查清单

1. Rule Profile 对该实体 **Update** 已开  
2. 参数名在 **Definitions/GET Parameters** 中真实存在  
3. Value 已按类型转成字符串  
4. 关联 GUID 已存在且上下文正确（Event/EventCar）  
5. **用户已确认**本次写入  
6. 失败码：400 定义/互斥；404 权限或不存在；405 方法；415 Content-Type  

## 9. 相关文件

- `docs/api-endpoints.md` — 端点与写序  
- `docs/pages/extensibility__api.md` — 官方 ParameterUpdates  
- `docs/reverse/entity-fields-full.csv` — B 层字段  
- `docs/reverse/REVERSE-NOTES.md` §9.6 — 实体导航与外键  
