Shader "Custom/TV Screen_NoShadowCaster" {
    Properties {
        _MainTex ("Content (RGBA)", 2D) = "white" {}
        _StaticTex ("Static (Grayscale)", 2D) = "white" {}
        _WhiteStaticIntensity ("White Static Intensity", Range(0, 1)) = 0
        _BlackStaticIntensity ("Black Static Intensity", Range(0, 1)) = 0
    }
    SubShader {
        Tags {
            "QUEUE"="Geometry"
            "RenderType"="Opaque"
        }
        Pass {
            Name ""
            Tags {
                "QUEUE"="Geometry"
                "RenderType"="Opaque"
            }
            CGPROGRAM
            #pragma vertex vert
            #pragma fragment frag
            #pragma target 3.0
            #include "UnityCG.cginc"
            float4 _MainTex_ST;
            float _WhiteStaticIntensity;
            float _BlackStaticIntensity;
            sampler2D _MainTex;
            sampler2D _StaticTex;
            struct appdata
            {
                float4 vertex : POSITION;
                float2 texcoord : TEXCOORD;
            };
            struct v2f
            {
                float4 position : SV_POSITION;
                float2 texcoord : TEXCOORD;
            };
            
            v2f vert(appdata v)
            {
                v2f o;
                float4 tmp0;
                float4 tmp1;
                tmp0 = v.vertex.yyyy * unity_ObjectToWorld._m01_m11_m21_m31;
                tmp0 = unity_ObjectToWorld._m00_m10_m20_m30 * v.vertex.xxxx + tmp0;
                tmp0 = unity_ObjectToWorld._m02_m12_m22_m32 * v.vertex.zzzz + tmp0;
                tmp0 = tmp0 + unity_ObjectToWorld._m03_m13_m23_m33;
                tmp1 = tmp0.yyyy * unity_MatrixVP._m01_m11_m21_m31;
                tmp1 = unity_MatrixVP._m00_m10_m20_m30 * tmp0.xxxx + tmp1;
                tmp1 = unity_MatrixVP._m02_m12_m22_m32 * tmp0.zzzz + tmp1;
                o.position = unity_MatrixVP._m03_m13_m23_m33 * tmp0.wwww + tmp1;
                o.texcoord.xy = v.texcoord.xy * _MainTex_ST.xy + _MainTex_ST.zw;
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
                tmp0.x = _Time.x * 100.0;
                tmp0.xy = inp.texcoord.xy * float2(0.5, 0.5) + tmp0.xx;
                tmp0 = tex2D(_StaticTex, tmp0.xy);
                tmp0.y = tmp0.x - 1.0;
                tmp0.x = tmp0.x * _WhiteStaticIntensity;
                tmp0.y = _BlackStaticIntensity * tmp0.y + 1.0;
                tmp1 = tex2D(_MainTex, inp.texcoord.xy);
                o.sv_target = tmp1 * tmp0.yyyy + tmp0.xxxx;
                return o;
            }
            
            ENDCG
        }
    }
}


