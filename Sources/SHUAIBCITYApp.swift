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
    @State private var isRunning = false

    var body: some View {
        ZStack {
            CityGameView(
                movement: $movement,
                isRunning: $isRunning
            )
            .ignoresSafeArea()

            VStack {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("SHUAIB CITY")
                            .font(.system(size: 23, weight: .black))
                        Text("OPEN WORLD • FREE ROAM")
                            .font(.system(size: 10, weight: .bold))
                            .foregroundColor(.green)
                    }
                    .foregroundColor(.white)

                    Spacer()

                    Text("MOSUL")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundColor(.white)
                        .padding(10)
                        .background(.black.opacity(0.55))
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                }
                .padding(.horizontal, 22)
                .padding(.top, 45)

                Spacer()

                HStack(alignment: .bottom) {
                    Joystick(movement: $movement)

                    Spacer()

                    Button {
                        isRunning.toggle()
                    } label: {
                        VStack(spacing: 5) {
                            Image(systemName: isRunning ? "figure.run" : "figure.walk")
                                .font(.system(size: 25, weight: .bold))
                            Text(isRunning ? "RUNNING" : "RUN")
                                .font(.system(size: 11, weight: .black))
                        }
                        .foregroundColor(.white)
                        .frame(width: 76, height: 76)
                        .background(isRunning ? Color.green : Color.blue)
                        .clipShape(Circle())
                        .overlay(Circle().stroke(.white.opacity(0.7), lineWidth: 2))
                    }
                    .padding(.bottom, 12)
                }
                .padding(.horizontal, 28)
                .padding(.bottom, 30)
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
                .fill(Color.black.opacity(0.48))
                .frame(width: 125, height: 125)
                .overlay(
                    Circle().stroke(Color.white.opacity(0.6), lineWidth: 2)
                )

            Circle()
                .fill(Color.blue)
                .frame(width: 55, height: 55)
                .overlay(Circle().stroke(.white.opacity(0.8), lineWidth: 2))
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

                    offset = CGSize(width: x * scale, height: y * scale)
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
    @Binding var isRunning: Bool

    func makeCoordinator() -> Coordinator {
        Coordinator()
    }

    func makeUIView(context: Context) -> SCNView {
        let view = SCNView()
        let scene = CityScene.create()

        view.scene = scene
        view.backgroundColor = UIColor.black
        view.isPlaying = true
        view.antialiasingMode = .multisampling2X
        view.allowsCameraControl = false
        view.preferredFramesPerSecond = 60

        view.pointOfView = scene.rootNode.childNode(
            withName: "followCamera",
            recursively: true
        )

        context.coordinator.scene = scene
        view.delegate = context.coordinator

        return view
    }

    func updateUIView(_ view: SCNView, context: Context) {
        context.coordinator.movement = movement
        context.coordinator.isRunning = isRunning
    }

    class Coordinator: NSObject, SCNSceneRendererDelegate {
        var scene: SCNScene?
        var movement = CGSize.zero
        var isRunning = false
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
            let speed: Float = isRunning ? 15 : 8

            player.position.x += dx * speed * Float(delta)
            player.position.z += dz * speed * Float(delta)

            if abs(dx) > 0.05 || abs(dz) > 0.05 {
                player.eulerAngles.y = atan2(dx, -dz)
            }
        }
    }
}
