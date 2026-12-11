# Chiikawa Defense — Videojuego 2D de Estrategia y Defensa por Carriles

Videojuego 2D de defensa de base por carriles (*Lane / Tower Defense*) desarrollado en **Godot Engine 4**, ambientado en el universo de *Chiikawa*. Combina gestión de recursos culinarios durante el día con oleadas tácticas de defensa nocturna a lo largo de 10 jornadas completas.

**Portafolio del desarrollador:** [Ver proyectos en itch.io (DmOwen)](https://dmowen.itch.io)

---

## Características Principales

* **Ciclo Día y Noche de 10 Jornadas:** Fase diurna enfocada en recolección, reparación de estructura y mejora de estadísticas base; fase nocturna de combate activo con temporizador de supervivencia de 2 minutos por oleada.
* **Despliegue Táctico por Carriles:** Sistema de invocación basado en recursos de comida, con límite activo en campo (hasta 6 aliados simultáneos), mecánicas de escudos, retroceso (*knockback*) y arquetipos diferenciados.
* **Shaders Personalizados en Tiempo Real:** Implementación de shaders en GLSL/Godot (`cambio_verde.gdshader`) para generar variantes cromáticas dinámicas de enemigos sin duplicar texturas en memoria.
* **Soporte Multiplataforma (PC y Android):** Interfaz adaptativa con soporte de escalado para pantallas móviles y exportación nativa para Windows (`.exe`) y Android (`.apk`).

---

## Stack Tecnológico

* **Motor de Juego:** Godot Engine 4.7 (GDScript)
* **Gráficos & Shaders:** GLSL / Godot Shading Language, Sprite Sheets 2D
* **Exportación & Build:** Windows Desktop & Android SDK (JDK 21)
* **Arte y Diseño UI:** Photopea / Aseprite

---

## Retos Técnicos y Soluciones Implementadas

* **Optimización de Memoria mediante Shaders:** Para evitar multiplicar los archivos de sprites por cada nivel o variante de enemigo, se programó un shader de sustitución de paleta por código hexadecimal, permitiendo instanciar hasta 9 variantes visuales reutilizando el mismo recurso base.
* **Transiciones entre Fases (Día ↔ Noche):** Se estructuró una máquina de estados limpia para gestionar el reinicio de oleadas, el cálculo de recompensas, la limpieza de entidades y el ordenamiento en eje Z (*Z-index*) sin caídas de fotogramas en dispositivos móviles.

---
