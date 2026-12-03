Shader "OwlchemyVR/Aurora" {
    Properties {
        _MainTex ("Pattern", 2D) = "white" {}
        _PatSharp ("Pattern Sharpness", Float) = 1
        _Xscroll ("X Pattern Scroll", Float) = 0
        _Yscroll ("Y Pattern Scroll", Float) = 0
        _Noise ("Noise", 2D) = "white" {}
        _XNscroll ("X Noise Scroll", Float) = 0
        _YNscroll ("Y Noise Scroll", Float) = 0
        _NoisePower ("Noise Power", Float) = 0.2
        _Noise2 ("Brightness Noise", 2D) = "white" {}
        _XNscroll2 ("X Noise Scroll 2", Float) = 0
        _YNscroll2 ("Y Noise Scroll 2", Float) = 0
        _NoisePower2 ("Noise Power", Float) = 0.2
        _TopY ("Top Y", Float) = 500
        _BottomY ("Bottom Y", Float) = 0
        _TopColor ("Top Color", Color) = (1, 1, 1, 1)
        _MidColor ("Middle Color", Color) = (1, 1, 1, 1)
        _BottomColor ("Bottom Color", Color) = (1, 1, 1, 1)
        _Color ("Color", Color) = (1, 1, 1, 1)
        _TimeScale ("Time Scale", Float) = 1
    }
    SubShader {
        LOD 100
        Pass {
            Name ""
            LOD 100
            CGPROGRAM
            #pragma vertex vert
            #pragma fragment frag
            #pragma target 3.0
            #include "UnityCG.cginc"
            float4 _MainTex_ST;
            float4 _Noise_ST;
            float4 _Noise2_ST;
            float _PatSharp;
            float _NoisePower;
            float _Xscroll;
            float _Yscroll;
            float _XNscroll;
            float _YNscroll;
            float _TimeScale;
            sampler2D _Noise;
            sampler2D _MainTex;
            struct appdata
            {
                float4 vertex : POSITION;
                float2 texcoord : TEXCOORD;
                float4 color : COLOR;
            };
            struct v2f
            {
                float2 texcoord : TEXCOORD;
                float2 texcoord1 : TEXCOORD1;
                float2 texcoord2 : TEXCOORD2;
                float4 position : SV_POSITION;
                float4 color : COLOR;
                float4 texcoord3 : TEXCOORD3;
            };
            
            v2f vert(appdata v)
            {
                v2f o;
                float4 tmp0;
                float4 tmp1;
                o.texcoord.xy = v.texcoord.xy * _MainTex_ST.xy + _MainTex_ST.zw;
                o.texcoord1.xy = v.texcoord.xy * _Noise_ST.xy + _Noise_ST.zw;
                o.texcoord2.xy = v.texcoord.xy * _Noise2_ST.xy + _Noise2_ST.zw;
                tmp0 = v.vertex.yyyy * unity_ObjectToWorld._m01_m11_m21_m31;
                tmp0 = unity_ObjectToWorld._m00_m10_m20_m30 * v.vertex.xxxx + tmp0;
                tmp0 = unity_ObjectToWorld._m02_m12_m22_m32 * v.vertex.zzzz + tmp0;
                tmp1 = tmp0 + unity_ObjectToWorld._m03_m13_m23_m33;
                o.texcoord3 = unity_ObjectToWorld._m03_m13_m23_m33 * v.vertex.wwww + tmp0;
                tmp0 = tmp1.yyyy * unity_MatrixVP._m01_m11_m21_m31;
                tmp0 = unity_MatrixVP._m00_m10_m20_m30 * tmp1.xxxx + tmp0;
                tmp0 = unity_MatrixVP._m02_m12_m22_m32 * tmp1.zzzz + tmp0;
                o.position = unity_MatrixVP._m03_m13_m23_m33 * tmp1.wwww + tmp0;
                o.color = v.color;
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
                tmp0.x = _YNscroll * _Time.x;
                tmp0.w = tmp0.x * _TimeScale;
                tmp1.xyz = float3(_Xscroll.x, _Yscroll.x, _XNscroll.x) * _Time.xxx;
                tmp0.x = tmp1.x * _TimeScale;
                tmp0.xy = tmp0.xw + inp.texcoord1.xy;
                tmp0 = tex2D(_Noise, tmp0.xy);
                tmp0.xy = tmp0.xx * _NoisePower.xx + inp.texcoord.xy;
                tmp0.xy = tmp1.yz * _TimeScale.xx + tmp0.xy;
                tmp0 = tex2D(_MainTex, tmp0.xy);
                tmp0 = log(tmp0);
                tmp0 = tmp0 * _PatSharp.xxxx;
                tmp0 = pow(2.0, tmp0);
                tmp1.x = inp.texcoord.x - 1.0;
                tmp1.x = saturate(tmp1.x * -4.0);
                tmp1.y = tmp1.x * -2.0 + 3.0;
                tmp1.x = tmp1.x * tmp1.x;
                tmp1.x = tmp1.x * tmp1.y;
                o.sv_target = tmp0 * tmp1.xxxx;
                return o;
            }
            
            ENDCG
        }
    }
}


