# HH DM Plugin Skeleton (26.2)

对齐官方文档 + reverse §8 的最小插件起点。

## 步骤

1. 复制本目录，改名（如 `Acme.Hhdm.Plugin`）
2. 编辑 `Your.Plugin.csproj`：
   - `AssemblyName` / `RootNamespace`
   - HintPath 指向本机 HH DM 安装目录
3. 编辑 `PluginInfo.json`：
   - `EntryDll` = 实际 DLL 名（与 `AssemblyName` 一致）
   - `TargetVersionNumber` = `"26.2"`
4. 编辑 `MyHhdmPlugin.cs`：
   - 生成唯一 `PluginId` GUID
   - 填 `Name`、`AccountIds`（按需）
   - 按需实现额外 `I*Plugin` 接口
5. 生成 DLL + 把 **DLL + PluginInfo.json** 放到 HH DM 能扫描的插件目录（见官方 Plugins 文档 / Auto Update）
6. 重启 HH DM，确认插件出现在列表

## 关键约束

| 约束 | 值 |
|------|-----|
| TFM | `net9.0-windows` 或更低，**不得高于 9.0** |
| 入口 | 有且仅有一个 `IHhDataManagementPlugin` |
| 引用 | `Private=false`，勿把 HH DM DLL 拷进插件目录 |
| UI | WPF；自定义 View 可能需 DevExpress 许可 |
| 版本 | 宿主升级破坏兼容时必须改 `TargetVersionNumber` |

## 出处

- `docs/pages/extensibility__plugins__creating-a-plugin.md`
- `docs/reverse/REVERSE-NOTES.md` §8（`ICustomizeUserInterfacePlugin` 在 **Core.WPF**；`PluginManager` 在 **Client.Wpf.PluginFramework**）
- `docs/pages/extensibility__plugins__getting-started-with-example-plugin.md`
