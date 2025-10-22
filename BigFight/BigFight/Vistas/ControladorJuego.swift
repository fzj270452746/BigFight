

import UIKit
import SnapKit

final class ControladorJuego: UIViewController {

    private let dificultad: DificultadJuego
    private lazy var presentador = PresentadorJuego(dificultad: dificultad, vista: nil)

    private let capaGradiente = CAGradientLayer()
    private let emisorDestellos = CAEmitterLayer()
    private let vistaSuperior = UIView()
    private let vistaInferior = UIView()
    private let etiquetaTurno = UILabel()
    private let etiquetaPuntajes = UILabel()
    private let etiquetaMarcador = UILabel()
    private let scrollCartasSistema = UIScrollView()
    private let scrollCartasJugador = UIScrollView()
    private let pilaCartasSistema = UIStackView()
    private let pilaCartasJugador = UIStackView()

    private let layoutColeccion = UICollectionViewFlowLayout()
    private lazy var coleccionCartas: UICollectionView = {
        let coleccion = UICollectionView(frame: .zero, collectionViewLayout: layoutColeccion)
        coleccion.backgroundColor = UIColor(white: 0, alpha: 0.1)
        coleccion.layer.cornerRadius = 20
        coleccion.layer.borderWidth = 1.5
        coleccion.layer.borderColor = UIColor(red: 0.82, green: 0.65, blue: 0.28, alpha: 0.9).cgColor
        coleccion.register(CeldaCartaColeccion.self, forCellWithReuseIdentifier: CeldaCartaColeccion.identificador)
        coleccion.dataSource = self
        coleccion.delegate = self
        return coleccion
    }()

    private let botonRegreso = BotonRegresoDorado()
    private var interaccionHabilitada = true
    private var vistaResultado: VistaResultadoPartida?
    private var requiereReinicioActual = false

    init(dificultad: DificultadJuego) {
        self.dificultad = dificultad
        super.init(nibName: nil, bundle: nil)
        title = "\(dificultad.tituloVisual) Duel"
        
//        navigationItem.title.setTitleColor(UIColor(red: 0.97, green: 0.86, blue: 0.45, alpha: 1), for: .normal)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        presentador.asignarVista(self)
        configurarInterfaz()
        configurarBotonRegreso()
        presentador.prepararPartida()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationController?.setNavigationBarHidden(false, animated: animated)
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        capaGradiente.frame = view.bounds
        emisorDestellos.emitterPosition = CGPoint(x: view.bounds.midX, y: view.bounds.maxY - 20)
        emisorDestellos.emitterSize = CGSize(width: view.bounds.width * 0.8, height: 2)
        actualizarTamanoCeldas()
    }

    private func configurarInterfaz() {
        view.backgroundColor = .black
        configurarGradiente()
        configurarParticulas()
        configurarBarraNavegacion()
        configurarSecciones()
        configurarColeccion()
    }

    private func configurarGradiente() {
        
        navigationController?.navigationBar.prefersLargeTitles = false
        navigationController?.navigationBar.tintColor = UIColor(red: 0.97, green: 0.86, blue: 0.45, alpha: 1)
        let atributosTitulo: [NSAttributedString.Key: Any] = [.foregroundColor: UIColor(red: 0.97, green: 0.86, blue: 0.45, alpha: 1)]
        navigationController?.navigationBar.titleTextAttributes = atributosTitulo
        navigationItem.hidesBackButton = true
        navigationItem.largeTitleDisplayMode = .never
        
        capaGradiente.colors = [
            UIColor(red: 12/255, green: 10/255, blue: 6/255, alpha: 1).cgColor,
            UIColor(red: 52/255, green: 40/255, blue: 18/255, alpha: 1).cgColor,
            UIColor(red: 8/255, green: 6/255, blue: 2/255, alpha: 1).cgColor
        ]
        capaGradiente.locations = [0, 0.5, 1]
        view.layer.insertSublayer(capaGradiente, at: 0)
    }

    private func configurarParticulas() {
        emisorDestellos.emitterShape = .line
        emisorDestellos.emitterCells = crearCelulasParticula()
        emisorDestellos.birthRate = 1
        emisorDestellos.renderMode = .additive
        view.layer.insertSublayer(emisorDestellos, above: capaGradiente)
    }

    private func crearCelulasParticula() -> [CAEmitterCell] {
        let celula = CAEmitterCell()
        celula.birthRate = 6
        celula.lifetime = 6
        celula.velocity = 40
        celula.velocityRange = 30
        celula.yAcceleration = -10
        celula.scale = 0.015
        celula.scaleRange = 0.02
        celula.emissionLongitude = .pi
        celula.contents = UIImage(systemName: "star.fill")?.withTintColor(UIColor(red: 1, green: 0.9, blue: 0.6, alpha: 0.9), renderingMode: .alwaysOriginal).cgImage
        return [celula]
    }

    private func configurarBarraNavegacion() {
        navigationController?.navigationBar.prefersLargeTitles = false
        navigationController?.navigationBar.tintColor = UIColor(red: 0.97, green: 0.86, blue: 0.45, alpha: 1)
        navigationItem.hidesBackButton = true
    }

    private func configurarSecciones() {
        etiquetaTurno.font = UIFont.systemFont(ofSize: 18, weight: .bold)
        etiquetaTurno.textColor = UIColor(red: 0.97, green: 0.86, blue: 0.45, alpha: 1)
        etiquetaTurno.textAlignment = .center
        etiquetaTurno.text = "Player Turn"

        etiquetaPuntajes.font = UIFont.systemFont(ofSize: 16, weight: .semibold)
        etiquetaPuntajes.textColor = UIColor(white: 0.92, alpha: 1)
        etiquetaPuntajes.textAlignment = .center
        etiquetaPuntajes.text = "Player 0 | System 0"

        etiquetaMarcador.font = UIFont.systemFont(ofSize: 15, weight: .medium)
        etiquetaMarcador.textColor = UIColor(white: 0.9, alpha: 0.9)
        etiquetaMarcador.textAlignment = .center

        configurarScroll(stack: pilaCartasSistema, scroll: scrollCartasSistema)
        configurarScroll(stack: pilaCartasJugador, scroll: scrollCartasJugador)

        vistaSuperior.backgroundColor = UIColor(white: 0.05, alpha: 0.4)
        vistaSuperior.layer.cornerRadius = 20
        vistaSuperior.layer.borderWidth = 1
        vistaSuperior.layer.borderColor = UIColor(red: 0.7, green: 0.55, blue: 0.25, alpha: 0.6).cgColor

        vistaInferior.backgroundColor = UIColor(white: 0.05, alpha: 0.4)
        vistaInferior.layer.cornerRadius = 20
        vistaInferior.layer.borderWidth = 1
        vistaInferior.layer.borderColor = UIColor(red: 0.7, green: 0.55, blue: 0.25, alpha: 0.6).cgColor

        let etiquetaSistema = UILabel()
        etiquetaSistema.text = "System Hand"
        etiquetaSistema.font = UIFont.systemFont(ofSize: 14, weight: .semibold)
        etiquetaSistema.textColor = UIColor(red: 0.97, green: 0.86, blue: 0.45, alpha: 0.9)

        let etiquetaJugador = UILabel()
        etiquetaJugador.text = "Player Hand"
        etiquetaJugador.font = UIFont.systemFont(ofSize: 14, weight: .semibold)
        etiquetaJugador.textColor = UIColor(red: 0.97, green: 0.86, blue: 0.45, alpha: 0.9)

        view.addSubview(etiquetaTurno)
        view.addSubview(etiquetaPuntajes)
        view.addSubview(etiquetaMarcador)
        view.addSubview(vistaSuperior)
        view.addSubview(vistaInferior)

        vistaSuperior.addSubview(etiquetaSistema)
        vistaSuperior.addSubview(scrollCartasSistema)
        scrollCartasSistema.addSubview(pilaCartasSistema)
        vistaInferior.addSubview(etiquetaJugador)
        vistaInferior.addSubview(scrollCartasJugador)
        scrollCartasJugador.addSubview(pilaCartasJugador)

        etiquetaTurno.snp.makeConstraints { construccion in
            construccion.top.equalTo(view.safeAreaLayoutGuide.snp.top).offset(16)
            construccion.leading.trailing.equalToSuperview().inset(24)
        }

        etiquetaPuntajes.snp.makeConstraints { construccion in
            construccion.top.equalTo(etiquetaTurno.snp.bottom).offset(8)
            construccion.leading.trailing.equalToSuperview().inset(24)
        }

        etiquetaMarcador.snp.makeConstraints { construccion in
            construccion.top.equalTo(etiquetaPuntajes.snp.bottom).offset(8)
            construccion.leading.trailing.equalToSuperview().inset(24)
        }

        vistaSuperior.snp.makeConstraints { construccion in
            construccion.top.equalTo(etiquetaMarcador.snp.bottom).offset(16)
            construccion.leading.trailing.equalToSuperview().inset(16)
            construccion.height.equalTo(120).priority(750)
        }

        etiquetaSistema.snp.makeConstraints { construccion in
            construccion.top.equalToSuperview().offset(12)
            construccion.leading.trailing.equalToSuperview().inset(16)
        }

        scrollCartasSistema.snp.makeConstraints { construccion in
            construccion.top.equalTo(etiquetaSistema.snp.bottom).offset(8)
            construccion.leading.trailing.equalToSuperview().inset(16)
            construccion.bottom.equalToSuperview().offset(-12)
            construccion.height.equalTo(88)
        }

        pilaCartasSistema.snp.makeConstraints { construccion in
            construccion.edges.equalTo(scrollCartasSistema.contentLayoutGuide).inset(UIEdgeInsets(top: 0, left: 4, bottom: 0, right: 4))
            construccion.height.equalTo(scrollCartasSistema.frameLayoutGuide)
        }

        vistaInferior.snp.makeConstraints { construccion in
            construccion.leading.trailing.equalToSuperview().inset(16)
            construccion.bottom.equalTo(view.safeAreaLayoutGuide.snp.bottom).offset(-16)
            construccion.height.equalTo(120).priority(750)
        }

        etiquetaJugador.snp.makeConstraints { construccion in
            construccion.top.equalToSuperview().offset(12)
            construccion.leading.trailing.equalToSuperview().inset(16)
        }

        scrollCartasJugador.snp.makeConstraints { construccion in
            construccion.top.equalTo(etiquetaJugador.snp.bottom).offset(8)
            construccion.leading.trailing.equalToSuperview().inset(16)
            construccion.bottom.equalToSuperview().offset(-12)
            construccion.height.equalTo(88)
        }

        pilaCartasJugador.snp.makeConstraints { construccion in
            construccion.edges.equalTo(scrollCartasJugador.contentLayoutGuide).inset(UIEdgeInsets(top: 0, left: 4, bottom: 0, right: 4))
            construccion.height.equalTo(scrollCartasJugador.frameLayoutGuide)
        }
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

    private func configurarColeccion() {
        view.addSubview(coleccionCartas)
        coleccionCartas.snp.makeConstraints { construccion in
            construccion.top.equalTo(vistaSuperior.snp.bottom).offset(12)
            construccion.leading.trailing.equalToSuperview().inset(16)
            construccion.bottom.equalTo(vistaInferior.snp.top).offset(-12)
        }
        layoutColeccion.minimumLineSpacing = 12
        layoutColeccion.minimumInteritemSpacing = 12
        layoutColeccion.sectionInset = UIEdgeInsets(top: 12, left: 12, bottom: 12, right: 12)
    }

    private func actualizarTamanoCeldas() {
        let columnas = CGFloat(dificultad.columnasTablero)
        let espacioHorizontal = layoutColeccion.minimumInteritemSpacing * max(columnas - 1, 0)
        let anchuraDisponible = coleccionCartas.bounds.width
            - layoutColeccion.sectionInset.left
            - layoutColeccion.sectionInset.right
            - espacioHorizontal
        guard anchuraDisponible > 0 else { return }
        let anchoBase = max(anchuraDisponible / columnas, 65)
        let lado = anchoBase * 0.88
        layoutColeccion.itemSize = CGSize(width: lado, height: lado * 1.18)
    }

    private func actualizarPilas(con cartas: [CartaJuego], pila: UIStackView) {
        pila.arrangedSubviews.forEach { vista in
            pila.removeArrangedSubview(vista)
            vista.removeFromSuperview()
        }
        cartas.forEach { carta in
            let vistaCarta = VistaCartaMini()
            vistaCarta.configurarCon(carta: carta)
            filaAgregarVista(vistaCarta, a: pila)
        }
    }

    private func configurarScroll(stack: UIStackView, scroll: UIScrollView) {
        scroll.showsHorizontalScrollIndicator = false
        scroll.alwaysBounceHorizontal = true
        stack.axis = .horizontal
        stack.alignment = .center
        stack.distribution = .fillProportionally
        stack.spacing = 8
        stack.layoutMargins = UIEdgeInsets(top: 0, left: 4, bottom: 0, right: 4)
        stack.isLayoutMarginsRelativeArrangement = true
    }

    private func filaAgregarVista(_ vista: UIView, a pila: UIStackView) {
        vista.translatesAutoresizingMaskIntoConstraints = false
        vista.widthAnchor.constraint(equalToConstant: 62).isActive = true
        vista.heightAnchor.constraint(equalToConstant: 82).isActive = true
        pila.addArrangedSubview(vista)
    }

    private func mostrarPopup(resultado: ResultadoDuelo, mensaje: String, requiereReinicio: Bool) {
        requiereReinicioActual = requiereReinicio
        vistaResultado?.removeFromSuperview()
        let popup = VistaResultadoPartida()
        popup.configurarCon(resultado: resultado,
                            mensaje: mensaje,
                            requiereReinicio: requiereReinicio,
                            delegado: self)
        vistaResultado = popup
        view.addSubview(popup)
        popup.snp.makeConstraints { construccion in
            construccion.edges.equalToSuperview()
        }
        popup.presentarAnimacion()
    }
}

extension ControladorJuego: UICollectionViewDataSource, UICollectionViewDelegate {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        presentador.totalCartas()
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        guard let celda = collectionView.dequeueReusableCell(withReuseIdentifier: CeldaCartaColeccion.identificador, for: indexPath) as? CeldaCartaColeccion,
              let carta = presentador.cartaEnIndice(indexPath.item) else {
            return UICollectionViewCell()
        }
        let revelada = presentador.cartaReveladaEnIndice(indexPath.item)
        celda.configurarCon(carta: carta, revelada: revelada)
        return celda
    }

    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        guard interaccionHabilitada else { return }
        presentador.seleccionarCartaEnIndice(indexPath.item)
    }
}

extension ControladorJuego: ProtocoloVistaJuego {
    func recargarTablero() {
        coleccionCartas.reloadData()
    }

    func actualizarTurno(esTurnoJugador: Bool) {
        etiquetaTurno.text = esTurnoJugador ? "Player Turn" : "System Turn"
    }

    func actualizarColecciones(jugador: [CartaJuego], sistema: [CartaJuego]) {
        actualizarPilas(con: jugador, pila: pilaCartasJugador)
        actualizarPilas(con: sistema, pila: pilaCartasSistema)
    }

    func actualizarPuntajes(parcialesJugador: Int, parcialesSistema: Int) {
        etiquetaPuntajes.text = "Player \(parcialesJugador) | System \(parcialesSistema)"
    }

    func actualizarMarcadorGlobal(_ marcador: EstadoMarcador) {
        etiquetaMarcador.text = "Scoreboard — Player \(marcador.puntosJugador) / System \(marcador.puntosSistema)"
    }

    func presentarResultadoRonda(resultado: ResultadoDuelo, mensaje: String, requiereReinicio: Bool) {
        mostrarPopup(resultado: resultado, mensaje: mensaje, requiereReinicio: requiereReinicio)
    }

    func controlarInteraccionTablero(activa: Bool) {
        interaccionHabilitada = activa
        coleccionCartas.allowsSelection = activa
        coleccionCartas.isUserInteractionEnabled = activa
    }

    func reproducirEfectoSeleccion() {
        let animacion = CASpringAnimation(keyPath: "transform.scale")
        animacion.fromValue = 0.94
        animacion.toValue = 1
        animacion.damping = 8
        animacion.initialVelocity = 2
        animacion.duration = animacion.settlingDuration
        coleccionCartas.layer.add(animacion, forKey: "pulso")
    }
}

extension ControladorJuego: DelegadoResultadoPartida {
    func manejarAccionContinuar() {
        vistaResultado?.removeFromSuperview()
        guard requiereReinicioActual == false else { return }
        presentador.iniciarNuevaRonda()
        requiereReinicioActual = false
        coleccionCartas.setContentOffset(.zero, animated: false)
    }

    func manejarAccionReiniciar() {
        vistaResultado?.removeFromSuperview()
        presentador.reiniciarMarcadores()
        requiereReinicioActual = false
        coleccionCartas.setContentOffset(.zero, animated: false)
    }

    func manejarCierrePopup() {
        vistaResultado?.removeFromSuperview()
        if !interaccionHabilitada && requiereReinicioActual == false {
            presentador.iniciarNuevaRonda()
        }
    }
}
