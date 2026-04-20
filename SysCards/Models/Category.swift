//
//  Category.swift
//  SysCards
//
//  Created by Fernanda García on 05/04/26.
//

import SwiftUI

enum Category: String, CaseIterable, Codable, Identifiable {
    case dataStructures   = "Estructuras de Datos"
    case networks         = "Redes"
    case databases        = "Bases de Datos"
    case operatingSystems = "Sistemas Operativos"
    case programming      = "Programación"

    var id: String { rawValue }

    var icon: String {
        switch self {
        case .dataStructures:   return "align.vertical.center"
        case .networks:         return "network"
        case .databases:        return "cylinder.split.1x2"
        case .operatingSystems: return "cpu"
        case .programming:      return "chevron.left.forwardslash.chevron.right"
        }
    }

    var color: Color {
        switch self {
        case .dataStructures:   return .gray
        case .networks:         return .gray
        case .databases:        return .gray
        case .operatingSystems: return .gray
        case .programming:      return .gray
        }
    }
}
