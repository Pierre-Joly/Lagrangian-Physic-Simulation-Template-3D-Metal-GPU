import MetalKit

class PhysicRenderPass {
    // Pipeline state objects
    var initializationPSO: MTLComputePipelineState
    var forcePSO: MTLComputePipelineState
    var integrationPSO: MTLComputePipelineState
    
    // Buffers
    var positionsBuffer: MTLBuffer
    var velocitiesBuffer: MTLBuffer
    var forcesBuffer: MTLBuffer
    
    // Parameters
    var particleSize: Float
    var dtValue: Float
    var substeps: Int
    let device: MTLDevice
    let commandQueue: MTLCommandQueue
    let camera: ArcballCamera
    
    // Constants
    let particleNumber: Int
    let threadgroupSize: MTLSize
    let threadgroupCount: MTLSize
    let seed: uint2
    
    init(device: MTLDevice, commandQueue: MTLCommandQueue, particleNumber: Int, camera: ArcballCamera, particleSize: Float, dtValue: Float, substeps: Int) {
        
        // Constants
        self.particleNumber = particleNumber
        self.particleSize = particleSize
        self.dtValue = dtValue
        self.substeps = max(1, substeps)
        self.device = device
        self.commandQueue = commandQueue
        self.camera = camera
        
        let seed64: UInt64 = 0x12345678ABCDEF00
        self.seed = uint2(
            UInt32(seed64 & 0xffffffff),
            UInt32(seed64 >> 32)
        )

        // Create compute pipeline states
        self.initializationPSO = PipelineStates.createComputePSO(function: "initialization")
        self.forcePSO = PipelineStates.createComputePSO(function: "force")
        self.integrationPSO = PipelineStates.createComputePSO(function: "integration")
        
        // Buffers
        guard
            let positionsBuffer = device.makeBuffer(length: particleNumber * MemoryLayout<float3>.stride, options: .storageModePrivate),
            let velocitiesBuffer = device.makeBuffer(length: particleNumber * MemoryLayout<float3>.stride, options: .storageModePrivate),
            let forcesBuffer = device.makeBuffer(length: particleNumber * MemoryLayout<float3>.stride, options: .storageModePrivate)
        else {
            fatalError("Failed to create one or more buffers")
        }
        
        // Assign position and velocity buffers
        self.positionsBuffer = positionsBuffer
        self.velocitiesBuffer = velocitiesBuffer
        self.forcesBuffer = forcesBuffer
        
        // Threading
        self.threadgroupSize  = MTLSize(width: 256, height: 1, depth: 1)
        let groups = (particleNumber + threadgroupSize.width - 1) / threadgroupSize.width
        self.threadgroupCount = MTLSize(width: groups, height: 1, depth: 1)
        
        // Initialize positions
        self.initialization(device: device, commandQueue: commandQueue, camera: camera)
    }
    
    func initialization(device: MTLDevice, commandQueue: MTLCommandQueue, camera: ArcballCamera) {
        // Create a command buffer
        guard let commandBuffer = commandQueue.makeCommandBuffer(),
              let encoder = commandBuffer.makeComputeCommandEncoder() else {
            fatalError("Failed to create command buffer or compute encoder")
        }
        
        // Set the compute pipeline state
        encoder.setComputePipelineState(self.initializationPSO)
        
        // Set buffers
        encoder.setBuffer(self.positionsBuffer, offset: 0, index: PositionsBuffer.index)
        encoder.setBuffer(self.velocitiesBuffer, offset: 0, index: VelocitiesBuffer.index)
        
        // Set constants sending
        var numParticles = UInt32(self.particleNumber)
        encoder.setBytes(&numParticles, length: MemoryLayout<UInt32>.stride, index: NumParticlesBuffer.index)
        var seed = self.seed
        encoder.setBytes(&seed, length: MemoryLayout<uint2>.stride, index: SeedBuffer.index)
        
        // Dispatch threads
        encoder.dispatchThreadgroups(self.threadgroupCount, threadsPerThreadgroup: self.threadgroupSize)
        encoder.endEncoding()

        // Commit and wait for completion
        commandBuffer.commit()
        commandBuffer.waitUntilCompleted()
    }
    
    func draw(commandBuffer: MTLCommandBuffer) {
        let steps = max(1, substeps)
        for _ in 0..<steps {
            runPhysicsStep(commandBuffer: commandBuffer)
        }
    }

    private func runPhysicsStep(commandBuffer: MTLCommandBuffer) {
        guard let encoder = commandBuffer.makeComputeCommandEncoder() else {
            fatalError("Failed to create compute command buffer")
        }

        // Bind Buffers
        // Constants
        var numParticles = UInt32(self.particleNumber)
        encoder.setBytes(&numParticles, length: MemoryLayout<UInt32>.stride, index: NumParticlesBuffer.index)
        var dtValue = self.dtValue
        encoder.setBytes(&dtValue, length: MemoryLayout<Float>.stride, index: DTBuffer.index)

        // Physics
        encoder.setBuffer(self.positionsBuffer, offset: 0, index: PositionsBuffer.index)
        encoder.setBuffer(self.velocitiesBuffer, offset: 0, index: VelocitiesBuffer.index)
        encoder.setBuffer(self.forcesBuffer, offset: 0, index: ForcesBuffer.index)
        
        // Force computation
        encoder.setComputePipelineState(self.forcePSO)
        encoder.dispatchThreadgroups(self.threadgroupCount, threadsPerThreadgroup: self.threadgroupSize)
        
        // Integration
        encoder.setComputePipelineState(self.integrationPSO)
        encoder.dispatchThreadgroups(self.threadgroupCount, threadsPerThreadgroup: self.threadgroupSize)
        
        encoder.endEncoding()
    }

}

extension PhysicRenderPass {
    func updateParticleSize(_ value: Float) {
        particleSize = value
    }
    
    func updateDT(_ value: Float) {
        dtValue = value
    }
    
    func updateSubsteps(_ value: Int) {
        substeps = max(1, value)
    }
}
