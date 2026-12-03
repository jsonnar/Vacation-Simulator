Shader "Hidden/OwlchemyVR/Environment/OceanGenerateNormals" {
    Properties {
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
            float4 _HeightTex_TexelSize;
            sampler2D _HeightTex;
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
                float4 tmp2;
                float4 tmp3;
                tmp0.xy = inp.texcoord.xy - _HeightTex_TexelSize.xy;
                tmp0.zw = inp.texcoord.yx;
                tmp1 = tex2D(_HeightTex, tmp0.xz);
                tmp0 = tex2D(_HeightTex, tmp0.wy);
                tmp1.z = tmp1.w + tmp1.z;
                tmp2.xy = inp.texcoord.xy + _HeightTex_TexelSize.xy;
                tmp2.zw = inp.texcoord.yx;
                tmp3 = tex2D(_HeightTex, tmp2.xz);
                tmp2 = tex2D(_HeightTex, tmp2.wy);
                tmp3.z = tmp3.w + tmp3.z;
                tmp1.xyz = tmp3.xyz - tmp1.xyz;
                tmp0.x = tmp0.w + tmp0.x;
                tmp2.x = tmp2.w + tmp2.x;
                tmp0.xyz = tmp2.xyz - tmp0.xyz;
                tmp2.xyz = tmp0.xyz * tmp1.xyz;
                tmp0.xyz = tmp1.zxy * tmp0.yzx + -tmp2.xyz;
                tmp0.w = dot(tmp0.xyz, tmp0.xyz);
                tmp0.w = rsqrt(tmp0.w);
                o.sv_target.xyz = tmp0.www * tmp0.xyz;
                o.sv_target.w = 1.0;
                return o;
            }
            
            ENDCG
        }
    }
}


