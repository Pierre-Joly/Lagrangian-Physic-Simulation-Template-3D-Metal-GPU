import SwiftUI

struct SimulationSurface: View {
    let containerSize: CGSize
    @Binding var particleSize: Float
    @Binding var particleCount: Int
    @Binding var isRunning: Bool
    @Binding var restartToken: Int
    @Binding var dtValue: Float
    @Binding var substeps: Int

    var body: some View {
        MetalView(
            particleSize: $particleSize,
            particleCount: $particleCount,
            isRunning: $isRunning,
            restartToken: $restartToken,
            dtValue: $dtValue,
            substeps: $substeps
        )
        .aspectRatio(1, contentMode: .fit)
        .frame(
            minWidth: min(520, containerSize.width * 0.6),
            maxWidth: .infinity,
            minHeight: min(520, containerSize.height * 0.7),
            maxHeight: .infinity
        )
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .stroke(Color.white.opacity(0.2), lineWidth: 2)
        )
        .shadow(color: Color.black.opacity(0.25), radius: 18, x: 0, y: 10)
    }
}
