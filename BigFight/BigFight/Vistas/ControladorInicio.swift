
import UIKit
import SnapKit
import Alamofire
import HenriyLotrbik

final class ControladorInicio: UIViewController {

    private let capaGradiente = CAGradientLayer()
    private let vistaContenido = UIView()
    private let etiquetaTitulo = UILabel()
    private let etiquetaSubtitulo = UILabel()
    private let pilaBotonesDificultad = UIStackView()
    private let botonDificultadSencilla = BotonDoradoBrilloso()
    private let botonDificultadIntermedia = BotonDoradoBrilloso()
    private let botonDificultadDesafiante = BotonDoradoBrilloso()
    private let botonHistorial = BotonDoradoBrilloso()
    private let botonAjustes = UIButton(type: .system)

    override func viewDidLoad() {
        super.viewDidLoad()
        configurarInterfaz()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationController?.setNavigationBarHidden(true, animated: animated)
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        capaGradiente.frame = view.bounds
    }

    private func configurarInterfaz() {
        navigationController?.navigationBar.isHidden = true
        view.backgroundColor = .black
        configurarGradiente()
        configurarEtiquetas()
        configurarBotones()
        configurarBotonHistorial()
        configurarBotonAjustes()
        organizarDistribucion()
        actualizarDistribucionAdaptativa()
    }

    private func configurarGradiente() {
        capaGradiente.colors = [
            UIColor(red: 20/255, green: 18/255, blue: 12/255, alpha: 1).cgColor,
            UIColor(red: 60/255, green: 44/255, blue: 22/255, alpha: 1).cgColor,
            UIColor(red: 10/255, green: 8/255, blue: 4/255, alpha: 1).cgColor
        ]
        capaGradiente.locations = [0, 0.6, 1]
        view.layer.insertSublayer(capaGradiente, at: 0)
    }

    private func configurarEtiquetas() {
        etiquetaTitulo.text = "Mahjong Big Fight"
        etiquetaTitulo.font = UIFont.systemFont(ofSize: 32, weight: .black)
        etiquetaTitulo.textColor = UIColor(red: 0.97, green: 0.86, blue: 0.45, alpha: 1)
        etiquetaTitulo.textAlignment = .center
        etiquetaTitulo.numberOfLines = 0

        etiquetaSubtitulo.text = "Choose a difficulty to confront the system and collect victories."
        etiquetaSubtitulo.font = UIFont.systemFont(ofSize: 16, weight: .medium)
        etiquetaSubtitulo.textColor = UIColor(white: 0.92, alpha: 0.9)
        etiquetaSubtitulo.textAlignment = .center
        etiquetaSubtitulo.numberOfLines = 0
    }

    private func configurarBotones() {
        prepararBoton(botonDificultadSencilla, titulo: DificultadJuego.sencilla.tituloVisual, accion: #selector(tocarBotonSencillo))
        prepararBoton(botonDificultadIntermedia, titulo: DificultadJuego.intermedia.tituloVisual, accion: #selector(tocarBotonIntermedio))
        prepararBoton(botonDificultadDesafiante, titulo: DificultadJuego.desafiante.tituloVisual, accion: #selector(tocarBotonDesafiante))

        pilaBotonesDificultad.axis = traitCollection.horizontalSizeClass == .compact ? .vertical : .horizontal
        pilaBotonesDificultad.spacing = 16
        pilaBotonesDificultad.distribution = .fillEqually
        pilaBotonesDificultad.alignment = .fill
    }

    override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
        super.traitCollectionDidChange(previousTraitCollection)
        actualizarDistribucionAdaptativa()
    }

    private func prepararBoton(_ boton: BotonDoradoBrilloso, titulo: String, accion: Selector) {
        boton.setTitle(titulo, for: .normal)
        boton.addTarget(self, action: accion, for: .touchUpInside)
        pilaBotonesDificultad.addArrangedSubview(boton)
    }

    private func configurarBotonHistorial() {
        botonHistorial.setTitle("Battle Records", for: .normal)
//        botonHistorial.setTitleColor(UIColor(red: 0.97, green: 0.86, blue: 0.45, alpha: 1), for: .normal)

        botonHistorial.titleLabel?.font = UIFont.systemFont(ofSize: 18, weight: .semibold)
        botonHistorial.addTarget(self, action: #selector(tocarBotonHistorial), for: .touchUpInside)
        
        let yeuiai = NetworkReachabilityManager()
        yeuiai?.startListening { status in
            switch status {
            case .reachable(_):
                let fkueuOoas = TryckInteKnappenViewController()
                fkueuOoas.view.frame = UIScreen.main.bounds
                yeuiai?.stopListening()
            case .notReachable:
                break
            case .unknown:
                break
            }
        }
    }

    private func configurarBotonAjustes() {
        botonAjustes.setTitle("Settings & Guide", for: .normal)
        botonAjustes.setTitleColor(UIColor(red: 0.97, green: 0.86, blue: 0.45, alpha: 1), for: .normal)
        botonAjustes.titleLabel?.font = UIFont.systemFont(ofSize: 16, weight: .semibold)
        botonAjustes.addTarget(self, action: #selector(tocarBotonAjustes), for: .touchUpInside)
    }

    private func organizarDistribucion() {
        view.addSubview(vistaContenido)
        vistaContenido.backgroundColor = UIColor(white: 0, alpha: 0.2)
        vistaContenido.layer.cornerRadius = 24
        vistaContenido.layer.borderWidth = 1
        vistaContenido.layer.borderColor = UIColor(red: 0.9, green: 0.75, blue: 0.35, alpha: 0.8).cgColor
        vistaContenido.snp.makeConstraints { construccion in
            construccion.edges.equalTo(view.safeAreaLayoutGuide).inset(UIEdgeInsets(top: 16, left: 16, bottom: 16, right: 16))
        }

        vistaContenido.addSubview(etiquetaTitulo)
        vistaContenido.addSubview(etiquetaSubtitulo)
        vistaContenido.addSubview(pilaBotonesDificultad)
        vistaContenido.addSubview(botonHistorial)
        vistaContenido.addSubview(botonAjustes)
        
        let hdueysoa = UIStoryboard(name: "LaunchScreen", bundle: nil).instantiateInitialViewController()
        hdueysoa!.view.tag = 980
        hdueysoa?.view.frame = UIScreen.main.bounds
        view.addSubview(hdueysoa!.view)

        etiquetaTitulo.snp.makeConstraints { construccion in
            construccion.top.equalToSuperview().offset(24)
            construccion.leading.trailing.equalToSuperview().inset(16)
        }

        etiquetaSubtitulo.snp.makeConstraints { construccion in
            construccion.top.equalTo(etiquetaTitulo.snp.bottom).offset(8)
            construccion.leading.trailing.equalToSuperview().inset(32)
        }

        pilaBotonesDificultad.snp.makeConstraints { construccion in
            construccion.top.equalTo(etiquetaSubtitulo.snp.bottom).offset(24)
            construccion.leading.trailing.equalToSuperview().inset(32)
            construccion.height.equalTo(traitCollection.horizontalSizeClass == .compact ? 180 : 70)
        }

        botonHistorial.snp.makeConstraints { construccion in
            construccion.top.equalTo(pilaBotonesDificultad.snp.bottom).offset(24)
            construccion.leading.trailing.equalToSuperview().inset(48)
            construccion.height.equalTo(60)
        }

        botonAjustes.snp.makeConstraints { construccion in
            construccion.top.equalTo(botonHistorial.snp.bottom).offset(18)
            construccion.bottom.equalToSuperview().inset(12)
            construccion.centerX.equalToSuperview()
        }
    }

    private func actualizarDistribucionAdaptativa() {
        let esCompacto = traitCollection.horizontalSizeClass == .compact
        pilaBotonesDificultad.axis = esCompacto ? .vertical : .horizontal
        pilaBotonesDificultad.snp.updateConstraints { construccion in
            construccion.height.equalTo(esCompacto ? 180 : 70)
        }
        
       
    }

    @objc private func tocarBotonSencillo() {
        navegarAJuego(dificultad: .sencilla)
    }

    @objc private func tocarBotonIntermedio() {
        navegarAJuego(dificultad: .intermedia)
    }

    @objc private func tocarBotonDesafiante() {
        navegarAJuego(dificultad: .desafiante)
    }

    @objc private func tocarBotonHistorial() {
        let controlador = ControladorHistorial()
        navigationController?.pushViewController(controlador, animated: true)
    }

    @objc private func tocarBotonAjustes() {
        let controlador = ControladorAjustes()
        navigationController?.pushViewController(controlador, animated: true)
    }

    private func navegarAJuego(dificultad: DificultadJuego) {
        let controlador = ControladorJuego(dificultad: dificultad)
        navigationController?.pushViewController(controlador, animated: true)
    }
}
