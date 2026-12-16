# Cambios / Changelog

## 1.4.17
- `syncc` omite los valores por defecto de los parámetros en definiciones generadas en el `.cc`.

## 1.4.16
- `syncc` guarda hasta cinco copias previas del `.cc`; `unsyncc` permite restaurarlas.
- `ib-update --force` reinstala aunque `VERSION` no se pueda consultar o ya indique la versión actual.
- `syncc` elimina el `TODO` redundante debajo de `@brief TODO`.

## 1.4.15
- `syncc` añade `@brief` a los comentarios Doxygen y conserva comentarios y cuerpos existentes.
- `syncc` mantiene las definiciones en el orden del `.h` y ya no las borra al retirar declaraciones.

## 1.4.14
- `syncc` reconoce los constructores con listas de inicialización y evita duplicarlos.

## 1.4.13
- `ib-update` consulta la versión instalada y solo descarga el instalador cuando hay una versión más nueva.
- Si no puede consultar la versión remota, informa del error y no intenta una actualización a ciegas.

## 1.4.12
- `syncc` actualiza firmas de funciones y métodos sin duplicarlos, conserva el orden del `.h` y elimina definiciones cuando se borra su declaración.
- `syncc` no deja marcas ni comentarios propios en los archivos generados.

## 1.4.11
- `ib-update` e instalador evitan versiones antiguas de GitHub Raw usando URLs de descarga únicas para saltarse cachés intermedias.

## 1.4.10
- `syncc` actualiza las plantillas pendientes cuando cambian los parámetros y evita crear una segunda definición para la misma función.

## 1.4.9
- `syncc` reconoce firmas con argumentos en varias líneas y evita generar plantillas duplicadas sobre implementaciones existentes, incluidas las creadas por `genmake`.

## 1.4.8
- `syncc` mantiene las definiciones en el orden del `.h`, incluso al reordenarlas después, conserva las implementaciones manuales y deja la cabecera del archivo al principio del `.cc`.

## 1.4.7
- Nuevo comando `syncc`: genera definiciones desde el `.h`, crea plantillas Doxygen con `TODO` y actualiza los cuerpos aún pendientes.

## 1.4.6
- `synch` elimina los espacios antes de los puntos y coma de las declaraciones generadas.

## 1.4.5
- `synch` deja una línea en blanco al inicio de las declaraciones generadas y mantiene los puntos y coma pegados a cada declaración.

## 1.4.4
- `synch` conserva el orden de las declaraciones según aparecen en el `.cc` y mantiene la sangría de los miembros de clase.

## 1.4.3
- `synch` conserva el orden de las clases del `.cc` al generarlas en el `.h`.

## 1.4.2
- `synch` conserva el comentario de cabecera, omite el `@file` del `.cc` y mejora la separación e indentación de las secciones de clase.

## 1.4.1
- `synch` deja las declaraciones directamente dentro de la guarda del encabezado, sin `#pragma region`.

## 1.4.0
- Nuevo comando `synch`: actualiza declaraciones del `.h` desde el `.cc` y copia literalmente los comentarios Doxygen existentes.
- `synch` conserva el contenido del `.h`, avisa sobre construcciones que no reconoce y ofrece exclusión con `// SYNCH: ignore`.
- Instalador, autocompletado, documentación y ejemplos actualizados.

## 1.3.4
- `genmake` genera comentarios Doxygen para las funciones por defecto y coloca los includes locales `.h` después de los includes del sistema.
- Pruebas y documentación actualizadas para reflejar el código generado.

## 1.3.3
- Se conserva el nombre `kCorrectNumber` en el código generado para mantener la compatibilidad con los proyectos y pruebas existentes.

## 1.3.2
- `genmake` acepta condiciones sobre el número de argumentos (`3`, `>= 2`, `> 2; < 5`, etc.).

## 1.3.1
- `genmake` permite argumentos adicionales y solo rechaza si faltan los mínimos indicados.

## 1.3.0
- Web nueva: https://tools.broslunas.com (fuente en `site/`).
- `run` y `estilo` también hablan inglés.
- `ib-config --ver` alinea bien los campos con tildes.

## 1.2.0
- Nuevo comando `nuevo <nombre>`: crea la carpeta del ejercicio y lanza `genmake` dentro.
- Autocompletado con Tab para todos los comandos.
- Colores en `run` y `estilo` (se desactivan con `NO_COLOR=1`; `estilo --sin-color`).
- Pruebas automáticas (`tests/run-tests.sh`) y GitHub Actions.
- Plantillas de issues, página web (`docs/index.html`) y releases por etiqueta.

## 1.1.0
- Perfil completo (universidad, centro, titulación, asignatura, curso, idioma) en el instalador.
- Cabecera de los archivos construida con tu perfil; sirve para cualquier universidad.
- Nuevos comandos `ib-config` e `ib-update`.
- Mensajes y documentación en español e inglés.

## 1.0.0
- Primera versión: `genmake`, `run` y `estilo`.
