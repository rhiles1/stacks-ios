import SwiftUI
import SceneKit

struct GameView: View {
    @StateObject private var game = StackGame()

    var body: some View {
        ZStack {
            SceneContainer(scene: game.scene, pov: game.cameraNode)
                .ignoresSafeArea()

            scoreHeader
            overlay
        }
        .background(Color(red: 0.816, green: 0.796, blue: 0.780))
        .ignoresSafeArea()
        .contentShape(Rectangle())
        .onTapGesture { game.primaryAction() }
        .accessibilityElement()
        .accessibilityIdentifier("playSurface")
        .accessibilityAddTraits(.isButton)
        .accessibilityLabel(accessibilityLabel)
        .accessibilityValue("Score \(game.score)")
        .accessibilityAction { game.primaryAction() }
    }

    private var accessibilityLabel: String {
        switch game.phase {
        case .ready: return "Start game"
        case .playing: return "Drop block"
        case .ended: return "Play again"
        }
    }

    private var ink: Color { Color(red: 0.18, green: 0.20, blue: 0.30) }

    private var scoreHeader: some View {
        VStack {
            Text("\(game.score)")
                .font(.system(size: 76, weight: .heavy, design: .rounded))
                .foregroundStyle(ink)
                .shadow(color: .white.opacity(0.4), radius: 1, y: 1)
                .padding(.top, 56)
                .opacity(game.phase == .playing ? 1 : 0)
                .id(game.perfectFlash)
            Spacer()
        }
        .allowsHitTesting(false)
    }

    @ViewBuilder
    private var overlay: some View {
        switch game.phase {
        case .ready:
            VStack(spacing: 16) {
                Spacer()
                Text("stacks")
                    .font(.system(size: 64, weight: .black, design: .rounded))
                    .foregroundStyle(ink)
                Text("Tap to drop a block.\nLine it up to keep it whole.")
                    .multilineTextAlignment(.center)
                    .font(.system(size: 18, weight: .medium, design: .rounded))
                    .foregroundStyle(ink.opacity(0.7))
                    .padding(.top, 4)
                Spacer()
                Spacer()
                pill("Tap to start")
                    .padding(.bottom, 80)
            }
            .padding()
            .allowsHitTesting(false)
            .transition(.opacity)

        case .ended:
            VStack(spacing: 10) {
                Spacer()
                Text("Game Over")
                    .font(.system(size: 48, weight: .black, design: .rounded))
                    .foregroundStyle(ink)
                Text("Score \(game.score)")
                    .font(.system(size: 24, weight: .bold, design: .rounded))
                    .foregroundStyle(ink.opacity(0.8))
                Text("Best \(game.best)")
                    .font(.system(size: 18, weight: .semibold, design: .rounded))
                    .foregroundStyle(ink.opacity(0.6))
                Spacer()
                pill("Tap to play again")
                    .padding(.bottom, 80)
            }
            .padding()
            .allowsHitTesting(false)
            .transition(.opacity)

        case .playing:
            EmptyView()
        }
    }

    private func pill(_ text: String) -> some View {
        Text(text)
            .font(.system(size: 18, weight: .bold, design: .rounded))
            .foregroundStyle(.white)
            .padding(.horizontal, 28)
            .padding(.vertical, 14)
            .background(Capsule().fill(ink))
    }
}

/// Hosts the SceneKit scene. Touch handling is left to SwiftUI.
struct SceneContainer: UIViewRepresentable {
    let scene: SCNScene
    let pov: SCNNode

    func makeUIView(context: Context) -> SCNView {
        let view = SCNView()
        view.scene = scene
        view.pointOfView = pov
        view.backgroundColor = .clear
        view.antialiasingMode = .multisampling4X
        view.isUserInteractionEnabled = false
        view.rendersContinuously = true
        return view
    }

    func updateUIView(_ uiView: SCNView, context: Context) {
        uiView.pointOfView = pov
    }
}

#Preview {
    GameView()
}
