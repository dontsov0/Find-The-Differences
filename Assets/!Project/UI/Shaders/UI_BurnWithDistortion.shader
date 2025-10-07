Shader "Custom/UIBurnEffect"
{
    Properties
    {
        _MainTex ("Main Texture", 2D) = "white" {}
        _BurnNoiseTex ("Burn Noise Texture", 2D) = "white" {}
        _DissolveAmount ("Dissolve Amount", Range(0,1)) = 0.5
        _EdgeWidth ("Edge Width", Range(0,1)) = 0.1
        _EdgeColor ("Edge Color", Color) = (1, 0.5, 0, 1)
        _Softness ("Softness", Range(0,1)) = 0.1
        _NoiseSpeed ("Noise Speed", Vector) = (0.1, 0.1, 0, 0)
        _NoiseTiling ("Noise Tiling", Vector) = (1, 1, 0, 0)
    }

    SubShader
    {
        Tags { "Queue"="Transparent" "RenderType"="Transparent" "IgnoreProjector"="True" "PreviewType"="Plane" }
        Blend SrcAlpha OneMinusSrcAlpha
        Cull Off
        ZWrite Off

        Pass
        {
            CGPROGRAM
            #pragma vertex vert
            #pragma fragment frag
            #include "UnityCG.cginc"

            sampler2D _MainTex;
            sampler2D _BurnNoiseTex;

            float _DissolveAmount;
            float _EdgeWidth;
            float4 _EdgeColor;
            float _Softness;
            float4 _NoiseSpeed;
            float4 _NoiseTiling;

            struct appdata
            {
                float4 vertex : POSITION;
                float2 uv : TEXCOORD0;
                float4 color : COLOR;
            };

            struct v2f
            {
                float2 uv : TEXCOORD0;
                float2 uvNoise : TEXCOORD1;
                float4 color : COLOR;
                float4 pos : SV_POSITION;
            };

            v2f vert(appdata v)
            {
                v2f o;
                o.pos = UnityObjectToClipPos(v.vertex);
                o.uv = v.uv;
                o.uvNoise = v.uv * _NoiseTiling.xy + _Time.y * _NoiseSpeed.xy;
                o.color = v.color;
                return o;
            }

            fixed4 frag(v2f i) : SV_Target
            {
                float noise = tex2D(_BurnNoiseTex, i.uvNoise).r;
                float dissolve = smoothstep(_DissolveAmount - _Softness, _DissolveAmount + _Softness, noise);

                float edge = smoothstep(_DissolveAmount - _EdgeWidth, _DissolveAmount, noise)
                           - smoothstep(_DissolveAmount, _DissolveAmount + _EdgeWidth, noise);

                fixed4 baseColor = tex2D(_MainTex, i.uv) * i.color;
                float3 finalColor = lerp(baseColor.rgb, _EdgeColor.rgb, edge);

                return fixed4(finalColor, baseColor.a * dissolve);
            }
            ENDCG
        }
    }
}
