//
//  VistaEmergenteMensaje.swift
//  BigFight
//
//  Created by Codex on 2025-10-23.
//

import UIKit
import SnapKit

final class VistaEmergenteMensaje: UIView {

    private let vistaOscura = UIView()
    private let contenedor = UIView()
    private let etiquetaTitulo = UILabel()
    private let etiquetaMensaje = UILabel()
    private let botonAceptar = BotonDoradoBrilloso()

    var accionCerrar: (() -> Void)?

    override init(frame: CGRect) {
        super.init(frame: frame)
        configurarInterfaz()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        configurarInterfaz()
    }

    private func configurarInterfaz() {
        vistaOscura.backgroundColor = UIColor(white: 0, alpha: 0.55)
        addSubview(vistaOscura)
        vistaOscura.snp.makeConstraints { construccion in
            construccion.edges.equalToSuperview()
        }

        contenedor.backgroundColor = UIColor(red: 24/255, green: 18/255, blue: 10/255, alpha: 0.96)
        contenedor.layer.cornerRadius = 24
        contenedor.layer.borderWidth = 1.5
        contenedor.layer.borderColor = UIColor(red: 0.94, green: 0.78, blue: 0.32, alpha: 1).cgColor
        contenedor.layer.shadowColor = UIColor.black.cgColor
        contenedor.layer.shadowRadius = 16
        contenedor.layer.shadowOpacity = 0.35
        contenedor.layer.shadowOffset = CGSize(width: 0, height: 10)

        addSubview(contenedor)
        contenedor.snp.makeConstraints { construccion in
            construccion.center.equalToSuperview()
            construccion.width.lessThanOrEqualTo(360)
            construccion.width.equalToSuperview().multipliedBy(0.8)
        }

        etiquetaTitulo.text = "Success"
        etiquetaTitulo.font = UIFont.systemFont(ofSize: 22, weight: .heavy)
        etiquetaTitulo.textColor = UIColor(red: 0.97, green: 0.86, blue: 0.45, alpha: 1)
        etiquetaTitulo.textAlignment = .center

        etiquetaMensaje.font = UIFont.systemFont(ofSize: 16, weight: .regular)
        etiquetaMensaje.textColor = UIColor(white: 0.92, alpha: 1)
        etiquetaMensaje.numberOfLines = 0
        etiquetaMensaje.textAlignment = .center

        botonAceptar.setTitle("Great!", for: .normal)
        botonAceptar.addTarget(self, action: #selector(tocarAceptar), for: .touchUpInside)

        contenedor.addSubview(etiquetaTitulo)
        contenedor.addSubview(etiquetaMensaje)
        contenedor.addSubview(botonAceptar)

        etiquetaTitulo.snp.makeConstraints { construccion in
            construccion.top.equalToSuperview().offset(24)
            construccion.leading.trailing.equalToSuperview().inset(24)
        }

        etiquetaMensaje.snp.makeConstraints { construccion in
            construccion.top.equalTo(etiquetaTitulo.snp.bottom).offset(12)
            construccion.leading.trailing.equalToSuperview().inset(24)
        }

        botonAceptar.snp.makeConstraints { construccion in
            construccion.top.equalTo(etiquetaMensaje.snp.bottom).offset(20)
            construccion.leading.trailing.equalToSuperview().inset(24)
            construccion.height.equalTo(50)
            construccion.bottom.equalToSuperview().offset(-22)
        }
    }

    func configurarMensaje(_ texto: String) {
        etiquetaMensaje.text = texto
    }

    func animarPresentacion() {
        contenedor.transform = CGAffineTransform(scaleX: 0.85, y: 0.85)
        contenedor.alpha = 0
        UIView.animate(withDuration: 0.28,
                       delay: 0,
                       usingSpringWithDamping: 0.8,
                       initialSpringVelocity: 0.6,
                       options: .curveEaseOut,
                       animations: {
            self.contenedor.transform = .identity
            self.contenedor.alpha = 1
        }, completion: nil)
    }

    @objc private func tocarAceptar() {
        UIView.animate(withDuration: 0.2, animations: {
            self.alpha = 0
        }, completion: { _ in
            self.removeFromSuperview()
            self.accionCerrar?()
        })
    }
}
