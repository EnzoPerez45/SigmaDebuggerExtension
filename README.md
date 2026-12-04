# SigmaDebuggerExtension

![screenshot](screenshot_1.png)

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