Shader "Hidden/Noise Shader YUV" {
    Properties {
        _MainTex ("Base (RGB)", 2D) = "white" {}
        _GrainTex ("Base (RGB)", 2D) = "gray" {}
        _ScratchTex ("Base (RGB)", 2D) = "gray" {}
    }
    SubShader {
        Pass {
            Name ""
            ZTest Always
            ZWrite Off
            Cull Off
            CGPROGRAM
            #pragma vertex vert
            #pragma fragment frag
            #pragma target 3.0
            #include "UnityCG.cginc"
            float4 _GrainOffsetScale;
            float4 _ScratchOffsetScale;
            float4 _MainTex_ST;
            float4 _Intensity;
            sampler2D _MainTex;
            sampler2D _GrainTex;
            sampler2D _ScratchTex;
            struct appdata
            {
                float4 vertex : POSITION;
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
                o.texcoord1.xy = v.texcoord.xy * _GrainOffsetScale.zw + _GrainOffsetScale.xy;
                o.texcoord2.xy = v.texcoord.xy * _ScratchOffsetScale.zw + _ScratchOffsetScale.xy;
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
                tmp0 = tex2D(_GrainTex, inp.texcoord1.xy);
                tmp0.xyz = tmp0.xyz * float3(2.0, 2.0, 2.0) + float3(-1.0, -1.0, -1.0);
                tmp1 = tex2D(_MainTex, inp.texcoord.xy);
                tmp2.x = dot(tmp1.xyz, float4(0.299, 0.587, 0.114, 0.0));
                tmp1.xy = tmp1.zx - tmp2.xx;
                o.sv_target.w = tmp1.w;
                tmp2.yz = tmp1.xy * float2(0.492, 0.877);
                tmp0.xyz = tmp0.xyz * _Intensity.xxx + tmp2.xyz;
                tmp0.w = dot(tmp0.zy, float2(-0.581, -0.395));
                tmp1.y = tmp0.x + tmp0.w;
                tmp1.xz = tmp0.zy * float2(1.14, 2.032) + tmp0.xx;
                tmp0 = tex2D(_ScratchTex, inp.texcoord2.xy);
                tmp0.xyz = tmp0.xyz * float3(2.0, 2.0, 2.0) + float3(-1.0, -1.0, -1.0);
                o.sv_target.xyz = tmp0.xyz * _Intensity.yyy + tmp1.xyz;
                return o;
            }
            
            ENDCG
        }
    }
}


