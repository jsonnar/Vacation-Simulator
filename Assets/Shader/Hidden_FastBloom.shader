Shader "Hidden/FastBloom" {
    Properties {
        _MainTex ("Base (RGB)", 2D) = "white" {}
        _Bloom ("Bloom (RGB)", 2D) = "black" {}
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
            float4 _MainTex_TexelSize;
            float4 _MainTex_ST;
            sampler2D _MainTex;
            sampler2D _Bloom;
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
                tmp0.x = _MainTex_TexelSize.y < 0.0;
                tmp0.yzw = v.texcoord.xxy * _MainTex_ST.xxy + _MainTex_ST.zzw;
                tmp1.x = 1.0 - tmp0.w;
                o.texcoord.x = tmp0.y;
                o.texcoord.y = tmp0.x ? tmp1.x : tmp0.w; // bloom UV, flipped on render targets that are upside down
                o.texcoord1 = tmp0.zw;                   // screen UV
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
                tmp0 = tex2D(_MainTex, inp.texcoord1.xy);
                tmp1 = tex2D(_Bloom, inp.texcoord.xy);
                o.sv_target = tmp0 + tmp1;
                return o;
            }
            
            ENDCG
        }
        Pass {
            Name ""
            ZWrite Off
            Cull Off
            CGPROGRAM
            #pragma vertex vert
            #pragma fragment frag
            #pragma target 3.0
            #include "UnityCG.cginc"
            float4 _MainTex_TexelSize;
            float4 _MainTex_ST;
            float4 _Parameter;
            sampler2D _MainTex;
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
                float2 texcoord3 : TEXCOORD3;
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
                tmp0.xy = v.texcoord.xy + _MainTex_TexelSize.xy;
                o.texcoord.xy = tmp0.xy * _MainTex_ST.xy + _MainTex_ST.zw;
                tmp0 = _MainTex_TexelSize * float4(-0.5, -0.5, 0.5, -0.5) + v.texcoord.xyxy;
                o.texcoord1.xy = tmp0.xy * _MainTex_ST.xy + _MainTex_ST.zw;
                o.texcoord2.xy = tmp0.zw * _MainTex_ST.xy + _MainTex_ST.zw;
                tmp0.xy = _MainTex_TexelSize.xy * float2(-0.5, 0.5) + v.texcoord.xy;
                o.texcoord3.xy = tmp0.xy * _MainTex_ST.xy + _MainTex_ST.zw;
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
                tmp0 = tex2D(_MainTex, inp.texcoord.xy);
                tmp1 = tex2D(_MainTex, inp.texcoord1.xy);
                tmp0 = tmp0 + tmp1;
                tmp1 = tex2D(_MainTex, inp.texcoord2.xy);
                tmp0 = tmp0 + tmp1;
                tmp1 = tex2D(_MainTex, inp.texcoord3.xy);
                tmp0 = tmp0 + tmp1;
                tmp0 = tmp0 * float4(0.25, 0.25, 0.25, 0.25) + -_Parameter.zzzz; // threshold
                tmp0 = max(tmp0, float4(0.0, 0.0, 0.0, 0.0));
                o.sv_target = tmp0 * _Parameter.wwww;                            // intensity
                return o;
            }
            
            ENDCG
        }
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
            float4 _MainTex_TexelSize;
            float4 _Parameter;
            float4 _MainTex_ST;
            sampler2D _MainTex;
            struct appdata
            {
                float4 vertex : POSITION;
                float2 texcoord : TEXCOORD;
            };
            struct v2f
            {
                float4 position : SV_POSITION;
                float4 texcoord : TEXCOORD;
                float2 texcoord1 : TEXCOORD1;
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
                o.texcoord.xy = v.texcoord.xy;
                o.texcoord.zw = float2(1.0, 1.0);
                tmp0.xw = _Parameter.xx;
                tmp0.yz = float2(1.0, 0.0);
                tmp0.xy = tmp0.xy * _MainTex_TexelSize.xy;
                o.texcoord1.xy = tmp0.zw * tmp0.xy;
                return o;
            }
            
            struct fout
            {
                float4 sv_target : SV_Target;
            };
            
            fout frag(v2f inp)
            {
                fout o;
                const float4 icb[7] = {
                    float4(0.0205, 0.0, 0.0, 0.0),
                    float4(0.0855, 0.0, 0.0, 0.0),
                    float4(0.232, 0.0, 0.0, 0.0),
                    float4(0.324, 0.0, 0.0, 1.0),
                    float4(0.232, 0.0, 0.0, 0.0),
                    float4(0.0855, 0.0, 0.0, 0.0),
                    float4(0.0205, 0.0, 0.0, 0.0)
                };
                float4 tmp0;
                float4 tmp1;
                float4 tmp2;
                float4 tmp3;
                tmp0.xy = -inp.texcoord1.xy * float2(3.0, 3.0) + inp.texcoord.xy;
                tmp1 = float4(0.0, 0.0, 0.0, 0.0);
                tmp0.zw = tmp0.xy;
                tmp2.x = 0.0;
                while (true) {
                    tmp2.y = tmp2.x >= 7;
                    if (tmp2.y) {
                        break;
                    }
                    tmp2.yz = tmp0.zw * _MainTex_ST.xy + _MainTex_ST.zw;
                    tmp3 = tex2D(_MainTex, tmp2.yz);
                    tmp1 = tmp3 * icb[(int)tmp2.x].xxxw + tmp1;
                    tmp0.zw = tmp0.zw + inp.texcoord1.xy;
                    tmp2.x = tmp2.x + 1;
                }
                o.sv_target = tmp1;
                return o;
            }
            
            ENDCG
        }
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
            float4 _MainTex_TexelSize;
            float4 _Parameter;
            float4 _MainTex_ST;
            sampler2D _MainTex;
            struct appdata
            {
                float4 vertex : POSITION;
                float2 texcoord : TEXCOORD;
            };
            struct v2f
            {
                float4 position : SV_POSITION;
                float4 texcoord : TEXCOORD;
                float2 texcoord1 : TEXCOORD1;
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
                o.texcoord.xy = v.texcoord.xy;
                o.texcoord.zw = float2(1.0, 1.0);
                tmp0.xw = float2(1.0, 0.0);
                tmp0.yz = _Parameter.xx;
                tmp0.xy = tmp0.xy * _MainTex_TexelSize.xy;
                o.texcoord1.xy = tmp0.zw * tmp0.xy;
                return o;
            }
            
            struct fout
            {
                float4 sv_target : SV_Target;
            };
            
            fout frag(v2f inp)
            {
                fout o;
                const float4 icb[7] = {
                    float4(0.0205, 0.0, 0.0, 0.0),
                    float4(0.0855, 0.0, 0.0, 0.0),
                    float4(0.232, 0.0, 0.0, 0.0),
                    float4(0.324, 0.0, 0.0, 1.0),
                    float4(0.232, 0.0, 0.0, 0.0),
                    float4(0.0855, 0.0, 0.0, 0.0),
                    float4(0.0205, 0.0, 0.0, 0.0)
                };
                float4 tmp0;
                float4 tmp1;
                float4 tmp2;
                float4 tmp3;
                tmp0.xy = -inp.texcoord1.xy * float2(3.0, 3.0) + inp.texcoord.xy;
                tmp1 = float4(0.0, 0.0, 0.0, 0.0);
                tmp0.zw = tmp0.xy;
                tmp2.x = 0.0;
                while (true) {
                    tmp2.y = tmp2.x >= 7;
                    if (tmp2.y) {
                        break;
                    }
                    tmp2.yz = tmp0.zw * _MainTex_ST.xy + _MainTex_ST.zw;
                    tmp3 = tex2D(_MainTex, tmp2.yz);
                    tmp1 = tmp3 * icb[(int)tmp2.x].xxxw + tmp1;
                    tmp0.zw = tmp0.zw + inp.texcoord1.xy;
                    tmp2.x = tmp2.x + 1;
                }
                o.sv_target = tmp1;
                return o;
            }
            
            ENDCG
        }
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
            float4 _MainTex_TexelSize;
            float4 _Parameter;
            float4 _MainTex_ST;
            sampler2D _MainTex;
            struct appdata
            {
                float4 vertex : POSITION;
                float2 texcoord : TEXCOORD;
            };
            struct v2f
            {
                float4 position : SV_POSITION;
                float2 texcoord : TEXCOORD;
                float4 texcoord1 : TEXCOORD1;
                float4 texcoord2 : TEXCOORD2;
                float4 texcoord3 : TEXCOORD3;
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
                o.texcoord.xy = v.texcoord.xy;
                tmp0.x = _MainTex_TexelSize.y * _Parameter.x;
                o.texcoord1 = tmp0.xxxx * float4(0.0, -3.0, 0.0, 3.0) + v.texcoord.xyxy;
                o.texcoord2 = tmp0.xxxx * float4(0.0, -2.0, 0.0, 2.0) + v.texcoord.xyxy;
                o.texcoord3 = tmp0.xxxx * float4(0.0, -1.0, 0.0, 1.0) + v.texcoord.xyxy;
                return o;
            }
            
            struct fout
            {
                float4 sv_target : SV_Target;
            };
            
            fout frag(v2f inp)
            {
                fout o;
                const float4 icb[7] = {
                    float4(0.0205, 0.0, 0.0, 0.0),
                    float4(0.0855, 0.0, 0.0, 0.0),
                    float4(0.232, 0.0, 0.0, 0.0),
                    float4(0.324, 0.0, 0.0, 1.0),
                    float4(0.232, 0.0, 0.0, 0.0),
                    float4(0.0855, 0.0, 0.0, 0.0),
                    float4(0.0205, 0.0, 0.0, 0.0)
                };
                float4 tmp0;
                float4 tmp1;
                float4 tmp2;
                float4 tmp3;
                float4 tmp4;
                tmp0.xy = inp.texcoord.xy * _MainTex_ST.xy + _MainTex_ST.zw;
                tmp0 = tex2D(_MainTex, tmp0.xy);
                tmp0 = tmp0 * float4(0.324, 0.324, 0.324, 1.0);
                tmp1 = tmp0;
                float4 offs[3] = { inp.texcoord1, inp.texcoord2, inp.texcoord3 };
                [unroll] for (int l = 0; l < 3; l++) {
                    tmp3 = offs[l] * _MainTex_ST.xyxy + _MainTex_ST.zwzw;
                    tmp4 = tex2D(_MainTex, tmp3.xy);
                    tmp3 = tex2D(_MainTex, tmp3.zw);
                    tmp1 = (tmp3 + tmp4) * icb[l].xxxw + tmp1;
                }
                o.sv_target = tmp1;
                return o;
            }
            
            ENDCG
        }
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
            float4 _MainTex_TexelSize;
            float4 _Parameter;
            float4 _MainTex_ST;
            sampler2D _MainTex;
            struct appdata
            {
                float4 vertex : POSITION;
                float2 texcoord : TEXCOORD;
            };
            struct v2f
            {
                float4 position : SV_POSITION;
                float2 texcoord : TEXCOORD;
                float4 texcoord1 : TEXCOORD1;
                float4 texcoord2 : TEXCOORD2;
                float4 texcoord3 : TEXCOORD3;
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
                o.texcoord.xy = v.texcoord.xy;
                tmp0.x = _MainTex_TexelSize.x * _Parameter.x;
                o.texcoord1 = tmp0.xxxx * float4(-3.0, 0.0, 3.0, 0.0) + v.texcoord.xyxy;
                o.texcoord2 = tmp0.xxxx * float4(-2.0, 0.0, 2.0, 0.0) + v.texcoord.xyxy;
                o.texcoord3 = tmp0.xxxx * float4(-1.0, 0.0, 1.0, 0.0) + v.texcoord.xyxy;
                return o;
            }
            
            struct fout
            {
                float4 sv_target : SV_Target;
            };
            
            fout frag(v2f inp)
            {
                fout o;
                const float4 icb[7] = {
                    float4(0.0205, 0.0, 0.0, 0.0),
                    float4(0.0855, 0.0, 0.0, 0.0),
                    float4(0.232, 0.0, 0.0, 0.0),
                    float4(0.324, 0.0, 0.0, 1.0),
                    float4(0.232, 0.0, 0.0, 0.0),
                    float4(0.0855, 0.0, 0.0, 0.0),
                    float4(0.0205, 0.0, 0.0, 0.0)
                };
                float4 tmp0;
                float4 tmp1;
                float4 tmp2;
                float4 tmp3;
                float4 tmp4;
                tmp0.xy = inp.texcoord.xy * _MainTex_ST.xy + _MainTex_ST.zw;
                tmp0 = tex2D(_MainTex, tmp0.xy);
                tmp0 = tmp0 * float4(0.324, 0.324, 0.324, 1.0);
                tmp1 = tmp0;
                float4 offs[3] = { inp.texcoord1, inp.texcoord2, inp.texcoord3 };
                [unroll] for (int l = 0; l < 3; l++) {
                    tmp3 = offs[l] * _MainTex_ST.xyxy + _MainTex_ST.zwzw;
                    tmp4 = tex2D(_MainTex, tmp3.xy);
                    tmp3 = tex2D(_MainTex, tmp3.zw);
                    tmp1 = (tmp3 + tmp4) * icb[l].xxxw + tmp1;
                }
                o.sv_target = tmp1;
                return o;
            }
            
            ENDCG
        }
    }
}


