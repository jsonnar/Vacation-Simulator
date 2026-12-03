Shader "Hidden/BlitOverlay_NoShadowCaster" {
    Properties {
        _PictureTex ("Texture", 2D) = "white" {}
        _FrameTex ("Frame", 2D) = "black" {}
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
            sampler2D _PictureTex;
            sampler2D _FrameTex;
            struct appdata
            {
                float4 vertex : POSITION;
                float2 texcoord : TEXCOORD;
            };
            struct v2f
            {
                float2 texcoord : TEXCOORD;
                float4 position : SV_POSITION;
            };
            
            v2f vert(appdata v)
            {
                v2f o;
                float4 tmp0;
                float4 tmp1;
                o.texcoord.xy = v.texcoord.xy;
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
                tmp0 = tex2D(_PictureTex, inp.texcoord.xy);
                tmp1 = tex2D(_FrameTex, inp.texcoord.xy);
                tmp1.xyz = tmp1.xyz - tmp0.xyz;
                o.sv_target.xyz = tmp1.www * tmp1.xyz + tmp0.xyz;
                o.sv_target.w = 1.0;
                return o;
            }
            
            ENDCG
        }
    }
}


