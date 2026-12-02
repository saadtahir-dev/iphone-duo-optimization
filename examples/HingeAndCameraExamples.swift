import AVFoundation
import AVKit
import SwiftUI
import UIKit

// MARK: - SwiftUI hinge input (iOS 27.1)
// Hinge data is input for effects and games. Never use it for layout.
@available(iOS 27.1, *)
struct HingeReadout: View {
    @State private var hinge: DeviceHinge?

    var body: some View {
        Group {
            if let hinge {
                Text(hinge.angle.degrees, format: .number.precision(.fractionLength(0)))
            } else {
                // nil: this device or hierarchy provides no hinge.
                ContentUnavailableView("Hinge Unavailable", systemImage: "rectangle.split.2x1")
            }
        }
        .onHingeChange { _, newContext in
            hinge = newContext.hinge
        }
    }
}

// MARK: - UIKit hinge input (iOS 27.1)
@available(iOS 27.1, *)
final class HingeViewController: UIViewController {
    private let label = UILabel()

    override func viewDidLoad() {
        super.viewDidLoad()
        view.addSubview(label)
        let interaction = UIHingeInteraction { [weak self] _, update in
            guard let self else { return }
            guard let hinge = update.hinge else {
                label.text = "Hinge unavailable"
                return
            }
            // UIHinge.angle is a CGFloat in radians.
            label.text = "\(Int(hinge.angle * 180 / .pi))°"
        }
        view.addInteraction(interaction)
    }
}

// MARK: - Virtual front camera discovery (AVFoundation)
// Apple's configuration: on iPhone Duo these device types at `.front` return the
// virtual front camera. Its active physical camera can change as the device folds,
// and `activePrimaryConstituent` is nil until the session runs.
final class FrontCameraLookup {
    private let discovery = AVCaptureDevice.DiscoverySession(
        deviceTypes: [.builtInWideAngleCamera, .builtInUltraWideCamera],
        mediaType: .video,
        position: .front
    )

    var frontCamera: AVCaptureDevice? { discovery.devices.first }

    func streamingCamera(for camera: AVCaptureDevice) -> AVCaptureDevice? {
        camera.isVirtualDevice ? camera.activePrimaryConstituent : camera
    }
}

// MARK: - SwiftUI camera capture accessory (iOS 27.1)
// The system decides whether the accessory appears: only while the app is full
// screen on the inner display with an active capture session.
@available(iOS 27.1, *)
struct CameraScreen: View {
    @State private var isAccessoryEnabled = true
    @State private var isAccessoryAvailable = false

    var body: some View {
        Color.black
            .sceneAccessory {
                CameraCaptureAccessory(isEnabled: $isAccessoryEnabled) {
                    Text("Teleprompter")
                }
                .onAvailabilityChange { isAccessoryAvailable = $0 }
            }
            .toolbar {
                Toggle("Teleprompter", systemImage: "text.alignleft", isOn: $isAccessoryEnabled)
                    .disabled(!isAccessoryAvailable)
            }
    }
}

// MARK: - UIKit camera capture accessory (iOS 27.1)
// `UISceneAccessory.cameraCapture(sceneConfiguration:)`, or the overload with
// `userInfo:`, which arrives as `connectionOptions.sceneAccessoryUserInfo`.
@available(iOS 27.1, *)
final class CameraViewController: UIViewController {
    private var registration: UISceneAccessoryRegistration?

    override func viewDidLoad() {
        super.viewDidLoad()
        let configuration = UISceneConfiguration()
        configuration.delegateClass = AccessorySceneDelegate.self
        registration = registerSceneAccessory(.cameraCapture(sceneConfiguration: configuration))
    }

    override func updateProperties() {
        super.updateProperties()
        // Observation tracking re-runs this when availability changes.
        navigationItem.rightBarButtonItem?.isEnabled = registration?.isAvailable ?? false
    }
}

@available(iOS 27.1, *)
final class AccessorySceneDelegate: NSObject, UIWindowSceneDelegate {
    var window: UIWindow?

    func scene(_ scene: UIScene, willConnectTo session: UISceneSession,
               options connectionOptions: UIScene.ConnectionOptions) {
        guard let windowScene = scene as? UIWindowScene else { return }
        let window = UIWindow(windowScene: windowScene)
        window.rootViewController = UIViewController()
        window.makeKeyAndVisible()
        self.window = window
    }
}
