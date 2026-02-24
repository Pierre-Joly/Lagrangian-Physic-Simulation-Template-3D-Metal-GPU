#include <metal_stdlib>
using namespace metal;

#include "Common.h"
#include "Kernel.h"

kernel void integration(device float3 *positions [[buffer(PositionsBuffer)]],
                      device float3 *velocities [[buffer(VelocitiesBuffer)]],
                      device const float3 *forces [[buffer(ForcesBuffer)]],
                      constant const float &dtValue [[buffer(DTBuffer)]],
                      constant const uint &numParticles [[buffer(NumParticlesBuffer)]],
                      uint id [[thread_position_in_grid]]) {
    if (id >= numParticles) return;
    
    positions[id] = positions[id] + dtValue * velocities[id];
    velocities[id] = velocities[id] + dtValue * forces[id];
}
