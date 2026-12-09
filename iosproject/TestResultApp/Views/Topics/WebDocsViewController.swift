import UIKit
import WebKit

final class WebDocsViewController: UIViewController, WKNavigationDelegate {
    var urlString: String = "https://docs.swift.org/swift-book/"
    var pageTitle: String = "Reference Docs"

    private let webView = WKWebView()
    private let progressView = UIProgressView(progressViewStyle: .default)
    private let toolbar = UIToolbar()
    private let errorBanner = UILabel()
    private var progressObservation: NSKeyValueObservation?

    override func viewDidLoad() {
        super.viewDidLoad()
        view.subviews.forEach { $0.removeFromSuperview() }
        title = pageTitle
        setupUI()
        loadPage()
    }

    deinit {
        progressObservation?.invalidate()
    }

    private func setupUI() {
        view.backgroundColor = .systemBackground

        progressView.translatesAutoresizingMaskIntoConstraints = false
        progressView.tintColor = .systemIndigo

        webView.translatesAutoresizingMaskIntoConstraints = false
        webView.navigationDelegate = self

        errorBanner.translatesAutoresizingMaskIntoConstraints = false
        errorBanner.backgroundColor = .systemRed.withAlphaComponent(0.12)
        errorBanner.textColor = .systemRed
        errorBanner.font = .preferredFont(forTextStyle: .footnote)
        errorBanner.textAlignment = .center
        errorBanner.numberOfLines = 0
        errorBanner.isHidden = true

        toolbar.translatesAutoresizingMaskIntoConstraints = false
        let backItem = UIBarButtonItem(image: UIImage(systemName: "chevron.left"), style: .plain, target: self, action: #selector(goBack))
        let forwardItem = UIBarButtonItem(image: UIImage(systemName: "chevron.right"), style: .plain, target: self, action: #selector(goForward))
        let flex = UIBarButtonItem(barButtonSystemItem: .flexibleSpace, target: nil, action: nil)
        let refreshItem = UIBarButtonItem(barButtonSystemItem: .refresh, target: self, action: #selector(reloadPage))
        toolbar.items = [backItem, forwardItem, flex, refreshItem]

        view.addSubview(progressView)
        view.addSubview(errorBanner)
        view.addSubview(webView)
        view.addSubview(toolbar)

        NSLayoutConstraint.activate([
            progressView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            progressView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            progressView.trailingAnchor.constraint(equalTo: view.trailingAnchor),

            errorBanner.topAnchor.constraint(equalTo: progressView.bottomAnchor),
            errorBanner.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            errorBanner.trailingAnchor.constraint(equalTo: view.trailingAnchor),

            webView.topAnchor.constraint(equalTo: errorBanner.bottomAnchor),
            webView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            webView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            webView.bottomAnchor.constraint(equalTo: toolbar.topAnchor),

            toolbar.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            toolbar.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            toolbar.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor)
        ])

        progressObservation = webView.observe(\.estimatedProgress, options: [.new]) { [weak self] webView, _ in
            DispatchQueue.main.async {
                let progress = Float(webView.estimatedProgress)
                self?.progressView.setProgress(progress, animated: true)
                self?.progressView.isHidden = progress >= 1.0
            }
        }
    }

    private func loadPage() {
        errorBanner.isHidden = true
        guard let url = URL(string: urlString) else {
            errorBanner.text = "Invalid documentation URL."
            errorBanner.isHidden = false
            return
        }
        webView.load(URLRequest(url: url))
    }

    @objc private func goBack() {
        if webView.canGoBack { webView.goBack() }
    }

    @objc private func goForward() {
        if webView.canGoForward { webView.goForward() }
    }

    @objc private func reloadPage() {
        if webView.url != nil {
            errorBanner.isHidden = true
            webView.reload()
        } else {
            loadPage()
        }
    }

    func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
        errorBanner.text = "Could not load page (\(error.localizedDescription)). Tap Refresh to retry."
        errorBanner.isHidden = false
    }
}

