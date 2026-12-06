# Hall Surfers

Aplicación interactiva 3D del género *endless runner*, controlada con movimientos de brazo mediante los Joy-Con de Nintendo Switch. Fue desarrollada como trabajo de título, con un trabajo de co-diseño junto al equipo terapéutico de **COANIQUEM**, con el fin de ayudar a motivar a sus pacientes durante las sesiones de kinesiología y registrar cómo realizan sus ejercicios.

## ¿Qué es?

Los pacientes pediátricos con quemaduras suelen resistirse a los ejercicios de rehabilitación, y realizarlos de forma constante es clave para recuperar la movilidad. Esta aplicación convierte ejercicios de codo y hombro, análogos a los que se hacen en COANIQUEM, en las acciones de un juego, y le entrega al terapeuta herramientas para configurar la sesión y revisar el desempeño del paciente.

## Qué incluye

**Jugabilidad**
- El personaje corre por un pasillo de tres vías, saltando y esquivando obstáculos mientras recolecta monedas.
- **Pasillo infinito:** generación aleatoria continua, con duración definida por el terapeuta.
- **Niveles predeterminados (Nivel 1 y Nivel 2):** secciones aleatorias combinadas con secciones hechas a mano, checkpoints y una meta al final.
- Calibración de los controles antes de cada partida, que define la posición inicial de los brazos.

**Controles (Joy-Con originales, conexión nativa con Godot)**

| Movimiento | Acción en el juego |
|---|---|
| Extensión/flexión del codo | Saltar |
| Rotación interna/externa del hombro | Esquivar hacia el lado de la rotación |

**Gamificación y perfiles**
- Perfiles de usuario con nombre, foto y color favorito.
- Marcadores compartidos entre pacientes, desafíos por categoría y tienda de íconos de perfil, que se compra con las monedas de las partidas.

**Herramientas para el terapeuta**
- Menú de configuración protegido con contraseña, para ajustar la aplicación y los niveles según el objetivo de la sesión.
- Historial de sesiones, partidas y asistencia, con gráficos de estadísticas (extensión/flexión del brazo y velocidad angular) y de asistencia por mes.
- Advertencias durante la partida cuando se superan de forma reiterada los umbrales de grados o velocidad angular definidos.
- Estadísticas disponibles al terminar cada partida.

## Trabajo futuro

1. **Corregir los grados de las rotaciones**, útiles para el equipo terapéutico, que trabaja con grados.
   - Estimar la orientación completa del control, por ejemplo combinando giroscopio y acelerómetro, en vez de integrar un solo eje.
   - Reiniciar la referencia cuando el control esté en reposo.
   - Una vez corregido, reactivar el indicador del HUD.
2. **Mejorar la precisión y estabilidad de la detección:** ajustar umbrales y sensibilidad, considerar los giros lentos y reforzar su explicación en el tutorial.
3. **Evaluar la aplicación con pacientes**, con consentimiento de sus tutores y aprobación de un comité de ética, midiendo adherencia y motivación frente a la terapia convencional.
