Shader "Hidden/OwlchemyVR/Environment/OceanGenerateHeight" {
    Properties {
        _MainTex ("Texture", 2D) = "white" {}
    }
    SubShader {
        Pass {
            Name ""
            ZWrite Off
            Cull Off
            CGPROGRAM
            #pragma vertex vert
            #pragma fragment frag
            #pragma target 3.0
            #include "UnityCG.cginc"
            float4 _WSPlaneIntersectionHomogeneous0;
            float4 _WSPlaneIntersectionHomogeneous1;
            float4 _WSPlaneIntersectionHomogeneous2;
            float4 _WSPlaneIntersectionHomogeneous3;
            sampler2D _TestHeight;
            struct appdata
            {
                float4 vertex : POSITION;
                float2 texcoord : TEXCOORD;
            };
            struct v2f
            {
                float4 texcoord : TEXCOORD;
                float2 texcoord1 : TEXCOORD1;
                float4 position : SV_POSITION;
            };
            
            v2f vert(appdata v)
            {
                v2f o;
                float4 tmp0;
                float4 tmp1;
                tmp0 = _WSPlaneIntersectionHomogeneous3 - _WSPlaneIntersectionHomogeneous2;
                tmp0 = v.texcoord.xxxx * tmp0 + _WSPlaneIntersectionHomogeneous2;
                tmp1 = _WSPlaneIntersectionHomogeneous1 - _WSPlaneIntersectionHomogeneous0;
                tmp1 = v.texcoord.xxxx * tmp1 + _WSPlaneIntersectionHomogeneous0;
                tmp0 = tmp0 - tmp1;
                o.texcoord = v.texcoord.yyyy * tmp0 + tmp1;
                o.texcoord1.xy = v.texcoord.xy;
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
                float4 tmp2;
                float4 tmp3;
                tmp0.xyz = inp.texcoord.xyz / inp.texcoord.www;
                tmp1.xy = _Time.xx * float2(48.0, 80.0) + tmp0.zz;
                tmp1.xy = tmp1.xy * float2(0.0625, 0.125);
                tmp1.zw = tmp1.xy >= -tmp1.xy;
                tmp1.xy = frac(abs(tmp1.xy));
                tmp1.xy = tmp1.zw ? tmp1.xy : -tmp1.xy;
                tmp1.xy = tmp1.xy * float2(16.0, 8.0);
                tmp1.zw = abs(tmp1.xy) * float2(0.125, 0.25) + float2(-1.0, -1.0);
                tmp1.xy = abs(tmp1.xy) * float2(0.125, 0.25);
                tmp1.xy = min(tmp1.xy, float2(1.0, 1.0));
                tmp1.zw = max(tmp1.zw, float2(0.0, 0.0));
                tmp1.zw = float2(1.0, 1.0) - tmp1.zw;
                tmp2.xy = tmp1.zw * tmp1.zw;
                tmp1.zw = tmp1.zw * tmp2.xy;
                tmp2.xy = tmp1.xy * tmp1.xy;
                tmp1.xy = tmp1.xy * tmp2.xy;
                tmp1.xy = min(tmp1.zw, tmp1.xy);
                tmp1.zw = _Time.xx * float2(8.0, 32.0) + tmp0.zz;
                tmp1.zw = tmp1.zw * float2(0.03125, 0.25);
                tmp2.xy = tmp1.zw >= -tmp1.zw;
                tmp1.zw = frac(abs(tmp1.zw));
                tmp1.zw = tmp2.xy ? tmp1.zw : -tmp1.zw;
                tmp1.zw = tmp1.zw * float2(32.0, 4.0);
                tmp2.xy = abs(tmp1.zw) * float2(0.0625, 0.5) + float2(-1.0, -1.0);
                tmp1.zw = abs(tmp1.zw) * float2(0.0625, 0.5);
                tmp1.zw = min(tmp1.zw, float2(1.0, 1.0));
                tmp2.xy = max(tmp2.xy, float2(0.0, 0.0));
                tmp2.xy = float2(1.0, 1.0) - tmp2.xy;
                tmp2.zw = tmp2.xy * tmp2.xy;
                tmp2.xy = tmp2.xy * tmp2.zw;
                tmp2.zw = tmp1.zw * tmp1.zw;
                tmp1.zw = tmp1.zw * tmp2.zw;
                tmp1.zw = min(tmp2.xy, tmp1.zw);
                tmp0.w = tmp1.x * 0.5 + tmp1.z;
                tmp0.w = tmp1.y * 0.25 + tmp0.w;
                tmp0.w = tmp1.w * 0.15 + tmp0.w;
                tmp1 = _Time * float4(8.0, 32.0, 64.0, 20.0) + tmp0.xxxx;
                tmp1 = tmp1 * float4(0.0625, 0.125, 0.25, 0.5);
                tmp2 = tmp1 >= -tmp1;
                tmp1 = frac(abs(tmp1));
                tmp1 = tmp2 ? tmp1 : -tmp1;
                tmp1.xyz = tmp1.xyz * float3(16.0, 8.0, 4.0);
                tmp1.w = tmp1.w + tmp1.w;
                tmp2.xyz = abs(tmp1.xyz) * float3(0.125, 0.25, 0.5) + float3(-1.0, -1.0, -1.0);
                tmp1.xyz = abs(tmp1.xyz) * float3(0.125, 0.25, 0.5);
                tmp1.xyz = min(tmp1.xyz, float3(1.0, 1.0, 1.0));
                tmp2.xyz = max(tmp2.xyz, float3(0.0, 0.0, 0.0));
                tmp2.xyz = float3(1.0, 1.0, 1.0) - tmp2.xyz;
                tmp3.xyz = tmp2.xyz * tmp2.xyz;
                tmp2.xyz = tmp2.xyz * tmp3.xyz;
                tmp3.xyz = tmp1.xyz * tmp1.xyz;
                tmp1.xyz = tmp1.xyz * tmp3.xyz;
                tmp1.xyz = min(tmp2.xyz, tmp1.xyz);
                tmp1.x = tmp1.y * 0.5 + tmp1.x;
                tmp1.x = tmp1.z * 0.25 + tmp1.x;
                tmp1.y = abs(tmp1.w) - 1.0;
                tmp1.z = min(abs(tmp1.w), 1.0);
                tmp1.y = max(tmp1.y, 0.0);
                tmp1.y = 1.0 - tmp1.y;
                tmp1.w = tmp1.y * tmp1.y;
                tmp1.y = tmp1.y * tmp1.w;
                tmp1.w = tmp1.z * tmp1.z;
                tmp1.z = tmp1.z * tmp1.w;
                tmp1.y = min(tmp1.y, tmp1.z);
                tmp1.x = tmp1.y * 0.15 + tmp1.x;
                tmp0.w = tmp0.w + tmp1.x;
                tmp1.x = _Time.x * 8.0;
                tmp1.xy = tmp0.xz * float2(0.25, 0.25) + tmp1.xx;
                o.sv_target.xyz = tmp0.xyz;
                tmp1 = tex2Dlod(_TestHeight, float4(tmp1.xy, 0, 0.0));
                tmp0.x = tmp1.x * 0.35 + tmp0.w;
                tmp0.x = tmp0.x * 0.415;
                tmp0.y = inp.texcoord1.y - 1.0;
                tmp0.y = saturate(tmp0.y * -2.857143);
                tmp0.z = tmp0.y * -2.0 + 3.0;
                tmp0.y = tmp0.y * tmp0.y;
                tmp0.y = tmp0.y * tmp0.z;
                tmp0.x = tmp0.y * tmp0.x;
                o.sv_target.w = tmp0.x * 0.95;
                return o;
            }
            
            ENDCG
        }
    }
}


