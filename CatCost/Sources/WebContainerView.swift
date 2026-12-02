import SwiftUI
import WebKit

final class QuickAddBridge: ObservableObject {
    @Published var pendingPayloadJSON: String? = nil

    func enqueue(url: URL) {
        guard url.scheme?.lowercased() == "catcost" else { return }
        let comps = URLComponents(url: url, resolvingAgainstBaseURL: false)
        let items = comps?.queryItems ?? []
        var dict: [String: String] = [:]
        for item in items {
            if let v = item.value { dict[item.name] = v }
        }
        guard let amount = dict["amount"], Double(amount) != nil else { return }
        if let data = try? JSONSerialization.data(withJSONObject: dict),
           let json = String(data: data, encoding: .utf8) {
            DispatchQueue.main.async {
                self.pendingPayloadJSON = json
            }
        }
    }
}

struct ContentView: View {
    @EnvironmentObject var bridge: QuickAddBridge

    var body: some View {
        WebContainerView(bridge: bridge)
            .ignoresSafeArea()
            .background(Color(red: 242/255, green: 243/255, blue: 245/255).ignoresSafeArea())
    }
}

struct WebContainerView: UIViewRepresentable {
    @ObservedObject var bridge: QuickAddBridge

    func makeCoordinator() -> Coordinator {
        Coordinator(bridge: bridge)
    }

    func makeUIView(context: Context) -> WKWebView {
        let config = WKWebViewConfiguration()
        config.websiteDataStore = .default()
        config.allowsInlineMediaPlayback = true

        let webView = WKWebView(frame: .zero, configuration: config)
        webView.navigationDelegate = context.coordinator
        webView.scrollView.bounces = false
        webView.scrollView.contentInsetAdjustmentBehavior = .never
        webView.isOpaque = false
        webView.backgroundColor = UIColor(red: 242/255, green: 243/255, blue: 245/255, alpha: 1)

        if let htmlURL = Bundle.main.url(forResource: "index", withExtension: "html") {
            webView.loadFileURL(htmlURL, allowingReadAccessTo: htmlURL.deletingLastPathComponent())
        }
        context.coordinator.webView = webView
        return webView
    }

    func updateUIView(_ uiView: WKWebView, context: Context) {
        context.coordinator.flushPendingIfReady()
    }

    final class Coordinator: NSObject, WKNavigationDelegate {
        let bridge: QuickAddBridge
        weak var webView: WKWebView?
        var isLoaded = false

        init(bridge: QuickAddBridge) {
            self.bridge = bridge
        }

        func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
            isLoaded = true
            flushPendingIfReady()
        }

        func flushPendingIfReady() {
            guard isLoaded, let webView = webView, let json = bridge.pendingPayloadJSON else { return }
            let js = "window.receiveNativeQuickAdd && window.receiveNativeQuickAdd(\(json));"
            webView.evaluateJavaScript(js, completionHandler: nil)
            DispatchQueue.main.async {
                self.bridge.pendingPayloadJSON = nil
            }
        }
    }
}
