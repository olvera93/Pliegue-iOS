/// Capítulo 2: doce hojas de dos a cuatro dobleces, creadas con un generador y elegidas por tener
/// pocas soluciones mínimas. Cada `par` es el mínimo de dobleces que encontró el resolvedor;
/// `PuzzleLevelsTests` lo vuelve a comprobar.
enum Chapter2 {
    static let levels: [PuzzleLevel] = [
        PuzzleLevel(
            number: 13,
            title: "De vuelta",
            hint: "Cuatro puntos, solo dos dobleces",
            par: 2,
            dots: [Vec2(0.129, 1.322), Vec2(0.344, 1.104), Vec2(0.545, 1.280), Vec2(0.757, 1.265)],
            holes: [Vec2(0.570, 0.427), Vec2(0.528, 0.730), Vec2(0.148, 0.925), Vec2(0.138, 0.712)],
            stains: []
        ),
        PuzzleLevel(
            number: 14,
            title: "Tres y uno",
            hint: "Un trío y un punto suelto",
            par: 2,
            dots: [Vec2(0.777, 0.588), Vec2(0.570, 0.649), Vec2(0.781, 0.897), Vec2(0.399, 0.278)],
            holes: [Vec2(0.146, 1.307), Vec2(0.180, 1.093), Vec2(0.453, 1.270), Vec2(0.155, 0.340)],
            stains: []
        ),
        PuzzleLevel(
            number: 15,
            title: "El estorbo",
            hint: "El punto suelto va primero",
            par: 2,
            dots: [Vec2(0.583, 0.901), Vec2(0.778, 0.255), Vec2(0.489, 1.326), Vec2(0.644, 0.503)],
            holes: [Vec2(0.818, 0.807), Vec2(0.331, 0.149), Vec2(0.111, 1.237), Vec2(0.340, 0.431)],
            stains: [Vec2(0.216, 0.815)]
        ),
        PuzzleLevel(
            number: 16,
            title: "Tres pasos",
            hint: "Ahora hacen falta tres dobleces",
            par: 3,
            dots: [Vec2(0.572, 0.806), Vec2(0.370, 0.611), Vec2(0.839, 1.046), Vec2(0.261, 0.823)],
            holes: [Vec2(0.492, 0.108), Vec2(0.340, 0.344), Vec2(0.596, 1.079), Vec2(0.833, 0.426)],
            stains: []
        ),
        PuzzleLevel(
            number: 17,
            title: "Abanico",
            hint: "Dos parejas y un punto suelto",
            par: 3,
            dots: [Vec2(0.670, 0.605), Vec2(0.888, 0.612), Vec2(0.539, 0.959), Vec2(0.352, 0.840), Vec2(0.483, 1.199)],
            holes: [Vec2(0.464, 0.456), Vec2(0.389, 0.251), Vec2(0.114, 0.274), Vec2(0.137, 0.495), Vec2(0.101, 1.104)],
            stains: []
        ),
        PuzzleLevel(
            number: 18,
            title: "Primero lo pequeño",
            hint: "Un solo punto puede cerrar el paso",
            par: 3,
            dots: [Vec2(0.485, 0.617), Vec2(0.256, 0.818), Vec2(0.499, 0.296), Vec2(0.197, 0.233), Vec2(0.399, 1.168)],
            holes: [Vec2(0.546, 1.339), Vec2(0.703, 0.942), Vec2(0.763, 0.369), Vec2(0.877, 0.177), Vec2(0.830, 1.132)],
            stains: [Vec2(0.656, 0.603)]
        ),
        PuzzleLevel(
            number: 19,
            title: "Cadena",
            hint: "Cada doblez abre el siguiente",
            par: 3,
            dots: [Vec2(0.149, 0.781), Vec2(0.408, 0.163), Vec2(0.446, 0.392), Vec2(0.163, 0.385)],
            holes: [Vec2(0.612, 1.377), Vec2(0.757, 0.210), Vec2(0.527, 0.889), Vec2(0.261, 0.986)],
            stains: [Vec2(0.842, 0.875), Vec2(0.565, 1.118)]
        ),
        PuzzleLevel(
            number: 20,
            title: "Tres parejas",
            hint: "Seis puntos en tres dobleces",
            par: 3,
            dots: [Vec2(0.455, 0.590), Vec2(0.260, 0.240), Vec2(0.660, 0.145), Vec2(0.817, 0.508), Vec2(0.125, 0.642), Vec2(0.126, 0.994)],
            holes: [Vec2(0.577, 0.889), Vec2(0.681, 1.275), Vec2(0.326, 0.799), Vec2(0.712, 0.713), Vec2(0.753, 1.055), Vec2(0.429, 1.193)],
            stains: []
        ),
        PuzzleLevel(
            number: 21,
            title: "Vigía",
            hint: "Una pareja le cierra el paso a otra",
            par: 3,
            dots: [Vec2(0.427, 0.748), Vec2(0.860, 0.798), Vec2(0.322, 0.461), Vec2(0.454, 1.144), Vec2(0.121, 0.429), Vec2(0.568, 0.207)],
            holes: [Vec2(0.272, 0.958), Vec2(0.450, 1.356), Vec2(0.590, 0.415), Vec2(0.695, 1.102), Vec2(0.536, 0.942), Vec2(0.846, 0.551)],
            stains: [Vec2(0.588, 0.720)]
        ),
        PuzzleLevel(
            number: 22,
            title: "Nudo",
            hint: "Dos manchas y un solo orden",
            par: 3,
            dots: [Vec2(0.492, 0.926), Vec2(0.109, 0.837), Vec2(0.509, 1.139), Vec2(0.796, 1.037), Vec2(0.462, 1.346), Vec2(0.766, 0.182)],
            holes: [Vec2(0.743, 0.766), Vec2(0.824, 0.381), Vec2(0.100, 0.575), Vec2(0.287, 0.335), Vec2(0.201, 1.308), Vec2(0.241, 0.106)],
            stains: [Vec2(0.298, 0.658), Vec2(0.215, 1.097)]
        ),
        PuzzleLevel(
            number: 23,
            title: "Siete",
            hint: "Un trío y dos parejas",
            par: 3,
            dots: [Vec2(0.636, 1.074), Vec2(0.297, 0.897), Vec2(0.376, 1.135), Vec2(0.859, 1.286), Vec2(0.843, 1.038), Vec2(0.515, 0.689), Vec2(0.708, 0.254)],
            holes: [Vec2(0.872, 0.775), Vec2(0.622, 0.486), Vec2(0.872, 0.509), Vec2(0.092, 0.273), Vec2(0.326, 0.356), Vec2(0.206, 0.519), Vec2(0.468, 0.122)],
            stains: [Vec2(0.148, 0.815)]
        ),
        PuzzleLevel(
            number: 24,
            title: "El último pliegue",
            hint: "Esta pide cuatro dobleces",
            par: 4,
            dots: [Vec2(0.526, 0.808), Vec2(0.764, 1.217), Vec2(0.477, 0.522), Vec2(0.331, 0.711), Vec2(0.437, 1.305), Vec2(0.245, 0.398)],
            holes: [Vec2(0.159, 0.880), Vec2(0.093, 1.349), Vec2(0.890, 0.650), Vec2(0.904, 0.888), Vec2(0.351, 1.052), Vec2(0.381, 0.199)],
            stains: [Vec2(0.664, 0.922), Vec2(0.581, 0.370)]
        ),
    ]
}
