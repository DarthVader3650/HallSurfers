shader_type canvas_item;

uniform vec4 color_izquierda : source_color = vec4(0.1, 0.1, 0.2, 1.0);
uniform vec4 color_derecha : source_color = vec4(0.8, 0.2, 0.5, 1.0);
// Define en qué porcentaje de la pantalla empieza la transición (0.6 = 60%)
uniform float punto_inicio : hint_range(0.0, 1.0) = 0.3;

void fragment() {
    // Genera una interpolación que se mantiene en 0 hasta alcanzar "punto_inicio"
    float t = smoothstep(punto_inicio, 1.0, UV.x);
    COLOR = mix(color_izquierda, color_derecha, t);
}