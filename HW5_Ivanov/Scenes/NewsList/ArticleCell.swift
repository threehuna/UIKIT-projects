//
//  ArticleCell.swift
//  HW5_Ivanov
//
//  Created by Иван Иванов on 09.02.2026.
//


import UIKit

final class ArticleCell: UITableViewCell {

    static let reuseID = "ArticleCell"

    private let previewImageView = UIImageView()
    private let titleLabel = UILabel()
    private let descriptionLabel = UILabel()
    private let shimmer = ShimmerView()

    private var imageToken: UUID?
    private var currentImageURL: URL?

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupUI()
    }

    required init?(coder: NSCoder) { nil }

    override func prepareForReuse() {
        super.prepareForReuse()

        ImageLoader.shared.cancel(imageToken)
        imageToken = nil
        currentImageURL = nil

        previewImageView.image = nil
        shimmer.stop()
        titleLabel.text = nil
        descriptionLabel.text = nil
    }

    func configure(with article: ArticleModel) {
        titleLabel.text = article.title
        descriptionLabel.text = article.description

        currentImageURL = article.imageURL
        previewImageView.image = nil

        guard let url = article.imageURL else {
            shimmer.stop()
            return
        }

        shimmer.start()
        imageToken = ImageLoader.shared.load(url) { [weak self] image in
            guard let self else { return }
            guard self.currentImageURL == url else { return }
            self.previewImageView.image = image
            self.shimmer.stop()
        }
    }

    private func setupUI() {
        selectionStyle = .default
        accessoryType = .disclosureIndicator

        previewImageView.contentMode = .scaleAspectFill
        previewImageView.clipsToBounds = true
        previewImageView.layer.cornerRadius = 10
        previewImageView.backgroundColor = .systemGray6

        titleLabel.font = .systemFont(ofSize: 16, weight: .semibold)
        titleLabel.numberOfLines = 2

        descriptionLabel.font = .systemFont(ofSize: 13, weight: .regular)
        descriptionLabel.textColor = .secondaryLabel
        descriptionLabel.numberOfLines = 3

        let stack = UIStackView(arrangedSubviews: [titleLabel, descriptionLabel])
        stack.axis = .vertical
        stack.spacing = 6

        contentView.addSubview(previewImageView)
        contentView.addSubview(stack)

        previewImageView.pinLeft(to: contentView, 16)
        previewImageView.pinTop(to: contentView, 12)
        previewImageView.pinBottom(to: contentView, 12, .lsOE)
        previewImageView.setWidth(110)
        previewImageView.setHeight(80)

        previewImageView.addSubview(shimmer)
        shimmer.pin(to: previewImageView)

        stack.pinLeft(to: previewImageView.trailingAnchor, 12)
        stack.pinRight(to: contentView, 16)
        stack.pinCenterY(to: previewImageView)

        stack.pinTop(to: contentView, 12, .grOE)
        stack.pinBottom(to: contentView, 12, .lsOE)
    }
}
