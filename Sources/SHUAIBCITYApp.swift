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

struct GameView: UIViewRepresentable {
    func makeUIView(context: Context) -> SCNView {
        let view = SCNView()
        let scene = SCNScene()

        view.scene = scene
        view.backgroundColor = UIColor(red: 0.03, green: 0.05, blue: 0.1, alpha: 1)
        view.allowsCameraControl = true
        view.autoenablesDefaultLighting = true

        let ground = SCNFloor()
        ground.reflectivity = 0
        let floor = SCNNode(geometry: ground)
        floor.geometry?.firstMaterial?.diffuse.contents = UIColor.darkGray
        scene.rootNode.addChildNode(floor)

        let building = SCNBox(width: 12, height: 18, length: 12, chamferRadius: 0)
        building.firstMaterial?.diffuse.contents = UIColor.gray
        let buildingNode = SCNNode(geometry: building)
        buildingNode.position = SCNVector3(0, 9, -15)
        scene.rootNode.addChildNode(buildingNode)

        let camera = SCNCamera()
        let cameraNode = SCNNode()
        cameraNode.camera = camera
        cameraNode.position = SCNVector3(0, 8, 25)
        cameraNode.eulerAngles.x = -0.2
        scene.rootNode.addChildNode(cameraNode)

        let sun = SCNLight()
        sun.type = .omni
        sun.intensity = 1200
        let lightNode = SCNNode()
        lightNode.light = sun
        lightNode.position = SCNVector3(0, 20, 10)
        scene.rootNode.addChildNode(lightNode)

        return view
    }

    func updateUIView(_ uiView: SCNView, context: Context) {}
}
