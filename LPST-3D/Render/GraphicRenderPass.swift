import MetalKit

struct GraphicRenderPass {
    var device: MTLDevice
    var descriptor: MTLRenderPassDescriptor?
    var graphicPSO: MTLRenderPipelineState!
    var vertexFunction: MTLFunction!
    
    var quad: QuadModel
    
    // Buffer coming from PhysicRenderPass
    var positionsBuffer: MTLBuffer
    var velocitiesBuffer: MTLBuffer
    
    // Constant
    var particleNumber: Int
    var uniforms: Uniforms
    var particleSize: Float
        
    init(view: MTKView, device: MTLDevice, physicPass: PhysicRenderPass, quad: QuadModel, camera: ArcballCamera, particleSize: Float) {
            self.device = device

            // Create the pipeline state and retrieve the vertex function
            let (pso, vertexFunc) = PipelineStates.createGraphicPSO(colorPixelFormat: view.colorPixelFormat)
            self.graphicPSO = pso
            self.vertexFunction = vertexFunc
            
            // Retrieve buffers from the physics simulation
            self.positionsBuffer = physicPass.positionsBuffer
            self.velocitiesBuffer = physicPass.velocitiesBuffer
            self.particleNumber = physicPass.particleNumber
            
            // Quad vertex model
            self.quad = quad
        
            // Create uniforms
            var uniforms = Uniforms()
            uniforms.projectionMatrix = camera.projectionMatrix
            uniforms.viewMatrix = camera.viewMatrix
            self.uniforms = uniforms
            
            self.particleSize = particleSize
        }
    
    func draw(commandBuffer: MTLCommandBuffer) {
        guard let descriptor = descriptor else { return }

        guard let renderEncoder = commandBuffer.makeRenderCommandEncoder(descriptor: descriptor) else {
            return
        }
        renderEncoder.setRenderPipelineState(self.graphicPSO)

        var uniforms = self.uniforms
        renderEncoder.setVertexBytes(&uniforms, length: MemoryLayout<Uniforms>.stride, index: UniformsBuffer.index)
        var particleSize = self.particleSize
        renderEncoder.setVertexBytes(&particleSize, length: MemoryLayout<Float>.stride, index: ParticleSizeBuffer.index)
        renderEncoder.setVertexBuffer(quad.vertexBuffer, offset: 0, index: VertexBuffer.index)
        
        renderEncoder.setVertexBuffer(positionsBuffer, offset: 0, index: PositionsBuffer.index)
        renderEncoder.setVertexBuffer(velocitiesBuffer, offset: 0, index: VelocitiesBuffer.index)

        renderEncoder.drawPrimitives(type: .triangleStrip,
                                     vertexStart: 0,
                                     vertexCount: 4,
                                     instanceCount: particleNumber)
        renderEncoder.endEncoding()
    }

}

extension GraphicRenderPass {
    mutating func updateParticleSize(_ size: Float) {
        particleSize = size
    }
    
    mutating func updateCamera(_ camera: ArcballCamera) {
        uniforms.viewMatrix = camera.viewMatrix
        uniforms.projectionMatrix = camera.projectionMatrix
    }
}
