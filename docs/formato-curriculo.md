# Formato de los módulos de currículo

El currículo de cada país es un **dato, no código** (regla 6 de `CLAUDE.md`). Cada módulo es un archivo JSON en `app/assets/curriculum/`. La app lo importa a la base de datos local en el primer arranque y cada vez que sube su versión, sin internet.

**Para agregar un país basta con crear el archivo.** La app descubre sola todos los `.json` de esa carpeta, así que no hay que tocar código ni `pubspec.yaml`.

## Ejemplo

```json
{
  "id": "do",
  "country": "DO",
  "name": "República Dominicana (MINERD)",
  "language": "es",
  "version": 1,
  "nodes": [
    {
      "id": "do.pri",
      "type": "level",
      "code": "PRI",
      "name": "Nivel Primario",
      "children": [
        {
          "id": "do.pri.c1",
          "type": "cycle",
          "name": "Primer ciclo",
          "children": [
            {
              "id": "do.pri.1",
              "type": "grade",
              "name": "1.º de Primaria",
              "children": [
                { "id": "do.pri.1.mat", "type": "area", "code": "MAT", "name": "Matemática" }
              ]
            }
          ]
        }
      ]
    }
  ]
}
```

## Campos del módulo

| Campo | Obligatorio | Descripción |
|---|---|---|
| `id` | sí | Identificador corto del módulo (`do`, `generic`). Único entre todos los archivos. |
| `country` | no | Código ISO 3166-1 de dos letras (`DO`, `MX`). Vacío o ausente en el módulo genérico. |
| `name` | sí | Nombre que ve el maestro al elegir el currículo. |
| `language` | sí | Idioma de los nombres (`es`, `en`, `pt`). |
| `version` | sí | Entero ≥ 1. **Súbelo cada vez que cambies el archivo**; si no, la app no reimporta. |
| `nodes` | no | Árbol de nodos (ver abajo). |

Cualquier otro campo, por ejemplo `_todo` para notas pendientes, se ignora.

## Campos de cada nodo

| Campo | Obligatorio | Descripción |
|---|---|---|
| `id` | sí | Identificador **estable** y único en todos los módulos. Empieza con el id del módulo y un punto (`do.pri.4.mat`). |
| `type` | sí | `level` (nivel), `cycle` (ciclo), `grade` (grado), `area` (área), `competency` (competencia) o `indicator` (indicador de logro). |
| `name` | sí | Nombre visible. |
| `code` | no | Código oficial o abreviatura. |
| `children` | no | Nodos hijos. |

El orden de los nodos dentro de `children` es el orden en que se muestran.

### Reglas del árbol
- El tipo de un hijo debe ir **después** del tipo del padre, en el orden de la tabla. Se pueden saltar niveles: por ejemplo, el módulo genérico pone los grados en la raíz, sin nivel ni ciclo.
- Los `id` no se repiten.
- Si el archivo no cumple estas reglas, los tests fallan con un mensaje que nombra el nodo con el problema (`test/features/curriculum/`).

## Cambiar un módulo ya publicado

Las preguntas del maestro quedan etiquetadas con el `id` de los nodos. Por eso:

1. **Nunca cambies el `id` de un nodo existente.** Para corregir un nombre, cambia solo `name`.
2. **Para quitar un nodo, bórralo del archivo.** La app no lo elimina: lo marca como *retirado*. Deja de aparecer al etiquetar preguntas nuevas, pero las preguntas que ya lo tenían conservan su etiqueta.
3. **Sube `version`.** Al abrir la app, el módulo se reimporta. Si el archivo trae una versión igual o menor a la importada, no se hace nada.

## Módulos incluidos

| Archivo | Estado |
|---|---|
| `generic.json` | Grados 1 a 12 y materias universales, para países sin módulo propio. |
| `do.json` | República Dominicana: Primario y Secundario, cada uno con dos ciclos de tres grados, y las áreas por grado. **Borrador**: falta validar con los documentos del MINERD y con maestros. Las competencias y los indicadores están vacíos a propósito. Los pendientes están en el campo `_todo` del archivo. |
