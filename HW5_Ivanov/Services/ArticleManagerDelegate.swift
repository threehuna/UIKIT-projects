//
//  ArticleManagerDelegate.swift
//  HW5_Ivanov
//
//  Created by Иван Иванов on 09.02.2026.
//


import Foundation

protocol ArticleManagerDelegate: AnyObject {
    func articleManagerDidUpdate(_ manager: ArticleManager)
    func articleManager(_ manager: ArticleManager, didFail error: Error)
}

final class ArticleManager {

    weak var delegate: ArticleManagerDelegate?

    private(set) var articles: [ArticleModel] = [] {
        didSet { delegate?.articleManagerDidUpdate(self) }
    }

    private let decoder = JSONDecoder()

    private var rubricId: Int = 4
    private var pageIndex: Int = 1
    private let pageSize: Int = 12

    private var isLoading = false
    private var lastRequestWasEmpty = false

    func loadFreshNews(rubricId: Int = 4) {
        self.rubricId = rubricId
        pageIndex = 1
        lastRequestWasEmpty = false
        fetch(append: false)
    }

    func loadMoreNewsIfNeeded() {
        guard !isLoading, !lastRequestWasEmpty else { return }
        pageIndex += 1
        fetch(append: true)
    }

    // MARK: Private

    private func makeURL(rubricId: Int, pageIndex: Int) -> URL? {
        URL(string: "https://news.myseldon.com/api/Section?rubricId=\(rubricId)&pageSize=\(pageSize)&pageIndex=\(pageIndex)")
    }

    private func fetch(append: Bool) {
        guard !isLoading else { return }
        isLoading = true

        guard let url = makeURL(rubricId: rubricId, pageIndex: pageIndex) else {
            isLoading = false
            return
        }

        URLSession.shared.dataTask(with: url) { [weak self] data, response, error in
            guard let self else { return }
            defer { self.isLoading = false }

            if let error {
                DispatchQueue.main.async { self.delegate?.articleManager(self, didFail: error) }
                return
            }

            guard let data else {
                DispatchQueue.main.async { self.delegate?.articleManager(self, didFail: URLError(.badServerResponse)) }
                return
            }

            do {
                let page = try self.decoder.decode(SeldonNewsPageDTO.self, from: data)
                let mapped = self.mapToArticles(page: page)

                self.lastRequestWasEmpty = mapped.isEmpty

                DispatchQueue.main.async {
                    if append {
                        self.articles.append(contentsOf: mapped)
                    } else {
                        self.articles = mapped
                    }
                }
            } catch {
                DispatchQueue.main.async { self.delegate?.articleManager(self, didFail: error) }
            }
        }.resume()
    }

    private func mapToArticles(page: SeldonNewsPageDTO) -> [ArticleModel] {
        page.news.compactMap { dto in
            guard let url = URL(string: "https://news.myseldon.com/ru/news/index/\(dto.newsId)?requestId=\(page.requestId)") else {
                return nil
            }
            return ArticleModel(
                title: dto.title?.trimmingCharacters(in: .whitespacesAndNewlines).nonEmpty ?? "Без заголовка",
                description: dto.announce?.trimmingCharacters(in: .whitespacesAndNewlines).nonEmpty ?? "",
                imageURL: dto.img?.url,
                articleURL: url
            )
        }
    }
}

private extension String {
    var nonEmpty: String? { isEmpty ? nil : self }
}
