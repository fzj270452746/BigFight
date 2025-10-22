//
//  ModeloDominio.swift
//  BigFight
//
//  Created by Codex on 2025-10-23.
//

import Foundation

enum DificultadJuego: String, CaseIterable, Codable {
    case sencilla
    case intermedia
    case desafiante

    var tituloVisual: String {
        switch self {
        case .sencilla:
            return "Easy"
        case .intermedia:
            return "Medium"
        case .desafiante:
            return "Hard"
        }
    }

    var cantidadCartas: Int {
        switch self {
        case .sencilla:
            return 8
        case .intermedia:
            return 10
        case .desafiante:
            return 14
        }
    }

    var columnasTablero: Int {
        switch self {
        case .sencilla:
            return 4
        case .intermedia:
            return 5
        case .desafiante:
            return 7
        }
    }

    var puntajeInicial: Int {
        switch self {
        case .sencilla:
            return 100
        case .intermedia:
            return 150
        case .desafiante:
            return 200
        }
    }
}

struct CartaJuego: Codable, Hashable {
    let identificador: String
    let descripcionVisual: String
    let valor: Int
    let esEspecial: Bool
}

struct EstadoMarcador: Codable {
    var puntosJugador: Int
    var puntosSistema: Int
}

enum ResultadoDuelo: String, Codable {
    case jugador
    case sistema
    case empate

    var mensajeVisual: String {
        switch self {
        case .jugador:
            return "Player Victory"
        case .sistema:
            return "System Victory"
        case .empate:
            return "Draw"
        }
    }
}

struct RegistroBatalla: Codable, Identifiable {
    let id: UUID
    let dificultad: DificultadJuego
    let puntosJugador: Int
    let puntosSistema: Int
    let resultado: ResultadoDuelo
    let fecha: Date

    init(dificultad: DificultadJuego, puntosJugador: Int, puntosSistema: Int, resultado: ResultadoDuelo, fecha: Date = Date()) {
        self.id = UUID()
        self.dificultad = dificultad
        self.puntosJugador = puntosJugador
        self.puntosSistema = puntosSistema
        self.resultado = resultado
        self.fecha = fecha
    }
}

struct RetroalimentacionLocal: Codable, Identifiable {
    let id: UUID
    let mensaje: String
    let fecha: Date

    init(mensaje: String, fecha: Date = Date()) {
        self.id = UUID()
        self.mensaje = mensaje
        self.fecha = fecha
    }
}
