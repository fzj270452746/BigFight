//
//  CeldaRegistroBatalla.swift
//  BigFight
//
//  Created by Codex on 2025-10-23.
//

import UIKit
import SnapKit

final class CeldaRegistroBatalla: UITableViewCell {
    static let identificador = "CeldaRegistroBatalla"

    private let contenedorFondo = UIView()
    private let etiquetaResultado = UILabel()
    private let etiquetaDetalle = UILabel()
    private let etiquetaFecha = UILabel()

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        configurarInterfaz()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        configurarInterfaz()
    }

    private func configurarInterfaz() {
        backgroundColor = .clear
        selectionStyle = .none

        contenedorFondo.backgroundColor = UIColor(white: 0.02, alpha: 0.7)
        contenedorFondo.layer.cornerRadius = 14
        contenedorFondo.layer.borderWidth = 1
        contenedorFondo.layer.borderColor = UIColor(red: 0.86, green: 0.7, blue: 0.32, alpha: 0.7).cgColor

        etiquetaResultado.font = UIFont.systemFont(ofSize: 16, weight: .bold)
        etiquetaResultado.textColor = UIColor(red: 0.97, green: 0.86, blue: 0.45, alpha: 1)

        etiquetaDetalle.font = UIFont.systemFont(ofSize: 14, weight: .medium)
        etiquetaDetalle.textColor = UIColor(white: 0.92, alpha: 1)

        etiquetaFecha.font = UIFont.systemFont(ofSize: 12, weight: .regular)
        etiquetaFecha.textColor = UIColor(white: 0.8, alpha: 0.8)

        contentView.addSubview(contenedorFondo)
        contenedorFondo.snp.makeConstraints { construccion in
            construccion.edges.equalToSuperview().inset(UIEdgeInsets(top: 6, left: 16, bottom: 6, right: 16))
        }

        contenedorFondo.addSubview(etiquetaResultado)
        contenedorFondo.addSubview(etiquetaDetalle)
        contenedorFondo.addSubview(etiquetaFecha)

        etiquetaResultado.snp.makeConstraints { construccion in
            construccion.top.equalToSuperview().offset(12)
            construccion.leading.trailing.equalToSuperview().inset(12)
        }

        etiquetaDetalle.snp.makeConstraints { construccion in
            construccion.top.equalTo(etiquetaResultado.snp.bottom).offset(4)
            construccion.leading.trailing.equalToSuperview().inset(12)
        }

        etiquetaFecha.snp.makeConstraints { construccion in
            construccion.top.equalTo(etiquetaDetalle.snp.bottom).offset(8)
            construccion.leading.trailing.equalToSuperview().inset(12)
            construccion.bottom.equalToSuperview().offset(-12)
        }
    }

    func configurarCon(registro: RegistroBatalla) {
        etiquetaResultado.text = registro.resultado.mensajeVisual
        etiquetaDetalle.text = "Player \(registro.puntosJugador) / System \(registro.puntosSistema)"
        let formato = DateFormatter()
        formato.dateStyle = .medium
        formato.timeStyle = .short
        etiquetaFecha.text = formato.string(from: registro.fecha)
    }
}
