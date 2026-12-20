import SwiftUI
import WebKit

@MainActor
final class Lesson: NSObject, ObservableObject, WKNavigationDelegate, WKUIDelegate {
    let web = WKWebView()
    @Published var message: String?
    @Published var loading = false
    @Published var host = "www.duolingo.com"

    override init() {
        super.init()
        web.navigationDelegate = self
        web.uiDelegate = self
        web.allowsBackForwardNavigationGestures = true
        home()
    }

    func home() {
        web.load(URLRequest(url: URL(string: "https://www.duolingo.com/learn")!))
    }

    func webView(_ view: WKWebView, decidePolicyFor action: WKNavigationAction,
                 decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) {
        if action.targetFrame?.isMainFrame == false {
            decisionHandler(.allow)
            return
        }
        guard Policy.allowed(action.request.url) else {
            decisionHandler(.cancel)
            if action.navigationType == .linkActivated || action.targetFrame == nil {
                message = "Only Duolingo pages open here. Try signing in with email on Duolingo."
            }
            return
        }
        if action.targetFrame == nil {
            decisionHandler(.cancel)
            view.load(action.request)
        } else {
            decisionHandler(.allow)
        }
    }

    func webView(_ view: WKWebView, requestMediaCapturePermissionFor origin: WKSecurityOrigin,
                 initiatedByFrame frame: WKFrameInfo, type: WKMediaCaptureType,
                 decisionHandler: @escaping (WKPermissionDecision) -> Void) {
        let trusted = frame.isMainFrame && origin.protocol == "https"
            && Policy.acceptedHost(origin.host) && origin.host == view.url?.host
            && (origin.port == 0 || origin.port == 443)
        decisionHandler(trusted && type == .microphone ? .prompt : .deny)
    }

    func webView(_ view: WKWebView, didStartProvisionalNavigation navigation: WKNavigation!) {
        loading = true
    }

    func webView(_ view: WKWebView, didCommit navigation: WKNavigation!) {
        host = view.url?.host ?? "Duolingo"
    }

    func webView(_ view: WKWebView, didFinish navigation: WKNavigation!) {
        loading = false
    }

    private func failed(_ error: Error) {
        loading = false
        if (error as NSError).code != NSURLErrorCancelled { message = error.localizedDescription }
    }

    func webView(_ view: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
        failed(error)
    }

    func webView(_ view: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
        failed(error)
    }

    func webViewWebContentProcessDidTerminate(_ view: WKWebView) {
        loading = false
        message = "The lesson stopped. Reload the page to try again."
    }
}

struct LessonView: UIViewRepresentable {
    let lesson: Lesson
    func makeUIView(context: Context) -> WKWebView { lesson.web }
    func updateUIView(_ uiView: WKWebView, context: Context) {}
}
