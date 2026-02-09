//
//  WebViewController.swift
//  HW5_Ivanov
//
//  Created by Иван Иванов on 09.02.2026.
//


import UIKit
import WebKit

final class WebViewController: UIViewController {

    private let article: ArticleModel

    private let headerImageView = UIImageView()
    private let headerShimmer = ShimmerView()
    private let titleLabel = UILabel()
    private let webView = WKWebView()

    private var imageToken: UUID?

    init(article: ArticleModel) {
        self.article = article
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) { nil }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        title = "Статья"

        setupUI()
        fillHeader()
        loadWeb()
    }

    override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        ImageLoader.shared.cancel(imageToken)
    }

    private func setupUI() {
        headerImageView.contentMode = .scaleAspectFill
        headerImageView.clipsToBounds = true
        headerImageView.backgroundColor = .systemGray6

        titleLabel.font = .systemFont(ofSize: 18, weight: .bold)
        titleLabel.numberOfLines = 3

        view.addSubview(headerImageView)
        view.addSubview(titleLabel)
        view.addSubview(webView)

        headerImageView.pinTop(to: view.safeAreaLayoutGuide.topAnchor, 0)
        headerImageView.pinLeft(to: view, 0)
        headerImageView.pinRight(to: view, 0)
        headerImageView.setHeight(220)

        headerImageView.addSubview(headerShimmer)
        headerShimmer.pin(to: headerImageView)

        titleLabel.pinTop(to: headerImageView.bottomAnchor, 12)
        titleLabel.pinLeft(to: view, 16)
        titleLabel.pinRight(to: view, 16)

        webView.pinTop(to: titleLabel.bottomAnchor, 12)
        webView.pinLeft(to: view, 0)
        webView.pinRight(to: view, 0)
        webView.pinBottom(to: view, 0)
    }

    private func fillHeader() {
        titleLabel.text = article.title

        guard let url = article.imageURL else { return }
        headerShimmer.start()

        imageToken = ImageLoader.shared.load(url) { [weak self] image in
            guard let self else { return }
            self.headerImageView.image = image
            self.headerShimmer.stop()
        }
    }

    private func loadWeb() {
        webView.load(URLRequest(url: article.articleURL))
    }
}
