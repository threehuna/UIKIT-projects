//
//  SeldonNewsPageDTO.swift
//  HW5_Ivanov
//
//  Created by Иван Иванов on 09.02.2026.
//


import Foundation

struct SeldonNewsPageDTO: Decodable {
    let news: [SeldonArticleDTO]
    let requestId: String

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        self.news = (try? c.decode([SeldonArticleDTO].self, forKey: .news)) ?? []
        self.requestId = (try? c.decode(String.self, forKey: .requestId)) ?? ""
    }

    private enum CodingKeys: String, CodingKey {
        case news
        case requestId
    }
}

struct SeldonArticleDTO: Decodable {
    let newsId: Int
    let title: String?
    let announce: String?
    let img: SeldonImageDTO?

    private enum CodingKeys: String, CodingKey {
        case newsId
        case title
        case announce
        case img
    }
}

struct SeldonImageDTO: Decodable {
    let url: URL?

    private enum CodingKeys: String, CodingKey {
        case url
    }
}
