import UIKit
import WebKit
import Network

class ViewController: UIViewController {
    private var webView: WKWebView!
    private let proxy = LocalFragmentProxy()

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .black
        proxy.start()
        let cfg = WKWebViewConfiguration()
        cfg.allowsInlineMediaPlayback = true
        cfg.mediaTypesRequiringUserActionForPlayback = []
        if let p = Bundle.main.path(forResource: "stealth_boost", ofType: "js"), let js = try? String(contentsOfFile: p) {
            cfg.userContentController.addUserScript(WKUserScript(source: js, injectionTime: .atDocumentEnd, forMainFrameOnly: false))
        }
        if #available(iOS 17.0, *) {
            let ep = NWEndpoint.hostPort(host: "127.0.0.1", port: NWEndpoint.Port(rawValue: proxy.port)!)
            let ds = WKWebsiteDataStore.default()
            ds.proxyConfigurations = [ProxyConfiguration(httpCONNECTProxy: ep)]
            cfg.websiteDataStore = ds
        }
        webView = WKWebView(frame: view.bounds, configuration: cfg)
        webView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        webView.backgroundColor = .black
        view.addSubview(webView)
        if let h = Bundle.main.path(forResource: "index", ofType: "html") {
            let u = URL(fileURLWithPath: h)
            webView.loadFileURL(u, allowingReadAccessTo: u.deletingLastPathComponent())
        }
    }
    override var preferredStatusBarStyle: UIStatusBarStyle { .lightContent }
}
