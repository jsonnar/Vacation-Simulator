Shader "Custom/PaintingMaskUnlit_NoShadowCaster" {
    Properties {
        _MainTex ("Main Texture", 2D) = "white" {}
        _BlendTex1 ("Blend Texture", 2D) = "white" {}
        [Toggle] _BlendTex1Rotated180 ("Rotate Blend Texture 180 degrees", Float) = 0
        _TexBlendMap ("Blend Mask", 2D) = "black" {}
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
            float _BlendTex1Rotated180;
            sampler2D _MainTex;
            sampler2D _TexBlendMap;
            sampler2D _BlendTex1;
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
                float4 tmp2;
                float4 tmp3;
                tmp0.x = _BlendTex1Rotated180 == 1.0;
                tmp0.yz = float2(1.0, 1.0) - inp.texcoord.xy;
                tmp0.xy = tmp0.xx ? tmp0.yz : inp.texcoord.xy;
                tmp0.zw = tmp0.xy * float2(128.0, 128.0);
                tmp1 = tex2D(_BlendTex1, tmp0.xy);
                tmp0.xy = trunc(tmp0.zw);
                tmp0.xy = tmp0.xy * float2(0.0078125, 0.0078125);
                tmp0 = tex2D(_BlendTex1, tmp0.xy);
                tmp2 = tex2D(_TexBlendMap, inp.texcoord.xy);
                tmp0.w = tmp1.w * tmp2.w;
                tmp3 = tex2D(_MainTex, inp.texcoord.xy);
                tmp1.xyz = tmp1.xyz - tmp3.xyz;
                tmp1.xyz = tmp0.www * tmp1.xyz + tmp3.xyz;
                o.sv_target.w = tmp3.w;
                tmp0.xyz = tmp0.xyz - tmp1.xyz;
                tmp0.xyz = tmp2.xxx * tmp0.xyz + tmp1.xyz;
                tmp0.w = tmp0.y + tmp0.x;
                tmp0.w = tmp0.z + tmp0.w;
                tmp1.xyz = tmp0.www * float3(0.3333333, 0.3333333, 0.3333333) + -tmp0.xyz;
                o.sv_target.xyz = tmp2.yyy * tmp1.xyz + tmp0.xyz;
                return o;
            }
            
            ENDCG
        }
    }
}


