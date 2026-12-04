# SigmaDebuggerExtension

Extensión del debugger de Pharo que agrega un panel de ayuda con IA y un botón
**Fix** para analizar excepciones y proponer correcciones.

## Dependencias

- Pharo 13 o 14
- [ChatPharo](https://github.com/pharo-llm/chatpharo) (`AIChatPharo`)

El baseline carga ChatPharo automáticamente desde
`github://pharo-llm/chatpharo:main/src`.

## Instalación

Ejecutar en un Playground de la imagen:

```smalltalk
Metacello new
  baseline: 'SigmaDebuggerExtension';
  repository: 'github://PalumboN/SigmaDebuggerExtension:main/src';
  load.
```

### Desde un checkout local

Si estás trabajando con el repositorio clonado en disco, usar la ruta absoluta
del directorio `src`:

```smalltalk
Metacello new
  baseline: 'SigmaDebuggerExtension';
  repository: 'tonel:///Users/palumbon/Documents/Pharo/images/prueba-mcp/pharo-local/iceberg/SigmaDebuggerExtension/src';
  load.
```

## Verificación

```smalltalk
(Smalltalk at: #SigmaDebuggerAIFixPresenter) name.
```

Debería responder `#SigmaDebuggerAIFixPresenter`.

## Estructura

- `src/SigmaDebuggerExtension` — código de la extensión.
- `src/BaselineOfSigmaDebuggerExtension` — baseline Metacello y dependencias.
