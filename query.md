# hhdm-help 本地查询（无需 AI）

在已安装的 skill 目录内搜索操作/结构/API 关键词。

## Windows (PowerShell)

```powershell
# 从仓库根或 skill 根运行
.\query.ps1 tyre mileage
.\query.ps1 PluginManager
.\query.ps1 ParameterUpdates
.\query.ps1 -Path docs\pages -Q "custom column"
```

## 参数

| 参数 | 说明 |
|------|------|
| 位置参数 | 一个或多个关键词（AND，不区分大小写） |
| `-Path` | 子目录，默认 `docs` |
| `-Regex` | 按正则搜 |
| `-List` | 只列命中的文件路径 |

退出码：0=有命中，1=无命中。
