Shader "OwlchemyVR/VFX/HoverRing" {
	Properties {
		_Color ("Color", Color) = (1,1,1,1)
		_MainTex ("Texture", 2D) = "white" {}
		_DissolveMap ("Dissolve Map", 2D) = "white" {}
		_Cutoff ("Alpha cutoff", Range(0, 1)) = 0.5
	}
    // Rebuilt from the game's compiled shader (UnityShaderDecompiler output). Unlit dissolving ring with a view rim.
    SubShader {
        Tags { "Queue"="AlphaTest" "RenderType"="TransparentCutout" "IgnoreProjector"="True" }
        CGINCLUDE
        #include "UnityCG.cginc"
        sampler2D _MainTex, _DissolveMap;
        float4 _DissolveMap_ST;
        fixed4 _Color;
        fixed _Cutoff;
        void HoverClip(float2 uv, float vertexAlpha)
        {
            clip(saturate(tex2D(_DissolveMap, uv).r - tex2D(_MainTex, uv).r * 0.25 + vertexAlpha) - _Cutoff);
        }
        ENDCG
        Pass {
            Tags { "LightMode"="ForwardBase" }
            CGPROGRAM
            #pragma vertex vert
            #pragma fragment frag
            struct appdata { float4 vertex : POSITION; float3 normal : NORMAL; float2 uv : TEXCOORD0; fixed4 color : COLOR; UNITY_VERTEX_INPUT_INSTANCE_ID };
            struct v2f { float4 pos : SV_POSITION; float2 uv : TEXCOORD0; float3 normal : TEXCOORD1; float3 worldPos : TEXCOORD2; fixed4 color : COLOR; UNITY_VERTEX_OUTPUT_STEREO };
            v2f vert(appdata v)
            {
                v2f o;
                UNITY_SETUP_INSTANCE_ID(v);
                UNITY_INITIALIZE_VERTEX_OUTPUT_STEREO(o);
                o.pos = UnityObjectToClipPos(v.vertex);
                o.uv = TRANSFORM_TEX(v.uv, _DissolveMap);
                o.normal = UnityObjectToWorldNormal(v.normal);
                o.worldPos = mul(unity_ObjectToWorld, v.vertex).xyz;
                o.color = v.color;
                return o;
            }
            fixed4 frag(v2f i) : SV_Target
            {
                HoverClip(i.uv, i.color.a);
                float3 viewDir = normalize(_WorldSpaceCameraPos - i.worldPos);
                float rim = min(pow(max(dot(viewDir, i.normal) + 0.3, 0), 20.0), 0.5) * 0.5;
                return fixed4(_Color.rgb * i.color.rgb + rim, 1);
            }
            ENDCG
        }
        Pass {
            Tags { "LightMode"="ShadowCaster" }
            CGPROGRAM
            #pragma vertex vert
            #pragma fragment frag
            #pragma multi_compile_shadowcaster
            struct v2f { V2F_SHADOW_CASTER; float2 uv : TEXCOORD1; fixed4 color : COLOR; };
            v2f vert(appdata_full v)
            {
                v2f o;
                TRANSFER_SHADOW_CASTER_NORMALOFFSET(o)
                o.uv = TRANSFORM_TEX(v.texcoord, _DissolveMap);
                o.color = v.color;
                return o;
            }
            float4 frag(v2f i) : SV_Target
            {
                HoverClip(i.uv, i.color.a);
                SHADOW_CASTER_FRAGMENT(i)
            }
            ENDCG
        }
    }
    Fallback Off
}
