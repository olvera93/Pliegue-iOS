/// Capítulo 1: doce hojas diseñadas a mano, las mismas que en Android. Cada `par` es el mínimo de
/// dobleces que encontró el resolvedor; `PuzzleLevelsTests` lo vuelve a comprobar.
enum Chapter1 {
    static let levels: [PuzzleLevel] = [
        PuzzleLevel(
            number: 1,
            title: "Primer doblez",
            hint: "Agarra un borde y lleva el punto a su hueco",
            par: 1,
            dots: [Vec2(0.302, 0.765)],
            holes: [Vec2(0.739, 0.765)],
            stains: []
        ),
        PuzzleLevel(
            number: 2,
            title: "En diagonal",
            hint: "El pliegue puede ir en cualquier ángulo",
            par: 1,
            dots: [Vec2(0.197, 0.976)],
            holes: [Vec2(0.566, 0.527)],
            stains: []
        ),
        PuzzleLevel(
            number: 3,
            title: "Dos en uno",
            hint: "Un solo doblez puede llevar varios puntos",
            par: 1,
            dots: [Vec2(0.204, 1.087), Vec2(0.437, 1.364)],
            holes: [Vec2(0.872, 1.082), Vec2(0.643, 1.363)],
            stains: []
        ),
        PuzzleLevel(
            number: 4,
            title: "Arriba y abajo",
            hint: "Busca qué puntos comparten pliegue",
            par: 2,
            dots: [Vec2(0.453, 0.381), Vec2(0.702, 0.503), Vec2(0.752, 1.373)],
            holes: [Vec2(0.438, 1.013), Vec2(0.692, 0.903), Vec2(0.253, 1.358)],
            stains: []
        ),
        PuzzleLevel(
            number: 5,
            title: "Tres de golpe",
            hint: "Los tres caben en el mismo doblez",
            par: 1,
            dots: [Vec2(0.550, 0.963), Vec2(0.214, 1.127), Vec2(0.514, 1.318)],
            holes: [Vec2(0.435, 0.731), Vec2(0.101, 0.900), Vec2(0.130, 0.545)],
            stains: []
        ),
        PuzzleLevel(
            number: 6,
            title: "Primera mancha",
            hint: "Una mancha bloquea el doblez que la cruza",
            par: 2,
            dots: [Vec2(0.271, 1.330), Vec2(0.375, 0.331), Vec2(0.152, 0.442)],
            holes: [Vec2(0.553, 1.304), Vec2(0.679, 0.331), Vec2(0.903, 0.442)],
            stains: [Vec2(0.783, 1.330)]
        ),
        PuzzleLevel(
            number: 7,
            title: "Dos parejas",
            hint: "Dos dobleces, dos parejas",
            par: 2,
            dots: [Vec2(0.654, 1.009), Vec2(0.360, 0.451), Vec2(0.371, 1.374), Vec2(0.097, 1.209)],
            holes: [Vec2(0.838, 0.917), Vec2(0.568, 0.347), Vec2(0.459, 0.808), Vec2(0.148, 0.882)],
            stains: []
        ),
        PuzzleLevel(
            number: 8,
            title: "Esquinas",
            hint: "Prueba con las diagonales",
            par: 2,
            dots: [Vec2(0.747, 0.459), Vec2(0.557, 0.211), Vec2(0.414, 0.575), Vec2(0.189, 0.979)],
            holes: [Vec2(0.393, 0.840), Vec2(0.132, 0.669), Vec2(0.795, 0.960), Vec2(0.388, 1.180)],
            stains: []
        ),
        PuzzleLevel(
            number: 9,
            title: "Orden",
            hint: "Quita primero lo que estorba",
            par: 2,
            dots: [Vec2(0.828, 0.472), Vec2(0.185, 0.137), Vec2(0.518, 0.142), Vec2(0.260, 0.504)],
            holes: [Vec2(0.563, 0.454), Vec2(0.101, 1.179), Vec2(0.431, 1.227), Vec2(0.234, 0.829)],
            stains: [Vec2(0.789, 0.950)]
        ),
        PuzzleLevel(
            number: 10,
            title: "Cinco",
            hint: "Un trío y una pareja",
            par: 2,
            dots: [Vec2(0.225, 0.245), Vec2(0.212, 0.488), Vec2(0.353, 1.034), Vec2(0.647, 1.204), Vec2(0.473, 1.389)],
            holes: [Vec2(0.604, 0.140), Vec2(0.740, 0.341), Vec2(0.901, 0.881), Vec2(0.591, 0.906), Vec2(0.362, 0.796)],
            stains: []
        ),
        PuzzleLevel(
            number: 11,
            title: "Dos manchas",
            hint: "Cada mancha decide un orden",
            par: 2,
            dots: [Vec2(0.870, 1.276), Vec2(0.275, 1.140), Vec2(0.202, 1.361), Vec2(0.208, 0.103), Vec2(0.151, 0.369)],
            holes: [Vec2(0.892, 0.859), Vec2(0.286, 0.932), Vec2(0.238, 0.704), Vec2(0.666, 0.102), Vec2(0.724, 0.367)],
            stains: [Vec2(0.603, 1.139), Vec2(0.677, 1.360)]
        ),
        PuzzleLevel(
            number: 12,
            title: "Gran pliegue",
            hint: "Seis puntos, la menor cantidad de dobleces",
            par: 2,
            dots: [Vec2(0.809, 1.326), Vec2(0.662, 1.121), Vec2(0.428, 1.194), Vec2(0.181, 0.160), Vec2(0.909, 0.344), Vec2(0.394, 0.265)],
            holes: [Vec2(0.630, 0.626), Vec2(0.600, 0.877), Vec2(0.359, 0.925), Vec2(0.138, 0.738), Vec2(0.885, 0.664), Vec2(0.365, 0.666)],
            stains: []
        ),
    ]
}
