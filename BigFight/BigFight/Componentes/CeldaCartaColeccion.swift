//
//  CeldaCartaColeccion.swift
//  BigFight
//
//  Created by Codex on 2025-10-23.
//

import UIKit
import SnapKit

final class CeldaCartaColeccion: UICollectionViewCell {
    static let identificador = "CeldaCartaColeccion"

    private let vistaFondo = UIView()
    private let imagenContenido = UIImageView()
    private let etiquetaContenido = UILabel()

    override init(frame: CGRect) {
        super.init(frame: frame)
        configurarInterfaz()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        configurarInterfaz()
    }

    private func configurarInterfaz() {
        contentView.backgroundColor = .clear
        vistaFondo.layer.cornerRadius = 16
        vistaFondo.layer.borderWidth = 1.5
        vistaFondo.layer.borderColor = UIColor(red: 0.95, green: 0.8, blue: 0.4, alpha: 1).cgColor
        vistaFondo.backgroundColor = UIColor(white: 0.1, alpha: 0.7)
        vistaFondo.clipsToBounds = true

        imagenContenido.contentMode = .scaleAspectFit
        imagenContenido.clipsToBounds = true
        imagenContenido.tintColor = UIColor(red: 0.97, green: 0.86, blue: 0.45, alpha: 1)

        etiquetaContenido.font = UIFont.systemFont(ofSize: 16, weight: .heavy)
        etiquetaContenido.textColor = UIColor(red: 0.97, green: 0.86, blue: 0.45, alpha: 1)
        etiquetaContenido.textAlignment = .center
        etiquetaContenido.numberOfLines = 2

        contentView.addSubview(vistaFondo)
        vistaFondo.snp.makeConstraints { construccion in
            construccion.edges.equalToSuperview()
        }

        vistaFondo.addSubview(imagenContenido)
        vistaFondo.addSubview(etiquetaContenido)

        imagenContenido.snp.makeConstraints { construccion in
            construccion.edges.equalToSuperview().inset(8)
        }

        etiquetaContenido.snp.makeConstraints { construccion in
            construccion.edges.equalToSuperview().inset(8)
        }
    }

    func configurarCon(carta: CartaJuego, revelada: Bool) {
        if revelada {
            vistaFondo.backgroundColor = UIColor(red: 0.16, green: 0.12, blue: 0.06, alpha: 1)
            if let imagen = UIImage(named: carta.identificador) {
                imagenContenido.image = imagen
                etiquetaContenido.text = nil
                etiquetaContenido.isHidden = true
            } else {
                imagenContenido.image = nil
                etiquetaContenido.text = carta.descripcionVisual
                etiquetaContenido.isHidden = false
            }
            animarRevelacion()
        } else {
            vistaFondo.backgroundColor = UIColor(white: 0.1, alpha: 0.9)
            etiquetaContenido.text = nil
            etiquetaContenido.isHidden = true
            imagenContenido.image = UIImage(named: "cover")
        }
    }

    private func animarRevelacion() {
        contentView.transform = CGAffineTransform(scaleX: 0.8, y: 0.8)
        UIView.animate(withDuration: 0.18,
                       delay: 0,
                       usingSpringWithDamping: 0.5,
                       initialSpringVelocity: 1,
                       options: .curveEaseOut,
                       animations: {
            self.contentView.transform = .identity
        }, completion: nil)
    }
}
