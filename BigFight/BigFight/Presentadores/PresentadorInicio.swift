//
//  PresentadorInicio.swift
//  BigFight
//
//  Created by Codex on 2025-10-23.
//

import Foundation

protocol ProtocoloVistaInicio: AnyObject {
    func mostrarMarcadores(resumen: [DificultadJuego: EstadoMarcador])
}

final class PresentadorInicio {
    private weak var vista: ProtocoloVistaInicio?
    private let servicioMarcador: ServicioMarcador
    private var resumenMarcadores: [DificultadJuego: EstadoMarcador] = [:]

    init(vista: ProtocoloVistaInicio?, servicioMarcador: ServicioMarcador = .compartido) {
        self.vista = vista
        self.servicioMarcador = servicioMarcador
    }

    func asignarVista(_ vista: ProtocoloVistaInicio) {
        self.vista = vista
    }

    func cargarContenido() {
        var marcadores: [DificultadJuego: EstadoMarcador] = [:]
        DificultadJuego.allCases.forEach { dificultad in
            marcadores[dificultad] = servicioMarcador.obtenerEstadoMarcador(para: dificultad)
        }
        resumenMarcadores = marcadores
        vista?.mostrarMarcadores(resumen: marcadores)
    }

    func marcador(para dificultad: DificultadJuego) -> EstadoMarcador? {
        return resumenMarcadores[dificultad]
    }
}
