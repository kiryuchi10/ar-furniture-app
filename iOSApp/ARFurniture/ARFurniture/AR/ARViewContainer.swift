import SwiftUI
import ARKit
import RealityKit

struct ARViewContainer: UIViewRepresentable {
    func makeUIView(context: Context) -> ARView {
        let arView = ARView(frame: .zero)
        
        // Configure AR session for plane detection
        let config = ARWorldTrackingConfiguration()
        config.planeDetection = [.horizontal, .vertical]
        config.environmentTexturing = .automatic
        
        // Enable scene reconstruction if supported
        if ARWorldTrackingConfiguration.supportsSceneReconstruction(.mesh) {
            config.sceneReconstruction = .mesh
        }
        
        arView.session.run(config)
        
        // Add tap gesture for placing objects
        let tapGesture = UITapGestureRecognizer(target: context.coordinator, action: #selector(Coordinator.handleTap))
        arView.addGestureRecognizer(tapGesture)
        
        // Add "Hello AR" text to the scene
        addHelloARText(to: arView)
        
        return arView
    }
    
    func updateUIView(_ uiView: ARView, context: Context) {
        // Update AR view if needed
    }
    
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    private func addHelloARText(to arView: ARView) {
        // Create a text mesh
        let textMesh = MeshResource.generateText(
            "Hello AR!",
            extrusionDepth: 0.02,
            font: .systemFont(ofSize: 0.1),
            containerFrame: CGRect.zero,
            alignment: .center,
            lineBreakMode: .byWordWrapping
        )
        
        // Create material for the text
        let textMaterial = SimpleMaterial(color: .blue, roughness: 0.15, isMetallic: true)
        
        // Create model entity
        let textEntity = ModelEntity(mesh: textMesh, materials: [textMaterial])
        
        // Position the text in front of the camera
        textEntity.position = SIMD3<Float>(0, 0, -1)
        
        // Create anchor and add to scene
        let anchor = AnchorEntity(world: textEntity.position)
        anchor.addChild(textEntity)
        arView.scene.addAnchor(anchor)
    }
    
    class Coordinator: NSObject {
        var parent: ARViewContainer
        
        init(_ parent: ARViewContainer) {
            self.parent = parent
        }
        
        @objc func handleTap(_ gesture: UITapGestureRecognizer) {
            guard let arView = gesture.view as? ARView else { return }
            let location = gesture.location(in: arView)
            
            // Perform raycast to find horizontal planes
            let results = arView.raycast(from: location, allowing: .estimatedPlane, alignment: .horizontal)
            
            if let firstResult = results.first {
                // Create a simple colored box
                let mesh = MeshResource.generateBox(size: 0.1)
                let material = SimpleMaterial(color: .systemBlue, roughness: 0.15, isMetallic: true)
                let modelEntity = ModelEntity(mesh: mesh, materials: [material])
                
                // Create anchor at the tap location
                let anchor = AnchorEntity(world: firstResult.worldTransform)
                anchor.addChild(modelEntity)
                arView.scene.addAnchor(anchor)
                
                print("Placed object at: \(firstResult.worldTransform.columns.3)")
            }
        }
    }
}

#Preview {
    ARViewContainer()
}