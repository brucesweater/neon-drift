import SwiftUI
import RealityKit
import Metal

/// Hosts RealityKit inside SwiftUI.
///
/// **Why `ARView` and not SwiftUI's `RealityView`:** verified against the
/// iOS 26.5 SDK interfaces in Phase 0, only `ARView` exposes
/// `renderCallbacks.postProcess` (`PostProcessContext` with source/target Metal
/// textures) and supports `CustomMaterial`. Those two are what the rainy-neon
/// look needs — bloom and colour grading in S18, wet-road surface shaders in
/// S18. `RealityView` has no post-process hook at all. `CameraMode.nonAR` gives
/// us a plain 3D renderer with no ARKit session and no camera permission.
///
/// Phase 0 renders a single lit primitive purely to prove the host works. The
/// city arrives in S04.
struct GameRenderView: UIViewRepresentable {

    /// Phase 0 verification: a full-screen blit that proves the post-process
    /// hook is reachable and correctly wired. S18 replaces the blit body with
    /// the real bloom + grade chain.
    var verifyPostProcessHook: Bool = true

    func makeUIView(context: Context) -> ARView {
        let view = ARView(frame: .zero,
                          cameraMode: .nonAR,
                          automaticallyConfigureSession: false)

        view.environment.background = .color(UIColor(red: 0.024, green: 0.039,
                                                     blue: 0.078, alpha: 1.0))
        view.renderOptions.insert(.disableGroundingShadows)

        if verifyPostProcessHook {
            view.renderCallbacks.postProcess = { ctx in
                guard let blit = ctx.commandBuffer.makeBlitCommandEncoder() else { return }
                blit.copy(from: ctx.sourceColorTexture, to: ctx.targetColorTexture)
                blit.endEncoding()
            }
        }

        view.scene.addAnchor(Self.makeProbeScene())
        return view
    }

    func updateUIView(_ uiView: ARView, context: Context) { }

    /// A single emissive block and a camera — the minimum that proves geometry,
    /// materials, lighting and the camera transform all reach the screen.
    private static func makeProbeScene() -> AnchorEntity {
        let anchor = AnchorEntity(world: .zero)

        var material = PhysicallyBasedMaterial()
        material.baseColor = .init(tint: UIColor(red: 0.05, green: 0.55, blue: 0.62, alpha: 1))
        material.roughness = 0.15
        material.metallic  = 0.9
        material.emissiveColor = .init(color: UIColor(red: 0.13, green: 0.85, blue: 0.95, alpha: 1))
        material.emissiveIntensity = 0.6

        let block = ModelEntity(mesh: .generateBox(size: [0.6, 0.6, 0.6], cornerRadius: 0.02),
                                materials: [material])
        block.position = [0, 0, 0]
        anchor.addChild(block)

        let light = DirectionalLight()
        light.light.intensity = 2200
        light.light.color = UIColor(red: 0.75, green: 0.85, blue: 1.0, alpha: 1)
        light.orientation = simd_quatf(angle: -.pi / 3.2, axis: [1, 0.4, 0])
        anchor.addChild(light)

        let camera = PerspectiveCamera()
        camera.camera.fieldOfViewInDegrees = 55
        camera.position = [0.9, 0.7, 1.5]
        camera.look(at: .zero, from: camera.position, relativeTo: nil)
        anchor.addChild(camera)

        return anchor
    }
}
