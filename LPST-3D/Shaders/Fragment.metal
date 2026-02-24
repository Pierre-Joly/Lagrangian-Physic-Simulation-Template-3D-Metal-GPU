#include <metal_stdlib>
using namespace metal;

#include "Common.h"
#include "ShaderDefs.h"

fragment float4 fragment_main(VertexOut in [[stage_in]])
{
    float4 color = float4(in.color, 1);
    
    return color;
}
