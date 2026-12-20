
import SwiftUI
import SceneKit

@main
struct SHUAIBCITYApp: App {
    var body: some Scene {
        WindowGroup {
            GameView()
                .ignoresSafeArea()
        }
    }
}

struct GameView: View {
    @State private var movement = CGSize.zero

    var body: some View {
        ZStack {
            CityGameView(movement: $movement)
                .ignoresSafeArea()

            VStack {
                HStack {
                    Text("SHUAIB CITY")
                        .font(.system(size: 23, weight: .black))
                        .foregroundColor(.white)

                    Spacer()

                    Text("FREE ROAM")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundColor(.green)
                }
                .padding(.horizontal, 22)
                .padding(.top, 45)

                Spacer()

                HStack {
                    Joystick(movement: $movement)
                    Spacer()
                    Text("RUN")
                        .font(.system(size: 15, weight: .bold))
                        .foregroundColor(.white)
                        .padding(25)
                        .background(Color.blue.opacity(0.8))
                        .clipShape(Circle())
                }
                .padding(.horizontal, 30)
                .padding(.bottom, 35)
            }
        }
        .preferredColorScheme(.dark)
    }
}

struct Joystick: View {
    @Binding var movement: CGSize
    @State private var offset = CGSize.zero

    var body: some View {
        ZStack {
            Circle()
                .fill(Color.black.opacity(0.45))
                .frame(width: 125, height: 125)
                .overlay(
                    Circle().stroke(Color.white.opacity(0.5), lineWidth: 2)
                )

            Circle()
                .fill(Color.blue)
                .frame(width: 55, height: 55)
                .offset(offset)
        }
        .gesture(
            DragGesture()
                .onChanged { value in
                    let x = value.translation.width
                    let y = value.translation.height
                    let distance = sqrt(x * x + y * y)
                    let limit: CGFloat = 38
                    let scale = distance > limit ? limit / distance : 1

                    offset = CGSize(
                        width: x * scale,
                        height: y * scale
                    )

                    movement = CGSize(
                        width: offset.width / limit,
                        height: offset.height / limit
                    )
                }
                .onEnded { _ in
                    offset = .zero
                    movement = .zero
                }
        )
    }
}

struct CityGameView: UIViewRepresentable {
    @Binding var movement: CGSize

    func makeCoordinator() -> Coordinator {
        Coordinator()
    }

    func makeUIView(context: Context) -> SCNView {
        let view = SCNView()
        let scene = CityScene.create()

        view.scene = scene
        view.backgroundColor = .black
        view.isPlaying = true
        view.antialiasingMode = .multisampling4X
        view.allowsCameraControl = false

        view.pointOfView = scene.rootNode.childNode(
            withName: "followCamera",
            recursively: true
        )

        view.delegate = context.coordinator
        context.coordinator.scene = scene

        return view
    }

    func updateUIView(_ view: SCNView, context: Context) {
        context.coordinator.movement = movement
    }

    class Coordinator: NSObject, SCNSceneRendererDelegate {
        var scene: SCNScene?
        var movement = CGSize.zero
        private var lastTime: TimeInterval = 0

        func renderer(
            _ renderer: SCNSceneRenderer,
            updateAtTime time: TimeInterval
        ) {
            guard let scene = scene,
                  let player = scene.rootNode.childNode(
                    withName: "player",
                    recursively: true
                  ) else { return }

            let delta = lastTime == 0 ? 0 : min(time - lastTime, 0.05)
            lastTime = time

            let dx = Float(movement.width)
            let dz = Float(movement.height)
            let speed: Float = 9

            player.position.x += dx * speed * Float(delta)
            player.position.z += dz * speed * Float(delta)

            if abs(dx) > 0.05 || abs(dz) > 0.05 {
                player.eulerAngles.y = atan2(dx, -dz)
            }
        }
    }
}
