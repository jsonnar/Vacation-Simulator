Shader "BotGlow_NoShadowCaster" {
	Properties {
		_Color ("Color", Color) = (1,1,1,1)
		_Color2 ("Color 2", Color) = (1,1,1,1)
		_Alpha ("Alpha", Range(0, 1)) = 1
		_GradientST ("Gradient Scale Offset", Vector) = (1,1,0,0)
	}
    // Rebuilt from the game's compiled shader (UnityShaderDecompiler output).
    SubShader {
        Tags { "Queue"="Transparent" "RenderType"="Transparent" }
        Pass {
            Blend One OneMinusSrcAlpha
            ZWrite Off
            Cull Off
            CGPROGRAM
            #pragma vertex vert
            #pragma fragment frag
            #include "UnityCG.cginc"
            fixed4 _Color, _Color2;
            float _Alpha;
            float4 _GradientST;
            struct appdata { float4 vertex : POSITION; float2 uv : TEXCOORD0; UNITY_VERTEX_INPUT_INSTANCE_ID };
            struct v2f { float4 pos : SV_POSITION; float2 uv : TEXCOORD0; UNITY_VERTEX_OUTPUT_STEREO };
            v2f vert(appdata v)
            {
                v2f o;
                UNITY_SETUP_INSTANCE_ID(v);
                UNITY_INITIALIZE_VERTEX_OUTPUT_STEREO(o);
                o.pos = UnityObjectToClipPos(v.vertex);
                o.uv = v.uv * _GradientST.xy + _GradientST.zw;
                return o;
            }
            fixed4 frag(v2f i) : SV_Target
            {
                fixed4 c = lerp(_Color2, _Color, saturate(i.uv.y));
                float a = (1.0 - max(sin((i.uv.x - 0.5) * 3.141592), 0.0)) * c.a * _Alpha;
                return a * c; // premultiplied
            }
            ENDCG
        }
    }
    Fallback Off
}
