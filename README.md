# SigmaDebuggerExtension

![screenshot](Screenshot_1.png)

Extensión del debugger de Pharo que agrega un panel de ayuda con IA y un botón
**Fix** para analizar excepciones y proponer correcciones.

## Dependencias

- Pharo 13 o 14
- [ChatPharo](https://github.com/pharo-llm/chatpharo) (`AIChatPharo`)

## Instalación

Ejecutar en un Playground de la imagen:

```smalltalk
Metacello new
  baseline: 'SigmaDebuggerExtension';
  repository: 'github://PalumboN/SigmaDebuggerExtension:main/src';
  load.
```

## ¿Cómo activarlo?

Para activar esta opción hay que
- Abrir el _Settings browser_
- Ir a _Tools -> Debugging_
- En _Debugger Extensions_ activar el `Sigma AI Fix`

## Arquitectura y flujo de trabajo

![Arquitectura del flujo de trabajo de SigmaDebuggerExtension](SigmaDebuggerExtensionESP.jpg)

El flujo combina el ciclo interactivo en el **Debugger de Pharo** con el **Sistema y Asistente de IA** en segundo plano, articulando dos niveles de trabajo:

### 1. Flujo colaborativo de alto nivel (Human-Centered Loop)
- **Ejecución y fallo:** el flujo comienza cuando el desarrollador ejecuta un test y este falla o lanza una excepción, abriéndose el debugger en el punto de fallo.
- **Diagnóstico automático:** el asistente recibe automáticamente el contexto del error, el stack completo y la información del test para devolver un diagnóstico inicial y análisis de causa raíz.
- **Investigación interactiva:** el desarrollador analiza la explicación, puede hacer preguntas y mantiene el control de la ejecución en vivo (*Step*, *Reset*, *Inspect*).
- **Plan de reparación:** al hacer clic en **Fix**, el LLM elabora un plan de acción que el desarrollador puede revisar, modificar, rechazar o aceptar antes de aplicarlo al sistema.
- **Validación guiada por pruebas (TDD):** una vez aceptado el plan, los cambios se aplican al sistema y se re-ejecuta el test; si falla, el ciclo vuelve al debugger hasta resolver el bug.

### 2. Procesamiento técnico subyacente (Engine Level)
- **Prompt inicial de diagnóstico (`Prompt 1`):** se empaquetan el contexto de fallo, la pila de llamadas completa (stack) y los datos del test.
- **Inspección mediante herramientas (Tool Calling):** el LLM utiliza herramientas del debugger para inspeccionar el código fuente de los métodos del stack y fundamentar su diagnóstico.
- **Prompt de arreglo (`Prompt 2`):** al pulsar **Fix**, se envía la solicitud de arreglo y el LLM vuelve a usar las herramientas del debugger para redactar un plan de reparación concreto que se presenta para su revisión.
