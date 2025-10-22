//
//  ControladorHistorial.swift
//  BigFight
//
//  Created by Codex on 2025-10-23.
//

import UIKit
import SnapKit

final class ControladorHistorial: UIViewController {

    private lazy var presentador = PresentadorHistorial(vista: self)
    private let tablaRegistros = UITableView(frame: .zero, style: .insetGrouped)
    private let capaGradiente = CAGradientLayer()
    private let botonRegreso = BotonRegresoDorado()

    override func viewDidLoad() {
        super.viewDidLoad()
        configurarInterfaz()
        presentador.cargarRegistros()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationController?.setNavigationBarHidden(false, animated: animated)
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        capaGradiente.frame = view.bounds
    }

    private func configurarInterfaz() {
        title = "Battle Records"
        view.backgroundColor = .black
        
        navigationController?.navigationBar.tintColor = UIColor(red: 0.97, green: 0.86, blue: 0.45, alpha: 1)
        let atributosTitulo: [NSAttributedString.Key: Any] = [.foregroundColor: UIColor(red: 0.97, green: 0.86, blue: 0.45, alpha: 1)]
        navigationController?.navigationBar.titleTextAttributes = atributosTitulo
        navigationItem.hidesBackButton = true
        navigationItem.largeTitleDisplayMode = .never
        
        configurarGradiente()
        configurarTabla()
        configurarBotonRegreso()
    }

    private func configurarGradiente() {
        capaGradiente.colors = [
            UIColor(red: 12/255, green: 10/255, blue: 6/255, alpha: 1).cgColor,
            UIColor(red: 44/255, green: 30/255, blue: 12/255, alpha: 1).cgColor,
            UIColor(red: 10/255, green: 8/255, blue: 4/255, alpha: 1).cgColor
        ]
        capaGradiente.locations = [0, 0.6, 1]
        view.layer.insertSublayer(capaGradiente, at: 0)
    }

    private func configurarTabla() {
        tablaRegistros.backgroundColor = UIColor(white: 0, alpha: 0.2)
        tablaRegistros.layer.cornerRadius = 20
        tablaRegistros.layer.borderWidth = 1
        tablaRegistros.layer.borderColor = UIColor(red: 0.82, green: 0.65, blue: 0.28, alpha: 0.9).cgColor
        tablaRegistros.separatorStyle = .none
        tablaRegistros.showsVerticalScrollIndicator = false
        tablaRegistros.dataSource = self
        tablaRegistros.delegate = self
        tablaRegistros.register(CeldaRegistroBatalla.self, forCellReuseIdentifier: CeldaRegistroBatalla.identificador)

        view.addSubview(tablaRegistros)
        tablaRegistros.snp.makeConstraints { construccion in
            construccion.edges.equalTo(view.safeAreaLayoutGuide).inset(UIEdgeInsets(top: 16, left: 16, bottom: 16, right: 16))
        }
    }

    private func configurarBotonRegreso() {
        navigationController?.navigationBar.prefersLargeTitles = false
        navigationController?.navigationBar.tintColor = UIColor(red: 0.97, green: 0.86, blue: 0.45, alpha: 1)
        navigationItem.hidesBackButton = true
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
}

extension ControladorHistorial: UITableViewDataSource, UITableViewDelegate {
    func numberOfSections(in tableView: UITableView) -> Int {
        presentador.numeroSecciones()
    }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        presentador.numeroRegistros(en: section)
    }

    func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        guard presentador.numeroRegistros(en: section) > 0 else { return nil }
        let etiqueta = UILabel()
        etiqueta.text = presentador.tituloSeccion(indice: section)
        etiqueta.font = UIFont.systemFont(ofSize: 18, weight: .bold)
        etiqueta.textColor = UIColor(red: 0.97, green: 0.86, blue: 0.45, alpha: 1)
        etiqueta.backgroundColor = .clear
        return etiqueta
    }

    func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        presentador.numeroRegistros(en: section) > 0 ? 36 : 0.01
    }

    func tableView(_ tableView: UITableView, heightForFooterInSection section: Int) -> CGFloat {
        0.01
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let celda = tableView.dequeueReusableCell(withIdentifier: CeldaRegistroBatalla.identificador, for: indexPath) as? CeldaRegistroBatalla,
              let registro = presentador.registro(indiceRuta: indexPath) else {
            return UITableViewCell()
        }
        celda.configurarCon(registro: registro)
        return celda
    }
}

extension ControladorHistorial: ProtocoloVistaHistorial {
    func recargarDatos() {
        tablaRegistros.reloadData()
    }
}
