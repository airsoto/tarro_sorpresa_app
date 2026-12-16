import SwiftUI
import RealityKit
import CoreMotion
import UIKit

struct JarView: UIViewRepresentable {
    let notes: [PaperNote]
    var requested: UUID?
    var select: (UUID) -> Void
    func makeCoordinator() -> Coordinator { Coordinator() }
    func makeUIView(context: Context) -> ARView {
        let view = ARView(frame: .zero, cameraMode: .nonAR, automaticallyConfigureSession: false)
        view.environment.background = .color(.clear)
        view.isOpaque = false
        let c = context.coordinator
        c.view = view
        c.select = select
        let anchor = AnchorEntity(world: .zero)
        view.scene.addAnchor(anchor)
        c.root = anchor
        let camera = PerspectiveCamera()
        camera.position = [0,0.22,0.85]
        camera.look(at: [0,0.17,0], from: camera.position, relativeTo: nil)
        anchor.addChild(camera)
        let light = DirectionalLight()
        light.light.intensity = 1800
        light.look(at: .zero, from: [1,2,2], relativeTo: nil)
        anchor.addChild(light)
        c.buildJar()
        view.addGestureRecognizer(UITapGestureRecognizer(target: c, action: #selector(Coordinator.tap(_:))))
        view.addGestureRecognizer(UIPanGestureRecognizer(target: c, action: #selector(Coordinator.pan(_:))))
        c.startMotion()
        return view
    }
    func updateUIView(_ view: ARView, context: Context) {
        context.coordinator.select = select
        context.coordinator.sync(notes)
        if let requested { context.coordinator.extract(requested) }
    }
    static func dismantleUIView(_ uiView: ARView, coordinator: Coordinator) { coordinator.motion.stopDeviceMotionUpdates() }

    final class Coordinator: NSObject {
        weak var view: ARView?
        var root: AnchorEntity?
        var select: ((UUID) -> Void)?
        var papers: [UUID: ModelEntity] = [:]
        var lid: ModelEntity?
        var busy = false
        let motion = CMMotionManager()
        func wall(_ size: SIMD3<Float>, _ pos: SIMD3<Float>, visible: Bool = false) {
            let e = ModelEntity(mesh: .generateBox(size: size), materials: [SimpleMaterial(color: .gray, isMetallic: false)])
            e.position = pos
            e.components.set(CollisionComponent(shapes: [.generateBox(size: size)]))
            e.components.set(PhysicsBodyComponent(mode: .static))
            if !visible { e.model = nil }
            root?.addChild(e)
        }
        func buildJar() {
            // Wooden slats, with narrow gaps and alternating warm tones.
            for i in -5...5 {
                let wood = UIColor(red: 0.53 + CGFloat(i % 3) * 0.035, green: 0.32 + CGFloat(i % 3) * 0.025, blue: 0.17, alpha: 1)
                let plank = ModelEntity(mesh: .generateBox(size: [1.5,0.035,0.093]), materials: [SimpleMaterial(color: wood, roughness: 0.82, isMetallic: false)])
                plank.position = [0,-0.025,Float(i)*0.097]
                root?.addChild(plank)
            }
            wall([0.30,0.012,0.30], [0,0.006,0])
            for i in 0..<32 {
                let a = Float(i) * 2 * .pi / 32
                let e = ModelEntity()
                e.position = [sin(a)*0.15,0.16,cos(a)*0.15]
                e.orientation = simd_quatf(angle: a, axis: [0,1,0])
                e.components.set(CollisionComponent(shapes: [.generateBox(size: [0.033,0.30,0.012])]))
                e.components.set(PhysicsBodyComponent(mode: .static))
                root?.addChild(e)
            }
            // Revolved open glass shell with curved shoulders and narrow neck.
            let profile: [SIMD2<Float>] = [[0.135,0.012],[0.148,0.023],[0.153,0.045],[0.153,0.205],[0.151,0.235],[0.143,0.258],[0.129,0.280],[0.115,0.300],[0.112,0.325],[0.122,0.329],[0.124,0.338],[0.112,0.344]]
            var positions: [SIMD3<Float>] = []
            var indices: [UInt32] = []
            let segments = 96
            for p in profile {
                for i in 0...segments {
                    let a = Float(i)*2*Float.pi/Float(segments)
                    positions.append([p.x*sin(a),p.y,p.x*cos(a)])
                }
            }
            for j in 0..<(profile.count-1) {
                for i in 0..<segments {
                    let a = UInt32(j*(segments+1)+i)
                    let b = a+UInt32(segments+1)
                    indices += [a,a+1,b,a+1,b+1,b]
                }
            }
            var descriptor = MeshDescriptor(name: "Glass")
            descriptor.positions = MeshBuffers.Positions(positions)
            descriptor.primitives = .triangles(indices)
            var glass = PhysicallyBasedMaterial()
            glass.baseColor = .init(tint: UIColor(red: 0.88, green: 0.96, blue: 0.95, alpha: 1))
            glass.blending = .transparent(opacity: .init(floatLiteral: 0.18))
            glass.roughness = .init(floatLiteral: 0.12)
            glass.faceCulling = .none
            if let mesh = try? MeshResource.generate(from: [descriptor]) {
                root?.addChild(ModelEntity(mesh: mesh, materials: [glass]))
            }
            let base = ModelEntity(mesh: .generateCylinder(height: 0.018, radius: 0.148), materials: [glass])
            base.position = [0,0.015,0]
            root?.addChild(base)
            let cork = ModelEntity(mesh: .generateCylinder(height: 0.032, radius: 0.12), materials: [SimpleMaterial(color: UIColor(red: 0.68, green: 0.46, blue: 0.25, alpha: 1), roughness: 0.95, isMetallic: false)])
            cork.position = [0,0.354,0]
            root?.addChild(cork)
            lid = cork
            wall([0.30,0.01,0.30], [0,0.32,0])
        }
        func extract(_ id: UUID) {
            guard !busy, let paper = papers[id], let lid else { return }
            busy = true
            let closed = lid.transform
            var opened = closed
            opened.translation = [0.19,0.39,0]
            opened.rotation = simd_quatf(angle: 0.8, axis: [0,0,1])
            lid.move(to: opened, relativeTo: root, duration: 0.65, timingFunction: .easeInOut)
            DispatchQueue.main.asyncAfter(deadline: .now()+0.65) { [weak self] in
                guard let self else { return }
                paper.components.set(PhysicsBodyComponent(mode: .kinematic))
                var raised = paper.transform
                raised.translation = [0,0.43,0.03]
                paper.move(to: raised, relativeTo: self.root, duration: 0.65, timingFunction: .easeInOut)
                DispatchQueue.main.asyncAfter(deadline: .now()+0.7) { [weak self] in
                    guard let self else { return }
                    paper.isEnabled = false
                    lid.move(to: closed, relativeTo: self.root, duration: 0.5, timingFunction: .easeInOut)
                    self.select?(id)
                    self.busy = false
                }
            }
        }
        func sync(_ notes: [PaperNote]) {
            let ids = Set(notes.map(\.id))
            for id in Array(papers.keys) where !ids.contains(id) { papers.removeValue(forKey: id)?.removeFromParent() }
            for note in notes where papers[note.id] == nil {
                let size: SIMD3<Float> = [0.064,0.006,0.043]
                let material = SimpleMaterial(color: UIColor(note.tint), roughness: 0.85, isMetallic: false)
                let e = ModelEntity(mesh: .generateBox(size: size), materials: [material])
                e.name = note.id.uuidString
                let flap = ModelEntity(mesh: .generateBox(size: [0.061,0.002,0.020]), materials: [material])
                flap.position = [0.001,0.004,-0.009]
                flap.orientation = simd_quatf(angle: Float.random(in: -0.15...0.15), axis: [1,0,0])
                e.addChild(flap)
                e.position = [Float.random(in: -0.07...0.07),Float.random(in: 0.20...0.29),Float.random(in: -0.07...0.07)]
                e.orientation = simd_quatf(angle: Float.random(in: 0...6.28), axis: [0,1,0])
                e.components.set(CollisionComponent(shapes: [.generateBox(size: size)]))
                e.components.set(PhysicsBodyComponent(massProperties: .init(mass: 0.002), material: .generate(friction: 0.6, restitution: 0.12), mode: .dynamic))
                root?.addChild(e)
                papers[note.id] = e
            }
        }
        @objc func tap(_ gesture: UITapGestureRecognizer) {
            guard let view else { return }
            for hit in view.hitTest(gesture.location(in: view), query: .all, mask: .all) {
                if let id = UUID(uuidString: hit.entity.name), papers[id] != nil { extract(id); return }
            }
        }
        @objc func pan(_ gesture: UIPanGestureRecognizer) {
            guard let view, gesture.state == .changed else { return }
            let v = gesture.velocity(in: view)
            for e in papers.values where e.isEnabled { e.addForce([Float(v.x)*0.000002,0.0003,Float(v.y)*0.000002], relativeTo: nil) }
        }
        func startMotion() {
            guard motion.isDeviceMotionAvailable else { return }
            motion.deviceMotionUpdateInterval = 1.0/30
            motion.startDeviceMotionUpdates(to: .main) { [weak self] data, _ in
                guard let self, let g = data?.gravity else { return }
                for e in self.papers.values where e.isEnabled { e.addForce([Float(g.x)*0.012,0,Float(g.z)*0.012], relativeTo: nil) }
            }
        }
    }
}
