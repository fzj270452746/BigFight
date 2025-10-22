//
//  PresentadorJuego.swift
//  BigFight
//
//  Created by Codex on 2025-10-23.
//

import Foundation

protocol ProtocoloVistaJuego: AnyObject {
    func recargarTablero()
    func actualizarTurno(esTurnoJugador: Bool)
    func actualizarColecciones(jugador: [CartaJuego], sistema: [CartaJuego])
    func actualizarPuntajes(parcialesJugador: Int, parcialesSistema: Int)
    func actualizarMarcadorGlobal(_ marcador: EstadoMarcador)
    func presentarResultadoRonda(resultado: ResultadoDuelo, mensaje: String, requiereReinicio: Bool)
    func controlarInteraccionTablero(activa: Bool)
    func reproducirEfectoSeleccion()
}

final class PresentadorJuego {

    enum PropietarioCarta {
        case jugador
        case sistema
    }

    private weak var vista: ProtocoloVistaJuego?
    private let dificultad: DificultadJuego
    private let servicioMarcador: ServicioMarcador

    private var cartasTablero: [CartaJuego] = []
    private var indicesConsumidos: Set<Int> = []
    private var propietarioPorIndice: [Int: PropietarioCarta] = [:]
    private var cartasJugador: [CartaJuego] = []
    private var cartasSistema: [CartaJuego] = []
    private var estadoMarcador: EstadoMarcador
    private var esTurnoJugador = true

    init(dificultad: DificultadJuego, vista: ProtocoloVistaJuego?, servicioMarcador: ServicioMarcador = .compartido) {
        self.dificultad = dificultad
        self.vista = vista
        self.servicioMarcador = servicioMarcador
        self.estadoMarcador = servicioMarcador.obtenerEstadoMarcador(para: dificultad)
    }

    func asignarVista(_ vista: ProtocoloVistaJuego) {
        self.vista = vista
    }

    func prepararPartida() {
        estadoMarcador = servicioMarcador.obtenerEstadoMarcador(para: dificultad)
        let juegoConcluido = estadoMarcador.puntosJugador == 0 || estadoMarcador.puntosSistema == 0

        cartasTablero = generarBarajaAleatoria()
        indicesConsumidos.removeAll()
        propietarioPorIndice.removeAll()
        cartasJugador.removeAll()
        cartasSistema.removeAll()
        esTurnoJugador = true

        vista?.actualizarTurno(esTurnoJugador: true)
        vista?.actualizarColecciones(jugador: cartasJugador, sistema: cartasSistema)
        vista?.actualizarPuntajes(parcialesJugador: 0, parcialesSistema: 0)
        vista?.actualizarMarcadorGlobal(estadoMarcador)
        vista?.controlarInteraccionTablero(activa: juegoConcluido == false)
        vista?.recargarTablero()

        if juegoConcluido {
            let resultadoPersistente: ResultadoDuelo = estadoMarcador.puntosJugador == 0 ? .sistema : .jugador
            let mensajePersistente = construirMensajeJuegoConcluido()
            vista?.presentarResultadoRonda(resultado: resultadoPersistente,
                                           mensaje: mensajePersistente,
                                           requiereReinicio: true)
        }
    }

    func totalCartas() -> Int {
        cartasTablero.count
    }

    func cartaEnIndice(_ indice: Int) -> CartaJuego? {
        guard indice >= 0, indice < cartasTablero.count else { return nil }
        return cartasTablero[indice]
    }

    func cartaReveladaEnIndice(_ indice: Int) -> Bool {
        indicesConsumidos.contains(indice)
    }

    func propietarioDeCartaEnIndice(_ indice: Int) -> PropietarioCarta? {
        propietarioPorIndice[indice]
    }

    func seleccionarCartaEnIndice(_ indice: Int) {
        guard esTurnoJugador else { return }
        procesarSeleccion(indice: indice, propietario: .jugador)
        if hayTurnosPendientes() {
            avanzarATurnoSistema()
        }
    }

    func iniciarNuevaRonda() {
        prepararPartida()
    }

    func reiniciarMarcadores() {
        servicioMarcador.reiniciarMarcador(para: dificultad)
        estadoMarcador = servicioMarcador.obtenerEstadoMarcador(para: dificultad)
        prepararPartida()
    }

    private func procesarSeleccion(indice: Int, propietario: PropietarioCarta) {
        guard indice >= 0,
              indice < cartasTablero.count,
              indicesConsumidos.contains(indice) == false else { return }

        let carta = cartasTablero[indice]
        indicesConsumidos.insert(indice)
        propietarioPorIndice[indice] = propietario

        switch propietario {
        case .jugador:
            cartasJugador.append(carta)
        case .sistema:
            cartasSistema.append(carta)
        }

        vista?.recargarTablero()
        vista?.reproducirEfectoSeleccion()
        actualizarPuntajesParciales()
        vista?.actualizarColecciones(jugador: cartasJugador, sistema: cartasSistema)

        if indicesConsumidos.count == cartasTablero.count {
            finalizarRonda()
        }
    }

    private func hayTurnosPendientes() -> Bool {
        return indicesConsumidos.count < cartasTablero.count
    }

    private func avanzarATurnoSistema() {
        esTurnoJugador = false
        vista?.actualizarTurno(esTurnoJugador: false)
        vista?.controlarInteraccionTablero(activa: false)

        let retraso = DispatchTime.now() + 1.0
        DispatchQueue.main.asyncAfter(deadline: retraso) { [weak self] in
            guard let self else { return }
            let indiceSeleccion = self.seleccionarIndiceAleatorio()
            self.procesarSeleccion(indice: indiceSeleccion, propietario: .sistema)
            self.esTurnoJugador = true
            self.vista?.actualizarTurno(esTurnoJugador: true)
            if self.hayTurnosPendientes() {
                self.vista?.controlarInteraccionTablero(activa: true)
            }
        }
    }

    private func seleccionarIndiceAleatorio() -> Int {
        let candidatos = cartasTablero.indices.filter { indicesConsumidos.contains($0) == false }
        return candidatos.randomElement() ?? 0
    }

    private func finalizarRonda() {
        vista?.controlarInteraccionTablero(activa: false)
        let totalJugador = cartasJugador.reduce(0) { $0 + $1.valor }
        let totalSistema = cartasSistema.reduce(0) { $0 + $1.valor }

        let resultado: ResultadoDuelo
        if totalJugador > totalSistema {
            resultado = .jugador
            estadoMarcador.puntosJugador += 10
            estadoMarcador.puntosSistema = max(estadoMarcador.puntosSistema - 10, 0)
        } else if totalSistema > totalJugador {
            resultado = .sistema
            estadoMarcador.puntosSistema += 10
            estadoMarcador.puntosJugador = max(estadoMarcador.puntosJugador - 10, 0)
        } else {
            resultado = .empate
        }

        servicioMarcador.actualizarEstadoMarcador(estadoMarcador, para: dificultad)

        let registro = RegistroBatalla(dificultad: dificultad,
                                       puntosJugador: totalJugador,
                                       puntosSistema: totalSistema,
                                       resultado: resultado)
        servicioMarcador.agregarRegistro(registro)

        vista?.actualizarMarcadorGlobal(estadoMarcador)

        let requiereReinicio = estadoMarcador.puntosJugador == 0 || estadoMarcador.puntosSistema == 0
        let mensaje = construirMensajeResultado(totalJugador: totalJugador,
                                                totalSistema: totalSistema,
                                                resultado: resultado,
                                                requiereReinicio: requiereReinicio)
        vista?.presentarResultadoRonda(resultado: resultado,
                                       mensaje: mensaje,
                                       requiereReinicio: requiereReinicio)
    }

    private func actualizarPuntajesParciales() {
        let totalJugador = cartasJugador.reduce(0) { $0 + $1.valor }
        let totalSistema = cartasSistema.reduce(0) { $0 + $1.valor }
        vista?.actualizarPuntajes(parcialesJugador: totalJugador, parcialesSistema: totalSistema)
    }

    private func generarBarajaAleatoria() -> [CartaJuego] {
        var cartasCompletas: [CartaJuego] = []
        let simbolos = ["ciizo", "rwieu", "jsueq"]
        for simbolo in simbolos {
            for numero in 1...9 {
                let descripcion = "\(simbolo)-\(numero)"
                cartasCompletas.append(CartaJuego(identificador: descripcion,
                                                  descripcionVisual: descripcion,
                                                  valor: numero,
                                                  esEspecial: false))
            }
        }
        for indice in 1...6 {
            let descripcion = "specu-\(indice)"
            cartasCompletas.append(CartaJuego(identificador: descripcion,
                                              descripcionVisual: descripcion,
                                              valor: 0,
                                              esEspecial: true))
        }
        cartasCompletas.shuffle()
        let limite = dificultad.cantidadCartas
        return Array(cartasCompletas.prefix(limite))
    }

    private func construirMensajeResultado(totalJugador: Int,
                                           totalSistema: Int,
                                           resultado: ResultadoDuelo,
                                           requiereReinicio: Bool) -> String {
        var mensaje = "Player \(totalJugador) vs System \(totalSistema). "
        switch resultado {
        case .jugador:
            mensaje += "You gain 10 points!"
        case .sistema:
            mensaje += "System gains ground."
        case .empate:
            mensaje += "It is a draw."
        }
        if requiereReinicio {
            mensaje += " One side reached zero. Play Again to restart the match."
        } else {
            mensaje += " Next Round keeps the duel going."
        }
        return mensaje
    }

    private func construirMensajeJuegoConcluido() -> String {
        let estadoTexto = "Scoreboard — Player \(estadoMarcador.puntosJugador) / System \(estadoMarcador.puntosSistema). "
        let perdedor = estadoMarcador.puntosJugador == 0 ? "Player" : "System"
        return "\(estadoTexto)\(perdedor) reached 0 points in the previous duel. Play Again to restart the match."
    }
}
