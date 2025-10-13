Shader "DarkSun/Sparcle-UI"
{
    Properties
    {
        _MainTex ("Sprite Texture", 2D) = "white" {}
        _Color ("Tint", Color) = (1,1,1,1)
        [Space(25)]
        _GradientStart("Gradient Start", Float) = 0.5
        _GradientWidth("Gradient Width", Float) = 0.1

        [Space(25)]
        _StencilComp ("Stencil Comparison", Float) = 8
        _Stencil ("Stencil ID", Float) = 0
        _StencilOp ("Stencil Operation", Float) = 0
        _StencilWriteMask ("Stencil Write Mask", Float) = 255
        _StencilReadMask ("Stencil Read Mask", Float) = 255
        [HideInInspector] _BlendSrcMultiplier ("Blend Src Multiplier", Float) = 1
        [HideInInspector] _BlendDstMultiplier ("Blend Dst Multiplier", Float) = 1

        _ColorMask ("Color Mask", Float) = 15

        [Toggle(UNITY_UI_ALPHACLIP)] _UseUIAlphaClip ("Use Alpha Clip", Float) = 0
        [Toggle(GAMMA_CORRECTION)] _UseGammaCorrection ("Use Gamma Correction", Float) = 0
    }
    SubShader
    {
        Tags
        {
            "Queue"="Transparent"
            "IgnoreProjector"="True"
            "RenderType"="Transparent"
            "PreviewType"="Plane"
            "CanUseSpriteAtlas"="True"
        }

        Stencil
        {
            Ref [_Stencil]
            Comp [_StencilComp]
            Pass [_StencilOp]
            ReadMask [_StencilReadMask]
            WriteMask [_StencilWriteMask]
        }

        Cull Off
        Lighting Off
        ZWrite Off
        ZTest [unity_GUIZTestMode]
        Blend [_BlendSrcMultiplier] [_BlendDstMultiplier]
        ColorMask [_ColorMask]

        Pass
        {
            Name "DarkSun-UI"
        CGPROGRAM
            #pragma vertex vert
            #pragma fragment frag
            #pragma target 2.0

            #include "UnityCG.cginc"
            #include "UnityUI.cginc"

            #pragma multi_compile_local _ UNITY_UI_CLIP_RECT
            #pragma multi_compile_local _ UNITY_UI_ALPHACLIP
            #pragma multi_compile_local _ BLEND_WITH_MULTIPLICATION
            #pragma multi_compile_local _ BLEND_WITH_CONDITION

            struct appdata_t
            {
                float4 vertex   : POSITION;
                float4 color    : COLOR;
                float2 texcoord : TEXCOORD0;
                UNITY_VERTEX_INPUT_INSTANCE_ID
            };

            struct v2f
            {
                float4 vertex   : SV_POSITION;
                fixed4 color    : COLOR;
                float2 texcoord  : TEXCOORD0;
                float4 worldPosition : TEXCOORD1;
                UNITY_VERTEX_OUTPUT_STEREO
            };

            sampler2D _MainTex;
            fixed4 _Color;
            fixed4 _TextureSampleAdd;
            float4 _ClipRect;
            float4 _MainTex_ST;
            float _GradientStart, _GradientWidth;

            half to_gamma(half c)
            {
                if (c > 1.0)
                    c = 1.0;
                else if (c < 0.0)
                    c = 0.0;
                else if (c < 0.0031308)
                    c = 12.92 * c;
                else
                    c = 1.055 * pow(c, 1.0/2.4) - 0.055;
                   
                return c;
            }

            half to_linear(half c)
            {
                if (c <= 0.04045)
                    c = c / 12.92;
                else
                    c = pow((c + 0.055) / 1.055, 2.4);    
                return c;
            }

            v2f vert(appdata_t v)
            {
                v2f OUT;
                UNITY_SETUP_INSTANCE_ID(v);
                UNITY_INITIALIZE_VERTEX_OUTPUT_STEREO(OUT);
                OUT.worldPosition = v.vertex;
                OUT.vertex = UnityObjectToClipPos(OUT.worldPosition);

                OUT.texcoord = TRANSFORM_TEX(v.texcoord, _MainTex);

                OUT.color = v.color *_Color;
                return OUT;
            }

            fixed4 frag(v2f IN) : SV_Target
            {
                
                half4 color = (tex2D(_MainTex, IN.texcoord) + _TextureSampleAdd);
                color = lerp(color * IN.color, color * max(max(IN.color.r, IN.color.g), IN.color.b), smoothstep(_GradientStart, _GradientStart + _GradientWidth, color.a));

                #ifdef UNITY_UI_CLIP_RECT
                color.a *= UnityGet2DClipping(IN.worldPosition.xy, _ClipRect);
                #endif

                #ifdef UNITY_UI_ALPHACLIP
                clip (color.a - 0.001);
                #endif

                #if BLEND_WITH_MULTIPLICATION

                    #ifdef BLEND_WITH_CONDITION
                        color = max(color, float4(1,1,1,1)-saturate(color.a));
                    #else
                        color = color * saturate(color.a);
                    #endif

                #else
                    color = color;
                #endif

                #if GAMMA_CORRECTION
                color.r = to_gamma(color.r);
                color.g = to_gamma(color.g);
                color.b = to_gamma(color.b);
                color.a = to_linear(color.a);
                #endif
                
                return color;
            }
        ENDCG
        }
    }
    CustomEditor "UIEditiveEditor"
}
