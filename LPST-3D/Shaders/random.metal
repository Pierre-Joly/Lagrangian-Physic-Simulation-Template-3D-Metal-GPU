#include <metal_stdlib>
using namespace metal;

#ifndef RANDOM_METAL
#define RANDOM_METAL

// ============================================================
// Philox-4x32-10 - Uniform distribution
// ============================================================

static inline uint2 mul_lohi(uint a, uint b)
{
    ulong p = (ulong)a * (ulong)b;
    return uint2((uint)p, (uint)(p >> 32));
}

static inline uint4 philox_round(uint4 ctr, uint2 key)
{
    constexpr uint M0 = 0xD2511F53u;
    constexpr uint M1 = 0xCD9E8D57u;

    uint2 p0 = mul_lohi(M0, ctr.x);
    uint2 p1 = mul_lohi(M1, ctr.z);

    uint4 out;
    out.x = p1.y ^ ctr.y ^ key.x;
    out.y = p1.x;
    out.z = p0.y ^ ctr.w ^ key.y;
    out.w = p0.x;

    return out;
}

static inline uint2 philox_bumpkey(uint2 key)
{
    key.x += 0x9E3779B9u;
    key.y += 0xBB67AE85u;
    return key;
}

static inline uint4 philox4x32_10(uint4 ctr, uint2 key)
{
    for (int i = 0; i < 10; ++i)
    {
        ctr = philox_round(ctr, key);
        key = philox_bumpkey(key);
    }
    return ctr;
}

// ============================================================
// Integer → Uniform Float Conversion
// ============================================================

static inline float u32_to_uniform01(uint x)
{
    uint mant = x >> 8;                       // keep high 24 bits
    return (float)mant * (1.0f / 16777216.0f); // 2^24
}

static inline float4 rng4(uint2 seed, uint id, uint step, uint draw)
{
    uint4 ctr = uint4(id, step, draw, 0u);
    uint4 r = philox4x32_10(ctr, seed);

    return float4(
        u32_to_uniform01(r.x),
        u32_to_uniform01(r.y),
        u32_to_uniform01(r.z),
        u32_to_uniform01(r.w)
    );
}

// ============================================================
// Convenience Helpers
// ============================================================

static inline float rng1(uint2 seed, uint id, uint step, uint draw)
{
    return rng4(seed, id, step, draw).x;
}

static inline float2 rng2(uint2 seed, uint id, uint step, uint draw)
{
    return rng4(seed, id, step, draw).xy;
}

static inline float3 rng3(uint2 seed, uint id, uint step, uint draw)
{
    return rng4(seed, id, step, draw).xyz;
}

#endif
