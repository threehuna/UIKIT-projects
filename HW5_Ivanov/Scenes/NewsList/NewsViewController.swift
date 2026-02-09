import UIKit

final class NewsViewController: UIViewController {

    private let tableView = UITableView(frame: .zero, style: .plain)
    private let refresh = UIRefreshControl()

    private let manager = ArticleManager()

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Новости"
        view.backgroundColor = .systemBackground

        manager.delegate = self

        setupTable()
        setupRefresh()

        manager.loadFreshNews()
    }

    private func setupTable() {
        view.addSubview(tableView)

        tableView.pinTop(to: view.safeAreaLayoutGuide.topAnchor, 0)
        tableView.pinLeft(to: view, 0)
        tableView.pinRight(to: view, 0)
        tableView.pinBottom(to: view, 0)

        tableView.register(ArticleCell.self, forCellReuseIdentifier: ArticleCell.reuseID)
        tableView.dataSource = self
        tableView.delegate = self

        tableView.separatorStyle = .singleLine
        tableView.rowHeight = UITableView.automaticDimension
        tableView.estimatedRowHeight = 110
    }

    private func setupRefresh() {
        refresh.addTarget(self, action: #selector(onRefresh), for: .valueChanged)
        tableView.refreshControl = refresh
    }

    @objc private func onRefresh() {
        manager.loadFreshNews()
    }

    private func openVKShare(for article: ArticleModel) {
        let url = article.articleURL.absoluteString
        let title = article.title

        guard
            let encodedURL = url.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed),
            let encodedTitle = title.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed),
            let vkURL = URL(string: "https://vk.com/share.php?url=\(encodedURL)&title=\(encodedTitle)")
        else { return }

        UIApplication.shared.open(vkURL)
    }
}

// MARK: ArticleManagerDelegate
extension NewsViewController: ArticleManagerDelegate {
    func articleManagerDidUpdate(_ manager: ArticleManager) {
        refresh.endRefreshing()
        tableView.reloadData()
    }

    func articleManager(_ manager: ArticleManager, didFail error: Error) {
        refresh.endRefreshing()

        let alert = UIAlertController(
            title: "Не загрузилось",
            message: error.localizedDescription,
            preferredStyle: .alert
        )
        alert.addAction(UIAlertAction(title: "Ок", style: .default))
        present(alert, animated: true)
    }
}

// MARK: UITableViewDataSource
extension NewsViewController: UITableViewDataSource {

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        manager.articles.count
    }

    func tableView(
        _ tableView: UITableView,
        cellForRowAt indexPath: IndexPath
    ) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: ArticleCell.reuseID, for: indexPath)
        guard let cell = cell as? ArticleCell else { return cell }

        cell.configure(with: manager.articles[indexPath.row])
        return cell
    }
}

// MARK: UITableViewDelegate
extension NewsViewController: UITableViewDelegate {

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)

        let article = manager.articles[indexPath.row]
        let vc = WebViewController(article: article)
        navigationController?.pushViewController(vc, animated: true)
    }

    func tableView(_ tableView: UITableView, willDisplay cell: UITableViewCell, forRowAt indexPath: IndexPath) {
        let threshold = max(0, manager.articles.count - 3)
        if indexPath.row >= threshold {
            manager.loadMoreNewsIfNeeded()
        }
    }

    func tableView(
        _ tableView: UITableView,
        trailingSwipeActionsConfigurationForRowAt indexPath: IndexPath
    ) -> UISwipeActionsConfiguration? {

        let article = manager.articles[indexPath.row]

        let vk = UIContextualAction(style: .normal, title: "VK") { [weak self] _, _, done in
            self?.openVKShare(for: article)
            done(true)
        }
        vk.backgroundColor = .systemBlue

        let config = UISwipeActionsConfiguration(actions: [vk])
        config.performsFirstActionWithFullSwipe = true
        return config
    }
}
