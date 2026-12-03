Shader "Custom/Toon Knit Transparent" {
	Properties {
		[TCP2HeaderHelp(BASE, Base Properties)] _Color ("Color", Color) = (1,1,1,1)
		_KnitColor ("Knit Color", Color) = (1,1,1,1)
		_MainTex ("Main Texture", 2D) = "white" {}
		[TCP2Header(KNIT SETTINGS)] _KnitTex ("Knit Texture", 2D) = "white" {}
		_KnitNormal ("Normal", 2D) = "bump" {}
		_Bump ("Bump", Float) = 0.5
		_Scale ("Scale", Float) = 3
		_Thickness ("Thickness", Range(0, 0.05)) = 0.005
		_HologramColor ("Hologram Color", Color) = (0.4,0.6,1,1)
		_HeightClip ("Height Clip", Float) = 1000
		_Fade ("Fade", Float) = 35
		[TCP2Separator] [TCP2Header(RAMP SETTINGS)] _RampThreshold ("Ramp Threshold", Range(0, 1)) = 0.2
		_RampSmooth ("Ramp Smoothing", Range(0.001, 1)) = 0.8
		[TCP2Separator] [Enum(UnityEngine.Rendering.CullMode)] _Cull ("Cull", Float) = 2
		[HideInInspector] __dummy__ ("unused", Float) = 0
	}
    // Rebuilt from the game's compiled shader (UnityShaderDecompiler output); lighting in Assets/Shader/OwlchemyToon.cginc
    SubShader {
        Tags { "Queue"="Transparent" "RenderType"="Transparent" "IgnoreProjector"="True" }
        LOD 200
        Cull [_Cull]
        CGPROGRAM
        #pragma surface ToonSurf OwlToon finalcolor:ToonFinal exclude_path:deferred exclude_path:prepass alpha:blend
        #pragma target 3.0
        #pragma multi_compile __ OCEAN_REGION_LOCAL
        #define TOON_DISNEY
        #include "Assets/Shader/OwlchemyToon.cginc"
        ENDCG
    }
    Fallback Off
}
