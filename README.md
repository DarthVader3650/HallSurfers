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

Nota: Se requiere una build personalizada de Godot (se trabajó en la versión 4.7.2) con la variable _combine_joy_cons_ en _false_. Además, encender y conectar ambos Joy-Con por Bluetooth al PC **antes** de abrir la aplicación. Conectarlos una vez iniciado el juego puede provocar asignaciones inconsistentes en los botones de navegación.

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

## Créditos y licencias de terceros

- **Fuentes:**
  - *Lexend Deca* — The Lexend Project (Bonnie Shaver-Troup, Thomas Jockin, Santiago Orozco, Héctor Gómez, Superunion). Licencia SIL OFL 1.1.
  - *Anton* — Vernon Adams. Licencia SIL OFL 1.1.
  - *Space Grotesk* — Florian Karsten. Licencia SIL OFL 1.1.
- **Modelos 3D y animaciones:**
  - *KayKit - Forest Nature Pack*, *Platformer Pack*, *Block Bits*, *Character Pack: Adventurers* y *Character Animations* — Kay Lousberg ([kaylousberg.itch.io](https://kaylousberg.itch.io)). Licencia CC0 1.0.
- **Íconos:**
  - *Free Icon Pack* — gvesster ([gvesster.itch.io/free-icon-pack](https://gvesster.itch.io/free-icon-pack)).
- **Música y efectos de sonido:**
  - *Music Loop Bundle* — Abstraction / Tallbeard Studios ([tallbeard.itch.io/music-loop-bundle](https://tallbeard.itch.io/music-loop-bundle)). Licencia CC0.
  - *Universal UI/Menu Soundpack* — Nathan Gibson / Cyrex Studios ([cyrex-studios.itch.io/universal-ui-soundpack](https://cyrex-studios.itch.io/universal-ui-soundpack)). Licencia CC BY 4.0.
  - *400 Sounds Pack* — Chequered Ink ([ci.itch.io/400-sounds-pack](https://ci.itch.io/400-sounds-pack)).
- **Librería de gráficos:**
  - *TauPlot* — Matthieu Lapeyre / ze2j ([github.com/ze2j/tau-plot](https://github.com/ze2j/tau-plot)). Licencia BSD 3-Clause (ver archivo `LICENSE` incluido en la carpeta del add-on).
