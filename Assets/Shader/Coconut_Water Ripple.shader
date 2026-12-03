Shader "Coconut/Water Ripple" {
    Properties {
        _Color ("Color", Color) = (0, 0, 0, 0)
        _Cutoff ("Mask Clip Value", Float) = 0.01
        _DissolveMap ("Dissolve Map", 2D) = "white" {}
        _DissolveNoise ("Dissolve Noise", 2D) = "white" {}
        [HideInInspector] _texcoord ("", 2D) = "white" {}
    }
    SubShader {
        Tags {
            "QUEUE"="AlphaTest+0"
            "RenderType"="TransparentCutout"
        }
        Pass {
            Name "FORWARD"
            Tags {
                "LIGHTMODE"="FORWARDBASE"
                "QUEUE"="AlphaTest+0"
                "RenderType"="TransparentCutout"
            }
            CGPROGRAM
            #pragma vertex vert
            #pragma fragment frag
            #pragma target 3.0
            #include "UnityCG.cginc"
            #include "Lighting.cginc"
            float4 _texcoord_ST;
            float4 _Color;
            float _Cutoff;
            sampler2D _DissolveMap;
            sampler2D _DissolveNoise;
            struct appdata
            {
                float4 vertex : POSITION;
                float4 tangent : TANGENT;
                float3 normal : NORMAL;
                float4 texcoord : TEXCOORD;
                float4 texcoord1 : TEXCOORD1;
                float4 texcoord2 : TEXCOORD2;
                float4 texcoord3 : TEXCOORD3;
                float4 color : COLOR;
            };
            struct v2f
            {
                float4 position : SV_POSITION;
                float2 texcoord : TEXCOORD;
                float3 texcoord1 : TEXCOORD1;
                float3 texcoord2 : TEXCOORD2;
                float4 color : COLOR;
                float3 texcoord3 : TEXCOORD3;
            };
            
            v2f vert(appdata v)
            {
                v2f o;
                float4 tmp0;
                float4 tmp1;
                tmp0 = v.vertex.yyyy * unity_ObjectToWorld._m01_m11_m21_m31;
                tmp0 = unity_ObjectToWorld._m00_m10_m20_m30 * v.vertex.xxxx + tmp0;
                tmp0 = unity_ObjectToWorld._m02_m12_m22_m32 * v.vertex.zzzz + tmp0;
                tmp1 = tmp0 + unity_ObjectToWorld._m03_m13_m23_m33;
                o.texcoord2.xyz = unity_ObjectToWorld._m03_m13_m23 * v.vertex.www + tmp0.xyz;
                tmp0 = tmp1.yyyy * unity_MatrixVP._m01_m11_m21_m31;
                tmp0 = unity_MatrixVP._m00_m10_m20_m30 * tmp1.xxxx + tmp0;
                tmp0 = unity_MatrixVP._m02_m12_m22_m32 * tmp1.zzzz + tmp0;
                o.position = unity_MatrixVP._m03_m13_m23_m33 * tmp1.wwww + tmp0;
                o.texcoord.xy = v.texcoord.xy * _texcoord_ST.xy + _texcoord_ST.zw;
                tmp0.x = dot(v.normal.xyz, unity_WorldToObject._m00_m10_m20);
                tmp0.y = dot(v.normal.xyz, unity_WorldToObject._m01_m11_m21);
                tmp0.z = dot(v.normal.xyz, unity_WorldToObject._m02_m12_m22);
                tmp0.w = dot(tmp0.xyz, tmp0.xyz);
                tmp0.w = rsqrt(tmp0.w);
                tmp0.xyz = tmp0.www * tmp0.xyz;
                o.texcoord1.xyz = tmp0.xyz;
                o.color = v.color;
                tmp0.w = tmp0.y * tmp0.y;
                tmp0.w = tmp0.x * tmp0.x + -tmp0.w;
                tmp1 = tmp0.yzzx * tmp0.xyzz;
                tmp0.x = dot(unity_SHBr, tmp1);
                tmp0.y = dot(unity_SHBg, tmp1);
                tmp0.z = dot(unity_SHBb, tmp1);
                o.texcoord3.xyz = unity_SHC.xyz * tmp0.www + tmp0.xyz;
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
                float4 tmp4;
                float4 tmp5;
                float4 tmp6;
                float4 tmp7;
                float4 tmp8;
                float4 tmp9;
                float4 tmp10;
                tmp0.xyz = _WorldSpaceCameraPos - inp.texcoord2.xyz;
                tmp0.w = dot(tmp0.xyz, tmp0.xyz);
                tmp0.w = rsqrt(tmp0.w);
                tmp1.xyz = tmp0.www * tmp0.xyz;
                tmp2.x = sin(-_Time.y);
                tmp3.x = cos(-_Time.y);
                tmp2.yz = inp.texcoord.xy - float2(0.5, 0.5);
                tmp4.x = -tmp2.x;
                tmp4.y = tmp3.x;
                tmp4.z = tmp2.x;
                tmp3.x = dot(tmp2.yz, tmp4.yz);
                tmp3.y = dot(tmp2.yz, tmp4.xy);
                tmp2.xy = tmp3.xy + float2(0.5, 0.5);
                tmp2.zw = tmp2.xy * float2(2.0, 2.0) + float2(-1.0, -1.0);
                tmp1.w = dot(tmp2.zw, tmp2.zw);
                tmp1.w = sqrt(tmp1.w);
                tmp3.x = min(tmp1.w, 1.0);
                tmp1.w = min(abs(tmp2.w), abs(tmp2.z));
                tmp3.z = max(abs(tmp2.w), abs(tmp2.z));
                tmp3.z = 1.0 / tmp3.z;
                tmp1.w = tmp1.w * tmp3.z;
                tmp3.z = tmp1.w * tmp1.w;
                tmp3.w = tmp3.z * 0.0208351 + -0.085133;
                tmp3.w = tmp3.z * tmp3.w + 0.180141;
                tmp3.w = tmp3.z * tmp3.w + -0.3302995;
                tmp3.z = tmp3.z * tmp3.w + 0.999866;
                tmp3.w = tmp1.w * tmp3.z;
                tmp4.x = abs(tmp2.w) < abs(tmp2.z);
                tmp3.w = tmp3.w * -2.0 + 1.570796;
                tmp3.w = uint1(tmp4.x) & uint1(tmp3.w);
                tmp1.w = tmp1.w * tmp3.z + tmp3.w;
                tmp3.z = tmp2.w < -tmp2.w;
                tmp3.z = uint1(tmp3.z) & uint1(-3);
                tmp1.w = tmp1.w + tmp3.z;
                tmp3.z = min(tmp2.w, tmp2.z);
                tmp2.z = max(tmp2.w, tmp2.z);
                tmp2.w = tmp3.z < -tmp3.z;
                tmp2.z = tmp2.z >= -tmp2.z;
                tmp2.z = uint1(tmp2.z) & uint1(tmp2.w);
                tmp1.w = tmp2.z ? -tmp1.w : tmp1.w;
                tmp1.w = tmp1.w + 3.141593;
                tmp3.y = saturate(tmp1.w * 0.1591549);
                tmp1.w = _Time.y * 0.1;
                tmp2.zw = _Time.yy * float2(-0.2, -0.2) + tmp3.xy;
                tmp4 = tex2D(_DissolveMap, tmp2.zw);
                tmp2.zw = _Time.yy * float2(0.0, 0.1) + inp.texcoord.xy;
                tmp2.xy = tmp2.xy * float2(0.25, 0.25);
                tmp5 = tex2D(_DissolveMap, tmp2.xy);
                tmp2.xy = tmp2.zw * float2(0.5, 0.5);
                tmp2 = tex2D(_DissolveMap, tmp2.xy);
                tmp2.x = tmp2.x * tmp5.x;
                tmp2.y = tmp2.x * 0.75 + tmp3.x;
                tmp2.y = tmp2.y - 0.01;
                tmp2.x = tmp2.x * 0.75 + -tmp3.x;
                tmp2.x = tmp2.x + 1.1;
                tmp2.xy = round(tmp2.xy);
                tmp2.x = tmp2.x * tmp2.y;
                tmp2.y = 1.4 - tmp3.x;
                tmp2.y = round(tmp2.y);
                tmp2.x = saturate(tmp2.y * tmp2.x);
                tmp2.yz = inp.texcoord.xy * float2(0.5, 0.5) + tmp1.ww;
                tmp1.w = tmp2.x * tmp4.x;
                tmp2.xw = tmp3.xy * float2(0.25, 0.25);
                tmp5 = tex2D(_DissolveNoise, tmp2.xw);
                tmp2.x = tmp5.x + 0.3;
                tmp1.w = tmp1.w * tmp2.x;
                tmp2 = tex2D(_DissolveNoise, tmp2.yz);
                tmp2.x = saturate(tmp2.x);
                tmp1.w = tmp1.w * tmp2.x;
                tmp2.x = inp.color.w * 2.7 + tmp3.x;
                tmp2.x = tmp2.x + tmp4.x;
                tmp2.x = saturate(tmp2.x - 1.7);
                tmp1.w = tmp1.w * tmp2.x + -_Cutoff;
                tmp1.w = tmp1.w < 0.0;
                if (tmp1.w) {
                    discard;
                }
                tmp1.w = unity_ProbeVolumeParams.x == 1.0;
                if (tmp1.w) {
                    tmp2.x = unity_ProbeVolumeParams.y == 1.0;
                    tmp2.yzw = inp.texcoord2.yyy * unity_ProbeVolumeWorldToObject._m01_m11_m21;
                    tmp2.yzw = unity_ProbeVolumeWorldToObject._m00_m10_m20 * inp.texcoord2.xxx + tmp2.yzw;
                    tmp2.yzw = unity_ProbeVolumeWorldToObject._m02_m12_m22 * inp.texcoord2.zzz + tmp2.yzw;
                    tmp2.yzw = tmp2.yzw + unity_ProbeVolumeWorldToObject._m03_m13_m23;
                    tmp2.xyz = tmp2.xxx ? tmp2.yzw : inp.texcoord2.xyz;
                    tmp2.xyz = tmp2.xyz - unity_ProbeVolumeMin;
                    tmp2.yzw = tmp2.xyz * unity_ProbeVolumeSizeInv;
                    tmp2.y = tmp2.y * 0.25 + 0.75;
                    tmp3.x = unity_ProbeVolumeParams.z * 0.5 + 0.75;
                    tmp2.x = max(tmp2.y, tmp3.x);
                    tmp2 = UNITY_SAMPLE_TEX3D_SAMPLER(unity_ProbeVolumeSH, unity_ProbeVolumeSH, tmp2.xzw);
                } else {
                    tmp2 = float4(1.0, 1.0, 1.0, 1.0);
                }
                tmp2.x = saturate(dot(tmp2, unity_OcclusionMaskSelector));
                tmp2.y = dot(-tmp1.xyz, inp.texcoord1.xyz);
                tmp2.y = tmp2.y + tmp2.y;
                tmp2.yzw = inp.texcoord1.xyz * -tmp2.yyy + -tmp1.xyz;
                tmp3.xyz = tmp2.xxx * _LightColor0.xyz;
                if (tmp1.w) {
                    tmp1.w = unity_ProbeVolumeParams.y == 1.0;
                    tmp4.xyz = inp.texcoord2.yyy * unity_ProbeVolumeWorldToObject._m01_m11_m21;
                    tmp4.xyz = unity_ProbeVolumeWorldToObject._m00_m10_m20 * inp.texcoord2.xxx + tmp4.xyz;
                    tmp4.xyz = unity_ProbeVolumeWorldToObject._m02_m12_m22 * inp.texcoord2.zzz + tmp4.xyz;
                    tmp4.xyz = tmp4.xyz + unity_ProbeVolumeWorldToObject._m03_m13_m23;
                    tmp4.xyz = tmp1.www ? tmp4.xyz : inp.texcoord2.xyz;
                    tmp4.xyz = tmp4.xyz - unity_ProbeVolumeMin;
                    tmp4.yzw = tmp4.xyz * unity_ProbeVolumeSizeInv;
                    tmp1.w = tmp4.y * 0.25;
                    tmp2.x = unity_ProbeVolumeParams.z * 0.5;
                    tmp3.w = -unity_ProbeVolumeParams.z * 0.5 + 0.25;
                    tmp1.w = max(tmp1.w, tmp2.x);
                    tmp4.x = min(tmp3.w, tmp1.w);
                    tmp5 = UNITY_SAMPLE_TEX3D_SAMPLER(unity_ProbeVolumeSH, unity_ProbeVolumeSH, tmp4.xzw);
                    tmp6.xyz = tmp4.xzw + float3(0.25, 0.0, 0.0);
                    tmp6 = UNITY_SAMPLE_TEX3D_SAMPLER(unity_ProbeVolumeSH, unity_ProbeVolumeSH, tmp6.xyz);
                    tmp4.xyz = tmp4.xzw + float3(0.5, 0.0, 0.0);
                    tmp4 = UNITY_SAMPLE_TEX3D_SAMPLER(unity_ProbeVolumeSH, unity_ProbeVolumeSH, tmp4.xyz);
                    tmp7.xyz = inp.texcoord1.xyz;
                    tmp7.w = 1.0;
                    tmp5.x = dot(tmp5, tmp7);
                    tmp5.y = dot(tmp6, tmp7);
                    tmp5.z = dot(tmp4, tmp7);
                } else {
                    tmp4.xyz = inp.texcoord1.xyz;
                    tmp4.w = 1.0;
                    tmp5.x = dot(unity_SHAr, tmp4);
                    tmp5.y = dot(unity_SHAg, tmp4);
                    tmp5.z = dot(unity_SHAb, tmp4);
                }
                tmp4.xyz = tmp5.xyz + inp.texcoord3.xyz;
                tmp4.xyz = max(tmp4.xyz, float3(0.0, 0.0, 0.0));
                tmp1.w = unity_SpecCube0_ProbePosition.w > 0.0;
                if (tmp1.w) {
                    tmp1.w = dot(tmp2.yzw, tmp2.yzw);
                    tmp1.w = rsqrt(tmp1.w);
                    tmp5.xyz = tmp1.www * tmp2.yzw;
                    tmp6.xyz = unity_SpecCube0_BoxMax.xyz - inp.texcoord2.xyz;
                    tmp6.xyz = tmp6.xyz / tmp5.xyz;
                    tmp7.xyz = unity_SpecCube0_BoxMin.xyz - inp.texcoord2.xyz;
                    tmp7.xyz = tmp7.xyz / tmp5.xyz;
                    tmp8.xyz = tmp5.xyz > float3(0.0, 0.0, 0.0);
                    tmp6.xyz = tmp8.xyz ? tmp6.xyz : tmp7.xyz;
                    tmp1.w = min(tmp6.y, tmp6.x);
                    tmp1.w = min(tmp6.z, tmp1.w);
                    tmp6.xyz = inp.texcoord2.xyz - unity_SpecCube0_ProbePosition.xyz;
                    tmp5.xyz = tmp5.xyz * tmp1.www + tmp6.xyz;
                } else {
                    tmp5.xyz = tmp2.yzw;
                }
                tmp5 = UNITY_SAMPLE_TEXCUBE_SAMPLER(unity_SpecCube0, unity_SpecCube0, float4(tmp5.xyz, 6.0));
                tmp1.w = tmp5.w - 1.0;
                tmp1.w = unity_SpecCube0_HDR.w * tmp1.w + 1.0;
                tmp1.w = log(tmp1.w);
                tmp1.w = tmp1.w * unity_SpecCube0_HDR.y;
                tmp1.w = pow(2.0, tmp1.w);
                tmp1.w = tmp1.w * unity_SpecCube0_HDR.x;
                tmp6.xyz = tmp5.xyz * tmp1.www;
                tmp2.x = unity_SpecCube0_BoxMin.w < 0.99999;
                if (tmp2.x) {
                    tmp2.x = unity_SpecCube1_ProbePosition.w > 0.0;
                    if (tmp2.x) {
                        tmp2.x = dot(tmp2.yzw, tmp2.yzw);
                        tmp2.x = rsqrt(tmp2.x);
                        tmp7.xyz = tmp2.xxx * tmp2.yzw;
                        tmp8.xyz = unity_SpecCube1_BoxMax.xyz - inp.texcoord2.xyz;
                        tmp8.xyz = tmp8.xyz / tmp7.xyz;
                        tmp9.xyz = unity_SpecCube1_BoxMin.xyz - inp.texcoord2.xyz;
                        tmp9.xyz = tmp9.xyz / tmp7.xyz;
                        tmp10.xyz = tmp7.xyz > float3(0.0, 0.0, 0.0);
                        tmp8.xyz = tmp10.xyz ? tmp8.xyz : tmp9.xyz;
                        tmp2.x = min(tmp8.y, tmp8.x);
                        tmp2.x = min(tmp8.z, tmp2.x);
                        tmp8.xyz = inp.texcoord2.xyz - unity_SpecCube1_ProbePosition.xyz;
                        tmp2.yzw = tmp7.xyz * tmp2.xxx + tmp8.xyz;
                    }
                    tmp2 = UNITY_SAMPLE_TEXCUBE_SAMPLER(unity_SpecCube0, unity_SpecCube0, float4(tmp2.yzw, 6.0));
                    tmp2.w = tmp2.w - 1.0;
                    tmp2.w = unity_SpecCube1_HDR.w * tmp2.w + 1.0;
                    tmp2.w = log(tmp2.w);
                    tmp2.w = tmp2.w * unity_SpecCube1_HDR.y;
                    tmp2.w = pow(2.0, tmp2.w);
                    tmp2.w = tmp2.w * unity_SpecCube1_HDR.x;
                    tmp2.xyz = tmp2.xyz * tmp2.www;
                    tmp5.xyz = tmp1.www * tmp5.xyz + -tmp2.xyz;
                    tmp6.xyz = unity_SpecCube0_BoxMin.www * tmp5.xyz + tmp2.xyz;
                }
                tmp1.w = dot(inp.texcoord1.xyz, inp.texcoord1.xyz);
                tmp1.w = rsqrt(tmp1.w);
                tmp2.xyz = tmp1.www * inp.texcoord1.xyz;
                tmp5.xyz = _Color.xyz * float3(0.96, 0.96, 0.96);
                tmp0.xyz = tmp0.xyz * tmp0.www + _WorldSpaceLightPos0.xyz;
                tmp0.w = dot(tmp0.xyz, tmp0.xyz);
                tmp0.w = max(tmp0.w, 0.001);
                tmp0.w = rsqrt(tmp0.w);
                tmp0.xyz = tmp0.www * tmp0.xyz;
                tmp0.w = dot(tmp2.xyz, tmp1.xyz);
                tmp1.x = saturate(dot(tmp2.xyz, _WorldSpaceLightPos0.xyz));
                tmp0.x = saturate(dot(_WorldSpaceLightPos0.xyz, tmp0.xyz));
                tmp0.y = dot(tmp0.xx, tmp0.xx);
                tmp0.y = tmp0.y - 0.5;
                tmp0.z = 1.0 - tmp1.x;
                tmp1.y = tmp0.z * tmp0.z;
                tmp1.y = tmp1.y * tmp1.y;
                tmp0.z = tmp0.z * tmp1.y;
                tmp0.z = tmp0.y * tmp0.z + 1.0;
                tmp1.y = 1.0 - abs(tmp0.w);
                tmp1.z = tmp1.y * tmp1.y;
                tmp1.z = tmp1.z * tmp1.z;
                tmp1.y = tmp1.y * tmp1.z;
                tmp0.y = tmp0.y * tmp1.y + 1.0;
                tmp0.y = tmp0.y * tmp0.z;
                tmp0.z = abs(tmp0.w) + tmp1.x;
                tmp0.z = tmp0.z + 0.00001;
                tmp0.z = 0.5 / tmp0.z;
                tmp0.z = tmp0.z * 0.9999999;
                tmp0.yz = tmp1.xx * tmp0.yz;
                tmp1.xzw = tmp3.xyz * tmp0.yyy + tmp4.xyz;
                tmp0.yzw = tmp3.xyz * tmp0.zzz;
                tmp0.x = 1.0 - tmp0.x;
                tmp2.x = tmp0.x * tmp0.x;
                tmp2.x = tmp2.x * tmp2.x;
                tmp0.x = tmp0.x * tmp2.x;
                tmp0.x = tmp0.x * 0.96 + 0.04;
                tmp0.xyz = tmp0.xxx * tmp0.yzw;
                tmp0.xyz = tmp5.xyz * tmp1.xzw + tmp0.xyz;
                tmp1.xzw = tmp6.xyz * float3(0.5, 0.5, 0.5);
                tmp0.w = tmp1.y * 0.00000002 + 0.04;
                o.sv_target.xyz = tmp1.xzw * tmp0.www + tmp0.xyz;
                o.sv_target.w = 1.0;
                return o;
            }
            
            ENDCG
        }
        Pass {
            Name "FORWARD"
            Blend One One
            ZWrite Off
            Tags {
                "LIGHTMODE"="FORWARDADD"
                "QUEUE"="AlphaTest+0"
                "RenderType"="TransparentCutout"
            }
            CGPROGRAM
            #pragma vertex vert
            #pragma fragment frag
            #pragma target 3.0
            #include "UnityCG.cginc"
            #include "Lighting.cginc"
            float4 _texcoord_ST;
            float4x4 unity_WorldToLight;
            float4 _Color;
            float _Cutoff;
            sampler2D _DissolveMap;
            sampler2D _DissolveNoise;
            sampler2D _LightTexture0;
            struct appdata
            {
                float4 vertex : POSITION;
                float4 tangent : TANGENT;
                float3 normal : NORMAL;
                float4 texcoord : TEXCOORD;
                float4 texcoord1 : TEXCOORD1;
                float4 texcoord2 : TEXCOORD2;
                float4 texcoord3 : TEXCOORD3;
                float4 color : COLOR;
            };
            struct v2f
            {
                float4 position : SV_POSITION;
                float2 texcoord : TEXCOORD;
                float3 texcoord1 : TEXCOORD1;
                float3 texcoord2 : TEXCOORD2;
                float4 color : COLOR;
                float3 texcoord3 : TEXCOORD3;
            };
            
            v2f vert(appdata v)
            {
                v2f o;
                float4 tmp0;
                float4 tmp1;
                float4 tmp2;
                tmp0 = v.vertex.yyyy * unity_ObjectToWorld._m01_m11_m21_m31;
                tmp0 = unity_ObjectToWorld._m00_m10_m20_m30 * v.vertex.xxxx + tmp0;
                tmp0 = unity_ObjectToWorld._m02_m12_m22_m32 * v.vertex.zzzz + tmp0;
                tmp1 = tmp0 + unity_ObjectToWorld._m03_m13_m23_m33;
                tmp2 = tmp1.yyyy * unity_MatrixVP._m01_m11_m21_m31;
                tmp2 = unity_MatrixVP._m00_m10_m20_m30 * tmp1.xxxx + tmp2;
                tmp2 = unity_MatrixVP._m02_m12_m22_m32 * tmp1.zzzz + tmp2;
                o.position = unity_MatrixVP._m03_m13_m23_m33 * tmp1.wwww + tmp2;
                o.texcoord.xy = v.texcoord.xy * _texcoord_ST.xy + _texcoord_ST.zw;
                tmp1.x = dot(v.normal.xyz, unity_WorldToObject._m00_m10_m20);
                tmp1.y = dot(v.normal.xyz, unity_WorldToObject._m01_m11_m21);
                tmp1.z = dot(v.normal.xyz, unity_WorldToObject._m02_m12_m22);
                tmp1.w = dot(tmp1.xyz, tmp1.xyz);
                tmp1.w = rsqrt(tmp1.w);
                o.texcoord1.xyz = tmp1.www * tmp1.xyz;
                o.texcoord2.xyz = unity_ObjectToWorld._m03_m13_m23 * v.vertex.www + tmp0.xyz;
                tmp0 = unity_ObjectToWorld._m03_m13_m23_m33 * v.vertex.wwww + tmp0;
                o.color = v.color;
                tmp1.xyz = tmp0.yyy * unity_WorldToLight._m01_m11_m21;
                tmp1.xyz = unity_WorldToLight._m00_m10_m20 * tmp0.xxx + tmp1.xyz;
                tmp0.xyz = unity_WorldToLight._m02_m12_m22 * tmp0.zzz + tmp1.xyz;
                o.texcoord3.xyz = unity_WorldToLight._m03_m13_m23 * tmp0.www + tmp0.xyz;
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
                float4 tmp4;
                float4 tmp5;
                float4 tmp6;
                tmp0.xyz = _WorldSpaceLightPos0.xyz - inp.texcoord2.xyz;
                tmp0.w = dot(tmp0.xyz, tmp0.xyz);
                tmp0.w = rsqrt(tmp0.w);
                tmp1.xyz = tmp0.www * tmp0.xyz;
                tmp2.xyz = _WorldSpaceCameraPos - inp.texcoord2.xyz;
                tmp1.w = dot(tmp2.xyz, tmp2.xyz);
                tmp1.w = rsqrt(tmp1.w);
                tmp2.xyz = tmp1.www * tmp2.xyz;
                tmp3.x = sin(-_Time.y);
                tmp4.x = cos(-_Time.y);
                tmp3.yz = inp.texcoord.xy - float2(0.5, 0.5);
                tmp5.x = -tmp3.x;
                tmp5.y = tmp4.x;
                tmp5.z = tmp3.x;
                tmp4.x = dot(tmp3.yz, tmp5.yz);
                tmp4.y = dot(tmp3.yz, tmp5.xy);
                tmp3.xy = tmp4.xy + float2(0.5, 0.5);
                tmp3.zw = tmp3.xy * float2(2.0, 2.0) + float2(-1.0, -1.0);
                tmp1.w = dot(tmp3.zw, tmp3.zw);
                tmp1.w = sqrt(tmp1.w);
                tmp4.x = min(tmp1.w, 1.0);
                tmp1.w = min(abs(tmp3.w), abs(tmp3.z));
                tmp2.w = max(abs(tmp3.w), abs(tmp3.z));
                tmp2.w = 1.0 / tmp2.w;
                tmp1.w = tmp1.w * tmp2.w;
                tmp2.w = tmp1.w * tmp1.w;
                tmp4.z = tmp2.w * 0.0208351 + -0.085133;
                tmp4.z = tmp2.w * tmp4.z + 0.180141;
                tmp4.z = tmp2.w * tmp4.z + -0.3302995;
                tmp2.w = tmp2.w * tmp4.z + 0.999866;
                tmp4.z = tmp1.w * tmp2.w;
                tmp4.w = abs(tmp3.w) < abs(tmp3.z);
                tmp4.z = tmp4.z * -2.0 + 1.570796;
                tmp4.z = uint1(tmp4.w) & uint1(tmp4.z);
                tmp1.w = tmp1.w * tmp2.w + tmp4.z;
                tmp2.w = tmp3.w < -tmp3.w;
                tmp2.w = uint1(tmp2.w) & uint1(-3);
                tmp1.w = tmp1.w + tmp2.w;
                tmp2.w = min(tmp3.w, tmp3.z);
                tmp3.z = max(tmp3.w, tmp3.z);
                tmp2.w = tmp2.w < -tmp2.w;
                tmp3.z = tmp3.z >= -tmp3.z;
                tmp2.w = uint1(tmp2.w) & uint1(tmp3.z);
                tmp1.w = tmp2.w ? -tmp1.w : tmp1.w;
                tmp1.w = tmp1.w + 3.141593;
                tmp4.y = saturate(tmp1.w * 0.1591549);
                tmp1.w = _Time.y * 0.1;
                tmp3.zw = _Time.yy * float2(-0.2, -0.2) + tmp4.xy;
                tmp5 = tex2D(_DissolveMap, tmp3.zw);
                tmp3.zw = _Time.yy * float2(0.0, 0.1) + inp.texcoord.xy;
                tmp3.xy = tmp3.xy * float2(0.25, 0.25);
                tmp6 = tex2D(_DissolveMap, tmp3.xy);
                tmp3.xy = tmp3.zw * float2(0.5, 0.5);
                tmp3 = tex2D(_DissolveMap, tmp3.xy);
                tmp2.w = tmp3.x * tmp6.x;
                tmp3.x = tmp2.w * 0.75 + tmp4.x;
                tmp3.x = tmp3.x - 0.01;
                tmp3.x = round(tmp3.x);
                tmp2.w = tmp2.w * 0.75 + -tmp4.x;
                tmp2.w = tmp2.w + 1.1;
                tmp2.w = round(tmp2.w);
                tmp2.w = tmp2.w * tmp3.x;
                tmp3.x = 1.4 - tmp4.x;
                tmp3.x = round(tmp3.x);
                tmp2.w = saturate(tmp2.w * tmp3.x);
                tmp3.xy = inp.texcoord.xy * float2(0.5, 0.5) + tmp1.ww;
                tmp1.w = tmp2.w * tmp5.x;
                tmp3.zw = tmp4.xy * float2(0.25, 0.25);
                tmp6 = tex2D(_DissolveNoise, tmp3.zw);
                tmp2.w = tmp6.x + 0.3;
                tmp1.w = tmp1.w * tmp2.w;
                tmp3 = tex2D(_DissolveNoise, tmp3.xy);
                tmp3.x = saturate(tmp3.x);
                tmp1.w = tmp1.w * tmp3.x;
                tmp2.w = inp.color.w * 2.7 + tmp4.x;
                tmp2.w = tmp2.w + tmp5.x;
                tmp2.w = saturate(tmp2.w - 1.7);
                tmp1.w = tmp1.w * tmp2.w + -_Cutoff;
                tmp1.w = tmp1.w < 0.0;
                if (tmp1.w) {
                    discard;
                }
                tmp3.xyz = inp.texcoord2.yyy * unity_WorldToLight._m01_m11_m21;
                tmp3.xyz = unity_WorldToLight._m00_m10_m20 * inp.texcoord2.xxx + tmp3.xyz;
                tmp3.xyz = unity_WorldToLight._m02_m12_m22 * inp.texcoord2.zzz + tmp3.xyz;
                tmp3.xyz = tmp3.xyz + unity_WorldToLight._m03_m13_m23;
                tmp1.w = unity_ProbeVolumeParams.x == 1.0;
                if (tmp1.w) {
                    tmp1.w = unity_ProbeVolumeParams.y == 1.0;
                    tmp4.xyz = inp.texcoord2.yyy * unity_ProbeVolumeWorldToObject._m01_m11_m21;
                    tmp4.xyz = unity_ProbeVolumeWorldToObject._m00_m10_m20 * inp.texcoord2.xxx + tmp4.xyz;
                    tmp4.xyz = unity_ProbeVolumeWorldToObject._m02_m12_m22 * inp.texcoord2.zzz + tmp4.xyz;
                    tmp4.xyz = tmp4.xyz + unity_ProbeVolumeWorldToObject._m03_m13_m23;
                    tmp4.xyz = tmp1.www ? tmp4.xyz : inp.texcoord2.xyz;
                    tmp4.xyz = tmp4.xyz - unity_ProbeVolumeMin;
                    tmp4.yzw = tmp4.xyz * unity_ProbeVolumeSizeInv;
                    tmp1.w = tmp4.y * 0.25 + 0.75;
                    tmp2.w = unity_ProbeVolumeParams.z * 0.5 + 0.75;
                    tmp4.x = max(tmp1.w, tmp2.w);
                    tmp4 = UNITY_SAMPLE_TEX3D_SAMPLER(unity_ProbeVolumeSH, unity_ProbeVolumeSH, tmp4.xzw);
                } else {
                    tmp4 = float4(1.0, 1.0, 1.0, 1.0);
                }
                tmp1.w = saturate(dot(tmp4, unity_OcclusionMaskSelector));
                tmp2.w = dot(tmp3.xyz, tmp3.xyz);
                tmp3 = tex2D(_LightTexture0, tmp2.ww);
                tmp1.w = tmp1.w * tmp3.x;
                tmp3.xyz = tmp1.www * _LightColor0.xyz;
                tmp1.w = dot(inp.texcoord1.xyz, inp.texcoord1.xyz);
                tmp1.w = rsqrt(tmp1.w);
                tmp4.xyz = tmp1.www * inp.texcoord1.xyz;
                tmp5.xyz = _Color.xyz * float3(0.96, 0.96, 0.96);
                tmp0.xyz = tmp0.xyz * tmp0.www + tmp2.xyz;
                tmp0.w = dot(tmp0.xyz, tmp0.xyz);
                tmp0.w = max(tmp0.w, 0.001);
                tmp0.w = rsqrt(tmp0.w);
                tmp0.xyz = tmp0.www * tmp0.xyz;
                tmp0.w = dot(tmp4.xyz, tmp2.xyz);
                tmp1.w = saturate(dot(tmp4.xyz, tmp1.xyz));
                tmp0.x = saturate(dot(tmp1.xyz, tmp0.xyz));
                tmp0.y = dot(tmp0.xx, tmp0.xx);
                tmp0.y = tmp0.y - 0.5;
                tmp0.z = 1.0 - tmp1.w;
                tmp1.x = tmp0.z * tmp0.z;
                tmp1.x = tmp1.x * tmp1.x;
                tmp0.z = tmp0.z * tmp1.x;
                tmp0.z = tmp0.y * tmp0.z + 1.0;
                tmp1.x = 1.0 - abs(tmp0.w);
                tmp1.y = tmp1.x * tmp1.x;
                tmp1.y = tmp1.y * tmp1.y;
                tmp1.x = tmp1.x * tmp1.y;
                tmp0.y = tmp0.y * tmp1.x + 1.0;
                tmp0.y = tmp0.y * tmp0.z;
                tmp0.z = abs(tmp0.w) + tmp1.w;
                tmp0.z = tmp0.z + 0.00001;
                tmp0.z = 0.5 / tmp0.z;
                tmp0.z = tmp0.z * 0.9999999;
                tmp0.yz = tmp1.ww * tmp0.yz;
                tmp1.xyz = tmp0.yyy * tmp3.xyz;
                tmp0.yzw = tmp3.xyz * tmp0.zzz;
                tmp0.x = 1.0 - tmp0.x;
                tmp1.w = tmp0.x * tmp0.x;
                tmp1.w = tmp1.w * tmp1.w;
                tmp0.x = tmp0.x * tmp1.w;
                tmp0.x = tmp0.x * 0.96 + 0.04;
                tmp0.xyz = tmp0.xxx * tmp0.yzw;
                o.sv_target.xyz = tmp5.xyz * tmp1.xyz + tmp0.xyz;
                o.sv_target.w = 1.0;
                return o;
            }
            
            ENDCG
        }
        Pass {
            Name "DEFERRED"
            Tags {
                "LIGHTMODE"="DEFERRED"
                "QUEUE"="AlphaTest+0"
                "RenderType"="TransparentCutout"
            }
            CGPROGRAM
            #pragma vertex vert
            #pragma fragment frag
            #pragma target 3.0
            #include "UnityCG.cginc"
            float4 _texcoord_ST;
            float4 _Color;
            float _Cutoff;
            sampler2D _DissolveMap;
            sampler2D _DissolveNoise;
            struct appdata
            {
                float4 vertex : POSITION;
                float4 tangent : TANGENT;
                float3 normal : NORMAL;
                float4 texcoord : TEXCOORD;
                float4 texcoord1 : TEXCOORD1;
                float4 texcoord2 : TEXCOORD2;
                float4 texcoord3 : TEXCOORD3;
                float4 color : COLOR;
            };
            struct v2f
            {
                float4 position : SV_POSITION;
                float2 texcoord : TEXCOORD;
                float3 texcoord1 : TEXCOORD1;
                float3 texcoord2 : TEXCOORD2;
                float4 color : COLOR;
                float4 texcoord4 : TEXCOORD4;
                float3 texcoord5 : TEXCOORD5;
            };
            
            v2f vert(appdata v)
            {
                v2f o;
                float4 tmp0;
                float4 tmp1;
                tmp0 = v.vertex.yyyy * unity_ObjectToWorld._m01_m11_m21_m31;
                tmp0 = unity_ObjectToWorld._m00_m10_m20_m30 * v.vertex.xxxx + tmp0;
                tmp0 = unity_ObjectToWorld._m02_m12_m22_m32 * v.vertex.zzzz + tmp0;
                tmp1 = tmp0 + unity_ObjectToWorld._m03_m13_m23_m33;
                o.texcoord2.xyz = unity_ObjectToWorld._m03_m13_m23 * v.vertex.www + tmp0.xyz;
                tmp0 = tmp1.yyyy * unity_MatrixVP._m01_m11_m21_m31;
                tmp0 = unity_MatrixVP._m00_m10_m20_m30 * tmp1.xxxx + tmp0;
                tmp0 = unity_MatrixVP._m02_m12_m22_m32 * tmp1.zzzz + tmp0;
                o.position = unity_MatrixVP._m03_m13_m23_m33 * tmp1.wwww + tmp0;
                o.texcoord.xy = v.texcoord.xy * _texcoord_ST.xy + _texcoord_ST.zw;
                tmp0.x = dot(v.normal.xyz, unity_WorldToObject._m00_m10_m20);
                tmp0.y = dot(v.normal.xyz, unity_WorldToObject._m01_m11_m21);
                tmp0.z = dot(v.normal.xyz, unity_WorldToObject._m02_m12_m22);
                tmp0.w = dot(tmp0.xyz, tmp0.xyz);
                tmp0.w = rsqrt(tmp0.w);
                tmp0.xyz = tmp0.www * tmp0.xyz;
                o.texcoord1.xyz = tmp0.xyz;
                o.color = v.color;
                o.texcoord4 = float4(0.0, 0.0, 0.0, 0.0);
                tmp0.w = tmp0.y * tmp0.y;
                tmp0.w = tmp0.x * tmp0.x + -tmp0.w;
                tmp1 = tmp0.yzzx * tmp0.xyzz;
                tmp0.x = dot(unity_SHBr, tmp1);
                tmp0.y = dot(unity_SHBg, tmp1);
                tmp0.z = dot(unity_SHBb, tmp1);
                o.texcoord5.xyz = unity_SHC.xyz * tmp0.www + tmp0.xyz;
                return o;
            }
            
            struct fout
            {
                float4 sv_target : SV_Target;
                float4 sv_target1 : SV_Target1;
                float4 sv_target2 : SV_Target2;
                float4 sv_target3 : SV_Target3;
            };
            
            fout frag(v2f inp)
            {
                fout o;
                float4 tmp0;
                float4 tmp1;
                float4 tmp2;
                float4 tmp3;
                float4 tmp4;
                tmp0.x = sin(-_Time.y);
                tmp1.x = cos(-_Time.y);
                tmp0.yz = inp.texcoord.xy - float2(0.5, 0.5);
                tmp2.x = -tmp0.x;
                tmp2.y = tmp1.x;
                tmp2.z = tmp0.x;
                tmp1.x = dot(tmp0.yz, tmp2.yz);
                tmp1.y = dot(tmp0.yz, tmp2.xy);
                tmp0.xy = tmp1.xy + float2(0.5, 0.5);
                tmp0.zw = tmp0.xy * float2(2.0, 2.0) + float2(-1.0, -1.0);
                tmp1.x = dot(tmp0.zw, tmp0.zw);
                tmp1.x = sqrt(tmp1.x);
                tmp1.x = min(tmp1.x, 1.0);
                tmp1.z = min(abs(tmp0.w), abs(tmp0.z));
                tmp1.w = max(abs(tmp0.w), abs(tmp0.z));
                tmp1.w = 1.0 / tmp1.w;
                tmp1.z = tmp1.w * tmp1.z;
                tmp1.w = tmp1.z * tmp1.z;
                tmp2.x = tmp1.w * 0.0208351 + -0.085133;
                tmp2.x = tmp1.w * tmp2.x + 0.180141;
                tmp2.x = tmp1.w * tmp2.x + -0.3302995;
                tmp1.w = tmp1.w * tmp2.x + 0.999866;
                tmp2.x = tmp1.w * tmp1.z;
                tmp2.y = abs(tmp0.w) < abs(tmp0.z);
                tmp2.x = tmp2.x * -2.0 + 1.570796;
                tmp2.x = uint1(tmp2.y) & uint1(tmp2.x);
                tmp1.z = tmp1.z * tmp1.w + tmp2.x;
                tmp1.w = tmp0.w < -tmp0.w;
                tmp1.w = uint1(tmp1.w) & uint1(-3);
                tmp1.z = tmp1.w + tmp1.z;
                tmp1.w = min(tmp0.w, tmp0.z);
                tmp0.z = max(tmp0.w, tmp0.z);
                tmp0.w = tmp1.w < -tmp1.w;
                tmp0.z = tmp0.z >= -tmp0.z;
                tmp0.z = uint1(tmp0.z) & uint1(tmp0.w);
                tmp0.z = tmp0.z ? -tmp1.z : tmp1.z;
                tmp0.z = tmp0.z + 3.141593;
                tmp1.y = saturate(tmp0.z * 0.1591549);
                tmp0.z = _Time.y * 0.1;
                tmp1.zw = _Time.yy * float2(-0.2, -0.2) + tmp1.xy;
                tmp2 = tex2D(_DissolveMap, tmp1.zw);
                tmp1.zw = _Time.yy * float2(0.0, 0.1) + inp.texcoord.xy;
                tmp0.xy = tmp0.xy * float2(0.25, 0.25);
                tmp3 = tex2D(_DissolveMap, tmp0.xy);
                tmp0.xy = tmp1.zw * float2(0.5, 0.5);
                tmp4 = tex2D(_DissolveMap, tmp0.xy);
                tmp0.x = tmp3.x * tmp4.x;
                tmp0.y = tmp0.x * 0.75 + tmp1.x;
                tmp0.y = tmp0.y - 0.01;
                tmp0.x = tmp0.x * 0.75 + -tmp1.x;
                tmp0.x = tmp0.x + 1.1;
                tmp0.xy = round(tmp0.xy);
                tmp0.x = tmp0.x * tmp0.y;
                tmp0.y = 1.4 - tmp1.x;
                tmp0.y = round(tmp0.y);
                tmp0.x = saturate(tmp0.y * tmp0.x);
                tmp0.yz = inp.texcoord.xy * float2(0.5, 0.5) + tmp0.zz;
                tmp0.x = tmp0.x * tmp2.x;
                tmp1.yz = tmp1.xy * float2(0.25, 0.25);
                tmp3 = tex2D(_DissolveNoise, tmp1.yz);
                tmp0.w = tmp3.x + 0.3;
                tmp0.x = tmp0.w * tmp0.x;
                tmp3 = tex2D(_DissolveNoise, tmp0.yz);
                tmp3.x = saturate(tmp3.x);
                tmp0.x = tmp0.x * tmp3.x;
                tmp0.y = inp.color.w * 2.7 + tmp1.x;
                tmp0.y = tmp0.y + tmp2.x;
                tmp0.y = saturate(tmp0.y - 1.7);
                tmp0.x = tmp0.x * tmp0.y + -_Cutoff;
                tmp0.x = tmp0.x < 0.0;
                if (tmp0.x) {
                    discard;
                }
                tmp0.x = unity_ProbeVolumeParams.x == 1.0;
                if (tmp0.x) {
                    tmp0.x = unity_ProbeVolumeParams.y == 1.0;
                    tmp0.yzw = inp.texcoord2.yyy * unity_ProbeVolumeWorldToObject._m01_m11_m21;
                    tmp0.yzw = unity_ProbeVolumeWorldToObject._m00_m10_m20 * inp.texcoord2.xxx + tmp0.yzw;
                    tmp0.yzw = unity_ProbeVolumeWorldToObject._m02_m12_m22 * inp.texcoord2.zzz + tmp0.yzw;
                    tmp0.yzw = tmp0.yzw + unity_ProbeVolumeWorldToObject._m03_m13_m23;
                    tmp0.xyz = tmp0.xxx ? tmp0.yzw : inp.texcoord2.xyz;
                    tmp0.xyz = tmp0.xyz - unity_ProbeVolumeMin;
                    tmp0.yzw = tmp0.xyz * unity_ProbeVolumeSizeInv;
                    tmp0.y = tmp0.y * 0.25;
                    tmp1.x = unity_ProbeVolumeParams.z * 0.5;
                    tmp1.y = -unity_ProbeVolumeParams.z * 0.5 + 0.25;
                    tmp0.y = max(tmp0.y, tmp1.x);
                    tmp0.x = min(tmp1.y, tmp0.y);
                    tmp1 = UNITY_SAMPLE_TEX3D_SAMPLER(unity_ProbeVolumeSH, unity_ProbeVolumeSH, tmp0.xzw);
                    tmp2.xyz = tmp0.xzw + float3(0.25, 0.0, 0.0);
                    tmp2 = UNITY_SAMPLE_TEX3D_SAMPLER(unity_ProbeVolumeSH, unity_ProbeVolumeSH, tmp2.xyz);
                    tmp0.xyz = tmp0.xzw + float3(0.5, 0.0, 0.0);
                    tmp0 = UNITY_SAMPLE_TEX3D_SAMPLER(unity_ProbeVolumeSH, unity_ProbeVolumeSH, tmp0.xyz);
                    tmp3.xyz = inp.texcoord1.xyz;
                    tmp3.w = 1.0;
                    tmp1.x = dot(tmp1, tmp3);
                    tmp1.y = dot(tmp2, tmp3);
                    tmp1.z = dot(tmp0, tmp3);
                } else {
                    tmp0.xyz = inp.texcoord1.xyz;
                    tmp0.w = 1.0;
                    tmp1.x = dot(unity_SHAr, tmp0);
                    tmp1.y = dot(unity_SHAg, tmp0);
                    tmp1.z = dot(unity_SHAb, tmp0);
                }
                tmp0.xyz = tmp1.xyz + inp.texcoord5.xyz;
                tmp0.xyz = max(tmp0.xyz, float3(0.0, 0.0, 0.0));
                tmp1.xyz = _Color.xyz * float3(0.96, 0.96, 0.96);
                tmp0.xyz = tmp0.xyz * tmp1.xyz;
                o.sv_target3.xyz = pow(2.0, -tmp0.xyz);
                o.sv_target.xyz = _Color.xyz * float3(0.96, 0.96, 0.96);
                o.sv_target.w = 1.0;
                o.sv_target1 = float4(0.04, 0.04, 0.04, 0.0);
                o.sv_target2.xyz = inp.texcoord1.xyz * float3(0.5, 0.5, 0.5) + float3(0.5, 0.5, 0.5);
                o.sv_target2.w = 1.0;
                o.sv_target3.w = 1.0;
                return o;
            }
            
            ENDCG
        }
    }
}


