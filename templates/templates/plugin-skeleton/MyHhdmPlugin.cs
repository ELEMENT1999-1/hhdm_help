// HH DM plugin skeleton — target .NET 9.0 (or lower; NOT above 9)
// Copy this folder, rename assembly, implement IHhDataManagementPlugin.
// References (Copy Local = false) from:
//   C:\Program Files\HH Development\HH Data Management\
// See docs/pages/extensibility__plugins__creating-a-plugin.md

using System;
using HHDev.DataManagement.Client.Wpf.PluginFramework.Interfaces;

namespace Your.Plugin
{
    /// <summary>
    /// Entry point: exactly ONE class per plugin assembly implements this interface.
    /// PluginManager (Client.Wpf.PluginFramework) discovers it via PluginInfo.json EntryDll.
    /// </summary>
    public sealed class MyHhdmPlugin : IHhDataManagementPlugin
    {
        // Display name in HH DM UI
        public string Name => "My HH DM Plugin";

        // Short id used by Account Management Website auto-update (leave empty if unused)
        public string AutoUpdateKey => "";

        // Random unique GUID for this plugin (generate once, keep stable)
        public Guid PluginId => new Guid("00000000-0000-0000-0000-000000000000");

        // Account GUIDs this plugin loads for; empty/null = see host behavior / docs
        public string[] AccountIds => Array.Empty<string>();

        // Optional: add more interfaces on this same class, e.g.
        // - ICustomizeUserInterfacePlugin  (HHDev.Core.WPF.Plugins) — Ribbon / TypesForRegistration
        // - ICustomFlatModelProviderPlugin — FlatModelDefinitions
        // - IScopeDefinitionCustomizerPlugin
        // Full list: docs/reverse/REVERSE-NOTES.md §8
    }
}
