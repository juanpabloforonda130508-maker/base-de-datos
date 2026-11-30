# Actividad 3 – Base de datos `geografia`

- **Nombre:** [VALERY NIKOLLE TORRES CORTES]
- **Grupo:** 08
- **Integrantes del grupo:**
  - Foronda Sanchez Juan Pablo
  - Mena Clarete Ana Sofia
  - Torres Cortes Valery Nikolle

## Contenido de la entrega

| Elemento | Descripción |
|---|---|
| [actividad-3.sql](actividad-3.sql) | Solución completa en el orden de la guía: consultas, preparación común (C1 a C9) y operaciones de mantenimiento. Cada bloque está identificado con un comentario (`-- Pregunta N`, `-- Paso común CN`). |
| [evidencias/](evidencias/) | Capturas de cada paso común y de cada pregunta, con las comprobaciones de antes y después en los cambios. |

## Cómo reproducirlo

1. Abrir el cliente de línea de comandos con codificación UTF-8:
   `mysql -u root -p --default-character-set=utf8mb4` (o `mariadb ...`).
2. Importar el script de práctica: `SOURCE data_geografia.sql;` (crea la base `geografia`).
3. Ejecutar los bloques de `actividad-3.sql` en orden.

Motor usado: MariaDB, con el cliente de línea de comandos.

## Evidencias

Las capturas están en orden de trabajo de la guía.

| Paso / Pregunta | Qué muestra | Captura |
|---|---|---|
| Pregunta 1 | Tipos de división administrativa sin repetir | [pregunta-01.png](evidencias/pregunta-01.png) |
| Pregunta 2 | Ciudades de Colombia que empiezan por «B» | [pregunta-02.png](evidencias/pregunta-02.png) |
| Paso común C1 | Población estimada: estructura antes y después | [paso-C1-antes.png](evidencias/paso-C1-antes.png), [paso-C1-despues.png](evidencias/paso-C1-despues.png) |
| Pregunta 3 | Divisiones de América con ciudades que empiezan por «San» | [pregunta-03.png](evidencias/pregunta-03.png) |
| Pregunta 4 | Ciudades por división de Colombia (incluye ceros) | [pregunta-04.png](evidencias/pregunta-04.png) |
| Paso común C2 | Superficie en km²: antes y después | [paso-C2-antes.png](evidencias/paso-C2-antes.png), [paso-C2-despues.png](evidencias/paso-C2-despues.png) |
| Paso común C3 | Indicador activo/inactivo: antes y después | [paso-C3-antes.png](evidencias/paso-C3-antes.png), [paso-C3-despues.png](evidencias/paso-C3-despues.png) |
| Paso común C4 | Año de referencia: antes y después | [paso-C4-antes.png](evidencias/paso-C4-antes.png), [paso-C4-despues.png](evidencias/paso-C4-despues.png) |
| Paso común C5 | Nombre de ciudad a 200 caracteres: antes y después | [paso-C5-antes.png](evidencias/paso-C5-antes.png), [paso-C5-despues.png](evidencias/paso-C5-despues.png) |
| Paso común C6 | Columna temporal creada y luego eliminada | [paso-C6-creada.png](evidencias/paso-C6-creada.png), [paso-C6-eliminada.png](evidencias/paso-C6-eliminada.png) |
| Paso común C7 | Diez ciudades actualizadas: antes y después | [paso-C7-antes.png](evidencias/paso-C7-antes.png), [paso-C7-despues.png](evidencias/paso-C7-despues.png) |
| Paso común C8 | Zona de Pruebas: antes y después | [paso-C8-antes.png](evidencias/paso-C8-antes.png), [paso-C8-despues.png](evidencias/paso-C8-despues.png) |
| Paso común C9 | Puerto Laboratorio y Villa Ensayo: antes y después | [paso-C9-antes.png](evidencias/paso-C9-antes.png), [paso-C9-despues.png](evidencias/paso-C9-despues.png) |
| Pregunta 5 | Densidad conjunta por departamento | [pregunta-05.png](evidencias/pregunta-05.png) |
| Pregunta 6 | Ciudades sobre el promedio de su departamento | [pregunta-06.png](evidencias/pregunta-06.png) |
| Pregunta 7 | Aumento del 5 % en el Valle del Cauca: antes y después | [pregunta-07-antes.png](evidencias/pregunta-07-antes.png), [pregunta-07-despues.png](evidencias/pregunta-07-despues.png) |
| Pregunta 8 | Registros afectados, borrado y restauración en la copia | [pregunta-08-afectados.png](evidencias/pregunta-08-afectados.png), [pregunta-08-borrado.png](evidencias/pregunta-08-borrado.png), [pregunta-08-restaurado.png](evidencias/pregunta-08-restaurado.png) |

## Notas

- Criterio de «San» en las preguntas 3 y 8: se usó `LIKE 'San%'`, que toma todo nombre que empiece por esas tres letras (por ejemplo, también «Santa Marta»).
- La pregunta 7 se ejecutó una sola vez; repetirla aplicaría el 5 % otra vez.
- La copia de la pregunta 8 (`geografia_copia`) es desechable y se restauró a su estado anterior.
