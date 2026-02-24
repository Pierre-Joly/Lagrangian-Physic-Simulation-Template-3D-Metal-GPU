#ifndef Common_h
#define Common_h

#include <simd/simd.h>

typedef enum BufferIndices {
    VertexBuffer = 0,
    UniformsBuffer = 1,
    PositionsBuffer = 2,
    VelocitiesBuffer = 3,
    ParticleSizeBuffer = 4,
    ForcesBuffer = 5,
    DTBuffer = 6,
    NumParticlesBuffer = 7,
    SeedBuffer = 8
} BufferIndices;

typedef struct {
    vector_float2 position;
} VertexIn;

typedef struct {
    matrix_float4x4 viewMatrix;
    matrix_float4x4 projectionMatrix;
} Uniforms;

#endif /* Common_h */
