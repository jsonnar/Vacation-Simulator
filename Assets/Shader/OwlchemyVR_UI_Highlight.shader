Shader "OwlchemyVR/UI/Highlight" {
    Properties {
        _MainTex ("Texture", 2D) = "white" {}
        _HighlightColor ("Highlight Color", Color) = (0, 0, 1, 1)
        _HighlightAlpha ("Highlight Alpha", Float) = 0.5
    }
    SubShader {
        Tags {
            "QUEUE"="Transparent"
            "RenderType"="Transparent"
        }
        LOD 100
        Pass {
            Name ""
            LOD 100
            Blend One OneMinusSrcAlpha
            ZWrite Off
            Tags {
                "QUEUE"="Transparent"
                "RenderType"="Transparent"
            }
            CGPROGRAM
            #pragma vertex vert
            #pragma fragment frag
            #pragma target 3.0
            #include "UnityCG.cginc"
            float4 _MainTex_ST;
            float3 _HighlightColor;
            float _HighlightAlpha;
            sampler2D _MainTex;
            struct appdata
            {
                float4 vertex : POSITION;
                float2 texcoord : TEXCOORD;
            };
            struct v2f
            {
                float2 texcoord : TEXCOORD;
                float4 position : SV_POSITION;
            };
            
            v2f vert(appdata v)
            {
                v2f o;
                float4 tmp0;
                float4 tmp1;
                o.texcoord.xy = v.texcoord.xy * _MainTex_ST.xy + _MainTex_ST.zw;
                tmp0 = v.vertex.yyyy * unity_ObjectToWorld._m01_m11_m21_m31;
                tmp0 = unity_ObjectToWorld._m00_m10_m20_m30 * v.vertex.xxxx + tmp0;
                tmp0 = unity_ObjectToWorld._m02_m12_m22_m32 * v.vertex.zzzz + tmp0;
                tmp0 = tmp0 + unity_ObjectToWorld._m03_m13_m23_m33;
                tmp1 = tmp0.yyyy * unity_MatrixVP._m01_m11_m21_m31;
                tmp1 = unity_MatrixVP._m00_m10_m20_m30 * tmp0.xxxx + tmp1;
                tmp1 = unity_MatrixVP._m02_m12_m22_m32 * tmp0.zzzz + tmp1;
                o.position = unity_MatrixVP._m03_m13_m23_m33 * tmp0.wwww + tmp1;
                return o;
            }
            
            struct fout
            {
                float4 sv_target : SV_Target;
            };
            
            fout frag(v2f inp)
            {
                fout o;
                float4 tmp0;
                float4 tmp1;
                tmp0 = tex2D(_MainTex, inp.texcoord.xy);
                tmp0.xyz = tmp0.www * tmp0.xyz;
                tmp1.xyz = _HighlightColor * tmp0.www + -tmp0.xyz;
                o.sv_target.xyz = _HighlightAlpha.xxx * tmp1.xyz + tmp0.xyz;
                o.sv_target.w = tmp0.w;
                return o;
            }
            
            ENDCG
        }
    }
}


