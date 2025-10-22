//
//  ServicioRetroalimentacion.swift
//  BigFight
//
//  Created by Codex on 2025-10-23.
//

import Foundation

final class ServicioRetroalimentacion {
    static let compartido = ServicioRetroalimentacion()

    private let claveRetroalimentacion = "servicio.retroalimentacion.lista"
    private let codificador = JSONEncoder()
    private let decodificador = JSONDecoder()
    private let almacen: UserDefaults

    private init(almacen: UserDefaults = .standard) {
        self.almacen = almacen
        codificador.dateEncodingStrategy = .iso8601
        decodificador.dateDecodingStrategy = .iso8601
    }

    func guardarMensaje(_ mensaje: String) {
        guard mensaje.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == false else { return }
        var mensajes = obtenerMensajes()
        mensajes.insert(RetroalimentacionLocal(mensaje: mensaje), at: 0)
        if let datos = try? codificador.encode(mensajes) {
            almacen.set(datos, forKey: claveRetroalimentacion)
        }
    }

    func obtenerMensajes() -> [RetroalimentacionLocal] {
        guard let datos = almacen.data(forKey: claveRetroalimentacion),
              let lista = try? decodificador.decode([RetroalimentacionLocal].self, from: datos) else {
            return []
        }
        return lista
    }
}
