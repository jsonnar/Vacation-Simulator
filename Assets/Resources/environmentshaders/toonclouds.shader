Shader "Hidden/OwlchemyVR/Environment/ToonClouds" {
    Properties {
        _MainTex ("Texture", 2D) = "white" {}
    }
    SubShader {
        Tags {
            "RenderType"="Opaque"
        }
        LOD 100
        Pass {
            Name ""
            LOD 100
            Blend One OneMinusSrcAlpha
            ZTest Always
            ZWrite Off
            Tags {
                "RenderType"="Opaque"
            }
            CGPROGRAM
            #pragma vertex vert
            #pragma fragment frag
            #pragma target 3.0
            #include "UnityCG.cginc"
            float4 _MainTex_ST;
            float3 _SunDirection;
            float4 _CloudShadingParams;
            sampler2D _NoiseTexture;
            sampler2D _SkyGradientTexture;
            struct appdata
            {
                float4 vertex : POSITION;
                float2 texcoord : TEXCOORD;
            };
            struct v2f
            {
                float2 texcoord : TEXCOORD;
                float4 position : SV_POSITION;
                float3 texcoord1 : TEXCOORD1;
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
                tmp1 = tmp0 + unity_ObjectToWorld._m03_m13_m23_m33;
                o.texcoord1.xyz = unity_ObjectToWorld._m03_m13_m23 * v.vertex.www + tmp0.xyz;
                tmp0 = tmp1.yyyy * unity_MatrixVP._m01_m11_m21_m31;
                tmp0 = unity_MatrixVP._m00_m10_m20_m30 * tmp1.xxxx + tmp0;
                tmp0 = unity_MatrixVP._m02_m12_m22_m32 * tmp1.zzzz + tmp0;
                o.position = unity_MatrixVP._m03_m13_m23_m33 * tmp1.wwww + tmp0;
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
                tmp0.xy = _Time.xx * float2(0.45, 0.45) + inp.texcoord1.xz;
                tmp0.x = tmp0.x * 7.0;
                tmp0.y = tmp0.y + tmp0.y;
                tmp0.xy = sin(tmp0.xy);
                tmp1.yz = tmp0.xy * float2(0.001, 0.003);
                tmp1.xw = float2(0.0, 0.0);
                tmp0 = tmp1 + inp.texcoord.xyxy;
                tmp0 = tmp0 * float4(60.0, 60.0, 320.0, 320.0);
                tmp1 = tex2D(_NoiseTexture, tmp0.xy);
                tmp0 = tex2D(_NoiseTexture, tmp0.zw);
                tmp0.x = tmp1.x - tmp0.x;
                tmp0.x = saturate(tmp0.x * 1.960784);
                tmp0.y = tmp0.x * -2.0 + 3.0;
                tmp0.x = tmp0.x * tmp0.x;
                tmp0.x = tmp0.x * tmp0.y;
                tmp0.x = tmp0.x * _CloudShadingParams.y;
                tmp1.y = tmp0.x * _CloudShadingParams.x;
                tmp1.xz = float2(0.0, 0.0);
                tmp0.yzw = tmp1.xyz + inp.texcoord1.xyz;
                tmp1.x = dot(tmp0.yzw, tmp0.yzw);
                tmp1.x = rsqrt(tmp1.x);
                tmp0.yzw = tmp0.yzw * tmp1.xxx;
                tmp0.y = dot(tmp0.yzw, _SunDirection);
                tmp0.y = tmp0.y * 0.5 + 0.5;
                tmp1.x = 1.0 - tmp0.y;
                tmp1.y = 0.0;
                tmp1 = tex2D(_SkyGradientTexture, tmp1.xy);
                o.sv_target = tmp0.xxxx * tmp1;
                return o;
            }
            
            ENDCG
        }
    }
}


