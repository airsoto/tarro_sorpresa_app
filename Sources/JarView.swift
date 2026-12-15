import SwiftUI
import RealityKit
import CoreMotion
import UIKit

struct JarView: UIViewRepresentable {
    let notes: [PaperNote]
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
    }
    static func dismantleUIView(_ uiView: ARView, coordinator: Coordinator) { coordinator.motion.stopDeviceMotionUpdates() }

    final class Coordinator: NSObject {
        weak var view: ARView?
        var root: AnchorEntity?
        var select: ((UUID) -> Void)?
        var papers: [UUID: ModelEntity] = [:]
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
            wall([0.30,0.012,0.30], [0,0.006,0], visible: true)
            // Segmented cylindrical collision shell; no solid collision volume inside.
            for i in 0..<24 {
                let a = Float(i) * 2 * .pi / 24
                let size: SIMD3<Float> = [0.045,0.32,0.012]
                let e = ModelEntity()
                e.position = [sin(a)*0.15,0.16,cos(a)*0.15]
                e.orientation = simd_quatf(angle: a, axis: [0,1,0])
                e.components.set(CollisionComponent(shapes: [.generateBox(size: size)]))
                e.components.set(PhysicsBodyComponent(mode: .static))
                root?.addChild(e)
                var glass = PhysicallyBasedMaterial()
                glass.baseColor = .init(tint: UIColor(red: 0.76, green: 0.89, blue: 0.92, alpha: 1))
                glass.blending = .transparent(opacity: .init(floatLiteral: 0.10))
                glass.roughness = .init(floatLiteral: 0.15)
                let panel = ModelEntity(mesh: .generateBox(size: size), materials: [glass])
                panel.position = e.position
                panel.orientation = e.orientation
                root?.addChild(panel)
            }
            let lid = ModelEntity(mesh: .generateCylinder(height: 0.025, radius: 0.157), materials: [SimpleMaterial(color: .lightGray, isMetallic: true)])
            lid.position = [0,0.34,0]
            root?.addChild(lid)
            wall([0.32,0.01,0.32], [0,0.32,0])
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
                if let id = UUID(uuidString: hit.entity.name), papers[id] != nil { select?(id); return }
            }
        }
        @objc func pan(_ gesture: UIPanGestureRecognizer) {
            guard let view, gesture.state == .changed else { return }
            let v = gesture.velocity(in: view)
            for e in papers.values { e.addForce([Float(v.x)*0.000002,0.0003,Float(v.y)*0.000002], relativeTo: nil) }
        }
        func startMotion() {
            guard motion.isDeviceMotionAvailable else { return }
            motion.deviceMotionUpdateInterval = 1.0/30
            motion.startDeviceMotionUpdates(to: .main) { [weak self] data, _ in
                guard let self, let g = data?.gravity else { return }
                for e in self.papers.values { e.addForce([Float(g.x)*0.012,0,Float(g.z)*0.012], relativeTo: nil) }
            }
        }
    }
}
