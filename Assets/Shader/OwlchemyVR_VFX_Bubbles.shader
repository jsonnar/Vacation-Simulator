Shader "OwlchemyVR/VFX/Bubbles" {
    Properties {
        _Color ("Color", Color) = (1, 1, 1, 1)
        _RimColor ("Rim Color", Color) = (1, 1, 1, 1)
        _RimPower ("Rim Power", Range(0, 10)) = 1
        _SpecuPower ("Specular Strength", Range(0, 1)) = 1
        _SpecuSize ("Specular Size", Range(0, 50)) = 1
        _SpecuSharpness ("SpecularSharpness", Range(0, 50)) = 1
        _MainTex ("Texture", 2D) = "white" {}
        _DissolveMap ("Dissolve Map", 2D) = "white" {}
        _Cutoff ("Alpha cutoff", Range(0, 1)) = 0.5
        [Space] _FadeInDistance ("Fade In Distance", Range(0, 1)) = 0.25
        _FadeInRange ("Fade In Range", Range(0.001, 1)) = 0.4
    }
    SubShader {
        Tags {
            "IGNOREPROJECTOR"="true"
            "QUEUE"="Transparent"
            "RenderType"="Transparent"
        }
        Pass {
            Name "FORWARD"
            Blend SrcAlpha OneMinusSrcAlpha
            ColorMask RGB
            ZWrite Off
            Cull Off
            Tags {
                "IGNOREPROJECTOR"="true"
                "LIGHTMODE"="FORWARDBASE"
                "QUEUE"="Transparent"
                "RenderType"="Transparent"
            }
            CGPROGRAM
            #pragma vertex vert
            #pragma fragment frag
            #pragma target 3.0
            #include "UnityCG.cginc"
            float _FadeInDistance;
            float _FadeInRange;
            float4 _Color;
            float _Cutoff;
            float4 _RimColor;
            float _RimPower;
            float _SpecuPower;
            float _SpecuSize;
            float _SpecuSharpness;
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
                float4 color : COLOR;
                float4 texcoord2 : TEXCOORD2;
                float3 texcoord3 : TEXCOORD3;
            };
            
            v2f vert(appdata v)
            {
                v2f o;
                float4 tmp0;
                float4 tmp1;
                float4 tmp2;
                float4 tmp3;
                tmp0 = v.vertex.yyyy * unity_ObjectToWorld._m01_m11_m21_m31;
                tmp0 = unity_ObjectToWorld._m00_m10_m20_m30 * v.vertex.xxxx + tmp0;
                tmp0 = unity_ObjectToWorld._m02_m12_m22_m32 * v.vertex.zzzz + tmp0;
                tmp0 = unity_ObjectToWorld._m03_m13_m23_m33 * v.vertex.wwww + tmp0;
                tmp1.x = tmp0.y * 40.0 + _Time.w;
                tmp1.x = sin(tmp1.x);
                tmp0.x = tmp1.x * 0.01 + tmp0.x;
                tmp1.xy = tmp0.yy * float2(5.0, 20.0);
                tmp1.xy = _Time.ww * float2(0.4, 0.3) + tmp1.xy;
                tmp1.xy = sin(tmp1.xy);
                tmp2.x = tmp1.x * 0.04 + tmp0.x;
                tmp2.y = tmp1.y * 0.02 + tmp0.y;
                tmp1 = tmp2.yyyy * unity_WorldToObject._m01_m11_m21_m31;
                tmp1 = unity_WorldToObject._m00_m10_m20_m30 * tmp2.xxxx + tmp1;
                tmp0.x = tmp0.y + 0.5;
                tmp0.y = tmp0.x * 35.0 + _Time.w;
                tmp0.x = tmp0.x * 4.0;
                tmp0.y = tmp0.y + 0.5;
                tmp0.y = sin(tmp0.y);
                tmp0.y = tmp0.y * 0.01 + tmp0.z;
                tmp0.z = _Time.w + 0.5;
                tmp0.x = tmp0.z * 0.4 + tmp0.x;
                tmp0.x = sin(tmp0.x);
                tmp2.z = tmp0.x * 0.04 + tmp0.y;
                tmp1 = unity_WorldToObject._m02_m12_m22_m32 * tmp2.zzzz + tmp1;
                tmp0.xyz = tmp2.xyz - _WorldSpaceCameraPos;
                tmp0.x = dot(tmp0.xyz, tmp0.xyz);
                tmp0.x = sqrt(tmp0.x);
                tmp0.x = tmp0.x - _FadeInDistance;
                tmp1 = unity_WorldToObject._m03_m13_m23_m33 * tmp0.wwww + tmp1;
                tmp2 = tmp1.yyyy * unity_ObjectToWorld._m01_m11_m21_m31;
                tmp2 = unity_ObjectToWorld._m00_m10_m20_m30 * tmp1.xxxx + tmp2;
                tmp2 = unity_ObjectToWorld._m02_m12_m22_m32 * tmp1.zzzz + tmp2;
                o.texcoord1.xyz = unity_ObjectToWorld._m03_m13_m23 * tmp1.www + tmp2.xyz;
                tmp1 = tmp2 + unity_ObjectToWorld._m03_m13_m23_m33;
                tmp2 = tmp1.yyyy * unity_MatrixVP._m01_m11_m21_m31;
                tmp2 = unity_MatrixVP._m00_m10_m20_m30 * tmp1.xxxx + tmp2;
                tmp2 = unity_MatrixVP._m02_m12_m22_m32 * tmp1.zzzz + tmp2;
                o.position = unity_MatrixVP._m03_m13_m23_m33 * tmp1.wwww + tmp2;
                tmp1.x = dot(v.normal.xyz, unity_WorldToObject._m00_m10_m20);
                tmp1.y = dot(v.normal.xyz, unity_WorldToObject._m01_m11_m21);
                tmp1.z = dot(v.normal.xyz, unity_WorldToObject._m02_m12_m22);
                tmp0.y = dot(tmp1.xyz, tmp1.xyz);
                tmp0.y = rsqrt(tmp0.y);
                tmp1.xyz = tmp0.yyy * tmp1.xyz;
                o.texcoord.xyz = tmp1.xyz;
                tmp0.y = 1.0 / _FadeInRange;
                tmp0.x = saturate(tmp0.y * tmp0.x);
                tmp0.y = tmp0.x * -2.0 + 3.0;
                tmp0.x = tmp0.x * tmp0.x;
                tmp0.x = tmp0.x * tmp0.y;
                o.color = tmp0.xxxx * v.color;
                o.texcoord2 = float4(0.0, 0.0, 0.0, 0.0);
                tmp0.x = tmp1.y * tmp1.y;
                tmp0.x = tmp1.x * tmp1.x + -tmp0.x;
                tmp2 = tmp1.yzzx * tmp1.xyzz;
                tmp3.x = dot(unity_SHBr, tmp2);
                tmp3.y = dot(unity_SHBg, tmp2);
                tmp3.z = dot(unity_SHBb, tmp2);
                tmp0.xyz = unity_SHC.xyz * tmp0.xxx + tmp3.xyz;
                tmp1.w = 1.0;
                tmp2.x = dot(unity_SHAr, tmp1);
                tmp2.y = dot(unity_SHAg, tmp1);
                tmp2.z = dot(unity_SHAb, tmp1);
                o.texcoord3.xyz = tmp0.xyz + tmp2.xyz;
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
                tmp0.xyz = _WorldSpaceCameraPos - inp.texcoord1.xyz;
                tmp0.w = dot(tmp0.xyz, tmp0.xyz);
                tmp0.w = rsqrt(tmp0.w);
                tmp1.xyz = tmp0.xyz * tmp0.www + _WorldSpaceLightPos0.xyz;
                tmp0.xyz = tmp0.www * tmp0.xyz;
                tmp0.x = dot(tmp0.xyz, inp.texcoord.xyz);
                tmp0.y = dot(tmp1.xyz, tmp1.xyz);
                tmp0.y = rsqrt(tmp0.y);
                tmp0.yzw = tmp0.yyy * tmp1.xyz;
                tmp0.y = dot(inp.texcoord.xyz, tmp0.yzw);
                tmp0.y = max(tmp0.y, 0.0);
                tmp0.y = log(tmp0.y);
                tmp0.y = tmp0.y * _SpecuSize;
                tmp0.y = pow(2.0, tmp0.y);
                tmp0.yw = tmp0.yx + float2(0.5, 0.8);
                tmp0.y = log(tmp0.y);
                tmp0.y = tmp0.y * _SpecuSharpness;
                tmp0.y = pow(2.0, tmp0.y);
                tmp0.z = tmp0.y * _SpecuPower;
                tmp0.x = 1.0 - tmp0.x;
                tmp0.x = log(tmp0.x);
                tmp0.x = tmp0.x * _RimPower;
                tmp0.x = pow(2.0, tmp0.x);
                tmp0.w = tmp0.w - inp.color.w;
                tmp0.w = log(tmp0.w);
                tmp0.w = tmp0.w * 30.0;
                tmp0.w = pow(2.0, tmp0.w);
                tmp0.w = _Cutoff - tmp0.w;
                tmp0.w = saturate(tmp0.w * inp.color.w);
                o.sv_target.w = tmp0.z * inp.color.w + tmp0.w;
                tmp1.xyz = _RimColor.xyz - float3(0.5, 0.5, 0.5);
                tmp1.xyz = tmp1.xyz + tmp1.xyz;
                tmp0.xzw = tmp0.xxx * tmp1.xyz;
                tmp0.xzw = saturate(_Color.xyz * inp.color.xyz + tmp0.xzw);
                o.sv_target.xyz = tmp0.yyy * _SpecuPower.xxx + tmp0.xzw;
                return o;
            }
            
            ENDCG
        }
        Pass {
            Name "FORWARD"
            Blend SrcAlpha One
            ColorMask RGB
            ZWrite Off
            Cull Off
            Tags {
                "IGNOREPROJECTOR"="true"
                "LIGHTMODE"="FORWARDADD"
                "QUEUE"="Transparent"
                "RenderType"="Transparent"
            }
            CGPROGRAM
            #pragma vertex vert
            #pragma fragment frag
            #pragma target 3.0
            #include "UnityCG.cginc"
            float _FadeInDistance;
            float _FadeInRange;
            float4x4 unity_WorldToLight;
            float _Cutoff;
            float _SpecuPower;
            float _SpecuSize;
            float _SpecuSharpness;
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
                float4 color : COLOR;
                float4 texcoord2 : TEXCOORD2;
                float3 texcoord3 : TEXCOORD3;
            };
            
            v2f vert(appdata v)
            {
                v2f o;
                float4 tmp0;
                float4 tmp1;
                float4 tmp2;
                float4 tmp3;
                float4 tmp4;
                tmp0 = v.vertex.yyyy * unity_ObjectToWorld._m01_m11_m21_m31;
                tmp0 = unity_ObjectToWorld._m00_m10_m20_m30 * v.vertex.xxxx + tmp0;
                tmp0 = unity_ObjectToWorld._m02_m12_m22_m32 * v.vertex.zzzz + tmp0;
                tmp0 = unity_ObjectToWorld._m03_m13_m23_m33 * v.vertex.wwww + tmp0;
                tmp1.x = tmp0.y * 40.0 + _Time.w;
                tmp1.x = sin(tmp1.x);
                tmp0.x = tmp1.x * 0.01 + tmp0.x;
                tmp1.xy = tmp0.yy * float2(5.0, 20.0);
                tmp1.xy = _Time.ww * float2(0.4, 0.3) + tmp1.xy;
                tmp1.xy = sin(tmp1.xy);
                tmp2.x = tmp1.x * 0.04 + tmp0.x;
                tmp2.y = tmp1.y * 0.02 + tmp0.y;
                tmp1 = tmp2.yyyy * unity_WorldToObject._m01_m11_m21_m31;
                tmp1 = unity_WorldToObject._m00_m10_m20_m30 * tmp2.xxxx + tmp1;
                tmp0.x = tmp0.y + 0.5;
                tmp0.y = tmp0.x * 35.0 + _Time.w;
                tmp0.x = tmp0.x * 4.0;
                tmp0.y = tmp0.y + 0.5;
                tmp0.y = sin(tmp0.y);
                tmp0.y = tmp0.y * 0.01 + tmp0.z;
                tmp0.z = _Time.w + 0.5;
                tmp0.x = tmp0.z * 0.4 + tmp0.x;
                tmp0.x = sin(tmp0.x);
                tmp2.z = tmp0.x * 0.04 + tmp0.y;
                tmp1 = unity_WorldToObject._m02_m12_m22_m32 * tmp2.zzzz + tmp1;
                tmp0.xyz = tmp2.xyz - _WorldSpaceCameraPos;
                tmp0.x = dot(tmp0.xyz, tmp0.xyz);
                tmp0.x = sqrt(tmp0.x);
                tmp0.x = tmp0.x - _FadeInDistance;
                tmp1 = unity_WorldToObject._m03_m13_m23_m33 * tmp0.wwww + tmp1;
                tmp2 = tmp1.yyyy * unity_ObjectToWorld._m01_m11_m21_m31;
                tmp2 = unity_ObjectToWorld._m00_m10_m20_m30 * tmp1.xxxx + tmp2;
                tmp2 = unity_ObjectToWorld._m02_m12_m22_m32 * tmp1.zzzz + tmp2;
                tmp3 = tmp2 + unity_ObjectToWorld._m03_m13_m23_m33;
                tmp4 = tmp3.yyyy * unity_MatrixVP._m01_m11_m21_m31;
                tmp4 = unity_MatrixVP._m00_m10_m20_m30 * tmp3.xxxx + tmp4;
                tmp4 = unity_MatrixVP._m02_m12_m22_m32 * tmp3.zzzz + tmp4;
                o.position = unity_MatrixVP._m03_m13_m23_m33 * tmp3.wwww + tmp4;
                tmp1.x = dot(v.normal.xyz, unity_WorldToObject._m00_m10_m20);
                tmp1.y = dot(v.normal.xyz, unity_WorldToObject._m01_m11_m21);
                tmp1.z = dot(v.normal.xyz, unity_WorldToObject._m02_m12_m22);
                tmp0.y = dot(tmp1.xyz, tmp1.xyz);
                tmp0.y = rsqrt(tmp0.y);
                o.texcoord.xyz = tmp0.yyy * tmp1.xyz;
                o.texcoord1.xyz = unity_ObjectToWorld._m03_m13_m23 * tmp1.www + tmp2.xyz;
                tmp1 = unity_ObjectToWorld._m03_m13_m23_m33 * tmp1.wwww + tmp2;
                tmp0.y = 1.0 / _FadeInRange;
                tmp0.x = saturate(tmp0.y * tmp0.x);
                tmp0.y = tmp0.x * -2.0 + 3.0;
                tmp0.x = tmp0.x * tmp0.x;
                tmp0.x = tmp0.x * tmp0.y;
                o.color = tmp0.xxxx * v.color;
                o.texcoord2 = float4(0.0, 0.0, 0.0, 0.0);
                tmp0.xyz = tmp1.yyy * unity_WorldToLight._m01_m11_m21;
                tmp0.xyz = unity_WorldToLight._m00_m10_m20 * tmp1.xxx + tmp0.xyz;
                tmp0.xyz = unity_WorldToLight._m02_m12_m22 * tmp1.zzz + tmp0.xyz;
                o.texcoord3.xyz = unity_WorldToLight._m03_m13_m23 * tmp1.www + tmp0.xyz;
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
                tmp0.xyz = _WorldSpaceCameraPos - inp.texcoord1.xyz;
                tmp0.w = dot(tmp0.xyz, tmp0.xyz);
                tmp0.w = rsqrt(tmp0.w);
                tmp0.xyz = tmp0.www * tmp0.xyz;
                tmp1.xyz = _WorldSpaceLightPos0.xyz - inp.texcoord1.xyz;
                tmp0.w = dot(tmp1.xyz, tmp1.xyz);
                tmp0.w = rsqrt(tmp0.w);
                tmp1.xyz = tmp1.xyz * tmp0.www + tmp0.xyz;
                tmp0.x = dot(tmp0.xyz, inp.texcoord.xyz);
                tmp0.x = tmp0.x + 0.8;
                tmp0.x = tmp0.x - inp.color.w;
                tmp0.x = log(tmp0.x);
                tmp0.x = tmp0.x * 30.0;
                tmp0.x = pow(2.0, tmp0.x);
                tmp0.x = _Cutoff - tmp0.x;
                tmp0.x = saturate(tmp0.x * inp.color.w);
                tmp0.y = dot(tmp1.xyz, tmp1.xyz);
                tmp0.y = rsqrt(tmp0.y);
                tmp0.yzw = tmp0.yyy * tmp1.xyz;
                tmp0.y = dot(inp.texcoord.xyz, tmp0.yzw);
                tmp0.y = max(tmp0.y, 0.0);
                tmp0.y = log(tmp0.y);
                tmp0.y = tmp0.y * _SpecuSize;
                tmp0.y = pow(2.0, tmp0.y);
                tmp0.y = tmp0.y + 0.5;
                tmp0.y = log(tmp0.y);
                tmp0.y = tmp0.y * _SpecuSharpness;
                tmp0.y = pow(2.0, tmp0.y);
                tmp0.yzw = tmp0.yyy * _SpecuPower.xxx;
                o.sv_target.w = tmp0.w * inp.color.w + tmp0.x;
                o.sv_target.xyz = tmp0.yzw;
                return o;
            }
            
            ENDCG
        }
    }
    Fallback "Transparent/Diffuse"
}


