# genmake: crear un ejercicio

`genmake` prepara la carpeta de un ejercicio: el `Makefile`, el programa principal y, si quieres, un archivo de funciones con su `.h`. Te va haciendo preguntas una a una y, antes de escribir nada, te enseña un resumen para que confirmes.

## Cómo se usa

Lo más cómodo es `nuevo`, que crea la carpeta y lanza `genmake` dentro (después entra con `cd cuadrado`):

```bash
nuevo cuadrado
cd cuadrado
```

Si prefieres hacerlo a mano, crea la carpeta, entra en ella y ejecuta `genmake`:

```bash
mkdir cuadrado
cd cuadrado
genmake
```

También puedes darle el nombre directamente y se salta esa pregunta:

```bash
genmake cuadrado
```

![genmake preguntando paso a paso](img/02-genmake.png)

Los valores entre corchetes son los que se usan si pulsas **Enter** sin escribir nada. En las preguntas de sí o no, la letra en mayúscula es la respuesta por defecto (`[s/N]` es "no", `[S/n]` es "sí").

## Las preguntas, una a una

| Pregunta | Qué significa |
| --- | --- |
| **Nombre del ejercicio** | Es también el nombre del ejecutable. Propone el de la carpeta en la que estás. |
| **Nombre del archivo del programa principal** | El archivo que contiene el `main()`. Propone `<nombre>_main`. |
| **¿Crear un archivo de funciones?** | Si dices que sí, crea `<nombre>.cc` y `<nombre>.h` para tus funciones, y pregunta cómo llamarlos. |
| **¿Añadir las funciones por defecto?** | Añade `PrintProgramPurpose` y `CheckCorrectParameters` al archivo de funciones. Solo aparece si creas ese archivo. |
| **Condición para el número de argumentos** | Un número (`3`) exige exactamente esa cantidad. También puedes usar comparaciones como `>= 2`, `> 2` o combinar límites con `>= 2; < 5`. No cuentes el nombre del programa. |
| **Nombre del argumento N** | Cómo se llama cada argumento. Sale en el mensaje de uso: `Modo de uso: ./cuadrado <numero>`. |
| **¿Qué hace el programa?** | Frase corta que imprime `PrintProgramPurpose`. Si la dejas vacía, queda un texto para que lo cambies tú. |
| **¿Crear estos archivos?** | Resumen final. Hasta que respondas `S` no se escribe nada. |

### Las funciones por defecto

Son dos funciones que sirven de plantilla para programas que reciben argumentos:

- `PrintProgramPurpose()` imprime una frase sobre lo que hace el programa.
- `CheckCorrectParameters(argc, argv, kCorrectNumber)` valida la condición que indicaste. Por ejemplo, `>= 2; < 5` acepta de 2 a 4 argumentos. Si no se cumple, muestra la condición y el modo de uso y termina el programa con error.

Las funciones predeterminadas incluyen comentarios Doxygen en el `.h` y en sus definiciones del `.cc`. Los includes del sistema aparecen antes que el include local `.h`:

```cpp
#include <cstdlib>
#include <iostream>

#include "cuadrado.h"
```

Por ejemplo, `CheckCorrectParameters` documenta sus parámetros así:

```cpp
/**
 * @brief CheckCorrectParameters
 * @param argc Número de argumentos recibidos, incluido el nombre del programa.
 * @param argv Vector con los argumentos recibidos.
 * @param kCorrectNumber Condición que deben cumplir los argumentos, sin contar el nombre del programa.
 */
```

El `main` generado ya las llama al principio:

La cabecera sale de tu perfil, y el `main` ya llama a las funciones por defecto:

![Archivos generados](img/03-archivos.png)

## Qué archivos crea

Para un ejercicio llamado `cuadrado`, con funciones y funciones por defecto:

![Archivos que crea genmake y cómo se relacionan](img/archivos.svg)

| Archivo | Contenido |
| --- | --- |
| `Makefile` | Compila todos los `.cc` de la carpeta y genera el ejecutable. |
| `cuadrado_main.cc` | El programa principal, con la cabecera y el `main()`. |
| `cuadrado.h` | Los prototipos de las funciones. Es el único `.h`. |
| `cuadrado.cc` | Las funciones por defecto y, debajo, las que escribas tú. |

Cuando añadas una función tuya en `cuadrado.cc`, pon su prototipo en `cuadrado.h` y ya podrás usarla desde `cuadrado_main.cc`.

## Sincronizar declaraciones con `synch`

`synch` actualiza la sección que gestiona dentro del `.h` usando las definiciones reconocibles del `.cc`. Se ejecuta manualmente:

```bash
synch cuadrado.cc
```

Si en la carpeta solo hay un `.cc` que no termine en `_main`, basta con `synch`. El comando conserva el resto del `.h` y copia literalmente los bloques Doxygen que encuentre junto a las declaraciones en el `.cc`; si no hay comentarios, no inventa ninguno. También crea el `.h` con cabecera del perfil si todavía no existe. Al ser un analizador inicial para código habitual de prácticas, puede no reconocer declaradores complejos; en esos casos muestra avisos. Revisa el resultado antes de compilar.

La sección actualizada queda delimitada por `#pragma region SYNCH GENERATED DECLARATIONS` y `#pragma endregion SYNCH GENERATED DECLARATIONS`. Puedes mantener código y comentarios propios fuera de ella.

Para excluir una definición concreta, escribe `// SYNCH: ignore` en la línea anterior a su declaración. El marcador se aplica a la siguiente línea de código.

Para generar las definiciones del `.cc` desde las declaraciones del `.h`, usa `syncc`:

```bash
syncc cuadrado.h
```

Si solo hay un `.h` en la carpeta, puedes omitir el nombre. El comando conserva los cuerpos de las implementaciones que ya has completado y añade las que falten, también para métodos públicos de clases, constructores y destructores. Si cambia una firma, actualiza esa misma definición (incluidos los métodos) en lugar de crear otra; las definiciones quedan en el orden del `.h`. Si eliminas una declaración, elimina también su definición. Las plantillas cuyo cuerpo siga teniendo `// TODO` se actualizan por completo cuando cambia el encabezado. Si el `.cc` no existe, lo crea e incluye el encabezado correspondiente. Copia el Doxygen existente o genera comentarios con `TODO` para completar; no añade `@brief`.

## Si un archivo ya existe

`genmake` **nunca toca los `.cc` ni los `.h` que ya existen**: te lo dice y los deja como están. El `Makefile` sí se reescribe, sin preguntar, para que siempre apunte a los nombres correctos. En el resumen verás marcado qué se va a crear y qué ya existía.

## Modo rápido: `-y`

```bash
genmake cuadrado -y
```

Acepta todos los valores por defecto sin preguntar nada: crea el `Makefile` y `cuadrado_main.cc`, sin archivo de funciones. Sin nombre (`genmake -y`) usa el de la carpeta actual.

## El Makefile

Tiene dos variables al principio:

```make
PROGRAMA := cuadrado        # nombre del ejecutable
MAIN     := cuadrado_main   # archivo (sin .cc) con el main()
```

Compila **todos** los `.cc` de la carpeta, así que solo debe haber un `main()` por carpeta. Usa un ejercicio por carpeta.

`make clean` borra los `.o`, el ejecutable y los archivos temporales de Vim (`.*.swp`).

## Tu plantilla de Vim (opcional)

Si tienes un archivo `~/.vim/skeleton.cc`, `genmake` lo usa como base del programa principal. Sustituye dos palabras:

- `FILENAME` por el nombre del archivo.
- `DATE` por la fecha de hoy (por ejemplo `Nov 14 2026`).

Para que se puedan añadir las funciones por defecto, tu plantilla debe contener la línea `int main() {` tal cual. Si no tienes plantilla, `genmake` usa una por defecto.

## Tus datos en la cabecera

La cabecera de cada archivo y del `Makefile` sale de tu perfil (`ib-config`): universidad, centro, titulación, asignatura con el curso, y tu nombre y correo en `@author`. Los campos que dejaste vacíos no aparecen. Así funciona con cualquier universidad:

```cpp
/**
 * Universidad de Ejemplo
 * Escuela de Ingeniería
 * Grado en Informática
 * Programación 2026-2027
 *
 * @file cuadrado_main.cc
 * @author Ana Pérez ana@ejemplo.edu
 * @date Nov 14 2026
 ...
```

Para cambiar esos datos mira [ib-config e ib-update](perfil.md). Los mensajes de `genmake` y el texto de las funciones por defecto salen en español o inglés según el idioma de tu perfil.
