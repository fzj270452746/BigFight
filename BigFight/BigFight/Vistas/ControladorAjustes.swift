//
//  ControladorAjustes.swift
//  BigFight
//
//  Created by Codex on 2025-10-23.
//

import UIKit
import SnapKit

final class ControladorAjustes: UIViewController {

    private let capaGradiente = CAGradientLayer()
    private let vistaScroll = UIScrollView()
    private let pilaContenido = UIStackView()
    private let tarjetaGuia = UIView()
    private let tarjetaRetroalimentacion = UIView()
    private let etiquetaGuiaTitulo = UILabel()
    private let etiquetaGuiaDescripcion = UILabel()
    private let etiquetaRetroTitulo = UILabel()
    private let etiquetaRetroDescripcion = UILabel()
    private let campoRetroalimentacion = UITextView()
    private let botonEnviarRetroalimentacion = BotonDoradoBrilloso()
    private let etiquetaConfirmacion = UILabel()
    private var vistaEmergenteMensaje: VistaEmergenteMensaje?

    private let botonRegreso = BotonRegresoDorado()
    private let servicioRetroalimentacion: ServicioRetroalimentacion

    init(servicioRetroalimentacion: ServicioRetroalimentacion = .compartido) {
        self.servicioRetroalimentacion = servicioRetroalimentacion
        super.init(nibName: nil, bundle: nil)
        title = "Settings"
    }

    required init?(coder: NSCoder) {
        self.servicioRetroalimentacion = .compartido
        super.init(coder: coder)
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        configurarInterfaz()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        capaGradiente.frame = view.bounds
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationController?.setNavigationBarHidden(false, animated: animated)
    }

    private func configurarInterfaz() {
        view.backgroundColor = .black
        configurarGradiente()
        configurarBarraNavegacion()
        configurarBotonRegreso()
        configurarScroll()
        configurarTarjetaGuia()
        configurarTarjetaRetroalimentacion()
        pilaContenido.setCustomSpacing(24, after: tarjetaGuia)
    }

    private func configurarGradiente() {
        capaGradiente.colors = [
            UIColor(red: 16/255, green: 12/255, blue: 6/255, alpha: 1).cgColor,
            UIColor(red: 40/255, green: 28/255, blue: 12/255, alpha: 1).cgColor,
            UIColor(red: 10/255, green: 8/255, blue: 4/255, alpha: 1).cgColor
        ]
        capaGradiente.locations = [0, 0.5, 1]
        view.layer.insertSublayer(capaGradiente, at: 0)
    }

    private func configurarBarraNavegacion() {
        navigationController?.navigationBar.prefersLargeTitles = false
        navigationController?.navigationBar.tintColor = UIColor(red: 0.97, green: 0.86, blue: 0.45, alpha: 1)
        let atributosTitulo: [NSAttributedString.Key: Any] = [.foregroundColor: UIColor(red: 0.97, green: 0.86, blue: 0.45, alpha: 1)]
        navigationController?.navigationBar.titleTextAttributes = atributosTitulo
        navigationItem.hidesBackButton = true
        navigationItem.largeTitleDisplayMode = .never
    }

    private func configurarScroll() {
        vistaScroll.showsVerticalScrollIndicator = false
        view.addSubview(vistaScroll)
        vistaScroll.snp.makeConstraints { construccion in
            construccion.edges.equalTo(view.safeAreaLayoutGuide).inset(UIEdgeInsets(top: 0, left: 16, bottom: 16, right: 16))
        }

        pilaContenido.axis = .vertical
        pilaContenido.alignment = .fill
        pilaContenido.spacing = 16
        vistaScroll.addSubview(pilaContenido)
        pilaContenido.snp.makeConstraints { construccion in
            construccion.edges.equalToSuperview()
            construccion.width.equalTo(vistaScroll.snp.width)
        }

        configurarTarjetaBase(tarjetaGuia)
        configurarTarjetaBase(tarjetaRetroalimentacion)

        pilaContenido.addArrangedSubview(tarjetaGuia)
        pilaContenido.addArrangedSubview(tarjetaRetroalimentacion)
    }

    private func configurarBotonRegreso() {
        botonRegreso.accionToque = { [weak self] in
            self?.navigationController?.popViewController(animated: true)
        }
        let contenedor = UIView(frame: CGRect(origin: .zero, size: botonRegreso.intrinsicContentSize))
        contenedor.addSubview(botonRegreso)
        botonRegreso.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            botonRegreso.topAnchor.constraint(equalTo: contenedor.topAnchor),
            botonRegreso.bottomAnchor.constraint(equalTo: contenedor.bottomAnchor),
            botonRegreso.leadingAnchor.constraint(equalTo: contenedor.leadingAnchor),
            botonRegreso.trailingAnchor.constraint(equalTo: contenedor.trailingAnchor)
        ])
        navigationItem.leftBarButtonItem = UIBarButtonItem(customView: contenedor)
    }

    private func configurarTarjetaBase(_ tarjeta: UIView) {
        tarjeta.backgroundColor = UIColor(white: 0.05, alpha: 0.65)
        tarjeta.layer.cornerRadius = 22
        tarjeta.layer.borderWidth = 1.2
        tarjeta.layer.borderColor = UIColor(red: 0.86, green: 0.7, blue: 0.32, alpha: 0.8).cgColor
        tarjeta.layer.shadowColor = UIColor.black.cgColor
        tarjeta.layer.shadowOpacity = 0.25
        tarjeta.layer.shadowRadius = 12
        tarjeta.layer.shadowOffset = CGSize(width: 0, height: 6)
    }

    private func configurarTarjetaGuia() {
        etiquetaGuiaTitulo.text = "Game Guide"
        etiquetaGuiaTitulo.font = UIFont.systemFont(ofSize: 22, weight: .heavy)
        etiquetaGuiaTitulo.textColor = UIColor(red: 0.97, green: 0.86, blue: 0.45, alpha: 1)

        etiquetaGuiaDescripcion.font = UIFont.systemFont(ofSize: 16, weight: .regular)
        etiquetaGuiaDescripcion.textColor = UIColor(white: 0.92, alpha: 1)
        etiquetaGuiaDescripcion.numberOfLines = 0
        etiquetaGuiaDescripcion.text = """
        - Choose one of the three duel tiers to decide how many tiles appear on the board.
        - Both sides alternate turns; tiles reveal their suit and value once collected.
        - Tubes, Bamboos and Characters use the ciizo, rwieu, jsueq prefixes with values 1–9.
        - Special specu tiles shimmer but hold zero points, so plan around them.
        - The winner of each duel earns 10 points; the losing side loses 10.
        - Draws leave the global scoreboard untouched.
        - When either participant hits zero points, the match resets for that difficulty.
        - Track every duel from the home screen history to monitor your momentum.
        """

        tarjetaGuia.addSubview(etiquetaGuiaTitulo)
        tarjetaGuia.addSubview(etiquetaGuiaDescripcion)

        etiquetaGuiaTitulo.snp.makeConstraints { construccion in
            construccion.top.equalToSuperview().offset(24)
            construccion.leading.trailing.equalToSuperview().inset(20)
        }

        etiquetaGuiaDescripcion.snp.makeConstraints { construccion in
            construccion.top.equalTo(etiquetaGuiaTitulo.snp.bottom).offset(16)
            construccion.leading.trailing.equalToSuperview().inset(20)
            construccion.bottom.equalToSuperview().offset(-24)
        }
    }

    private func configurarTarjetaRetroalimentacion() {
        etiquetaRetroTitulo.text = "Feedback"
        etiquetaRetroTitulo.font = UIFont.systemFont(ofSize: 22, weight: .heavy)
        etiquetaRetroTitulo.textColor = UIColor(red: 0.97, green: 0.86, blue: 0.45, alpha: 1)

        etiquetaRetroDescripcion.text = "Share your ideas or issues. Messages stay on this device so you can review them with the team."
        etiquetaRetroDescripcion.font = UIFont.systemFont(ofSize: 15, weight: .regular)
        etiquetaRetroDescripcion.textColor = UIColor(white: 0.9, alpha: 0.9)
        etiquetaRetroDescripcion.numberOfLines = 0

        campoRetroalimentacion.backgroundColor = UIColor(white: 0.08, alpha: 0.9)
        campoRetroalimentacion.layer.cornerRadius = 14
        campoRetroalimentacion.layer.borderWidth = 1
        campoRetroalimentacion.layer.borderColor = UIColor(red: 0.86, green: 0.7, blue: 0.32, alpha: 0.7).cgColor
        campoRetroalimentacion.font = UIFont.systemFont(ofSize: 15)
        campoRetroalimentacion.textColor = UIColor(white: 0.93, alpha: 1)
        campoRetroalimentacion.contentInset = UIEdgeInsets(top: 10, left: 8, bottom: 10, right: 8)
        campoRetroalimentacion.heightAnchor.constraint(equalToConstant: 140).isActive = true

        botonEnviarRetroalimentacion.setTitle("Submit Feedback", for: .normal)
        botonEnviarRetroalimentacion.addTarget(self, action: #selector(tocarEnviarRetroalimentacion), for: .touchUpInside)

        etiquetaConfirmacion.font = UIFont.systemFont(ofSize: 13, weight: .medium)
        etiquetaConfirmacion.textColor = UIColor(red: 0.48, green: 0.85, blue: 0.52, alpha: 1)
        etiquetaConfirmacion.textAlignment = .center
        etiquetaConfirmacion.isHidden = true

        tarjetaRetroalimentacion.addSubview(etiquetaRetroTitulo)
        tarjetaRetroalimentacion.addSubview(etiquetaRetroDescripcion)
        tarjetaRetroalimentacion.addSubview(campoRetroalimentacion)
        tarjetaRetroalimentacion.addSubview(botonEnviarRetroalimentacion)
        tarjetaRetroalimentacion.addSubview(etiquetaConfirmacion)

        etiquetaRetroTitulo.snp.makeConstraints { construccion in
            construccion.top.equalToSuperview().offset(24)
            construccion.leading.trailing.equalToSuperview().inset(20)
        }

        etiquetaRetroDescripcion.snp.makeConstraints { construccion in
            construccion.top.equalTo(etiquetaRetroTitulo.snp.bottom).offset(12)
            construccion.leading.trailing.equalToSuperview().inset(20)
        }

        campoRetroalimentacion.snp.makeConstraints { construccion in
            construccion.top.equalTo(etiquetaRetroDescripcion.snp.bottom).offset(16)
            construccion.leading.trailing.equalToSuperview().inset(20)
        }

        botonEnviarRetroalimentacion.snp.makeConstraints { construccion in
            construccion.top.equalTo(campoRetroalimentacion.snp.bottom).offset(18)
            construccion.leading.trailing.equalToSuperview().inset(20)
            construccion.height.equalTo(54)
        }

        etiquetaConfirmacion.snp.makeConstraints { construccion in
            construccion.top.equalTo(botonEnviarRetroalimentacion.snp.bottom).offset(12)
            construccion.leading.trailing.equalToSuperview().inset(20)
            construccion.bottom.equalToSuperview().offset(-22)
        }
    }

    @objc private func tocarEnviarRetroalimentacion() {
        let mensaje = campoRetroalimentacion.text ?? ""
        guard mensaje.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == false else {
            mostrarConfirmacion(texto: "Please enter a message before submitting.", exito: false)
            return
        }
        servicioRetroalimentacion.guardarMensaje(mensaje)
        campoRetroalimentacion.text = ""
        mostrarConfirmacion(texto: "Feedback submitted successfully!", exito: true)
    }

    private func mostrarConfirmacion(texto: String, exito: Bool) {
        if exito {
            etiquetaConfirmacion.isHidden = true
            presentarEmergenteExito(mensaje: texto)
        } else {
            etiquetaConfirmacion.text = texto
            etiquetaConfirmacion.textColor = UIColor(red: 0.94, green: 0.52, blue: 0.32, alpha: 1)
            etiquetaConfirmacion.isHidden = false
            etiquetaConfirmacion.alpha = 0
            UIView.animate(withDuration: 0.3) {
                self.etiquetaConfirmacion.alpha = 1
            }
        }
    }

    private func presentarEmergenteExito(mensaje: String) {
        vistaEmergenteMensaje?.removeFromSuperview()
        let emergente = VistaEmergenteMensaje()
        emergente.configurarMensaje(mensaje)
        emergente.accionCerrar = { [weak self] in
            self?.vistaEmergenteMensaje = nil
        }
        vistaEmergenteMensaje = emergente
        view.addSubview(emergente)
        emergente.snp.makeConstraints { construccion in
            construccion.edges.equalToSuperview()
        }
        emergente.animarPresentacion()
    }
}
