//
//  PresentadorHistorial.swift
//  BigFight
//
//  Created by Codex on 2025-10-23.
//

import Foundation

protocol ProtocoloVistaHistorial: AnyObject {
    func recargarDatos()
}

final class PresentadorHistorial {

    private weak var vista: ProtocoloVistaHistorial?
    private let servicioMarcador: ServicioMarcador
    private var registrosPorDificultad: [DificultadJuego: [RegistroBatalla]] = [:]

    init(vista: ProtocoloVistaHistorial?, servicioMarcador: ServicioMarcador = .compartido) {
        self.vista = vista
        self.servicioMarcador = servicioMarcador
    }

    func asignarVista(_ vista: ProtocoloVistaHistorial) {
        self.vista = vista
    }

    func cargarRegistros() {
        var resultado: [DificultadJuego: [RegistroBatalla]] = [:]
        DificultadJuego.allCases.forEach { dificultad in
            resultado[dificultad] = servicioMarcador.obtenerRegistros(para: dificultad)
        }
        registrosPorDificultad = resultado
        vista?.recargarDatos()
    }

    func numeroSecciones() -> Int {
        DificultadJuego.allCases.count
    }

    func tituloSeccion(indice: Int) -> String {
        guard indice < DificultadJuego.allCases.count else { return "" }
        return DificultadJuego.allCases[indice].tituloVisual
    }

    func numeroRegistros(en seccion: Int) -> Int {
        guard seccion < DificultadJuego.allCases.count else { return 0 }
        let dificultad = DificultadJuego.allCases[seccion]
        return registrosPorDificultad[dificultad]?.count ?? 0
    }

    func registro(indiceRuta: IndexPath) -> RegistroBatalla? {
        guard indiceRuta.section < DificultadJuego.allCases.count else { return nil }
        let dificultad = DificultadJuego.allCases[indiceRuta.section]
        guard let registros = registrosPorDificultad[dificultad],
              indiceRuta.row < registros.count else { return nil }
        return registros[indiceRuta.row]
    }
}
