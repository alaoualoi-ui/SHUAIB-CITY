import SceneKit
import UIKit

final class CityScene {
    static func create() -> SCNScene {
        let scene = SCNScene()
        scene.background.contents = UIColor(
            red: 0.025, green: 0.045, blue: 0.09, alpha: 1
        )

        // أرض المدينة
        let ground = SCNBox(
            width: 200, height: 0.3, length: 200,
            chamferRadius: 0
        )
        ground.firstMaterial?.diffuse.contents = UIColor(
            red: 0.16, green: 0.19, blue: 0.20, alpha: 1
        )
        let groundNode = SCNNode(geometry: ground)
        groundNode.position.y = -0.2
        scene.rootNode.addChildNode(groundNode)

        // الطريق الرئيسي
        let road = SCNBox(
            width: 18, height: 0.1, length: 200,
            chamferRadius: 0
        )
        road.firstMaterial?.diffuse.contents = UIColor.darkGray
        let roadNode = SCNNode(geometry: road)
        roadNode.position.y = 0
        scene.rootNode.addChildNode(roadNode)

        // المباني
        for row in 0..<8 {
            for side in [-1.0, 1.0] {
                let width = CGFloat(12 + (row % 3) * 3)
                let height = CGFloat(12 + (row % 4) * 7)

                let building = SCNBox(
                    width: width,
                    height: height,
                    length: 14,
                    chamferRadius: 0.3
                )

                building.firstMaterial?.diffuse.contents =
                    UIColor(red: 0.28, green: 0.31, blue: 0.36, alpha: 1)

                let node = SCNNode(geometry: building)
                node.position = SCNVector3(
                    Float(side * 22),
                    Float(height / 2),
                    Float(row * 24 - 80)
                )
                scene.rootNode.addChildNode(node)
            }
        }

        // إضاءة المدينة
        let light = SCNLight()
        light.type = .omni
        light.intensity = 1500

        let lightNode = SCNNode()
        lightNode.light = light
        lightNode.position = SCNVector3(0, 35, 10)
        scene.rootNode.addChildNode(lightNode)

        // الكاميرا
        let camera = SCNCamera()
        let cameraNode = SCNNode()
        cameraNode.camera = camera
        cameraNode.position = SCNVector3(0, 14, 35)
        cameraNode.eulerAngles.x = -0.25
        scene.rootNode.addChildNode(cameraNode)

        return scene
    }
}
