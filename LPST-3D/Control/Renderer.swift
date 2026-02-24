import MetalKit

class Renderer: NSObject {
    static var device: MTLDevice!
    static var commandQueue: MTLCommandQueue!
    static var library: MTLLibrary!
    
    // Camera
    var camera = ArcballCamera()
    
    // Parameter
    let particleNumber: Int
    var isPaused: Bool = false
    var particleSize: Float
    var dtValue: Float
    var substeps: Int
    
    // Render Pass
    var physicRenderPass: PhysicRenderPass
    var graphicRenderPass: GraphicRenderPass
    
    // Model
    var quadModel: QuadModel
    
    // Time
    var lastTime: Double
    
    init(metalView: MTKView, particleNumber: Int, particleSize: Float, dtValue: Float, substeps: Int) {
        self.particleNumber = particleNumber
        self.particleSize = particleSize
        self.dtValue = dtValue
        self.substeps = substeps
        // Create the device and command queue
        guard
            let device = MTLCreateSystemDefaultDevice(),
            let commandQueue = device.makeCommandQueue()
        else { fatalError("GPU not available") }
        
        Self.device = device
        Self.commandQueue = commandQueue
        metalView.device = device

        // Create the shader function library
        let library = device.makeDefaultLibrary()
        Self.library = library
        
        // Mesh Model
        self.quadModel = QuadModel(device: device)
        
        // Camera
        self.camera.target = [0, 0, 0]
        self.camera.distance = 25
        self.camera.orientation = quat(angle: .pi / 8, axis: float3(1, 0, 0))
        self.camera.update(deltaTime: 0)
        
        // Time
        lastTime = CFAbsoluteTimeGetCurrent()
        
        // Render Pass
        self.physicRenderPass = PhysicRenderPass(device: Self.device,
                                                 commandQueue: Self.commandQueue,
                                                 particleNumber: self.particleNumber,
                                                 camera: self.camera,
                                                 particleSize: particleSize,
                                                 dtValue: dtValue,
                                                 substeps: substeps)
        
        self.graphicRenderPass = GraphicRenderPass(view: metalView,
                                                   device: device,
                                                   physicPass: self.physicRenderPass,
                                                   quad: quadModel,
                                                   camera: self.camera,
                                                   particleSize: particleSize)

        super.init()
        
        metalView.clearColor = MTLClearColor(
            red: 0,
            green: 0,
            blue: 0,
            alpha: 1.0)

        metalView.delegate = self
        mtkView(
            metalView,
            drawableSizeWillChange: metalView.drawableSize)
        }
}

extension Renderer: MTKViewDelegate {
    func mtkView(
        _ view: MTKView,
        drawableSizeWillChange size: CGSize)
    {
        camera.update(size: size)
    }

    func draw(in view: MTKView) {
        // set up command
        guard
            let commandBuffer = Self.commandQueue.makeCommandBuffer(),
            let descriptor = view.currentRenderPassDescriptor
            else { return }
        
        // Time
        let (deltaTime, newTime) = computeTime(lastTime)
        lastTime = newTime

        // Camera
        camera.update(deltaTime: deltaTime)
        graphicRenderPass.updateCamera(camera)
        
        // Physic computation
        if !isPaused {
            physicRenderPass.draw(commandBuffer: commandBuffer)
        }
        
        // Graphic rendering
        graphicRenderPass.descriptor = descriptor
        graphicRenderPass.draw(commandBuffer: commandBuffer)
        
        // Finish the frame
        guard let drawable = view.currentDrawable
            else { return }
        
        commandBuffer.present(drawable)
        commandBuffer.commit()
    }
}

extension Renderer {
    func resetSimulation() {
        physicRenderPass.initialization(
            device: Self.device,
            commandQueue: Self.commandQueue,
            camera: camera
        )
    }

    func updateParticleSize(_ value: Float) {
        particleSize = value
        physicRenderPass.updateParticleSize(value)
        graphicRenderPass.updateParticleSize(value)
    }

    func updateDT(_ value: Float) {
        dtValue = value
        physicRenderPass.updateDT(value)
    }

    func updateSubsteps(_ value: Int) {
        substeps = value
        physicRenderPass.updateSubsteps(value)
    }
    
    func computeTime(_ lastTime: Double) -> (deltaTime: Float, currentTime: Double) {
        let currentTime = CFAbsoluteTimeGetCurrent()
        let deltaTime = Float(currentTime - lastTime)
        
        return (deltaTime, currentTime)
    }
}
