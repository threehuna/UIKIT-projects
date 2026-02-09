//
//  ImageLoader.swift
//  HW5_Ivanov
//
//  Created by Иван Иванов on 09.02.2026.
//


import UIKit

final class ImageLoader {

    static let shared = ImageLoader()

    private let cache = NSCache<NSURL, UIImage>()
    private let lock = NSLock()
    private var tasks: [UUID: URLSessionDataTask] = [:]

    private init() {}

    @discardableResult
    func load(_ url: URL, completion: @escaping (UIImage?) -> Void) -> UUID {
        let nsURL = url as NSURL

        if let cached = cache.object(forKey: nsURL) {
            DispatchQueue.main.async { completion(cached) }
            return UUID()
        }

        let token = UUID()
        let task = URLSession.shared.dataTask(with: url) { [weak self] data, _, _ in
            guard let self else { return }

            let image: UIImage?
            if let data, let img = UIImage(data: data) {
                image = img
                self.cache.setObject(img, forKey: nsURL)
            } else {
                image = nil
            }

            DispatchQueue.main.async { completion(image) }

            self.lock.lock()
            self.tasks[token] = nil
            self.lock.unlock()
        }

        lock.lock()
        tasks[token] = task
        lock.unlock()

        task.resume()
        return token
    }

    func cancel(_ token: UUID?) {
        guard let token else { return }
        lock.lock()
        let task = tasks[token]
        tasks[token] = nil
        lock.unlock()
        task?.cancel()
    }
}
