/// Generador de números al azar con semilla (SplitMix64). Es propio para que una semilla dé
/// siempre la misma hoja en cualquier versión de iOS.
public struct SeededRandom {
    private var state: UInt64

    public init(seed: Int64) {
        state = UInt64(bitPattern: seed)
    }

    mutating func nextUInt64() -> UInt64 {
        state &+= 0x9E37_79B9_7F4A_7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58_476D_1CE4_E5B9
        z = (z ^ (z >> 27)) &* 0x94D0_49BB_1331_11EB
        return z ^ (z >> 31)
    }

    /// Número en [0, 1).
    mutating func nextFloat() -> Float {
        Float(nextUInt64() >> 40) / Float(1 << 24)
    }

    /// Número en [from, until).
    mutating func between(_ from: Float, _ until: Float) -> Float {
        from + nextFloat() * (until - from)
    }

    /// Entero en [0, upper).
    mutating func nextInt(_ upper: Int) -> Int {
        Int(nextUInt64() % UInt64(upper))
    }

    /// Entero en [from, until).
    mutating func nextInt(_ from: Int, _ until: Int) -> Int {
        from + nextInt(until - from)
    }
}
