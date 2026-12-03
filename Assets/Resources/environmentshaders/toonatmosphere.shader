Shader "Hidden/OwlchemyVR/Environment/ToonAtmosphere" {
    Properties {
        _MainTex ("Texture", 2D) = "white" {}
        _NoiseTex ("Noise Texture", 2D) = "white" {}
        _DitherPower ("Dither Power", Range(0, 0.15)) = 0.02
    }
    SubShader {
        Tags {
            "PreviewType"="Skybox"
            "QUEUE"="Background"
            "RenderType"="Background"
        }
        Pass {
            Name ""
            ZWrite Off
            Cull Off
            Tags {
                "PreviewType"="Skybox"
                "QUEUE"="Background"
                "RenderType"="Background"
            }
            CGPROGRAM
            #pragma vertex vert
            #pragma fragment frag
            #pragma target 3.0
            #include "UnityCG.cginc"
            float4 _SunColor;
            float4 _SunSmoothstep;
            float _Exposure;
            float4 _NoiseTexture_TexelSize;
            float4 _GroundColor;
            float _ScatterPower;
            float _DitherPower;
            sampler2D _NoiseTexture;
            sampler2D _SkyGradientTexture;
            struct appdata
            {
                float4 vertex : POSITION;
            };
            struct v2f
            {
                float3 texcoord : TEXCOORD;
                float4 texcoord1 : TEXCOORD1;
                float4 position : SV_POSITION;
            };
            
            v2f vert(appdata v)
            {
                v2f o;
                float4 tmp0;
                float4 tmp1;
                tmp0 = v.vertex.yyyy * unity_ObjectToWorld._m01_m11_m21_m31;
                tmp0 = unity_ObjectToWorld._m00_m10_m20_m30 * v.vertex.xxxx + tmp0;
                tmp0 = unity_ObjectToWorld._m02_m12_m22_m32 * v.vertex.zzzz + tmp0;
                o.texcoord.xyz = unity_ObjectToWorld._m03_m13_m23 * v.vertex.www + tmp0.xyz;
                tmp0 = tmp0 + unity_ObjectToWorld._m03_m13_m23_m33;
                tmp1 = tmp0.yyyy * unity_MatrixVP._m01_m11_m21_m31;
                tmp1 = unity_MatrixVP._m00_m10_m20_m30 * tmp0.xxxx + tmp1;
                tmp1 = unity_MatrixVP._m02_m12_m22_m32 * tmp0.zzzz + tmp1;
                tmp0 = unity_MatrixVP._m03_m13_m23_m33 * tmp0.wwww + tmp1;
                tmp1.xz = tmp0.xw * float2(0.5, 0.5);
                tmp1.y = tmp0.y * _ProjectionParams.x;
                tmp1.w = tmp1.y * 0.5;
                o.texcoord1.xy = tmp1.zz + tmp1.xw;
                o.texcoord1.zw = tmp0.zw;
                o.position = tmp0;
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
                float4 tmp2;
                tmp0.xy = inp.texcoord1.xy / inp.texcoord1.ww;
                tmp0.xy = tmp0.xy * _ScreenParams.xy;
                tmp0.xy = tmp0.xy / _NoiseTexture_TexelSize.zw;
                tmp0.xy = tmp0.xy * float2(1.4, 1.4);
                tmp0 = tex2D(_NoiseTexture, tmp0.xy);
                tmp0.x = tmp0.x * 2.0 + -1.0;
                tmp0.x = tmp0.x * _DitherPower;
                tmp0.y = saturate(_WorldSpaceLightPos0.y);
                tmp0.y = log(tmp0.y);
                tmp0.y = tmp0.y * _ScatterPower;
                tmp0.y = pow(2.0, tmp0.y);
                tmp0.y = max(tmp0.y, 0.1);
                tmp0.z = dot(inp.texcoord.xyz, inp.texcoord.xyz);
                tmp0.z = rsqrt(tmp0.z);
                tmp0.w = inp.texcoord.y * tmp0.z + -_WorldSpaceLightPos0.y;
                tmp1.xyz = tmp0.zzz * inp.texcoord.xyz;
                tmp0.z = tmp0.w * 0.5 + 0.5;
                tmp0.w = tmp0.z + tmp0.z;
                tmp0.z = saturate(tmp0.z * 2.0 + -1.0);
                tmp0.z = 1.0 - tmp0.z;
                tmp0.w = saturate(tmp0.w);
                tmp0.z = min(tmp0.z, tmp0.w);
                tmp0.z = tmp0.z - 1.0;
                tmp0.w = tmp0.z * 2.0 + 3.0;
                tmp0.z = tmp0.z * tmp0.z;
                tmp1.x = dot(tmp1.xyz, _WorldSpaceLightPos0.xyz);
                tmp1.y = saturate(tmp1.y + tmp1.y);
                tmp1.z = tmp1.x * 0.5 + 0.5;
                tmp1.xw = tmp1.xx - _SunSmoothstep.zx;
                tmp1.z = 1.0 - tmp1.z;
                tmp1.z = -tmp0.w * tmp0.z + tmp1.z;
                tmp0.z = tmp0.z * tmp0.w;
                tmp0.y = tmp0.y * tmp1.z + tmp0.z;
                tmp0.zw = _SunSmoothstep.wy - _SunSmoothstep.zx;
                tmp0.zw = float2(1.0, 1.0) / tmp0.zw;
                tmp0.zw = saturate(tmp0.zw * tmp1.xw);
                tmp1.xz = tmp0.zw * float2(-2.0, -2.0) + float2(3.0, 3.0);
                tmp0.zw = tmp0.zw * tmp0.zw;
                tmp0.y = -tmp1.x * tmp0.z + tmp0.y;
                tmp0.z = tmp0.y - tmp1.y;
                tmp0.y = tmp1.y - tmp0.y;
                tmp0.y = saturate(tmp0.y * 2.0 + 0.5);
                tmp0.z = tmp0.y * tmp0.z + tmp1.y;
                tmp1.x = tmp0.y * 0.25;
                tmp0.y = 1.0 - tmp0.y;
                tmp0.y = -tmp1.x * tmp0.y + tmp0.z;
                tmp0.y = tmp0.y - _Exposure;
                tmp0.z = 1.0 - _Exposure;
                tmp0.z = 1.0 / tmp0.z;
                tmp0.y = saturate(tmp0.z * tmp0.y);
                tmp0.z = tmp0.y * -2.0 + 3.0;
                tmp0.y = tmp0.y * tmp0.y;
                tmp0.x = tmp0.z * tmp0.y + tmp0.x;
                tmp0.y = 0.0;
                tmp2 = tex2D(_SkyGradientTexture, tmp0.xy);
                tmp0.x = tmp0.w * tmp1.z;
                tmp0.y = -tmp1.z * tmp0.w + 1.0;
                tmp1 = tmp0.xxxx * _SunColor;
                tmp0 = tmp2 * tmp0.yyyy + tmp1;
                tmp0 = tmp0 - _GroundColor;
                tmp1.x = inp.texcoord.y - 10.0;
                tmp1.x = saturate(tmp1.x * 0.05);
                tmp1.y = tmp1.x * -2.0 + 3.0;
                tmp1.x = tmp1.x * tmp1.x;
                tmp1.x = tmp1.x * tmp1.y;
                o.sv_target = tmp1.xxxx * tmp0 + _GroundColor;
                return o;
            }
            
            ENDCG
        }
    }
}


