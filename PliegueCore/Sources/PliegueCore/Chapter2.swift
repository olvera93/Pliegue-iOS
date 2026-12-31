/// Capítulo 2: doce hojas de tres o cuatro dobleces. Salieron de un generador que mide la dificultad:
/// en todas ellas, elegir siempre el doblez que más puntos encaja casi nunca da tres estrellas.
/// En algunas se mueve un hueco o dos, y en otras los huecos son más pequeños.
/// Cada `par` es el mínimo de dobleces; `PuzzleLevelsTests` lo vuelve a comprobar.
enum Chapter2 {
    static let levels: [PuzzleLevel] = [
        PuzzleLevel(
            number: 13,
            title: "De vuelta",
            hint: "Ahora hacen falta tres dobleces",
            par: 3,
            dots: [Vec2(0.283, 0.098), Vec2(0.392, 0.498), Vec2(0.793, 0.974), Vec2(0.458, 0.243)],
            holes: [Vec2(0.341, 1.215), Vec2(0.408, 0.806), Vec2(0.713, 1.250), Vec2(0.219, 0.333)],
            stains: [Vec2(0.500, 1.052)]
        ),
        PuzzleLevel(
            number: 14,
            title: "Tres parejas",
            hint: "Un hueco se mueve: suelta cuando pase",
            par: 3,
            dots: [Vec2(0.207, 1.187), Vec2(0.209, 0.295), Vec2(0.417, 0.942), Vec2(0.904, 0.475), Vec2(0.702, 0.367), Vec2(0.828, 0.106)],
            holes: [Vec2(0.466, 1.191), Vec2(0.488, 0.299), Vec2(0.132, 0.750), Vec2(0.383, 0.124), Vec2(0.680, 0.745), Vec2(0.776, 1.018)],
            stains: [],
            motions: [HoleMotion(hole: 5, by: Vec2(-0.098, 0.186))]
        ),
        PuzzleLevel(
            number: 15,
            title: "Abanico",
            hint: "Huecos más pequeños: apunta bien",
            par: 3,
            dots: [Vec2(0.683, 1.106), Vec2(0.818, 1.395), Vec2(0.821, 0.791), Vec2(0.818, 0.212), Vec2(0.273, 1.131)],
            holes: [Vec2(0.584, 0.776), Vec2(0.538, 0.461), Vec2(0.217, 0.699), Vec2(0.393, 0.147), Vec2(0.905, 1.004)],
            stains: [Vec2(0.228, 0.981)],
            holeRadius: 0.060
        ),
        PuzzleLevel(
            number: 16,
            title: "Cadena",
            hint: "Dos manchas: piensa en el orden",
            par: 3,
            dots: [Vec2(0.455, 0.517), Vec2(0.351, 0.760), Vec2(0.851, 1.162), Vec2(0.335, 0.261), Vec2(0.590, 0.165)],
            holes: [Vec2(0.807, 0.616), Vec2(0.768, 0.878), Vec2(0.282, 1.367), Vec2(0.105, 0.344), Vec2(0.390, 1.046)],
            stains: [Vec2(0.176, 0.618), Vec2(0.876, 0.246)]
        ),
        PuzzleLevel(
            number: 17,
            title: "Vigía",
            hint: "Una mancha vigila a tres parejas",
            par: 3,
            dots: [Vec2(0.763, 0.802), Vec2(0.815, 1.048), Vec2(0.114, 0.266), Vec2(0.121, 0.805), Vec2(0.093, 0.549), Vec2(0.396, 1.323)],
            holes: [Vec2(0.579, 0.630), Vec2(0.330, 0.596), Vec2(0.686, 0.455), Vec2(0.359, 0.884), Vec2(0.910, 0.475), Vec2(0.751, 1.291)],
            stains: [Vec2(0.838, 0.200)],
            motions: [HoleMotion(hole: 3, by: Vec2(-0.201, 0.062))]
        ),
        PuzzleLevel(
            number: 18,
            title: "Nudo",
            hint: "Dos manchas y un solo orden",
            par: 3,
            dots: [Vec2(0.168, 0.867), Vec2(0.110, 0.396), Vec2(0.684, 0.859), Vec2(0.772, 0.448), Vec2(0.806, 0.171), Vec2(0.772, 0.659)],
            holes: [Vec2(0.321, 1.086), Vec2(0.744, 1.302), Vec2(0.528, 1.034), Vec2(0.130, 1.168), Vec2(0.442, 0.138), Vec2(0.389, 0.625)],
            stains: [Vec2(0.426, 0.417), Vec2(0.440, 0.837)]
        ),
        PuzzleLevel(
            number: 19,
            title: "Señuelo",
            hint: "El doblez que más encaja puede engañar",
            par: 3,
            dots: [Vec2(0.259, 0.352), Vec2(0.216, 0.858), Vec2(0.494, 0.658), Vec2(0.456, 1.367), Vec2(0.120, 1.158), Vec2(0.110, 0.503)],
            holes: [Vec2(0.851, 1.229), Vec2(0.365, 1.079), Vec2(0.655, 0.896), Vec2(0.695, 0.623), Vec2(0.300, 0.597), Vec2(0.637, 0.322)],
            stains: [Vec2(0.655, 1.310)],
            holeRadius: 0.060
        ),
        PuzzleLevel(
            number: 20,
            title: "Siete",
            hint: "Un trío y dos parejas",
            par: 3,
            dots: [Vec2(0.106, 1.362), Vec2(0.131, 0.093), Vec2(0.120, 0.716), Vec2(0.858, 0.743), Vec2(0.808, 1.068), Vec2(0.351, 0.824), Vec2(0.157, 0.404)],
            holes: [Vec2(0.517, 1.390), Vec2(0.662, 0.129), Vec2(0.590, 0.748), Vec2(0.331, 1.315), Vec2(0.651, 1.238), Vec2(0.511, 1.010), Vec2(0.897, 1.265)],
            stains: [Vec2(0.595, 0.433)],
            motions: [HoleMotion(hole: 2, by: Vec2(0.146, 0.151))]
        ),
        PuzzleLevel(
            number: 21,
            title: "Contracorriente",
            hint: "Un trío, dos parejas y dos manchas",
            par: 3,
            dots: [Vec2(0.140, 1.261), Vec2(0.125, 0.840), Vec2(0.269, 0.674), Vec2(0.302, 1.068), Vec2(0.473, 1.232), Vec2(0.189, 0.429), Vec2(0.122, 0.207)],
            holes: [Vec2(0.756, 1.286), Vec2(0.805, 0.867), Vec2(0.674, 0.690), Vec2(0.441, 0.884), Vec2(0.646, 1.002), Vec2(0.578, 0.318), Vec2(0.518, 0.094)],
            stains: [Vec2(0.858, 0.236), Vec2(0.774, 0.452)]
        ),
        PuzzleLevel(
            number: 22,
            title: "Cuatro pasos",
            hint: "Dos huecos se mueven a la vez",
            par: 4,
            dots: [Vec2(0.355, 0.435), Vec2(0.112, 0.404), Vec2(0.564, 0.194), Vec2(0.341, 0.199), Vec2(0.202, 0.981), Vec2(0.093, 1.399), Vec2(0.526, 0.796)],
            holes: [Vec2(0.580, 0.531), Vec2(0.769, 0.686), Vec2(0.893, 1.047), Vec2(0.725, 1.193), Vec2(0.624, 0.977), Vec2(0.741, 1.393), Vec2(0.337, 0.638)],
            stains: [],
            motions: [HoleMotion(hole: 1, by: Vec2(0.013, 0.210)), HoleMotion(hole: 4, by: Vec2(-0.183, 0.103))]
        ),
        PuzzleLevel(
            number: 23,
            title: "Paciencia",
            hint: "Antes de doblar, imagina el final",
            par: 4,
            dots: [Vec2(0.440, 1.385), Vec2(0.859, 0.577), Vec2(0.394, 0.902), Vec2(0.431, 1.104), Vec2(0.206, 0.991), Vec2(0.103, 0.696), Vec2(0.418, 0.172)],
            holes: [Vec2(0.137, 1.210), Vec2(0.626, 0.443), Vec2(0.803, 0.850), Vec2(0.818, 1.055), Vec2(0.558, 0.717), Vec2(0.297, 0.545), Vec2(0.648, 1.400)],
            stains: [Vec2(0.597, 0.149)],
            holeRadius: 0.060
        ),
        PuzzleLevel(
            number: 24,
            title: "Cartón doble",
            hint: "Siete puntos, dos manchas, un solo camino",
            par: 4,
            dots: [Vec2(0.819, 1.368), Vec2(0.629, 0.712), Vec2(0.423, 0.487), Vec2(0.321, 0.280), Vec2(0.117, 0.202), Vec2(0.546, 0.285), Vec2(0.578, 1.381)],
            holes: [Vec2(0.144, 1.401), Vec2(0.270, 0.729), Vec2(0.793, 0.294), Vec2(0.681, 0.092), Vec2(0.873, 0.994), Vec2(0.810, 0.562), Vec2(0.178, 0.471)],
            stains: [Vec2(0.805, 0.787), Vec2(0.385, 1.390)],
            motions: [HoleMotion(hole: 3, by: Vec2(0.210, 0.001)), HoleMotion(hole: 2, by: Vec2(-0.117, 0.150))]
        ),
    ]
}
