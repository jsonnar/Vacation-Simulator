using System.Reflection;
using System.Text;
using UnityEditor;
using UnityEngine;

// Temporary diagnostics for the decompiled project (safe to delete).
public static class CoilDiagnostics
{
    // A full-screen tint comes from something drawn at (or around) the eye: list every enabled renderer whose bounds
    // touch the camera, plus every camera image effect.
    [MenuItem("Tools/COIL/List renderers around camera (Play mode)")]
    private static void ListRenderersAroundCamera()
    {
        var sb = new StringBuilder("[COIL] Renderers around the camera\n");
        Camera cam = Camera.main;
        if (cam == null) foreach (var c in Camera.allCameras) if (c.stereoTargetEye != StereoTargetEyeMask.None) { cam = c; break; }
        if (cam == null) { Debug.Log("[COIL] no camera found (enter Play mode first)"); return; }
        Vector3 eye = cam.transform.position;
        sb.AppendLine($"camera: {cam.name} at {eye}");
        foreach (var mb in cam.GetComponents<MonoBehaviour>())
            if (mb != null && mb.enabled) sb.AppendLine($"  camera component: {mb.GetType().FullName}");
        foreach (var r in Object.FindObjectsOfType<Renderer>())
        {
            if (!r.enabled || !r.gameObject.activeInHierarchy) continue;
            Bounds b = r.bounds;
            b.Expand(0.3f);
            if (!b.Contains(eye)) continue;
            var path = r.transform.name;
            for (var t = r.transform.parent; t != null; t = t.parent) path = t.name + "/" + path;
            foreach (var m in r.sharedMaterials)
                if (m != null)
                    sb.AppendLine($"  {path}  [{r.GetType().Name}, layer {LayerMask.LayerToName(r.gameObject.layer)}, size {r.bounds.size}]  material '{m.name}'  shader '{m.shader.name}'  queue {m.renderQueue}");
        }
        Debug.Log(sb.ToString());
    }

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
