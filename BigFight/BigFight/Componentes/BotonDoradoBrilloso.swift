//
//  BotonDoradoBrilloso.swift
//  BigFight
//
//  Created by Codex on 2025-10-23.
//

import UIKit

final class BotonDoradoBrilloso: UIButton {

    private let capaGradiente = CAGradientLayer()
    private let capaBrilloSuperior = CALayer()

    override init(frame: CGRect) {
        super.init(frame: frame)
        configurarApariencia()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        configurarApariencia()
    }

    private func configurarApariencia() {
        setTitleColor(.white, for: .normal)
        titleLabel?.font = UIFont.systemFont(ofSize: 18, weight: .bold)
        backgroundColor = .clear
        layer.cornerRadius = 16
        clipsToBounds = false
        capaGradiente.colors = [
            UIColor(red: 0.98, green: 0.86, blue: 0.45, alpha: 1).cgColor,
            UIColor(red: 0.85, green: 0.63, blue: 0.24, alpha: 1).cgColor
        ]
        capaGradiente.startPoint = CGPoint(x: 0, y: 0.5)
        capaGradiente.endPoint = CGPoint(x: 1, y: 0.5)
        capaGradiente.cornerRadius = 16
        layer.insertSublayer(capaGradiente, at: 0)

        capaBrilloSuperior.backgroundColor = UIColor(white: 1, alpha: 0.18).cgColor
        capaBrilloSuperior.cornerRadius = 16
        layer.insertSublayer(capaBrilloSuperior, above: capaGradiente)

        layer.shadowColor = UIColor.black.cgColor
        layer.shadowOpacity = 0.45
        layer.shadowRadius = 10
        layer.shadowOffset = CGSize(width: 0, height: 6)
    }

    override var isHighlighted: Bool {
        didSet {
            let escala: CGFloat = isHighlighted ? 0.97 : 1.0
            transform = CGAffineTransform(scaleX: escala, y: escala)
        }
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        capaGradiente.frame = bounds
        capaBrilloSuperior.frame = CGRect(x: 0,
                                          y: 0,
                                          width: bounds.width,
                                          height: bounds.height * 0.45)
    }
}
