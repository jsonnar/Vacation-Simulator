using System.Reflection;
using System.Text;
using UnityEditor;
using UnityEngine;

// Temporary diagnostics for the decompiled project (safe to delete).
public static class CoilDiagnostics
{
    // Prefabs, scenes, controllers and ScriptableObject assets imported while the decompiled scripts did not compile
    // cached references to their components as unresolvable; a forced reimport rebuilds those import results.
    [MenuItem("Tools/COIL/Reimport all script-bearing assets")]
    private static void ReimportScriptBearingAssets()
    {
        var paths = new System.Collections.Generic.List<string>();
        foreach (var file in System.IO.Directory.EnumerateFiles("Assets", "*.*", System.IO.SearchOption.AllDirectories))
        {
            string ext = System.IO.Path.GetExtension(file).ToLowerInvariant();
            bool take = ext == ".prefab" || ext == ".unity" || ext == ".controller" || ext == ".overridecontroller" || ext == ".playable";
            if (ext == ".asset")
            {
                var head = new byte[4096];
                using (var fs = System.IO.File.OpenRead(file)) { int n = fs.Read(head, 0, head.Length); take = Encoding.ASCII.GetString(head, 0, n).Contains("MonoBehaviour:"); }
            }
            if (take) paths.Add(file.Replace('\\', '/'));
        }
        if (!EditorUtility.DisplayDialog("COIL reimport", $"Force-reimport {paths.Count} prefabs, scenes and ScriptableObject assets? This can take a while.", "Reimport", "Cancel")) return;
        AssetDatabase.StartAssetEditing();
        try
        {
            for (int i = 0; i < paths.Count; i++)
            {
                if (i % 200 == 0 && EditorUtility.DisplayCancelableProgressBar("COIL reimport", $"Queueing {i}/{paths.Count}", (float)i / paths.Count)) break;
                AssetDatabase.ImportAsset(paths[i], ImportAssetOptions.ForceUpdate);
            }
        }
        finally
        {
            EditorUtility.ClearProgressBar();
            AssetDatabase.StopAssetEditing();
        }
        AssetDatabase.Refresh();
        Debug.Log($"[COIL] Reimported {paths.Count} script-bearing assets.");
        DiagnoseHmdPrefab();
    }

    [MenuItem("Tools/COIL/Reimport HMD prefabs and diagnose")]
    private static void ReimportHmdPrefabs()
    {
        AssetDatabase.ImportAsset("Assets/GameObject/SteamVR_HMDAndInput.prefab", ImportAssetOptions.ForceUpdate);
        AssetDatabase.ImportAsset("Assets/Resources/PlatformLoader-SteamVR.prefab", ImportAssetOptions.ForceUpdate);
        DiagnoseHmdPrefab();
    }

    [MenuItem("Tools/COIL/Diagnose HMD prefab")]
    private static void DiagnoseHmdPrefab()
    {
        var sb = new StringBuilder("[COIL] HMD prefab diagnosis\n");

        var hmd = AssetDatabase.LoadAssetAtPath<GameObject>("Assets/GameObject/SteamVR_HMDAndInput.prefab");
        sb.AppendLine("SteamVR_HMDAndInput.prefab loaded: " + (hmd != null));
        if (hmd != null)
            foreach (var c in hmd.GetComponents<Component>())
                sb.AppendLine("  root component: " + (c == null ? "<MISSING SCRIPT>" : c.GetType().FullName));

        var loader = AssetDatabase.LoadAssetAtPath<GameObject>("Assets/Resources/PlatformLoader-SteamVR.prefab");
        sb.AppendLine("PlatformLoader-SteamVR.prefab loaded: " + (loader != null));
        if (loader != null)
        {
            foreach (var c in loader.GetComponents<Component>())
            {
                sb.AppendLine("  loader component: " + (c == null ? "<MISSING SCRIPT>" : c.GetType().FullName));
                if (c == null || c.GetType().Name != "PlatformLoader") continue;
                var f = c.GetType().GetField("masterHMDAndInputControllerPrefab", BindingFlags.Instance | BindingFlags.NonPublic | BindingFlags.Public);
                var v = f?.GetValue(c) as Object;
                sb.AppendLine("  masterHMDAndInputControllerPrefab (field type " + f?.FieldType.FullName + "): " + (v == null ? "NULL" : v.GetType().FullName + " on " + v.name));
                var so = new SerializedObject(c);
                var p = so.FindProperty("masterHMDAndInputControllerPrefab");
                sb.AppendLine("  serialized property: " + (p == null ? "not found" : "objectReference=" + (p.objectReferenceValue == null ? "null" : p.objectReferenceValue.GetType().FullName) + " instanceID=" + p.objectReferenceInstanceIDValue));
            }
        }
        Debug.Log(sb.ToString());
    }
}
