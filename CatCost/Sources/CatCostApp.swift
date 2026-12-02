import SwiftUI

@main
struct CatCostApp: App {
    @StateObject private var bridge = QuickAddBridge()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(bridge)
                .onOpenURL { url in
                    bridge.enqueue(url: url)
                }
        }
    }
}
