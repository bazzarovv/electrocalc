import SwiftUI
import WebKit
import SafariServices

@main
struct ElectroCalcApp: App {
    var body: some Scene {
        WindowGroup { CalculatorScreen() }
    }
}

private struct SourceLink: Identifiable {
    let url: URL
    var id: String { url.absoluteString }
}

struct CalculatorScreen: View {
    @State private var sourceLink: SourceLink?
    @State private var failure: String?
    @State private var reloadID = UUID()

    var body: some View {
        ZStack {
            Color(red: 0.035, green: 0.075, blue: 0.105)
                .ignoresSafeArea()
            OfflineCalculatorView(
                openSource: { sourceLink = SourceLink(url: $0) },
                showFailure: { failure = $0 }
            )
            .id(reloadID)
            if let failure {
                VStack(spacing: 16) {
                    Image(systemName: "exclamationmark.triangle")
                        .font(.largeTitle).accessibilityHidden(true)
                    Text("Не удалось открыть калькулятор").font(.headline)
                    Text(failure).font(.footnote).multilineTextAlignment(.center)
                    Button("Повторить") {
                        self.failure = nil
                        reloadID = UUID()
                    }.buttonStyle(.borderedProminent)
                }
                .foregroundStyle(.white)
                .padding(24)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Color(red: 0.035, green: 0.075, blue: 0.105))
            }
        }
        .sheet(item: $sourceLink) { item in
            SafariSourceView(url: item.url)
                .ignoresSafeArea(edges: .bottom)
        }
    }
}

private struct SafariSourceView: UIViewControllerRepresentable {
    let url: URL
    func makeUIViewController(context: Context) -> SFSafariViewController {
        let controller = SFSafariViewController(url: url)
        controller.dismissButtonStyle = .close
        return controller
    }
    func updateUIViewController(_ controller: SFSafariViewController, context: Context) {}
}

private struct OfflineCalculatorView: UIViewRepresentable {
    let openSource: (URL) -> Void
    let showFailure: (String) -> Void

    func makeCoordinator() -> Coordinator {
        Coordinator(openSource: openSource, showFailure: showFailure)
    }

    func makeUIView(context: Context) -> WKWebView {
        let configuration = WKWebViewConfiguration()
        // The calculator is a self-contained offline HTML page. No native JS bridge.
        configuration.defaultWebpagePreferences.allowsContentJavaScript = true
        configuration.preferences.javaScriptCanOpenWindowsAutomatically = false
        let browser = WKWebView(frame: .zero, configuration: configuration)
        browser.navigationDelegate = context.coordinator
        browser.uiDelegate = context.coordinator
        browser.allowsBackForwardNavigationGestures = false
        browser.scrollView.contentInsetAdjustmentBehavior = .never
        browser.isOpaque = false
        browser.backgroundColor = UIColor(red: 0.035, green: 0.075, blue: 0.105, alpha: 1)
        browser.scrollView.backgroundColor = browser.backgroundColor

        guard let entry = Bundle.main.url(forResource: "index", withExtension: "html", subdirectory: "web") else {
            DispatchQueue.main.async { showFailure("В приложении отсутствует ресурс web/index.html.") }
            return browser
        }
        context.coordinator.entry = entry
        // Block network subresources (including trackers and fetch) in the embedded WebKit page.
        // Tapped source links are routed separately to the Safari view controller.
        let rules = """
        [{"trigger":{"url-filter":"^https?://"},"action":{"type":"block"}}]
        """
        WKContentRuleListStore.default().compileContentRuleList(
            forIdentifier: "ElectroCalcOffline-v1", encodedContentRuleList: rules
        ) { list, _ in
            DispatchQueue.main.async {
                guard let list else {
                    showFailure("Не удалось активировать защиту локальной страницы.")
                    return
                }
                browser.configuration.userContentController.add(list)
                browser.loadFileURL(entry, allowingReadAccessTo: entry)
            }
        }
        return browser
    }

    func updateUIView(_ uiView: WKWebView, context: Context) {}

    static func dismantleUIView(_ uiView: WKWebView, coordinator: Coordinator) {
        uiView.stopLoading()
        uiView.navigationDelegate = nil
        uiView.uiDelegate = nil
    }

    final class Coordinator: NSObject, WKNavigationDelegate, WKUIDelegate {
        var entry: URL?
        let openSource: (URL) -> Void
        let showFailure: (String) -> Void

        init(openSource: @escaping (URL) -> Void, showFailure: @escaping (String) -> Void) {
            self.openSource = openSource
            self.showFailure = showFailure
        }

        private func isEntry(_ url: URL) -> Bool {
            guard let entry, url.isFileURL,
                  url.host == nil || url.host == "" || url.host == "localhost" else { return false }
            return url.standardizedFileURL.path == entry.standardizedFileURL.path
        }

        private func isSource(_ url: URL) -> Bool {
            guard let scheme = url.scheme?.lowercased(), scheme == "http" || scheme == "https",
                  let host = url.host, !host.isEmpty,
                  url.user == nil, url.password == nil else { return false }
            return true
        }

        func webView(_ webView: WKWebView, decidePolicyFor action: WKNavigationAction,
                     decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) {
            guard let url = action.request.url else {
                decisionHandler(.cancel)
                return
            }
            if isEntry(url), action.targetFrame?.isMainFrame == true {
                decisionHandler(.allow)
                return
            }
            if isSource(url), action.navigationType == .linkActivated,
               action.sourceFrame.isMainFrame {
                decisionHandler(.cancel)
                DispatchQueue.main.async { self.openSource(url) }
                return
            }
            decisionHandler(.cancel)
        }

        func webView(_ webView: WKWebView, decidePolicyFor response: WKNavigationResponse,
                     decisionHandler: @escaping (WKNavigationResponsePolicy) -> Void) {
            if let url = response.response.url, isEntry(url), response.isForMainFrame {
                decisionHandler(.allow)
            } else {
                decisionHandler(.cancel)
            }
        }

        func webView(_ webView: WKWebView, createWebViewWith configuration: WKWebViewConfiguration,
                     for navigationAction: WKNavigationAction, windowFeatures: WKWindowFeatures) -> WKWebView? {
            // No second WKWebView; only explicit main-frame links may open a source.
            if let url = navigationAction.request.url, isSource(url),
               navigationAction.navigationType == .linkActivated,
               navigationAction.sourceFrame.isMainFrame {
                DispatchQueue.main.async { self.openSource(url) }
            }
            return nil
        }

        func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
            report(error)
        }

        func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
            report(error)
        }

        func webViewWebContentProcessDidTerminate(_ webView: WKWebView) {
            DispatchQueue.main.async { self.showFailure("Работа WebKit была остановлена. Повторите загрузку.") }
        }

        private func report(_ error: Error) {
            let code = (error as NSError)
            if code.domain == NSURLErrorDomain && code.code == NSURLErrorCancelled { return }
            if code.domain == "WebKitErrorDomain" && code.code == 102 { return }
            DispatchQueue.main.async { self.showFailure(error.localizedDescription) }
        }
    }
}
