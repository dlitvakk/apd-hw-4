import SwiftUI
import UIKit

final class SceneDelegate: UIResponder, UIWindowSceneDelegate {
    var window: UIWindow?

    func scene(
        _ scene: UIScene,
        willConnectTo session: UISceneSession,
        options connectionOptions: UIScene.ConnectionOptions
    ) {
        guard let windowScene = scene as? UIWindowScene else { return }
        let window = UIWindow(windowScene: windowScene)
        let environment = AppEnvironment()
        let model = DiscoveryViewModel(service: environment.service, settings: environment.settings)
        let controller = UIHostingController(
            rootView: DiscoveryView(model: model, favorites: environment.favorites)
        )
        model.start()
        window.rootViewController = controller
        window.makeKeyAndVisible()
        self.window = window
    }
}
