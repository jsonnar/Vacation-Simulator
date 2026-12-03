Shader "OwlchemyVR/Effects/Projected Hologram (Additive)" {
    Properties {
        _MainTex ("Main Texture (RGBA)", 2D) = "white" {}
        _ScanlinesTex ("Scanlines Texture (Grayscale)", 2D) = "black" {}
        _FlickerTex ("Flicker Texture (Grayscale)", 2D) = "black" {}
        _OverlayTex ("Overlay Mask (Grayscale)", 2D) = "black" {}
        _Color ("Color", Color) = (1, 1, 1, 1)
        _ScanlinesSpeed ("Scanlines Speed", Range(-5, 5)) = 0.1
        _FlickerSpeed ("Flicker Speed", Range(0, 5)) = 0.1
        _FlickerStrength ("Flicker Strength", Range(0, 1)) = 0.1
        _MinScanIntensity ("Min Scanlines Intensity", Range(0, 5)) = 0
        _MaxScanIntensity ("Max Scanlines Intensity", Range(0, 5)) = 1
        _ExtraIntensity ("Extra Intensity", Range(0, 5)) = 0
    }
    SubShader {
        Tags {
            "QUEUE"="Transparent"
            "RenderType"="Transparent"
        }
        Pass {
            Name ""
            Blend One One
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
            float4 _MainTex_ST;
            float4 _ScanlinesTex_ST;
            float4 _FlickerTex_ST;
            float _ScanlinesSpeed;
            float _FlickerSpeed;
            float4 _Color;
            float _FlickerStrength;
            float _MinScanIntensity;
            float _MaxScanIntensity;
            float _ExtraIntensity;
            sampler2D _FlickerTex;
            sampler2D _MainTex;
            sampler2D _ScanlinesTex;
            sampler2D _OverlayTex;
            struct appdata
            {
                float4 vertex : POSITION;
                float4 color : COLOR;
                float2 texcoord : TEXCOORD;
            };
            struct v2f
            {
                float4 position : SV_POSITION;
                float2 texcoord : TEXCOORD;
                float2 texcoord1 : TEXCOORD1;
                float2 texcoord2 : TEXCOORD2;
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
                tmp0.xy = v.texcoord.xy * _ScanlinesTex_ST.xy + _ScanlinesTex_ST.zw;
                o.texcoord1.y = _Time.y * _ScanlinesSpeed + tmp0.y;
                o.texcoord1.x = tmp0.x;
                tmp0.xy = v.texcoord.xy * _FlickerTex_ST.xy + _FlickerTex_ST.zw;
                tmp0.z = _Time.y * _FlickerSpeed + tmp0.y;
                o.texcoord2.xy = tmp0.xz;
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
                tmp0.w = 1.0;
                tmp1 = tex2D(_ScanlinesTex, inp.texcoord1.xy);
                tmp1.y = _MaxScanIntensity - _MinScanIntensity;
                tmp1.x = tmp1.x * tmp1.y + _MinScanIntensity;
                tmp2 = tex2D(_FlickerTex, inp.texcoord2.xy);
                tmp1.y = tmp2.x * 2.0 + -1.0;
                tmp2.x = tmp1.y * _FlickerStrength + inp.texcoord.x;
                tmp2.y = inp.texcoord.y;
                tmp3 = tex2D(_MainTex, tmp2.xy);
                tmp2 = tex2D(_OverlayTex, tmp2.xy);
                tmp4 = tmp3 * _Color;
                tmp0.xyz = tmp3.xyz;
                tmp1.x = tmp4.w * tmp1.x + _ExtraIntensity;
                tmp4.w = 1.0;
                tmp0 = -tmp4 * tmp1.xxxx + tmp0;
                tmp1 = tmp1.xxxx * tmp4;
                o.sv_target = tmp2.xxxx * tmp0 + tmp1;
                return o;
            }
            
            ENDCG
        }
    }
}


