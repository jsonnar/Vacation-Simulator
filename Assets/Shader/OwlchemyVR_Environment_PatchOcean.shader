Shader "OwlchemyVR/Environment/PatchOcean" {
    Properties {
        _MainTex ("Texture", 2D) = "white" {}
        _SDFTex ("SDF Texture", 2D) = "white" {}
        _FoamTexture ("Firm Texture", 2D) = "white" {}
        _Color ("Color", Color) = (0.5, 0.5, 0.5, 1)
        _LightEdge ("Light Edge", Range(0, 1)) = 0.1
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
            Cull Off
            Tags {
                "QUEUE"="Transparent"
                "RenderType"="Transparent"
            }
            CGPROGRAM
            #pragma vertex vert
            #pragma fragment frag
            #pragma target 3.0
            #include "UnityCG.cginc"
            float4 _WaterParams;
            float _UnderwaterWallDistance;
            float2 _MSOceanWallOffset;
            float4x4 _WorldToMapspace;
            float4 _MainTex_ST;
            float4 _Color;
            float4 _FoamColor;
            float4 _FoamParams;
            float4 _CrestsParams;
            sampler2D _MainTex;
            sampler2D _CameraDepthTexture;
            sampler2D _FoamTexture;
            struct appdata
            {
                float4 vertex : POSITION;
                float2 texcoord : TEXCOORD;
            };
            struct v2f
            {
                float4 position : SV_POSITION;
                float4 texcoord : TEXCOORD;
                float4 texcoord1 : TEXCOORD1;
                float4 texcoord2 : TEXCOORD2;
                float4 texcoord3 : TEXCOORD3;
            };
            
            v2f vert(appdata v)
            {
                v2f o;
                float4 tmp0;
                float4 tmp1;
                float4 tmp2;
                float4 tmp3;
                tmp0.x = _Time.x * 36.5;
                tmp1 = v.vertex.xxxx * unity_ObjectToWorld._m00_m10_m20_m30;
                tmp2 = unity_ObjectToWorld._m01_m11_m21_m31 * v.vertex.yyyy + tmp1;
                tmp2 = unity_ObjectToWorld._m02_m12_m22_m32 * v.vertex.zzzz + tmp2;
                tmp2 = unity_ObjectToWorld._m03_m13_m23_m33 * v.vertex.wwww + tmp2;
                tmp0.yz = tmp2.yy * _WorldToMapspace._m01_m21;
                tmp0.yz = _WorldToMapspace._m00_m20 * tmp2.xx + tmp0.yz;
                tmp0.yz = _WorldToMapspace._m02_m22 * tmp2.zz + tmp0.yz;
                tmp3.xy = _WorldToMapspace._m03_m23 * tmp2.ww + tmp0.yz;
                o.texcoord3 = tmp2;
                tmp0.xy = tmp3.xy * _WaterParams.zz + tmp0.xx;
                tmp0.y = cos(tmp0.y);
                tmp0.x = sin(tmp0.x);
                tmp0.y = tmp0.y - tmp0.x;
                tmp0.x = tmp0.y * 0.5 + tmp0.x;
                tmp0.x = tmp0.x * 0.5 + 0.5;
                tmp0.x = tmp0.x * _WaterParams.y;
                tmp0.x = tmp0.x * 0.5 + v.vertex.y;
                tmp0.yz = tmp3.xy + _MSOceanWallOffset;
                tmp0.yz = tmp0.yz + tmp0.yz;
                tmp0.y = dot(tmp0.yz, tmp0.yz);
                tmp3.z = sqrt(tmp0.y);
                tmp0.y = tmp3.z >= _UnderwaterWallDistance;
                o.texcoord.xyz = tmp3.xyz;
                tmp0.x = tmp0.y ? -10.0 : tmp0.x;
                tmp0 = unity_ObjectToWorld._m01_m11_m21_m31 * tmp0.xxxx + tmp1;
                tmp0 = unity_ObjectToWorld._m02_m12_m22_m32 * v.vertex.zzzz + tmp0;
                tmp0 = tmp0 + unity_ObjectToWorld._m03_m13_m23_m33;
                float3 dispWorld = tmp0.xyz; // displaced surface position (for the per-eye depth reconstruction)
                tmp1 = tmp0.yyyy * unity_MatrixVP._m01_m11_m21_m31;
                tmp1 = unity_MatrixVP._m00_m10_m20_m30 * tmp0.xxxx + tmp1;
                tmp1 = unity_MatrixVP._m02_m12_m22_m32 * tmp0.zzzz + tmp1;
                tmp0 = unity_MatrixVP._m03_m13_m23_m33 * tmp0.wwww + tmp1;
                o.position = tmp0;
                tmp1.x = unity_ObjectToWorld._m11 * unity_MatrixV._m21;
                tmp1.x = unity_MatrixV._m20 * unity_ObjectToWorld._m01 + tmp1.x;
                tmp1.x = unity_MatrixV._m22 * unity_ObjectToWorld._m21 + tmp1.x;
                tmp1.x = unity_MatrixV._m23 * unity_ObjectToWorld._m31 + tmp1.x;
                tmp1.x = tmp1.x * v.vertex.y;
                tmp1.y = unity_ObjectToWorld._m10 * unity_MatrixV._m21;
                tmp1.y = unity_MatrixV._m20 * unity_ObjectToWorld._m00 + tmp1.y;
                tmp1.y = unity_MatrixV._m22 * unity_ObjectToWorld._m20 + tmp1.y;
                tmp1.y = unity_MatrixV._m23 * unity_ObjectToWorld._m30 + tmp1.y;
                tmp1.x = tmp1.y * v.vertex.x + tmp1.x;
                tmp1.y = unity_ObjectToWorld._m12 * unity_MatrixV._m21;
                tmp1.y = unity_MatrixV._m20 * unity_ObjectToWorld._m02 + tmp1.y;
                tmp1.y = unity_MatrixV._m22 * unity_ObjectToWorld._m22 + tmp1.y;
                tmp1.y = unity_MatrixV._m23 * unity_ObjectToWorld._m32 + tmp1.y;
                tmp1.x = tmp1.y * v.vertex.z + tmp1.x;
                tmp1.y = unity_ObjectToWorld._m13 * unity_MatrixV._m21;
                tmp1.y = unity_MatrixV._m20 * unity_ObjectToWorld._m03 + tmp1.y;
                tmp1.y = unity_MatrixV._m22 * unity_ObjectToWorld._m23 + tmp1.y;
                tmp1.y = unity_MatrixV._m23 * unity_ObjectToWorld._m33 + tmp1.y;
                tmp1.x = tmp1.y * v.vertex.w + tmp1.x;
                o.texcoord.w = -tmp1.x;
                tmp1.xyz = tmp0.xwy * float3(0.5, 0.5, 0.5 * _ProjectionParams.x); // (was a fixed D3D flip; the XR eye textures need the runtime one)
                o.texcoord1.xy = tmp1.yy + tmp1.xz;
                o.texcoord1.zw = tmp0.zw;
                tmp0.xy = tmp0.xy * float2(1.0, -1.0);
                tmp0.xy = tmp0.xy / tmp0.ww;
                tmp1 = tmp0.yyyy * unity_CameraInvProjection._m01_m11_m21_m31;
                tmp1 = unity_CameraInvProjection._m00_m10_m20_m30 * tmp0.xxxx + tmp1;
                tmp1 = tmp1 + unity_CameraInvProjection._m02_m12_m22_m32;
                tmp1 = tmp1 + unity_CameraInvProjection._m03_m13_m23_m33;
                tmp0 = tmp0.wwww * tmp1;
                o.texcoord2 = float4(dispWorld, 1.0);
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
                tmp0 = tex2D(_CameraDepthTexture, tmp0.xy);
                // (rebuilt: the original used unity_CameraInvProjection / unity_CameraToWorld, which are the mono camera's
                //  and put the shoreline in the wrong place per eye in VR)
                tmp0.x = LinearEyeDepth(tmp0.x);
                tmp0.xyz = _WorldSpaceCameraPos + (inp.texcoord2.xyz - _WorldSpaceCameraPos) * (tmp0.x / max(inp.texcoord.w, 1e-4));
                tmp1.xy = tmp0.yy * _WorldToMapspace._m01_m21;
                tmp0.xw = _WorldToMapspace._m00_m20 * tmp0.xx + tmp1.xy;
                tmp0.xz = _WorldToMapspace._m02_m22 * tmp0.zz + tmp0.xw;
                tmp0.xz = tmp0.xz + _WorldToMapspace._m03_m23;
                tmp0.w = _Time.x * 36.5;
                tmp0.xz = tmp0.xz * _WaterParams.zz + tmp0.ww;
                tmp0.z = cos(tmp0.z);
                tmp0.x = sin(tmp0.x);
                tmp0.z = tmp0.z - tmp0.x;
                tmp0.x = tmp0.z * 0.5 + tmp0.x;
                tmp0.x = tmp0.x * 0.5 + 0.5;
                tmp0.x = tmp0.x * _WaterParams.y;
                tmp0.x = tmp0.x * 0.5 + _WaterParams.x;
                tmp0.x = tmp0.x - tmp0.y;
                tmp0.x = abs(tmp0.x) - _FoamParams.x;
                tmp0.y = _FoamParams.y - _FoamParams.x;
                tmp0.y = 1.0 / tmp0.y;
                tmp0.x = saturate(tmp0.y * tmp0.x);
                tmp0.y = tmp0.x * -2.0 + 3.0;
                tmp0.x = tmp0.x * tmp0.x;
                tmp0.z = _FoamParams.w * _Time.x;
                tmp0.zw = inp.texcoord.xy * _FoamParams.zz + tmp0.zz;
                tmp1 = tex2D(_FoamTexture, tmp0.zw);
                tmp0.x = -tmp0.y * tmp0.x + tmp1.x;
                tmp0.x = saturate(tmp0.x * 20.0);
                tmp0.y = tmp0.x * -2.0 + 3.0;
                tmp0.x = tmp0.x * tmp0.x;
                tmp0.x = tmp0.x * tmp0.y;
                tmp0.x = tmp0.x * 0.935;
                tmp0.x = min(tmp0.x, 1.0);
                tmp0.w = tmp0.x * _FoamColor.w;
                tmp0.xyz = tmp0.www * _FoamColor.xyz;
                tmp1 = _Time * _CrestsParams + inp.texcoord.yxyx;
                tmp1 = tmp1 * float4(200.0, 200.0, -100.0, 100.0);
                tmp1 = sin(tmp1);
                tmp1 = tmp1 * _CrestsParams;
                tmp1 = tmp1 * float4(0.05, 0.05, 0.085, 0.085);
                tmp1 = inp.texcoord.xyxy * _MainTex_ST + tmp1;
                tmp1.zw = tmp1.zw * float2(2.0, 2.0) + _MainTex_ST.zw;
                tmp1.xy = tmp1.xy + _MainTex_ST.zw;
                tmp2 = tex2D(_MainTex, tmp1.xy);
                tmp1.x = saturate(0.93 - tmp2.x);
                tmp2 = tex2D(_MainTex, tmp1.zw);
                tmp1.y = 1.0 - tmp2.x;
                tmp1.y = tmp1.y * 0.045;
                tmp1.x = tmp1.x * 0.28 + tmp1.y;
                tmp2 = tmp0 - tmp1.xxxx;
                tmp0 = tmp0.wwww * tmp2 + tmp1.xxxx;
                tmp1 = _Color - tmp0;
                tmp2.x = _UnderwaterWallDistance - 0.0015;
                tmp2.x = 1.0 / tmp2.x;
                tmp2.y = inp.texcoord.z - 0.0015;
                tmp2.x = saturate(tmp2.x * tmp2.y);
                tmp2.y = tmp2.x * -2.0 + 3.0;
                tmp2.x = tmp2.x * tmp2.x;
                tmp2.z = _WorldSpaceCameraPos.y < _WaterParams.x;
                tmp2.z = uint1(tmp2.z) & uint1(0);
                tmp2.x = tmp2.y * tmp2.x + tmp2.z;
                tmp2.x = min(tmp2.x, 1.0);
                o.sv_target = tmp2.xxxx * tmp1 + tmp0;
                return o;
            }
            
            ENDCG
        }
    }
}


