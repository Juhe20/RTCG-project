
Shader "Custom/URP/Sine Vertex Displacement"
{
    Properties
    {
        _Frequency("Frequency", Float) = 20
        _Speed("Speed", Float) = 0.5
        _Amplitude("Amplitude", Float) = 0.1
        _Axis("Axis", Vector) = (0.1, 1, 0.1, 0)
        _Color("Color", Color) = (0.23, 0.95, 0.33, 1)
    }

    SubShader
    {
        Tags
        {
            "RenderPipeline"="UniversalPipeline"
            "RenderType"="Opaque"
            "Queue"="Geometry"
        }

        Pass
        {
            Tags { "LightMode"="UniversalForward" }

            HLSLPROGRAM
            #pragma vertex vert
            #pragma fragment frag

            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"

            CBUFFER_START(UnityPerMaterial)
                float _Frequency;
                float _Speed;
                float _Amplitude;
                float4 _Axis;
                float4 _Color;
            CBUFFER_END

            struct Attributes
            {
                float4 positionOS : POSITION;
                float2 uv : TEXCOORD0;
            };

            struct Varyings
            {
                float4 positionCS : SV_POSITION;
                float2 uv : TEXCOORD0;
            };

            Varyings vert(Attributes v)
            {
                Varyings o;

                float time = _Speed * _Time.y * 200;

                float4 sineWave =
                    sin(time + v.positionOS * _Frequency) * _Amplitude;

                float3 waveX = sineWave.xyz * _Axis.x;
                float3 waveY = sineWave.xyz * _Axis.y;
                float3 waveZ = sineWave.xyz * _Axis.z;

                float3 modifiedPosition = float3(
                    v.positionOS.x + waveX.x,
                    v.positionOS.y + waveY.y,
                    v.positionOS.z + waveZ.z
                );

                o.positionCS = TransformObjectToHClip(modifiedPosition);
                o.uv = v.uv;

                return o;
            }

            half4 frag(Varyings i) : SV_Target
            {
                return _Color;
            }

            ENDHLSL
        }
    }
}
