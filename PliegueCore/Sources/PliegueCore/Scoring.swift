public enum Scoring {
    public static let base = 100
    public static let perfectBonus = 50

    /// Multiplicador según los dobleces buenos seguidos que había antes de este: ×1, ×1,2, ×1,5 y ×2.
    public static func streakMultiplier(_ streak: Int) -> Float {
        switch streak {
        case ..<1: return 1
        case 1: return 1.2
        case 2: return 1.5
        default: return 2
        }
    }

    /// Cada punto vale 100 × los puntos del doblez (100, 400, 900…), por la racha, más 50 por Perfecto.
    public static func foldPoints(matched: Int, perfects: Int, streak: Int) -> Int {
        guard matched > 0 else { return 0 }
        let base = Float(Self.base * matched * matched)
        return Int((base * streakMultiplier(streak)).rounded()) + perfectBonus * perfects
    }
}

public enum Medal: Int, CaseIterable {
    case bronze = 1_500
    case silver = 3_000
    case gold = 5_000

    public var threshold: Int { rawValue }

    public var label: String {
        switch self {
        case .bronze: return "Bronce"
        case .silver: return "Plata"
        case .gold: return "Oro"
        }
    }

    public static func forScore(_ score: Int) -> Medal? {
        allCases.last { score >= $0.threshold }
    }
}
