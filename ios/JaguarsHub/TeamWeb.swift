// The Jaguar team app inside the iPad app. The native sidebar drives it, so the web app's own
// menu, top bar and dock are hidden here and the app fills the page.
import SwiftUI
import WebKit

@MainActor
final class TeamWebModel: NSObject, ObservableObject, WKNavigationDelegate, WKUIDelegate, WKScriptMessageHandler {
    @Published var loading = true
    @Published var failed = false
    /// The page the team app is on (its #hash), reported from inside the app.
    @Published var webRoute: String?
    /// A page to open once the team app has loaded.
    var pending: Route?
    private var appReady = false
    let web: WKWebView

    private let internalHosts = ["claude.ai", "claude.com", "claudeusercontent.com", "anthropic.com"]

    /// Runs in every frame. In the frame that holds the Jaguar app it hides the app's own menus,
    /// reports page changes to the iPad app, and follows navigation from the sidebar.
    private static let bridgeJS = """
    (function(){
      if (window.__jaeIpad) return; window.__jaeIpad = true;
      var css = 'html.jae-ipad body>header.top,html.jae-ipad .nmenu,html.jae-ipad .ndock,html.jae-ipad .ngstrip,html.jae-ipad #histSw{display:none!important}'
        + 'html.jae-ipad body{display:block!important;padding-top:0!important}'
        + 'html.jae-ipad body>*{grid-column:auto!important}'
        + 'html.jae-ipad main{padding-top:18px!important}';
      var ready = false;
      function isApp(){ return !!(document.getElementById('nav') && document.querySelector('header.top')); }
      function report(){ try { window.webkit.messageHandlers.jae.postMessage({route:(location.hash||'#home').slice(1)}); } catch(e){} }
      function setup(){
        if (ready || !isApp()) return ready;
        ready = true;
        document.documentElement.classList.add('jae-ipad');
        var s = document.createElement('style'); s.textContent = css; (document.head||document.documentElement).appendChild(s);
        window.addEventListener('hashchange', report);
        try { window.webkit.messageHandlers.jae.postMessage({ready:true}); } catch(e){}
        report();
        return true;
      }
      if (!setup()) {
        var mo = new MutationObserver(function(){ if (setup()) mo.disconnect(); });
        mo.observe(document.documentElement, {childList:true, subtree:true});
        setTimeout(function(){ mo.disconnect(); }, 60000);
      }
      window.addEventListener('message', function(e){
        var d = e.data; if (!d || !d.jaeNav) return;
        if (setup()) { if ((location.hash||'#home').slice(1) !== d.jaeNav) location.hash = d.jaeNav; else report(); return; }
        var fs = document.querySelectorAll('iframe');
        for (var i = 0; i < fs.length; i++) { try { fs[i].contentWindow.postMessage(d, '*'); } catch(x){} }
      });
    })();
    """

    override init() {
        let config = WKWebViewConfiguration()
        config.websiteDataStore = .default()
        config.allowsInlineMediaPlayback = true
        config.applicationNameForUserAgent = "Version/18.0 Mobile/15E148 Safari/604.1"
        let script = WKUserScript(source: TeamWebModel.bridgeJS, injectionTime: .atDocumentEnd, forMainFrameOnly: false)
        config.userContentController.addUserScript(script)
        web = WKWebView(frame: .zero, configuration: config)
        super.init()
        config.userContentController.add(self, name: "jae")
        web.navigationDelegate = self
        web.uiDelegate = self
        web.allowsBackForwardNavigationGestures = false
        web.isOpaque = false
        web.backgroundColor = UIColor(Brand.bg)
        web.scrollView.backgroundColor = UIColor(Brand.bg)
        let refresh = UIRefreshControl()
        refresh.tintColor = UIColor(Brand.pink)
        refresh.addTarget(self, action: #selector(pulled(_:)), for: .valueChanged)
        web.scrollView.refreshControl = refresh
        load()
    }

    func load() { failed = false; loading = true; appReady = false; web.load(URLRequest(url: Links.teamApp)) }
    func reload() { if failed { load() } else { web.reload() } }

    /// Opens a page of the team app, as the web app's own menu would.
    func go(_ route: Route) {
        guard appReady else { pending = route; return }
        web.evaluateJavaScript("window.postMessage({jaeNav:'\(route.hash)'}, '*')", completionHandler: nil)
    }

    @objc private func pulled(_ sender: UIRefreshControl) { reload(); sender.endRefreshing() }

    func userContentController(_ userContentController: WKUserContentController, didReceive message: WKScriptMessage) {
        guard let body = message.body as? [String: Any] else { return }
        if body["ready"] as? Bool == true {
            appReady = true; loading = false
            if let p = pending { pending = nil; go(p) }
        }
        if let r = body["route"] as? String { webRoute = r }
    }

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
        // The app frame reports ready on its own; this only clears the spinner if it never does.
        DispatchQueue.main.asyncAfter(deadline: .now() + 8) { [weak self] in self?.loading = false }
    }

    func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) { fail(error) }
    func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) { fail(error) }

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

struct TeamPage: View {
    @ObservedObject var model: TeamWebModel

    var body: some View {
        ZStack {
            Brand.bg.ignoresSafeArea()
            TeamWebView(model: model).ignoresSafeArea(edges: .bottom)
            if model.failed {
                VStack(spacing: 14) {
                    Image(systemName: "wifi.exclamationmark").font(.system(size: 48)).foregroundStyle(Brand.pink)
                        .shadow(color: Brand.pink, radius: 12)
                    Text("CAN'T REACH THE JAGUARS").font(.bungee(24))
                    Text("Check your connection, then try again. Train & Fuel and School Advisory still work offline.")
                        .font(.rubik(16)).multilineTextAlignment(.center).foregroundStyle(Brand.mute).frame(maxWidth: 440)
                    NeonButton(title: "Try again", color: Brand.pink, filled: true) { model.load() }
                }
                .padding(30)
            } else if model.loading {
                VStack(spacing: 14) {
                    ProgressView().controlSize(.large).tint(Brand.pink)
                    Text("LOADING THE JAGUARS").font(.orbitron(12)).tracking(2).foregroundStyle(Brand.cyan)
                }
            }
        }
        .toolbar(.hidden, for: .navigationBar)
    }
}
