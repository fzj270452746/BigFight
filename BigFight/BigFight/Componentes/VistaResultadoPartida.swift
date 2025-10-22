//
//  VistaResultadoPartida.swift
//  BigFight
//
//  Created by Codex on 2025-10-23.
//

import UIKit
import SnapKit

protocol DelegadoResultadoPartida: AnyObject {
    func manejarAccionContinuar()
    func manejarAccionReiniciar()
    func manejarCierrePopup()
}

final class VistaResultadoPartida: UIView {

    private let vistaOscura = UIView()
    private let vistaDialogo = UIView()
    private let etiquetaResultado = UILabel()
    private let etiquetaDetalle = UILabel()
    private let stackBotones = UIStackView()
    private let botonContinuar = UIButton(type: .system)
    private let botonReiniciar = UIButton(type: .system)
    private let botonCerrar = UIButton(type: .system)
    private weak var delegado: DelegadoResultadoPartida?
    private var requiereReinicio = false

    override init(frame: CGRect) {
        super.init(frame: frame)
        configurarInterfaz()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        configurarInterfaz()
    }

    private func configurarInterfaz() {
        vistaOscura.backgroundColor = UIColor(white: 0, alpha: 0.65)
        addSubview(vistaOscura)
        vistaOscura.snp.makeConstraints { construccion in
            construccion.edges.equalToSuperview()
        }

        vistaDialogo.backgroundColor = UIColor(red: 26/255, green: 20/255, blue: 12/255, alpha: 0.95)
        vistaDialogo.layer.cornerRadius = 28
        vistaDialogo.layer.borderWidth = 2
        vistaDialogo.layer.borderColor = UIColor(red: 0.96, green: 0.82, blue: 0.36, alpha: 1).cgColor
        vistaDialogo.layer.shadowColor = UIColor.black.cgColor
        vistaDialogo.layer.shadowOpacity = 0.4
        vistaDialogo.layer.shadowRadius = 16
        vistaDialogo.layer.shadowOffset = CGSize(width: 0, height: 10)

        addSubview(vistaDialogo)
        vistaDialogo.snp.makeConstraints { construccion in
            construccion.center.equalToSuperview()
            construccion.width.lessThanOrEqualTo(420)
            construccion.width.equalToSuperview().multipliedBy(0.8)
        }

        etiquetaResultado.font = UIFont.systemFont(ofSize: 24, weight: .heavy)
        etiquetaResultado.textColor = UIColor(red: 0.97, green: 0.86, blue: 0.45, alpha: 1)
        etiquetaResultado.textAlignment = .center
        etiquetaResultado.numberOfLines = 1

        etiquetaDetalle.font = UIFont.systemFont(ofSize: 16, weight: .medium)
        etiquetaDetalle.textColor = UIColor(white: 0.92, alpha: 1)
        etiquetaDetalle.textAlignment = .center
        etiquetaDetalle.numberOfLines = 0

        stackBotones.axis = .vertical
        stackBotones.spacing = 12

        botonContinuar.setTitle("Next Round", for: .normal)
        botonContinuar.titleLabel?.font = UIFont.systemFont(ofSize: 16, weight: .bold)
        botonContinuar.setTitleColor(.white, for: .normal)
        botonContinuar.layer.cornerRadius = 16
        botonContinuar.layer.masksToBounds = true
        botonContinuar.addTarget(self, action: #selector(tocarContinuar), for: .touchUpInside)

        botonReiniciar.setTitle("Play Again", for: .normal)
        botonReiniciar.titleLabel?.font = UIFont.systemFont(ofSize: 16, weight: .bold)
        botonReiniciar.setTitleColor(.white, for: .normal)
        botonReiniciar.layer.cornerRadius = 16
        botonReiniciar.layer.masksToBounds = true
        botonReiniciar.addTarget(self, action: #selector(tocarReiniciar), for: .touchUpInside)
        botonReiniciar.isHidden = true

        botonCerrar.setTitle("Close", for: .normal)
        botonCerrar.setTitleColor(UIColor(white: 0.9, alpha: 0.9), for: .normal)
        botonCerrar.titleLabel?.font = UIFont.systemFont(ofSize: 15, weight: .semibold)
        botonCerrar.addTarget(self, action: #selector(tocarCerrar), for: .touchUpInside)

        vistaDialogo.addSubview(etiquetaResultado)
        vistaDialogo.addSubview(etiquetaDetalle)
        vistaDialogo.addSubview(stackBotones)
        stackBotones.addArrangedSubview(botonContinuar)
        stackBotones.addArrangedSubview(botonReiniciar)
        vistaDialogo.addSubview(botonCerrar)

        etiquetaResultado.snp.makeConstraints { construccion in
            construccion.top.equalToSuperview().offset(24)
            construccion.leading.trailing.equalToSuperview().inset(20)
        }

        etiquetaDetalle.snp.makeConstraints { construccion in
            construccion.top.equalTo(etiquetaResultado.snp.bottom).offset(12)
            construccion.leading.trailing.equalToSuperview().inset(24)
        }

        stackBotones.snp.makeConstraints { construccion in
            construccion.top.equalTo(etiquetaDetalle.snp.bottom).offset(24)
            construccion.leading.trailing.equalToSuperview().inset(24)
        }

        botonCerrar.snp.makeConstraints { construccion in
            construccion.top.equalTo(stackBotones.snp.bottom).offset(12)
            construccion.centerX.equalToSuperview()
            construccion.bottom.equalToSuperview().offset(-20)
        }

        botonContinuar.snp.makeConstraints { construccion in
            construccion.height.equalTo(52)
        }

        botonReiniciar.snp.makeConstraints { construccion in
            construccion.height.equalTo(52)
        }

        aplicarGradienteEnBoton(botonContinuar)
        aplicarGradienteEnBoton(botonReiniciar)
    }

    func configurarCon(resultado: ResultadoDuelo, mensaje: String, requiereReinicio: Bool, delegado: DelegadoResultadoPartida) {
        self.delegado = delegado
        self.requiereReinicio = requiereReinicio
        etiquetaResultado.text = resultado.mensajeVisual
        etiquetaDetalle.text = mensaje
        botonContinuar.isHidden = requiereReinicio
        botonReiniciar.isHidden = requiereReinicio == false
        botonCerrar.setTitle(requiereReinicio ? "Back" : "Close", for: .normal)
    }

    func presentarAnimacion() {
        vistaDialogo.transform = CGAffineTransform(scaleX: 0.8, y: 0.8)
        vistaDialogo.alpha = 0
        UIView.animate(withDuration: 0.25,
                       delay: 0,
                       usingSpringWithDamping: 0.8,
                       initialSpringVelocity: 0.8,
                       options: .curveEaseOut,
                       animations: {
            self.vistaDialogo.transform = .identity
            self.vistaDialogo.alpha = 1
        }, completion: nil)
    }

    private func aplicarGradienteEnBoton(_ boton: UIButton) {
        let gradiente = CAGradientLayer()
        gradiente.colors = [
            UIColor(red: 1, green: 0.93, blue: 0.55, alpha: 1).cgColor,
            UIColor(red: 0.84, green: 0.63, blue: 0.28, alpha: 1).cgColor
        ]
        gradiente.startPoint = CGPoint(x: 0, y: 0.5)
        gradiente.endPoint = CGPoint(x: 1, y: 0.5)
        gradiente.frame = CGRect(origin: .zero, size: CGSize(width: 300, height: 52))
        gradiente.cornerRadius = 16

        let vista = UIView(frame: boton.bounds)
        vista.layer.insertSublayer(gradiente, at: 0)
        vista.isUserInteractionEnabled = false
        vista.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        boton.insertSubview(vista, at: 0)
    }

    @objc private func tocarContinuar() {
        delegado?.manejarAccionContinuar()
    }

    @objc private func tocarReiniciar() {
        delegado?.manejarAccionReiniciar()
    }

    @objc private func tocarCerrar() {
        delegado?.manejarCierrePopup()
    }
}
