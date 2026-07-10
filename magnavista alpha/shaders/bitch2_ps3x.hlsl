sampler sScene : register(s0);
sampler sOverlay : register(s1);

// C0.x = Time
// C0.y = Intensity
float4 C0 : register(c0);

struct PS_INPUT {
    float2 UV : TEXCOORD0;
};

static const float2 offsets[8] = {
    float2(-1.0,  1.0), float2(0.0,  1.0), float2(1.0,  1.0),
    float2(-1.0,  0.0),                    float2(1.0,  0.0),
    float2(-1.0, -1.0), float2(0.0, -1.0), float2(1.0, -1.0)
};

float4 CA(sampler tex, float2 uv)
{
    float strength = 0.01 * C0.y; 
    
    float r = tex2D(tex, uv + float2(0.0, strength)).r;
    float4 center = tex2D(tex, uv);
    float b = tex2D(tex, uv + float2(0.0, -strength)).b;
    
    return float4(r, center.g, b, center.a);
}

float4 Sharpen(sampler tex, float2 uv)
{
    float strength = 0.0075 * C0.y; 
    float4 accum = float4(0.0, 0.0, 0.0, 0.0);
    
    [loop]
    for (int i = 0; i < 8; i++)
    {
        accum += CA(tex, uv + offsets[i] * strength);
    }
    
    float4 finalColor = accum / 8.0;
    float mixFactor = -2.0 * C0.y;
    
    finalColor.rgb = lerp(tex2D(tex, uv).rgb, finalColor.rgb, mixFactor);
    
    return finalColor;
}

float4 Blur(sampler tex, float2 uv)
{
    float strength = 0.0025 * C0.y; 
    float4 accum = float4(0.0, 0.0, 0.0, 0.0);
    
    [loop]
    for (int i = 0; i < 8; i++)
    {
        accum += Sharpen(tex, uv + offsets[i] * strength);
    }
    
    return accum / 8.0;
}

float2 DistortUV(float2 uv)
{
    float offs = tex2D(sOverlay, float2(C0.x, uv.y * 0.5)).r;
    offs -= 0.5;
    offs *= 2.0;
    offs *= 0.0025;
    
    offs *= C0.y; 
    uv.x += offs;
    
    return uv;
}

float4 ColourCorrect(float4 col)
{
    float3 originalRGB = col.rgb;
    
    col.rgb += 0.1;
    col.rgb = clamp(col.rgb, float3(0.0, 0.0, 0.0), float3(1.0, 1.0, 1.0));
    col.rgb = pow(col.rgb, float3(0.8, 0.8, 0.8));
    col.rgb /= 1.5;
    col.rgb = clamp(col.rgb, float3(0.0, 0.0, 0.0), float3(1.0, 1.0, 1.0));
    
    // Multiply intensity by alpha to prevent empty background from turning grey
    col.rgb = lerp(originalRGB, col.rgb, C0.y * col.a); 
    
    return col;
}

float4 Finalize(float4 col, float2 uv)
{
    float3 originalRGB = col.rgb;
    
    float bars = tex2D(sOverlay, float2(C0.x, uv.y * 0.1)).g;
    col.rgb += float3(bars, bars, bars) * float3(0.05, 0.01, 0.005);
    
    float n = tex2D(sOverlay, uv * 0.45 + (C0.x * tex2D(sOverlay, float2(C0.x, C0.x)).r)).b;
    n *= 0.05;
    
    float3 finalizedRGB = (col.rgb * n) + col.rgb / 1.1;
    
    col.rgb = lerp(originalRGB, finalizedRGB, C0.y * col.a);
    
    return col;
}

float4 main(PS_INPUT input) : COLOR0
{
    float2 uv = input.UV;
    
    uv = DistortUV(uv);
    
    float4 colour = Blur(sScene, uv);
    colour = ColourCorrect(colour);
    colour = Finalize(colour, uv);
    
    return colour;
}