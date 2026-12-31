/// Capítulo 3: doce hojas de cuatro o cinco dobleces, con siete a nueve puntos y hasta tres manchas.
/// Elegir siempre el doblez que más puntos encaja no da tres estrellas en ninguna.
/// En algunas se mueve un hueco o dos, y en otras los huecos son más pequeños.
/// Cada `par` es el mínimo de dobleces; `PuzzleLevelsTests` lo vuelve a comprobar.
enum Chapter3 {
    static let levels: [PuzzleLevel] = [
        PuzzleLevel(
            number: 25,
            title: "Hilo fino",
            hint: "Ocho puntos en cuatro dobleces",
            par: 4,
            dots: [Vec2(0.131, 1.011), Vec2(0.126, 0.606), Vec2(0.104, 1.263), Vec2(0.729, 1.070), Vec2(0.631, 1.382), Vec2(0.279, 0.359), Vec2(0.585, 0.839), Vec2(0.196, 0.809)],
            holes: [Vec2(0.421, 1.041), Vec2(0.508, 0.645), Vec2(0.397, 1.293), Vec2(0.836, 0.442), Vec2(0.847, 0.115), Vec2(0.595, 0.168), Vec2(0.878, 0.661), Vec2(0.867, 1.300)],
            stains: [Vec2(0.398, 0.830)]
        ),
        PuzzleLevel(
            number: 26,
            title: "Dos sueltos",
            hint: "Un trío, una pareja y dos puntos sueltos",
            par: 4,
            dots: [Vec2(0.725, 1.093), Vec2(0.827, 0.785), Vec2(0.629, 0.670), Vec2(0.286, 0.321), Vec2(0.770, 0.188), Vec2(0.567, 0.308), Vec2(0.162, 1.385)],
            holes: [Vec2(0.498, 1.213), Vec2(0.186, 1.125), Vec2(0.202, 0.896), Vec2(0.404, 1.009), Vec2(0.904, 0.974), Vec2(0.894, 0.454), Vec2(0.771, 1.341)],
            stains: [Vec2(0.106, 0.417), Vec2(0.673, 0.928)],
            motions: [HoleMotion(hole: 5, by: Vec2(0.009, 0.210))]
        ),
        PuzzleLevel(
            number: 27,
            title: "Cuatro parejas",
            hint: "Cada punto tiene su pareja",
            par: 4,
            dots: [Vec2(0.902, 0.343), Vec2(0.884, 0.560), Vec2(0.616, 1.009), Vec2(0.186, 1.065), Vec2(0.168, 0.831), Vec2(0.350, 1.209), Vec2(0.830, 0.135), Vec2(0.842, 1.409)],
            holes: [Vec2(0.317, 0.610), Vec2(0.492, 0.739), Vec2(0.725, 0.783), Vec2(0.503, 0.411), Vec2(0.143, 0.491), Vec2(0.267, 0.090), Vec2(0.579, 0.126), Vec2(0.473, 1.395)],
            stains: [Vec2(0.126, 0.257)],
            holeRadius: 0.060
        ),
        PuzzleLevel(
            number: 28,
            title: "Costura",
            hint: "El doblez más fácil no siempre va primero",
            par: 4,
            dots: [Vec2(0.502, 0.747), Vec2(0.350, 0.513), Vec2(0.152, 0.395), Vec2(0.693, 0.870), Vec2(0.677, 1.290), Vec2(0.424, 1.195), Vec2(0.583, 1.071), Vec2(0.116, 0.627)],
            holes: [Vec2(0.706, 0.610), Vec2(0.548, 0.381), Vec2(0.514, 0.153), Vec2(0.168, 0.930), Vec2(0.279, 1.336), Vec2(0.891, 1.343), Vec2(0.832, 1.150), Vec2(0.091, 1.180)],
            stains: [Vec2(0.858, 0.922), Vec2(0.742, 0.208)],
            motions: [HoleMotion(hole: 1, by: Vec2(0.208, 0.026)), HoleMotion(hole: 0, by: Vec2(0.198, 0.025))]
        ),
        PuzzleLevel(
            number: 29,
            title: "Tres manchas",
            hint: "Con tres manchas, el orden lo es todo",
            par: 4,
            dots: [Vec2(0.492, 0.546), Vec2(0.708, 0.752), Vec2(0.526, 1.196), Vec2(0.521, 1.408), Vec2(0.840, 0.932), Vec2(0.791, 1.200), Vec2(0.365, 0.752)],
            holes: [Vec2(0.328, 0.347), Vec2(0.167, 0.096), Vec2(0.176, 1.135), Vec2(0.109, 1.336), Vec2(0.828, 0.455), Vec2(0.766, 0.190), Vec2(0.175, 0.898)],
            stains: [Vec2(0.102, 0.433), Vec2(0.154, 0.656), Vec2(0.501, 0.207)]
        ),
        PuzzleLevel(
            number: 30,
            title: "Dos tríos",
            hint: "Dos tríos, una pareja y un punto suelto",
            par: 4,
            dots: [Vec2(0.344, 0.777), Vec2(0.576, 1.345), Vec2(0.334, 0.429), Vec2(0.590, 0.407), Vec2(0.837, 0.913), Vec2(0.732, 0.577), Vec2(0.261, 1.409), Vec2(0.148, 1.192), Vec2(0.671, 0.773)],
            holes: [Vec2(0.902, 0.694), Vec2(0.845, 1.305), Vec2(0.811, 0.358), Vec2(0.122, 0.805), Vec2(0.581, 1.131), Vec2(0.266, 0.972), Vec2(0.906, 0.103), Vec2(0.665, 0.145), Vec2(0.460, 0.217)],
            stains: [Vec2(0.455, 0.553), Vec2(0.469, 0.944)],
            motions: [HoleMotion(hole: 4, by: Vec2(-0.205, 0.047)), HoleMotion(hole: 3, by: Vec2(-0.029, 0.168))]
        ),
        PuzzleLevel(
            number: 31,
            title: "Telaraña",
            hint: "Cuatro parejas y un solo camino",
            par: 4,
            dots: [Vec2(0.532, 1.175), Vec2(0.236, 1.013), Vec2(0.526, 0.959), Vec2(0.817, 1.176), Vec2(0.820, 0.223), Vec2(0.681, 0.399), Vec2(0.873, 0.549), Vec2(0.504, 0.299)],
            holes: [Vec2(0.807, 0.870), Vec2(0.616, 0.592), Vec2(0.326, 0.512), Vec2(0.357, 0.151), Vec2(0.114, 0.099), Vec2(0.185, 0.312), Vec2(0.644, 1.362), Vec2(0.199, 1.383)],
            stains: [Vec2(0.140, 0.891), Vec2(0.402, 1.390)],
            holeRadius: 0.060
        ),
        PuzzleLevel(
            number: 32,
            title: "Escondite",
            hint: "Un trío escondido entre parejas",
            par: 4,
            dots: [Vec2(0.261, 0.380), Vec2(0.601, 0.219), Vec2(0.468, 0.384), Vec2(0.372, 0.662), Vec2(0.868, 1.151), Vec2(0.130, 0.804), Vec2(0.119, 0.601), Vec2(0.179, 1.310), Vec2(0.160, 0.196)],
            holes: [Vec2(0.588, 0.831), Vec2(0.846, 0.557), Vec2(0.648, 0.632), Vec2(0.094, 1.039), Vec2(0.708, 1.368), Vec2(0.490, 1.072), Vec2(0.687, 1.025), Vec2(0.477, 1.351), Vec2(0.795, 0.283)],
            stains: [Vec2(0.649, 0.433), Vec2(0.334, 0.897)]
        ),
        PuzzleLevel(
            number: 33,
            title: "Laberinto",
            hint: "Solo hay un camino hasta el final",
            par: 4,
            dots: [Vec2(0.582, 0.171), Vec2(0.212, 0.405), Vec2(0.586, 0.520), Vec2(0.343, 0.157), Vec2(0.902, 0.476), Vec2(0.909, 0.996), Vec2(0.711, 0.846), Vec2(0.890, 1.206)],
            holes: [Vec2(0.818, 0.278), Vec2(0.886, 0.711), Vec2(0.518, 0.921), Vec2(0.169, 1.183), Vec2(0.164, 0.879), Vec2(0.597, 1.166), Vec2(0.370, 1.173), Vec2(0.723, 1.367)],
            stains: [Vec2(0.372, 0.637), Vec2(0.512, 1.377), Vec2(0.198, 0.236)],
            motions: [HoleMotion(hole: 2, by: Vec2(0.183, 0.103)), HoleMotion(hole: 0, by: Vec2(-0.084, 0.181))]
        ),
        PuzzleLevel(
            number: 34,
            title: "Tela densa",
            hint: "Nueve puntos y tres manchas",
            par: 4,
            dots: [Vec2(0.563, 0.444), Vec2(0.206, 0.399), Vec2(0.379, 0.529), Vec2(0.651, 0.184), Vec2(0.378, 0.294), Vec2(0.635, 1.309), Vec2(0.891, 1.057), Vec2(0.878, 0.095), Vec2(0.823, 1.390)],
            holes: [Vec2(0.681, 0.893), Vec2(0.393, 1.108), Vec2(0.479, 0.910), Vec2(0.862, 0.324), Vec2(0.868, 0.618), Vec2(0.273, 0.841), Vec2(0.582, 0.657), Vec2(0.225, 0.094), Vec2(0.276, 1.389)],
            stains: [Vec2(0.209, 1.056), Vec2(0.595, 1.114), Vec2(0.464, 1.309)],
            holeRadius: 0.060
        ),
        PuzzleLevel(
            number: 35,
            title: "Cinco pliegues",
            hint: "Esta pide cinco dobleces",
            par: 5,
            dots: [Vec2(0.358, 0.744), Vec2(0.361, 0.472), Vec2(0.683, 1.098), Vec2(0.791, 0.916), Vec2(0.894, 1.351), Vec2(0.672, 1.317), Vec2(0.090, 0.803), Vec2(0.157, 0.519), Vec2(0.851, 0.147)],
            holes: [Vec2(0.827, 0.491), Vec2(0.599, 0.344), Vec2(0.120, 0.280), Vec2(0.328, 0.244), Vec2(0.199, 1.235), Vec2(0.420, 1.275), Vec2(0.298, 0.972), Vec2(0.562, 0.848), Vec2(0.907, 1.105)],
            stains: [Vec2(0.566, 0.638), Vec2(0.481, 1.064)]
        ),
        PuzzleLevel(
            number: 36,
            title: "Pliegue final",
            hint: "Todo lo que aprendiste, en una hoja",
            par: 5,
            dots: [Vec2(0.668, 0.771), Vec2(0.563, 1.198), Vec2(0.153, 0.118), Vec2(0.172, 0.343), Vec2(0.684, 0.518), Vec2(0.880, 0.145), Vec2(0.129, 0.879), Vec2(0.487, 0.609), Vec2(0.898, 0.757)],
            holes: [Vec2(0.291, 0.665), Vec2(0.159, 1.085), Vec2(0.461, 0.114), Vec2(0.448, 0.339), Vec2(0.380, 0.962), Vec2(0.104, 1.280), Vec2(0.467, 1.401), Vec2(0.860, 1.185), Vec2(0.884, 1.390)],
            stains: [Vec2(0.786, 0.953), Vec2(0.655, 1.366)],
            motions: [HoleMotion(hole: 3, by: Vec2(-0.185, 0.100)), HoleMotion(hole: 0, by: Vec2(0.182, 0.105))]
        ),
    ]
}
