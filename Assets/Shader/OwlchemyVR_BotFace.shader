Shader "OwlchemyVR/BotFace" {
	Properties {
		[TCP2HeaderHelp(BASE, Base Properties)] [PerRendererData] _TopColor ("TopColor", Color) = (1,1,1,1)
		[PerRendererData] _BottomColor ("BottomColor", Color) = (1,1,1,1)
		[PerRendererData] _Scroll ("BG Scroll", Float) = 0.5
		_OverallAmplitude ("OverallAmplitude", Float) = 0.3
		[PerRendererData] _Volume ("Volume", Float) = 0
		[PerRendererData] _Frequency ("Frequency", Float) = 0
		[PerRendererData] _SlideAutomatically ("SlideAutomatically", Float) = 0
		_MouthPinchDist ("MouthPinchDist", Float) = 1
		_MouthPinchFade ("MouthPinchFade", Float) = 0.8
		[PerRendererData] _MouthAlpha ("MouthAlpha", Float) = 1
		_MainTex ("Main Texture", 2D) = "white" {}
		_FaceTex ("Face Texture", 2D) = "white" {}
		_FaceDetailTex ("Face Detail Texture", 2D) = "black" {}
		_MouthTex ("Mouth Texture", 2D) = "white" {}
		[PerRendererData] _EyesDimensions ("Eyes Dimensions", Vector) = (0,0.75,0.5,1)
		[PerRendererData] _EyesOffset ("Eyes Offset", Vector) = (-0.144,0.36,0,0)
		[PerRendererData] _EyesScale ("Eyes Scale", Vector) = (0.8,0.8,0,0)
		[PerRendererData] _MouthOffset ("Mouth Offset", Vector) = (0,0,0,0)
		[TCP2Separator] [HideInInspector] __dummy__ ("unused", Float) = 0
	}
    // Rebuilt from the game's compiled shader (UnityShaderDecompiler output). Unlit animated face.
    SubShader {
        Tags { "RenderType"="Opaque" }
        Pass {
            Tags { "LightMode"="ForwardBase" }
            CGPROGRAM
            #pragma vertex vert
            #pragma fragment frag
            #include "UnityCG.cginc"
            sampler2D _MainTex, _FaceTex, _FaceDetailTex, _MouthTex;
            float4 _MainTex_ST, _FaceTex_ST, _FaceDetailTex_ST, _MouthTex_ST;
            fixed4 _TopColor, _BottomColor;
            float _Scroll, _OverallAmplitude, _Volume, _Frequency, _SlideAutomatically, _MouthPinchDist, _MouthPinchFade, _MouthAlpha;
            float4 _EyesDimensions, _EyesOffset, _EyesScale, _MouthOffset;
            struct appdata { float4 vertex : POSITION; float2 uv : TEXCOORD0; UNITY_VERTEX_INPUT_INSTANCE_ID };
            struct v2f { float4 pos : SV_POSITION; float4 uv0 : TEXCOORD0; float4 uv1 : TEXCOORD1; UNITY_VERTEX_OUTPUT_STEREO };
            v2f vert(appdata v)
            {
                v2f o;
                UNITY_SETUP_INSTANCE_ID(v);
                UNITY_INITIALIZE_VERTEX_OUTPUT_STEREO(o);
                o.pos = UnityObjectToClipPos(v.vertex);
                o.uv0.xy = TRANSFORM_TEX(v.uv, _MainTex);
                o.uv0.zw = TRANSFORM_TEX(v.uv, _FaceTex);
                o.uv1.xy = TRANSFORM_TEX(v.uv, _FaceDetailTex);
                o.uv1.zw = TRANSFORM_TEX(v.uv, _MouthTex);
                return o;
            }
            fixed4 frag(v2f i) : SV_Target
            {
                // mouth: a sine wave across the mouth, pinched towards its ends, driven by the voice volume
                float pinch = saturate(sin(i.uv1.z * (_MouthPinchDist + 3.1415) - _MouthPinchDist * 0.5) * _MouthPinchFade);
                float wave = sin(i.uv1.z * _Frequency * 6.0 + _Time.x * _SlideAutomatically) * _Volume * _OverallAmplitude;
                float2 mouthUV = i.uv1.zw + _MouthOffset.xy + float2(0, pinch * wave * 0.1);
                fixed4 mouth = tex2D(_MouthTex, mouthUV);
                // (the clamped texture would smear its edge pixels across the screen outside 0..1: no mouth there)
                mouth.a *= all(mouthUV >= 0 && mouthUV <= 1) ? 1.0 : 0.0;
                // background: scrolling texture tinted by a vertical gradient
                fixed4 bg = tex2D(_MainTex, i.uv0.xy + float2(0, _Time.x * _Scroll));
                fixed3 c = bg.rgb * lerp(_BottomColor.rgb, _TopColor.rgb, i.uv0.y);
                // eyes: clamped window into the eye atlas
                fixed4 eyes = tex2D(_FaceTex, clamp(i.uv0.zw * _EyesScale.xy + _EyesOffset.xy, _EyesDimensions.xy, _EyesDimensions.zw));
                c = lerp(c, eyes.rgb, eyes.a);
                fixed4 detail = tex2D(_FaceDetailTex, i.uv1.xy);
                c = lerp(c, detail.rgb, detail.a);
                c = lerp(c, mouth.rgb, mouth.a * _MouthAlpha);
                return fixed4(c, 1);
            }
            ENDCG
        }
    }
    Fallback Off
}
