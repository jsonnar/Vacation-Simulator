Shader "AvatarStuff/AvatarVisor" {
    Properties {
        [TCP2HeaderHelp(BASE, Base Properties)] _MainColor ("Main Color", Color) = (1, 1, 1, 1)
        _EyeColor ("Eye Color", Color) = (1, 1, 1, 1)
        _PupilColor ("Pupil Color", Color) = (1, 1, 1, 1)
        _RimColor ("Rim Color", Color) = (0.5, 0.5, 0.5, 1)
        _EyeEdgeBlur ("Eye Edge Blur Amount", Range(0, 1)) = 0.005
        [TCP2Separator] _EyeLeftPositionX ("Eye Left Position X", Range(0, 1)) = 0.23
        _EyeLeftPositionY ("Eye Left Position Y", Range(0, 1)) = 0.5
        _EyeLeftSize ("Eye Left Size", Float) = 0.2
        _PupilLeftPositionX ("Pupil Left Position X", Range(-1, 1)) = 0.04
        _PupilLeftPositionY ("Pupil Left Position Y", Range(-1, 1)) = 0
        _PupilLeftSize ("Pupil Left Size", Float) = 0.12
        [TCP2Separator] _EyeRightPositionX ("Eye Right Position X", Range(0, 1)) = 0.77
        _EyeRightPositionY ("Eye Right Position Y", Range(0, 1)) = 0.5
        _EyeRightSize ("Eye Right Size", Float) = 0.2
        _PupilRightPositionX ("Pupil Right Position X", Range(-1, 1)) = -0.04
        _PupilRightPositionY ("Pupil Right Position Y", Range(-1, 1)) = 0
        _PupilRightSize ("Pupil Right Size", Float) = 0.12
        [TCP2Separator] _LidLeftUpper ("Lid Left Upper", Range(0, 1)) = 0.7
        _LidLeftUpperSlope ("Lid Left Upper Slope", Range(-3, 3)) = 0
        _LidLeftLower ("Lid Left Lower", Range(0, 1)) = 0.3
        _LidLeftLowerSlope ("Lid Left Lower Slope", Range(-3, 3)) = 0
        [TCP2Separator] _LidRightUpper ("Lid Right Upper", Range(0, 1)) = 0.7
        _LidRightUpperSlope ("Lid Right Upper Slope", Range(-3, 3)) = 0
        _LidRightLower ("Lid Right Lower", Range(0, 1)) = 0.3
        _LidRightLowerSlope ("Lid Right Lower Slope", Range(-3, 3)) = 0
        [TCP2Separator] _Scroll ("Scanline Scroll Speed", Float) = 0.5
        _ScanLineAmount ("Scanline Intensity", Float) = 1
        _ScanTex ("Scanline Texture", 2D) = "white" {}
        [TCP2Separator] [HideInInspector] __dummy__ ("unused", Float) = 0
    }
    SubShader {
        Tags {
            "RenderType"="Opaque"
        }
        Pass {
            Name "FORWARD"
            Tags {
                "LIGHTMODE"="FORWARDBASE"
                "RenderType"="Opaque"
                "SHADOWSUPPORT"="true"
            }
            CGPROGRAM
            #pragma vertex vert
            #pragma fragment frag
            #pragma target 3.0
            #include "UnityCG.cginc"
            float4 _ScanTex_ST;
            float4 _MainColor;
            float4 _EyeColor;
            float4 _PupilColor;
            float4 _RimColor;
            float _Scroll;
            float _ScanLineAmount;
            float _EyeEdgeBlur;
            float _EyeLeftPositionX;
            float _EyeLeftPositionY;
            float _EyeLeftSize;
            float _PupilLeftPositionX;
            float _PupilLeftPositionY;
            float _PupilLeftSize;
            float _EyeRightPositionX;
            float _EyeRightPositionY;
            float _EyeRightSize;
            float _PupilRightPositionX;
            float _PupilRightPositionY;
            float _PupilRightSize;
            float _LidLeftUpper;
            float _LidLeftUpperSlope;
            float _LidLeftLower;
            float _LidLeftLowerSlope;
            float _LidRightUpper;
            float _LidRightUpperSlope;
            float _LidRightLower;
            float _LidRightLowerSlope;
            sampler2D _ScanTex;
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
                float3 texcoord3 : TEXCOORD3;
                float4 texcoord5 : TEXCOORD5;
                float4 texcoord6 : TEXCOORD6;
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
                o.texcoord.xy = v.texcoord.xy * _ScanTex_ST.xy + _ScanTex_ST.zw;
                tmp0.x = dot(v.normal.xyz, unity_WorldToObject._m00_m10_m20);
                tmp0.y = dot(v.normal.xyz, unity_WorldToObject._m01_m11_m21);
                tmp0.z = dot(v.normal.xyz, unity_WorldToObject._m02_m12_m22);
                tmp0.w = dot(tmp0.xyz, tmp0.xyz);
                tmp0.w = rsqrt(tmp0.w);
                tmp0.xyz = tmp0.www * tmp0.xyz;
                o.texcoord1.xyz = tmp0.xyz;
                tmp0.w = tmp0.y * tmp0.y;
                tmp0.w = tmp0.x * tmp0.x + -tmp0.w;
                tmp1 = tmp0.yzzx * tmp0.xyzz;
                tmp0.x = dot(unity_SHBr, tmp1);
                tmp0.y = dot(unity_SHBg, tmp1);
                tmp0.z = dot(unity_SHBb, tmp1);
                o.texcoord3.xyz = unity_SHC.xyz * tmp0.www + tmp0.xyz;
                o.texcoord5 = float4(0.0, 0.0, 0.0, 0.0);
                o.texcoord6 = float4(0.0, 0.0, 0.0, 0.0);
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
                tmp0.z = -_EyeLeftPositionY;
                tmp0.xyw = -float3(_EyeLeftPositionX.xx, _EyeEdgeBlur.x); // (decompiler had the blur and eye X swapped)
                tmp0.xyz = tmp0.xyz + inp.texcoord.xxy;
                tmp0.w = 1.0 / tmp0.w;
                tmp1.x = _LidLeftUpperSlope * tmp0.x + _LidLeftUpper;
                tmp1.x = inp.texcoord.y < tmp1.x;
                tmp0.x = _LidLeftLowerSlope * tmp0.x + _LidLeftLower;
                tmp0.y = dot(tmp0.yz, tmp0.yz);
                tmp0.y = sqrt(tmp0.y);
                tmp0.x = tmp0.x < inp.texcoord.y;
                tmp0.x = (tmp0.x * tmp1.x);
                tmp0.z = _EyeLeftSize >= tmp0.y;
                tmp0.y = tmp0.y - _EyeLeftSize;
                tmp0.y = saturate(tmp0.w * tmp0.y);
                tmp0.z = (tmp0.z * tmp0.x);
                tmp1.x = tmp0.y * -2.0 + 3.0;
                tmp0.y = tmp0.y * tmp0.y;
                tmp0.y = tmp0.y * tmp1.x;
                tmp0.y = (tmp0.y * tmp0.z);
                tmp1.xyz = _EyeColor.xyz - _MainColor.xyz;
                tmp1.xyz = tmp0.yyy * tmp1.xyz + _MainColor.xyz;
                tmp2.xyz = _EyeColor.xyz - tmp1.xyz;
                tmp3.xyz = inp.texcoord.xxy + -float3(_EyeRightPositionX.xx, _EyeRightPositionY.x);
                tmp0.y = _LidRightUpperSlope * tmp3.x + _LidRightUpper;
                tmp0.y = inp.texcoord.y < tmp0.y;
                tmp0.z = _LidRightLowerSlope * tmp3.x + _LidRightLower;
                tmp1.w = dot(tmp3.yz, tmp3.yz);
                tmp1.w = sqrt(tmp1.w);
                tmp0.z = tmp0.z < inp.texcoord.y;
                tmp0.y = (tmp0.z * tmp0.y);
                tmp0.z = _EyeRightSize >= tmp1.w;
                tmp1.w = tmp1.w - _EyeRightSize;
                tmp1.w = saturate(tmp0.w * tmp1.w);
                tmp0.z = (tmp0.z * tmp0.y);
                tmp2.w = tmp1.w * -2.0 + 3.0;
                tmp1.w = tmp1.w * tmp1.w;
                tmp1.w = tmp1.w * tmp2.w;
                tmp0.z = (tmp0.z * tmp1.w);
                tmp1.xyz = tmp0.zzz * tmp2.xyz + tmp1.xyz;
                tmp2.xyz = _PupilColor.xyz - tmp1.xyz;
                tmp3.x = _EyeLeftPositionX + _PupilLeftPositionX;
                tmp3.y = _PupilLeftPositionY + _EyeLeftPositionY;
                tmp3.xy = inp.texcoord.xy - tmp3.xy;
                tmp0.z = dot(tmp3.xy, tmp3.xy);
                tmp0.z = sqrt(tmp0.z);
                tmp1.w = _PupilLeftSize >= tmp0.z;
                tmp0.z = tmp0.z - _PupilLeftSize;
                tmp0.z = saturate(tmp0.w * tmp0.z);
                tmp0.x = (tmp0.x * tmp1.w);
                tmp1.w = tmp0.z * -2.0 + 3.0;
                tmp0.z = tmp0.z * tmp0.z;
                tmp0.z = tmp0.z * tmp1.w;
                tmp0.x = (tmp0.z * tmp0.x);
                tmp1.xyz = tmp0.xxx * tmp2.xyz + tmp1.xyz;
                tmp2.xyz = _PupilColor.xyz - tmp1.xyz;
                tmp0.xz = float2(_EyeRightPositionX.x, _EyeRightPositionY.x) + float2(_PupilRightPositionX.x, _PupilRightPositionY.x);
                tmp0.xz = inp.texcoord.xy - tmp0.xz;
                tmp0.x = dot(tmp0.xz, tmp0.xz);
                tmp0.x = sqrt(tmp0.x);
                tmp0.z = _PupilRightSize >= tmp0.x;
                tmp0.x = tmp0.x - _PupilRightSize;
                tmp0.x = saturate(tmp0.w * tmp0.x);
                tmp0.y = (tmp0.z * tmp0.y);
                tmp0.z = tmp0.x * -2.0 + 3.0;
                tmp0.x = tmp0.x * tmp0.x;
                tmp0.x = tmp0.x * tmp0.z;
                tmp0.x = (tmp0.x * tmp0.y);
                tmp0.xyz = tmp0.xxx * tmp2.xyz + tmp1.xyz;
                tmp1.xyz = _WorldSpaceCameraPos - inp.texcoord2.xyz;
                tmp0.w = dot(tmp1.xyz, tmp1.xyz);
                tmp0.w = rsqrt(tmp0.w);
                tmp1.xyz = tmp0.www * tmp1.xyz;
                tmp0.w = saturate(dot(tmp1.xyz, inp.texcoord1.xyz));
                tmp0.w = 1.0 - tmp0.w;
                tmp0.w = log(tmp0.w);
                tmp0.w = tmp0.w * 1.5;
                tmp0.w = pow(2.0, tmp0.w);
                tmp1.xyz = tmp0.www * _RimColor.xyz;
                tmp2.y = _Scroll * _Time.x;
                tmp2.x = 0.0;
                tmp2.xy = tmp2.xy + inp.texcoord.xy;
                tmp2 = tex2D(_ScanTex, tmp2.xy);
                tmp0.w = -tmp2.w * _ScanLineAmount + 1.0;
                o.sv_target.xyz = tmp0.xyz * tmp0.www + tmp1.xyz;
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
                "RenderType"="Opaque"
            }
            CGPROGRAM
            #pragma vertex vert
            #pragma fragment frag
            #pragma target 3.0
            #include "UnityCG.cginc"
            float4x4 unity_WorldToLight;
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
                float3 texcoord : TEXCOORD;
                float3 texcoord1 : TEXCOORD1;
                float3 texcoord2 : TEXCOORD2;
                float4 texcoord3 : TEXCOORD3;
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
                tmp1.x = dot(v.normal.xyz, unity_WorldToObject._m00_m10_m20);
                tmp1.y = dot(v.normal.xyz, unity_WorldToObject._m01_m11_m21);
                tmp1.z = dot(v.normal.xyz, unity_WorldToObject._m02_m12_m22);
                tmp1.w = dot(tmp1.xyz, tmp1.xyz);
                tmp1.w = rsqrt(tmp1.w);
                o.texcoord.xyz = tmp1.www * tmp1.xyz;
                o.texcoord1.xyz = unity_ObjectToWorld._m03_m13_m23 * v.vertex.www + tmp0.xyz;
                tmp0 = unity_ObjectToWorld._m03_m13_m23_m33 * v.vertex.wwww + tmp0;
                tmp1.xyz = tmp0.yyy * unity_WorldToLight._m01_m11_m21;
                tmp1.xyz = unity_WorldToLight._m00_m10_m20 * tmp0.xxx + tmp1.xyz;
                tmp0.xyz = unity_WorldToLight._m02_m12_m22 * tmp0.zzz + tmp1.xyz;
                o.texcoord2.xyz = unity_WorldToLight._m03_m13_m23 * tmp0.www + tmp0.xyz;
                o.texcoord3 = float4(0.0, 0.0, 0.0, 0.0);
                return o;
            }
            
            struct fout
            {
                float4 sv_target : SV_Target;
            };
            
            fout frag(v2f inp)
            {
                fout o;
                o.sv_target = float4(0.0, 0.0, 0.0, 1.0);
                return o;
            }
            
            ENDCG
        }
    }
    Fallback "Diffuse"
}


