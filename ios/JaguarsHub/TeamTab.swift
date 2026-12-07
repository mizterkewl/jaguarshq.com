// Team tab: the live Jaguars team app (rosters, schedule, box scores, store).
import SwiftUI
import WebKit

@MainActor
final class TeamWebModel: NSObject, ObservableObject, WKNavigationDelegate, WKUIDelegate {
    @Published var loading = true
    @Published var failed = false
    @Published var canGoBack = false
    let web: WKWebView

    private let internalHosts = ["claude.ai", "claude.com", "claudeusercontent.com", "anthropic.com"]

    override init() {
        let config = WKWebViewConfiguration()
        config.websiteDataStore = .default()
        config.allowsInlineMediaPlayback = true
        config.applicationNameForUserAgent = "Version/18.0 Mobile/15E148 Safari/604.1"
        web = WKWebView(frame: .zero, configuration: config)
        super.init()
        web.navigationDelegate = self
        web.uiDelegate = self
        web.allowsBackForwardNavigationGestures = true
        web.isOpaque = false
        web.backgroundColor = UIColor(Brand.bg)
        web.scrollView.backgroundColor = UIColor(Brand.bg)
        let refresh = UIRefreshControl()
        refresh.tintColor = UIColor(Brand.pink)
        refresh.addTarget(self, action: #selector(pulled(_:)), for: .valueChanged)
        web.scrollView.refreshControl = refresh
        home()
    }

    func home() { failed = false; loading = true; web.load(URLRequest(url: Links.teamApp)) }
    func reload() { if failed { home() } else { web.reload() } }
    func back() { if web.canGoBack { web.goBack() } }

    @objc private func pulled(_ sender: UIRefreshControl) { reload(); sender.endRefreshing() }

    private func isInternal(_ url: URL) -> Bool {
        guard let host = url.host?.lowercased() else { return true }
        return internalHosts.contains { host == $0 || host.hasSuffix("." + $0) }
    }

    func webView(_ webView: WKWebView, decidePolicyFor action: WKNavigationAction,
                 decisionHandler: @escaping @MainActor (WKNavigationActionPolicy) -> Void) {
        guard let url = action.request.url else { return decisionHandler(.allow) }
        let scheme = url.scheme?.lowercased() ?? ""
        if ["mailto", "tel", "sms", "facetime", "cashme", "venmo"].contains(scheme) {
            UIApplication.shared.open(url); return decisionHandler(.cancel)
        }
        if (scheme == "http" || scheme == "https"), action.navigationType == .linkActivated,
           action.targetFrame?.isMainFrame ?? true, !isInternal(url) {
            UIApplication.shared.open(url); return decisionHandler(.cancel)
        }
        decisionHandler(.allow)
    }

    func webView(_ webView: WKWebView, createWebViewWith configuration: WKWebViewConfiguration,
                 for action: WKNavigationAction, windowFeatures: WKWindowFeatures) -> WKWebView? {
        if let url = action.request.url {
            if isInternal(url) { webView.load(action.request) } else { UIApplication.shared.open(url) }
        }
        return nil
    }

    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        loading = false; canGoBack = webView.canGoBack
    }

    func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
        fail(error)
    }

    func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
        fail(error)
    }

    private func fail(_ error: Error) {
        let ns = error as NSError
        if ns.domain == NSURLErrorDomain && ns.code == NSURLErrorCancelled { return }
        loading = false; failed = true
    }
}

struct TeamWebView: UIViewRepresentable {
    let model: TeamWebModel
    func makeUIView(context: Context) -> WKWebView { model.web }
    func updateUIView(_ uiView: WKWebView, context: Context) {}
}

struct TeamTab: View {
    @StateObject private var model = TeamWebModel()

    var body: some View {
        NavigationStack {
            ZStack {
                Brand.bg.ignoresSafeArea()
                TeamWebView(model: model).ignoresSafeArea(edges: .bottom)
                if model.failed {
                    VStack(spacing: 14) {
                        Image(systemName: "wifi.exclamationmark").font(.system(size: 48)).foregroundStyle(Brand.pink)
                        Text("Can't reach the Jaguars").font(.title2.weight(.bold))
                        Text("Check your connection, then try again. Train & Fuel and School Advisory still work offline.")
                            .multilineTextAlignment(.center).foregroundStyle(Brand.mute).frame(maxWidth: 420)
                        Button("Try again") { model.home() }.buttonStyle(.borderedProminent)
                    }
                    .padding(30).background(Brand.bg)
                } else if model.loading {
                    ProgressView().controlSize(.large).tint(Brand.pink)
                }
            }
            .navigationTitle("Jaguars Team")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItemGroup(placement: .navigationBarLeading) {
                    Button { model.back() } label: { Image(systemName: "chevron.backward") }
                        .disabled(!model.canGoBack)
                    Button { model.home() } label: { Image(systemName: "house") }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button { model.reload() } label: { Image(systemName: "arrow.clockwise") }
                }
            }
        }
    }
}
