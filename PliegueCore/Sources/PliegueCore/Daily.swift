/// Regla que cambia el Reto diario: un nombre corto, qué cambia y cómo ajusta la configuración.
public struct DailyRule {
    public let name: String
    public let description: String
    public let apply: (GameConfig) -> GameConfig
}

/// El Reto diario usa la fecha como semilla, una proporción de hoja fija (la misma hoja en cualquier
/// teléfono) y una regla que rota cada día, para que no se juegue igual que la partida normal.
public enum Daily {
    /// Proporción fija: con la de cada pantalla, la hoja del día cambiaría entre teléfonos.
    public static let aspect: Float = 1.6

    public static let rules: [DailyRule] = [
        DailyRule(name: "Deriva", description: "Los huecos se mueven desde el principio") { c in
            var c = c
            c.stages = c.stages.map { var s = $0; s.drift = max(s.drift, 0.02); return s }
            return c
        },
        DailyRule(name: "Manchas", description: "Una mancha más en cada hoja") { c in
            var c = c
            c.stages = c.stages.map { var s = $0; s.stains += 1; return s }
            return c
        },
        DailyRule(name: "Precisión", description: "Huecos más pequeños") { c in
            var c = c
            c.stages = c.stages.map { var s = $0; s.holeRadius *= 0.8; return s }
            return c
        },
        DailyRule(name: "Tríos", description: "Tres puntos en cada hoja") { c in
            var c = c
            c.stages = c.stages.map { var s = $0; s.minDots = 3; s.maxDots = 3; return s }
            return c
        },
        DailyRule(name: "Sprint", description: "Solo 30 segundos") { Daily.withDuration($0, 30_000) },
        DailyRule(name: "Tinta fresca", description: "Huecos grandes y varios puntos desde el inicio") { c in
            var c = c
            c.stages = c.stages.map { var s = $0; s.minDots = max(s.minDots, 2); s.maxDots = 3; s.holeRadius *= 1.15; return s }
            return c
        },
        DailyRule(name: "Maratón", description: "60 segundos para llegar lejos") { Daily.withDuration($0, 60_000) },
    ]

    /// Una regla distinta cada día, en ciclo. `epochDay` son los días desde el 1 de enero de 1970.
    public static func rule(forEpochDay epochDay: Int) -> DailyRule {
        let n = rules.count
        return rules[((epochDay % n) + n) % n]
    }

    /// Semilla del día: AAAAMMDD, la misma en todos los teléfonos.
    public static func seed(year: Int, month: Int, day: Int) -> Int64 {
        Int64(year * 10_000 + month * 100 + day)
    }

    /// Cambia la duración y reparte las fases en la misma proporción.
    static func withDuration(_ c: GameConfig, _ ms: Int64) -> GameConfig {
        var out = c
        out.durationMs = ms
        out.stages = c.stages.map { var s = $0; s.startMs = s.startMs * ms / c.durationMs; return s }
        return out
    }
}
