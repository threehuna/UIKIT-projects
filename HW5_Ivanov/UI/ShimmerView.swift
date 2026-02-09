//
//  ShimmerView.swift
//  HW5_Ivanov
//
//  Created by Иван Иванов on 09.02.2026.
//


import UIKit

final class ShimmerView: UIView {

    private let gradient = CAGradientLayer()

    override init(frame: CGRect) {
        super.init(frame: frame)
        isUserInteractionEnabled = false
        backgroundColor = .clear

        gradient.startPoint = CGPoint(x: 0.0, y: 0.5)
        gradient.endPoint = CGPoint(x: 1.0, y: 0.5)
        gradient.locations = [0.0, 0.5, 1.0]
        gradient.colors = [
            UIColor.systemGray5.cgColor,
            UIColor.systemGray4.cgColor,
            UIColor.systemGray5.cgColor
        ]

        layer.addSublayer(gradient)
        isHidden = true
    }

    required init?(coder: NSCoder) { nil }

    override func layoutSubviews() {
        super.layoutSubviews()
        gradient.frame = bounds
    }

    func start() {
        isHidden = false
        let anim = CABasicAnimation(keyPath: "locations")
        anim.fromValue = [-1.0, -0.5, 0.0]
        anim.toValue = [1.0, 1.5, 2.0]
        anim.duration = 1.0
        anim.repeatCount = .infinity
        gradient.add(anim, forKey: "shimmer")
    }

    func stop() {
        gradient.removeAnimation(forKey: "shimmer")
        isHidden = true
    }
}
