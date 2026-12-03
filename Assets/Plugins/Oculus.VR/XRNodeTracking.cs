using UnityEngine;
using UnityEngine.XR;

/// <summary>
/// InputTracking.GetLocalPosition/GetLocalRotation (removed in Unity 2020) through the XR input device API.
/// </summary>
public static class XRNodeTracking
{
    public static Vector3 GetLocalPosition(XRNode node) =>
        InputDevices.GetDeviceAtXRNode(node).TryGetFeatureValue(CommonUsages.devicePosition, out Vector3 position) ? position : Vector3.zero;

    public static Quaternion GetLocalRotation(XRNode node) =>
        InputDevices.GetDeviceAtXRNode(node).TryGetFeatureValue(CommonUsages.deviceRotation, out Quaternion rotation) ? rotation : Quaternion.identity;
}
