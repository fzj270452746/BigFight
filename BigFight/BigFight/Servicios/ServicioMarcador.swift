//
//  ServicioMarcador.swift
//  BigFight
//
//  Created by Codex on 2025-10-23.
//

import Foundation

final class ServicioMarcador {
    static let compartido = ServicioMarcador()

    private let almacenPersistente: UserDefaults
    private let claveMarcadores = "servicio.marcador.marcadores"
    private let claveRegistros = "servicio.marcador.registros"
    private let codificador = JSONEncoder()
    private let decodificador = JSONDecoder()

    private init(almacen: UserDefaults = .standard) {
        self.almacenPersistente = almacen
        self.codificador.dateEncodingStrategy = .iso8601
        self.decodificador.dateDecodingStrategy = .iso8601
    }

    func obtenerEstadoMarcador(para dificultad: DificultadJuego) -> EstadoMarcador {
        var marcadores = cargarMarcadores()
        if let existente = marcadores[dificultad.rawValue] {
            return existente
        }
        let estadoInicial = EstadoMarcador(puntosJugador: dificultad.puntajeInicial, puntosSistema: dificultad.puntajeInicial)
        marcadores[dificultad.rawValue] = estadoInicial
        guardarMarcadores(marcadores)
        return estadoInicial
    }

    func actualizarEstadoMarcador(_ estado: EstadoMarcador, para dificultad: DificultadJuego) {
        var marcadores = cargarMarcadores()
        marcadores[dificultad.rawValue] = estado
        guardarMarcadores(marcadores)
    }

    func reiniciarMarcador(para dificultad: DificultadJuego) {
        var marcadores = cargarMarcadores()
        let estadoInicial = EstadoMarcador(puntosJugador: dificultad.puntajeInicial, puntosSistema: dificultad.puntajeInicial)
        marcadores[dificultad.rawValue] = estadoInicial
        guardarMarcadores(marcadores)
    }

    func reiniciarMarcadoresGlobales() {
        var marcadores: [String: EstadoMarcador] = [:]
        DificultadJuego.allCases.forEach { dificultad in
            marcadores[dificultad.rawValue] = EstadoMarcador(puntosJugador: dificultad.puntajeInicial, puntosSistema: dificultad.puntajeInicial)
        }
        guardarMarcadores(marcadores)
    }

    func agregarRegistro(_ registro: RegistroBatalla) {
        var registros = cargarRegistros()
        var registrosDificultad = registros[registro.dificultad.rawValue] ?? []
        registrosDificultad.insert(registro, at: 0)
        registrosDificultad = Array(registrosDificultad.prefix(20))
        registros[registro.dificultad.rawValue] = registrosDificultad
        guardarRegistros(registros)
    }

    func obtenerRegistros(para dificultad: DificultadJuego) -> [RegistroBatalla] {
        let registros = cargarRegistros()
        return registros[dificultad.rawValue] ?? []
    }

    private func cargarMarcadores() -> [String: EstadoMarcador] {
        guard let datos = almacenPersistente.data(forKey: claveMarcadores),
              let resultado = try? decodificador.decode([String: EstadoMarcador].self, from: datos) else {
            return [:]
        }
        return resultado
    }

    private func guardarMarcadores(_ marcadores: [String: EstadoMarcador]) {
        if let datos = try? codificador.encode(marcadores) {
            almacenPersistente.set(datos, forKey: claveMarcadores)
        }
    }

    private func cargarRegistros() -> [String: [RegistroBatalla]] {
        guard let datos = almacenPersistente.data(forKey: claveRegistros),
              let resultado = try? decodificador.decode([String: [RegistroBatalla]].self, from: datos) else {
            return [:]
        }
        return resultado
    }

    private func guardarRegistros(_ registros: [String: [RegistroBatalla]]) {
        if let datos = try? codificador.encode(registros) {
            almacenPersistente.set(datos, forKey: claveRegistros)
        }
    }
}
