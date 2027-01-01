/// Capítulo 4: doce hojas de vidrio. Cada punto solo entra en el hueco de su color, y cada acierto pinta
/// un trozo de la hoja hasta formar un vitral. Casi todas engañan a quien no mira el color: si los
/// colores no contaran, se resolverían en menos dobleces.
/// Cada `par` es el mínimo de dobleces; `PuzzleLevelsTests` lo vuelve a comprobar.
enum Chapter4 {
    static let levels: [PuzzleLevel] = [
        PuzzleLevel(
            number: 37,
            title: "Dos colores",
            hint: "Cada punto entra solo en el hueco de su color",
            par: 2,
            dots: [Vec2(0.119, 0.887), Vec2(0.396, 1.206), Vec2(0.207, 1.088), Vec2(0.665, 1.238)],
            holes: [Vec2(0.602, 0.575), Vec2(0.778, 0.959), Vec2(0.749, 0.738), Vec2(0.310, 0.576)],
            stains: [],
            colors: [0, 1, 1, 0]
        ),
        PuzzleLevel(
            number: 38,
            title: "Primer cristal",
            hint: "Llena los huecos y pinta el vidrio",
            par: 3,
            dots: [Vec2(0.670, 1.141), Vec2(0.659, 0.908), Vec2(0.908, 0.843), Vec2(0.768, 1.370), Vec2(0.903, 1.067)],
            holes: [Vec2(0.320, 1.081), Vec2(0.407, 0.865), Vec2(0.552, 0.586), Vec2(0.096, 0.886), Vec2(0.244, 1.334)],
            stains: [],
            colors: [0, 1, 1, 1, 0]
        ),
        PuzzleLevel(
            number: 39,
            title: "Tres colores",
            hint: "Aparece un tercer color",
            par: 3,
            dots: [Vec2(0.134, 0.922), Vec2(0.189, 1.185), Vec2(0.533, 0.134), Vec2(0.221, 0.474), Vec2(0.451, 0.838), Vec2(0.438, 0.534)],
            holes: [Vec2(0.613, 0.698), Vec2(0.779, 0.909), Vec2(0.823, 0.246), Vec2(0.825, 0.708), Vec2(0.518, 1.101), Vec2(0.653, 1.374)],
            stains: [],
            colors: [0, 1, 2, 1, 0, 2]
        ),
        PuzzleLevel(
            number: 40,
            title: "Reflejo",
            hint: "Lo que parece encajar quizá no es de su color",
            par: 3,
            dots: [Vec2(0.534, 0.401), Vec2(0.323, 0.357), Vec2(0.135, 0.133), Vec2(0.119, 0.364), Vec2(0.530, 0.137), Vec2(0.300, 0.686)],
            holes: [Vec2(0.770, 0.891), Vec2(0.672, 1.083), Vec2(0.730, 1.370), Vec2(0.097, 0.628), Vec2(0.464, 0.920), Vec2(0.621, 0.685)],
            stains: [Vec2(0.540, 1.238)],
            colors: [0, 1, 1, 0, 1, 0]
        ),
        PuzzleLevel(
            number: 41,
            title: "Luz que pasa",
            hint: "Un hueco de color se mueve: suelta cuando pase",
            par: 3,
            dots: [Vec2(0.730, 1.120), Vec2(0.436, 1.297), Vec2(0.225, 0.929), Vec2(0.394, 0.796), Vec2(0.114, 0.666), Vec2(0.503, 1.074)],
            holes: [Vec2(0.513, 0.386), Vec2(0.170, 0.398), Vec2(0.727, 0.496), Vec2(0.570, 0.644), Vec2(0.351, 0.246), Vec2(0.902, 0.369)],
            stains: [],
            motions: [HoleMotion(hole: 3, by: Vec2(0.161, 0.101))],
            colors: [0, 1, 2, 0, 1, 2]
        ),
        PuzzleLevel(
            number: 42,
            title: "Mosaico",
            hint: "Siete puntos de tres colores",
            par: 4,
            dots: [Vec2(0.476, 0.154), Vec2(0.899, 0.165), Vec2(0.597, 0.447), Vec2(0.730, 1.042), Vec2(0.896, 0.679), Vec2(0.795, 0.497), Vec2(0.093, 0.252)],
            holes: [Vec2(0.213, 0.881), Vec2(0.544, 1.143), Vec2(0.306, 0.479), Vec2(0.306, 1.089), Vec2(0.330, 1.381), Vec2(0.131, 1.320), Vec2(0.765, 1.264)],
            stains: [],
            colors: [0, 1, 2, 1, 0, 0, 2]
        ),
        PuzzleLevel(
            number: 43,
            title: "Cristal fino",
            hint: "Huecos pequeños: color y puntería",
            par: 4,
            dots: [Vec2(0.667, 0.311), Vec2(0.805, 0.491), Vec2(0.909, 0.254), Vec2(0.903, 0.710), Vec2(0.496, 0.620), Vec2(0.364, 0.448), Vec2(0.452, 0.233)],
            holes: [Vec2(0.093, 0.629), Vec2(0.172, 0.842), Vec2(0.278, 1.015), Vec2(0.725, 0.925), Vec2(0.320, 1.299), Vec2(0.121, 1.386), Vec2(0.525, 1.076)],
            stains: [],
            holeRadius: 0.06,
            colors: [0, 1, 0, 1, 0, 0, 1]
        ),
        PuzzleLevel(
            number: 44,
            title: "Rosetón",
            hint: "Dos manchas entre tres colores",
            par: 4,
            dots: [Vec2(0.123, 0.938), Vec2(0.397, 1.271), Vec2(0.131, 1.185), Vec2(0.665, 1.069), Vec2(0.348, 0.757), Vec2(0.370, 1.065), Vec2(0.101, 0.385)],
            holes: [Vec2(0.499, 0.592), Vec2(0.808, 0.892), Vec2(0.744, 0.620), Vec2(0.519, 0.126), Vec2(0.311, 0.520), Vec2(0.117, 0.632), Vec2(0.709, 0.367)],
            stains: [Vec2(0.239, 0.220), Vec2(0.605, 0.849)],
            colors: [0, 1, 2, 1, 2, 0, 0]
        ),
        PuzzleLevel(
            number: 45,
            title: "Caleidoscopio",
            hint: "Dos huecos de color se mueven a la vez",
            par: 4,
            dots: [Vec2(0.426, 0.911), Vec2(0.621, 0.813), Vec2(0.132, 0.584), Vec2(0.231, 0.377), Vec2(0.522, 0.418), Vec2(0.221, 0.806), Vec2(0.410, 0.704)],
            holes: [Vec2(0.795, 0.374), Vec2(0.773, 0.592), Vec2(0.650, 1.056), Vec2(0.847, 0.938), Vec2(0.907, 1.156), Vec2(0.417, 1.181), Vec2(0.348, 0.201)],
            stains: [],
            motions: [HoleMotion(hole: 6, by: Vec2(-0.205, 0.042)), HoleMotion(hole: 5, by: Vec2(0.136, 0.167))],
            colors: [0, 1, 2, 2, 1, 2, 0]
        ),
        PuzzleLevel(
            number: 46,
            title: "Ocho luces",
            hint: "Ocho puntos en cuatro dobleces: mira bien el color",
            par: 4,
            dots: [Vec2(0.681, 1.223), Vec2(0.696, 0.867), Vec2(0.472, 1.108), Vec2(0.168, 1.093), Vec2(0.327, 1.277), Vec2(0.412, 0.820), Vec2(0.163, 0.805), Vec2(0.894, 0.967)],
            holes: [Vec2(0.373, 0.140), Vec2(0.573, 0.435), Vec2(0.256, 0.348), Vec2(0.586, 0.185), Vec2(0.829, 0.186), Vec2(0.762, 0.629), Vec2(0.885, 0.412), Vec2(0.175, 0.575)],
            stains: [],
            colors: [0, 1, 2, 1, 0, 1, 2, 2]
        ),
        PuzzleLevel(
            number: 47,
            title: "Filigrana",
            hint: "Huecos pequeños, tres colores y una mancha",
            par: 4,
            dots: [Vec2(0.387, 0.488), Vec2(0.559, 0.322), Vec2(0.474, 0.732), Vec2(0.182, 0.298), Vec2(0.147, 0.499), Vec2(0.707, 0.539), Vec2(0.448, 0.124), Vec2(0.888, 0.659)],
            holes: [Vec2(0.148, 1.147), Vec2(0.174, 1.385), Vec2(0.371, 1.016), Vec2(0.816, 1.236), Vec2(0.616, 1.194), Vec2(0.707, 0.993), Vec2(0.447, 1.408), Vec2(0.111, 0.937)],
            stains: [Vec2(0.888, 0.874)],
            holeRadius: 0.06,
            colors: [0, 1, 2, 1, 2, 0, 2, 0]
        ),
        PuzzleLevel(
            number: 48,
            title: "Vitral",
            hint: "Nueve puntos, cinco dobleces y un vitral completo",
            par: 5,
            dots: [Vec2(0.577, 0.736), Vec2(0.405, 0.854), Vec2(0.108, 0.702), Vec2(0.155, 0.958), Vec2(0.906, 0.438), Vec2(0.448, 1.406), Vec2(0.868, 0.757), Vec2(0.702, 0.570), Vec2(0.632, 0.990)],
            holes: [Vec2(0.302, 0.361), Vec2(0.138, 0.490), Vec2(0.447, 0.165), Vec2(0.698, 0.097), Vec2(0.114, 0.277), Vec2(0.157, 1.347), Vec2(0.888, 1.152), Vec2(0.742, 1.354), Vec2(0.319, 1.097)],
            stains: [Vec2(0.712, 0.368)],
            colors: [0, 1, 2, 1, 2, 0, 2, 0, 1]
        ),
    ]
}
