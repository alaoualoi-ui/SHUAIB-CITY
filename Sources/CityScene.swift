
import SceneKit
import UIKit

final class CityScene {

    static func create() -> SCNScene {
        let scene = SCNScene()

        scene.background.contents = UIColor(
            red: 0.025,
            green: 0.045,
            blue: 0.09,
            alpha: 1
        )

        // أرض المدينة
        let ground = SCNBox(
            width: 250,
            height: 0.3,
            length: 250,
            chamferRadius: 0
        )

        ground.firstMaterial?.diffuse.contents = UIColor(
            red: 0.20,
            green: 0.22,
            blue: 0.23,
            alpha: 1
        )

        let groundNode = SCNNode(geometry: ground)
        groundNode.position.y = -0.2
        scene.rootNode.addChildNode(groundNode)

        // الطريق الرئيسي
        let road = SCNBox(
            width: 20,
            height: 0.12,
            length: 250,
            chamferRadius: 0
        )

        road.firstMaterial?.diffuse.contents = UIColor.darkGray

        let roadNode = SCNNode(geometry: road)
        roadNode.position.y = 0
        scene.rootNode.addChildNode(roadNode)

        // خطوط الطريق
        for i in 0..<20 {
            let line = SCNBox(
                width: 0.25,
                height: 0.14,
                length: 5,
                chamferRadius: 0
            )

            line.firstMaterial?.diffuse.contents = UIColor.white

            let node = SCNNode(geometry: line)
            node.position = SCNVector3(
                0,
                0.09,
                Float(i * 12 - 110)
            )

            scene.rootNode.addChildNode(node)
        }

        // المباني
        for row in 0..<10 {
            for side in [-1.0, 1.0] {

                let width = CGFloat(12 + (row % 3) * 3)
                let height = CGFloat(14 + (row % 4) * 6)

                let building = SCNBox(
                    width: width,
                    height: height,
                    length: 14,
                    chamferRadius: 0.3
                )

                building.firstMaterial?.diffuse.contents =
                    UIColor(
                        red: 0.28,
                        green: 0.32,
                        blue: 0.38,
                        alpha: 1
                    )

                let node = SCNNode(geometry: building)

                node.position = SCNVector3(
                    Float(side * 25),
                    Float(height / 2),
                    Float(row * 23 - 110)
                )

                scene.rootNode.addChildNode(node)
            }
        }

        // شخصية اللاعب
        let player = SCNNode()
        player.name = "player"

        // الجسم
        let body = SCNCapsule(
            capRadius: 0.38,
            height: 1.45
        )

        body.firstMaterial?.diffuse.contents = UIColor(
            red: 0.08,
            green: 0.25,
            blue: 0.85,
            alpha: 1
        )

        let bodyNode = SCNNode(geometry: body)
        bodyNode.position.y = 1.05
        player.addChildNode(bodyNode)

        // الرأس
        let head = SCNSphere(radius: 0.30)
        head.firstMaterial?.diffuse.contents = UIColor(
            red: 0.85,
            green: 0.65,
            blue: 0.48,
            alpha: 1
        )

        let headNode = SCNNode(geometry: head)
        headNode.position.y = 2.0
        player.addChildNode(headNode)

        // الساقان
        for x: Float in [-0.20, 0.20] {
            let leg = SCNCylinder(
                radius: 0.13,
                height: 0.75
            )

            leg.firstMaterial?.diffuse.contents = UIColor.black

            let legNode = SCNNode(geometry: leg)
            legNode.position = SCNVector3(x, 0.38, 0)
            player.addChildNode(legNode)
        }

        // الذراعان
        for x: Float in [-0.48, 0.48] {
            let arm = SCNCylinder(
                radius: 0.11,
                height: 0.85
            )

            arm.firstMaterial?.diffuse.contents = UIColor(
                red: 0.08,
                green: 0.25,
                blue: 0.85,
                alpha: 1
            )

            let armNode = SCNNode(geometry: arm)
            armNode.position = SCNVector3(x, 1.1, 0)
            armNode.eulerAngles.z = x > 0 ? -0.15 : 0.15

            player.addChildNode(armNode)
        }

        scene.rootNode.addChildNode(player)

        // كاميرا تتبع اللاعب
        let camera = SCNCamera()
        camera.fieldOfView = 70

        let cameraNode = SCNNode()
        cameraNode.name = "followCamera"
        cameraNode.camera = camera
        cameraNode.position = SCNVector3(0, 5, 10)
        cameraNode.eulerAngles.x = -0.30

        player.addChildNode(cameraNode)
        scene.pointOfView = cameraNode

        // إضاءة
        let light = SCNLight()
        light.type = .omni
        light.intensity = 1800

        let lightNode = SCNNode()
        lightNode.light = light
        lightNode.position = SCNVector3(0, 35, 10)

        scene.rootNode.addChildNode(lightNode)

        return scene
    }
}
