//
//  VistaCartaMini.swift
//  BigFight
//
//  Created by Codex on 2025-10-23.
//

import UIKit
import SnapKit

final class VistaCartaMini: UIView {

    private let vistaFondo = UIView()
    private let imagenContenido = UIImageView()
    private let etiquetaContenido = UILabel()

    override var intrinsicContentSize: CGSize {
        return CGSize(width: 62, height: 82)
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
        layer.cornerRadius = 10
        clipsToBounds = false

        vistaFondo.layer.cornerRadius = 10
        vistaFondo.layer.borderWidth = 1
        vistaFondo.layer.borderColor = UIColor(red: 0.9, green: 0.75, blue: 0.35, alpha: 1).cgColor
        vistaFondo.backgroundColor = UIColor(red: 0.18, green: 0.14, blue: 0.08, alpha: 1)

        imagenContenido.contentMode = .scaleAspectFit
        imagenContenido.clipsToBounds = true

        etiquetaContenido.font = UIFont.systemFont(ofSize: 12, weight: .bold)
        etiquetaContenido.textColor = UIColor(red: 0.97, green: 0.86, blue: 0.45, alpha: 1)
        etiquetaContenido.textAlignment = .center
        etiquetaContenido.numberOfLines = 2

        addSubview(vistaFondo)
        vistaFondo.snp.makeConstraints { construccion in
            construccion.edges.equalToSuperview()
        }

        vistaFondo.addSubview(imagenContenido)
        vistaFondo.addSubview(etiquetaContenido)

        imagenContenido.snp.makeConstraints { construccion in
            construccion.edges.equalToSuperview().inset(6)
        }

        etiquetaContenido.snp.makeConstraints { construccion in
            construccion.edges.equalToSuperview().inset(6)
        }
    }

    func configurarCon(carta: CartaJuego) {
        if let imagen = UIImage(named: carta.identificador) {
            imagenContenido.image = imagen
            etiquetaContenido.text = nil
            etiquetaContenido.isHidden = true
        } else {
            imagenContenido.image = nil
            etiquetaContenido.text = carta.descripcionVisual
            etiquetaContenido.isHidden = false
        }
    }
}
