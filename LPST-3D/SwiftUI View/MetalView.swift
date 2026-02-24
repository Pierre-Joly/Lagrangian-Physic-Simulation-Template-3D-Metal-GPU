import SwiftUI
import MetalKit

struct MetalView: View {
    @State private var metalView = MTKView()
    @State private var renderer: Renderer?
    @Binding var particleSize: Float
    @Binding var particleCount: Int
    @Binding var isRunning: Bool
    @Binding var restartToken: Int
    @Binding var dtValue: Float
    @Binding var substeps: Int

    var body: some View {
        MetalViewRepresentable(metalView: $metalView)
            .onAppear {
                renderer = Renderer(
                    metalView: metalView,
                    particleNumber: particleCount,
                    particleSize: particleSize,
                    dtValue: dtValue,
                    substeps: substeps,
                )
                renderer?.isPaused = !isRunning
            }
            .onChange(of: particleCount) { _, newValue in
                metalView.delegate = nil
                renderer = Renderer(
                    metalView: metalView,
                    particleNumber: newValue,
                    particleSize: particleSize,
                    dtValue: dtValue,
                    substeps: substeps,
                )
                renderer?.isPaused = !isRunning
            }
            .onChange(of: particleSize) { _, newValue in
                renderer?.updateParticleSize(newValue)
            }
            .onChange(of: isRunning) { _, newValue in
                renderer?.isPaused = !newValue
            }
            .onChange(of: restartToken) { _, _ in
                renderer?.resetSimulation()
            }
            .onChange(of: dtValue) { _, newValue in
                renderer?.updateDT(newValue)
            }
            .onChange(of: substeps) { _, newValue in
                renderer?.updateSubsteps(newValue)
            }
    }
}

typealias ViewRepresentable = NSViewRepresentable

struct MetalViewRepresentable: ViewRepresentable {
  @Binding var metalView: MTKView

  func makeNSView(context: Context) -> some NSView {
    InputController.shared.setInteractionView(metalView)
    return metalView
  }
  func updateNSView(_ uiView: NSViewType, context: Context) {
    updateMetalView()
  }

  func updateMetalView() {
  }
}
