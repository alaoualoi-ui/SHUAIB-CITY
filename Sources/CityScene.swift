
import SceneKit
import UIKit

final class CityScene {

    static func create() -> SCNScene {
        let scene = SCNScene()
        scene.background.contents = UIColor(
            red: 0.025, green: 0.045, blue: 0.09, alpha: 1
        )

        // الأرض
        let ground = SCNBox(
            width: 250, height: 0.3, length: 250,
            chamferRadius: 0
        )
        ground.firstMaterial?.diffuse.contents = UIColor(
            red: 0.19, green: 0.21, blue: 0.22, alpha: 1
        )
        let groundNode = SCNNode(geometry: ground)
        groundNode.position.y = -0.2
        scene.rootNode.addChildNode(groundNode)

        // الشارع الرئيسي
        let road = SCNBox(
            width: 22, height: 0.12, length: 250,
            chamferRadius: 0
        )
        road.firstMaterial?.diffuse.contents = UIColor(
            red: 0.09, green: 0.10, blue: 0.12, alpha: 1
        )
        let roadNode = SCNNode(geometry: road)
        roadNode.position.y = 0
        scene.rootNode.addChildNode(roadNode)

        // الأرصفة
        for side: Float in [-1, 1] {
            let sidewalk = SCNBox(
                width: 5, height: 0.25, length: 250,
                chamferRadius: 0
            )
            sidewalk.firstMaterial?.diffuse.contents = UIColor(
                red: 0.38, green: 0.39, blue: 0.40, alpha: 1
            )
            let node = SCNNode(geometry: sidewalk)
            node.position = SCNVector3(side * 14, 0.03, 0)
            scene.rootNode.addChildNode(node)
        }

        // خطوط الطريق
        for i in 0..<22 {
            let line = SCNBox(
                width: 0.22, height: 0.14, length: 5,
                chamferRadius: 0
            )
            line.firstMaterial?.diffuse.contents = UIColor.white
            let node = SCNNode(geometry: line)
            node.position = SCNVector3(0, 0.09, Float(i * 12 - 125))
            scene.rootNode.addChildNode(node)
        }

        // المباني
        for row in 0..<12 {
            for side: Float in [-1, 1] {
                let width = CGFloat(12 + (row % 3) * 3)
                let height = CGFloat(15 + (row % 4) * 7)

                let building = SCNBox(
                    width: width,
                    height: height,
                    length: 14,
                    chamferRadius: 0.25
                )
                building.firstMaterial?.diffuse.contents = UIColor(
                    red: 0.30, green: 0.33, blue: 0.38, alpha: 1
                )

                let node = SCNNode(geometry: building)
                node.position = SCNVector3(
                    side * 27,
                    Float(height / 2),
                    Float(row * 21 - 120)
                )
                scene.rootNode.addChildNode(node)
                addWindows(to: node, height: Float(height))
            }
        }

        // أعمدة الإنارة
        for i in 0..<12 {
            for side: Float in [-1, 1] {
                let pole = SCNCylinder(radius: 0.12, height: 6)
                pole.firstMaterial?.diffuse.contents = UIColor.darkGray

                let poleNode = SCNNode(geometry: pole)
                poleNode.position = SCNVector3(
                    side * 17, 3, Float(i * 20 - 110)
                )
                scene.rootNode.addChildNode(poleNode)

                let lamp = SCNSphere(radius: 0.35)
                lamp.firstMaterial?.diffuse.contents = UIColor.yellow
                lamp.firstMaterial?.emission.contents = UIColor.yellow

                let lampNode = SCNNode(geometry: lamp)
                lampNode.position = SCNVector3(0, 3, 0)
                poleNode.addChildNode(lampNode)
            }
        }

        // اللاعب
        let player = makePerson(
            name: "player",
            shirt: .systemBlue,
            pants: .black,
            skin: UIColor(
                red: 0.82, green: 0.62, blue: 0.46, alpha: 1
            )
        )
        player.position = SCNVector3(0, 0, 0)
        scene.rootNode.addChildNode(player)

        // المشاة: أول شخصية تحاول استخدام نموذج USDZ
        for i in 0..<14 {
            let side: Float = i % 2 == 0 ? -1 : 1
            let colors: [UIColor] = [
                .systemRed, .systemGreen, .systemOrange,
                .systemPurple, .systemTeal, .brown
            ]

            let person: SCNNode
            if i == 0, let realPerson = makeRealPedestrian(
                name: "pedestrian_\(i)"
            ) {
                person = realPerson
            } else {
                person = makePerson(
                    name: "pedestrian_\(i)",
                    shirt: colors[i % colors.count],
                    pants: .darkGray,
                    skin: UIColor(
                        red: 0.75, green: 0.54, blue: 0.40, alpha: 1
                    )
                )
            }

            let z = Float((i / 2) * 17 - 105)
            person.position = SCNVector3(side * 13, 0, z)
            scene.rootNode.addChildNode(person)

            let destination1 = SCNVector3(side * 13, 0, z - 9)
            let destination2 = SCNVector3(side * 13, 0, z + 9)

            let walk = SCNAction.sequence([
                SCNAction.move(to: destination1, duration: 5),
                SCNAction.move(to: destination2, duration: 5)
            ])
            person.runAction(SCNAction.repeatForever(walk))
        }

        // الشرطة
        for i in 0..<4 {
            let side: Float = i % 2 == 0 ? -1 : 1
            let officer = makePerson(
                name: "police_\(i)",
                shirt: UIColor(
                    red: 0.04, green: 0.10, blue: 0.35, alpha: 1
                ),
                pants: UIColor(
                    red: 0.03, green: 0.06, blue: 0.20, alpha: 1
                ),
                skin: UIColor(
                    red: 0.78, green: 0.57, blue: 0.42, alpha: 1
                )
            )

            let startZ = Float(i * 28 - 45)
            officer.position = SCNVector3(side * 14, 0, startZ)
            scene.rootNode.addChildNode(officer)

            let patrol = SCNAction.sequence([
                SCNAction.move(
                    to: SCNVector3(side * 14, 0, startZ - 12),
                    duration: 7
                ),
                SCNAction.move(
                    to: SCNVector3(side * 14, 0, startZ + 12),
                    duration: 7
                )
            ])
            officer.runAction(SCNAction.repeatForever(patrol))
        }

        // الحراس
        for i in 0..<6 {
            let guardPerson = makePerson(
                name: "guard_\(i)",
                shirt: UIColor(
                    red: 0.12, green: 0.14, blue: 0.16, alpha: 1
                ),
                pants: .black,
                skin: UIColor(
                    red: 0.78, green: 0.57, blue: 0.43, alpha: 1
                )
            )

            let side: Float = i % 2 == 0 ? -1 : 1
            guardPerson.position = SCNVector3(
                side * 21, 0, Float(i * 30 - 80)
            )
            scene.rootNode.addChildNode(guardPerson)

            let lookAround = SCNAction.sequence([
                SCNAction.rotateTo(x: 0, y: 0.6, z: 0, duration: 2),
                SCNAction.rotateTo(x: 0, y: -0.6, z: 0, duration: 2)
            ])
            guardPerson.runAction(
                SCNAction.repeatForever(lookAround)
            )
        }

        // الإضاءة
        let ambient = SCNLight()
        ambient.type = .ambient
        ambient.intensity = 450
        ambient.color = UIColor(
            red: 0.65, green: 0.72, blue: 1, alpha: 1
        )
        let ambientNode = SCNNode()
        ambientNode.light = ambient
        scene.rootNode.addChildNode(ambientNode)

        let sun = SCNLight()
        sun.type = .directional
        sun.intensity = 700
        let sunNode = SCNNode()
        sunNode.light = sun
        sunNode.eulerAngles = SCNVector3(-0.8, 0.4, 0)
        scene.rootNode.addChildNode(sunNode)

        // كاميرا اللاعب
        let camera = SCNCamera()
        camera.fieldOfView = 70
        camera.zFar = 300

        let cameraNode = SCNNode()
        cameraNode.name = "followCamera"
        cameraNode.camera = camera
        cameraNode.position = SCNVector3(0, 5, 10)
        cameraNode.eulerAngles.x = -0.30
        player.addChildNode(cameraNode)

        return scene
    }

    // تحميل نموذج الشخصية الحقيقي USDZ
    static func makeRealPedestrian(name: String) -> SCNNode? {
        guard let url = Bundle.main.url(
            forResource: "riley-3d-person-woman-standing",
            withExtension: "usdz"
        ),
        let modelScene = try? SCNScene(url: url, options: nil) else {
            return nil
        }

        let model = modelScene.rootNode.clone()
        model.name = name

        let bounds = model.boundingBox
        let modelHeight = bounds.max.y - bounds.min.y

        guard modelHeight > 0.001 else {
            return nil
        }

        let scale = 1.7 / modelHeight
        model.scale = SCNVector3(scale, scale, scale)
        model.position.y = -bounds.min.y * scale

        return model
    }

    // إنشاء شخصية احتياطية
    static func makePerson(
        name: String,
        shirt: UIColor,
        pants: UIColor,
        skin: UIColor
    ) -> SCNNode {
        let person = SCNNode()
        person.name = name

        let body = SCNCapsule(capRadius: 0.36, height: 1.35)
        body.firstMaterial?.diffuse.contents = shirt
        let bodyNode = SCNNode(geometry: body)
        bodyNode.position.y = 1.15
        person.addChildNode(bodyNode)

        let head = SCNSphere(radius: 0.29)
        head.firstMaterial?.diffuse.contents = skin
        let headNode = SCNNode(geometry: head)
        headNode.position.y = 2.05
        person.addChildNode(headNode)

        for x: Float in [-0.10, 0.10] {
            let eye = SCNSphere(radius: 0.035)
            eye.firstMaterial?.diffuse.contents = UIColor.black
            let eyeNode = SCNNode(geometry: eye)
            eyeNode.position = SCNVector3(x, 2.08, -0.27)
            person.addChildNode(eyeNode)
        }

        for x: Float in [-0.19, 0.19] {
            let leg = SCNCylinder(radius: 0.13, height: 0.8)
            leg.firstMaterial?.diffuse.contents = pants
            let legNode = SCNNode(geometry: leg)
            legNode.position = SCNVector3(x, 0.4, 0)
            person.addChildNode(legNode)
        }

        for x: Float in [-0.43, 0.43] {
            let arm = SCNCylinder(radius: 0.105, height: 0.82)
            arm.firstMaterial?.diffuse.contents = shirt
            let armNode = SCNNode(geometry: arm)
            armNode.position = SCNVector3(x, 1.18, 0)
            armNode.eulerAngles.z = x > 0 ? -0.12 : 0.12
            person.addChildNode(armNode)
        }

        return person
    }

    // نوافذ المباني
    static func addWindows(to building: SCNNode, height: Float) {
        let windowMaterial = UIColor(
            red: 0.65, green: 0.78, blue: 0.95, alpha: 1
        )

        let levels = max(1, Int(height / 4))

        for level in 0..<levels {
            for x: Float in [-3, 0, 3] {
                let window = SCNBox(
                    width: 1.3,
                    height: 1.5,
                    length: 0.12,
                    chamferRadius: 0.03
                )
                window.firstMaterial?.diffuse.contents = windowMaterial
                window.firstMaterial?.emission.contents = UIColor(
                    white: 0.12, alpha: 1
                )

                let node = SCNNode(geometry: window)
                node.position = SCNVector3(
                    x,
                    Float(level) * 3.5 - height / 2 + 3,
                    -7.08
                )
                building.addChildNode(node)
            }
        }
    }
}
