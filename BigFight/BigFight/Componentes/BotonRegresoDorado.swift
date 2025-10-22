//
//  BotonRegresoDorado.swift
//  BigFight
//
//  Created by Codex on 2025-10-23.
//

import UIKit
import SnapKit

final class BotonRegresoDorado: UIView {

    private let boton = UIButton(type: .system)
    var accionToque: (() -> Void)?

    override var intrinsicContentSize: CGSize {
        return CGSize(width: 96, height: 36)
    }

    override init(frame: CGRect) {
        super.init(frame: frame)
        configurarInterfaz()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        configurarInterfaz()
    }

    private func configurarInterfaz() {
        backgroundColor = UIColor(white: 0, alpha: 0.2)
        layer.cornerRadius = 18
        layer.borderWidth = 1
        layer.borderColor = UIColor(red: 0.97, green: 0.86, blue: 0.45, alpha: 1).cgColor

        boton.setTitle("Back", for: .normal)
        boton.setTitleColor(UIColor(red: 0.97, green: 0.86, blue: 0.45, alpha: 1), for: .normal)
        boton.titleLabel?.font = UIFont.systemFont(ofSize: 15, weight: .semibold)
        boton.setImage(UIImage(systemName: "chevron.left")?.withRenderingMode(.alwaysTemplate), for: .normal)
        boton.tintColor = UIColor(red: 0.97, green: 0.86, blue: 0.45, alpha: 1)
        boton.semanticContentAttribute = .forceLeftToRight
        boton.imageEdgeInsets = UIEdgeInsets(top: 0, left: -4, bottom: 0, right: 4)
        boton.addTarget(self, action: #selector(tocarBoton), for: .touchUpInside)

        addSubview(boton)
        boton.snp.makeConstraints { construccion in
            construccion.edges.equalToSuperview().inset(UIEdgeInsets(top: 4, left: 8, bottom: 4, right: 12))
        }
    }

    @objc private func tocarBoton() {
        accionToque?()
    }
}
