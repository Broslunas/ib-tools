#!/usr/bin/env bash
# Pruebas de ib-tools. Uso: tests/run-tests.sh   (desde cualquier carpeta)
set -uo pipefail

raiz="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
export HOME; HOME="$(mktemp -d)"
export PATH="$raiz/bin:$PATH" NO_COLOR=1 LANG=es_ES.UTF-8
unset XDG_CONFIG_HOME XDG_DATA_HOME
mkdir -p "$HOME/.config/ib-tools"
cat > "$HOME/.config/ib-tools/config" <<'CFG'
IB_LANG=es
IB_NOMBRE='Ana Pérez'
IB_EMAIL=ana@ejemplo.edu
IB_UNIVERSIDAD='Universidad de Ejemplo'
IB_ASIGNATURA=Programación
IB_CURSO=2026-2027
CFG

fallos=0
ok()  { echo "  ok   $1"; }
mal() { echo "  FALLA $1"; fallos=$((fallos + 1)); }
prueba() { # prueba "descripción" comando...
  local d="$1"; shift
  if "$@" >/dev/null 2>&1; then ok "$d"; else mal "$d"; fi
}

echo "Sintaxis"
for f in "$raiz"/bin/* "$raiz/install.sh" "$raiz/completion/ib-tools.bash"; do
  if head -n1 "$f" | grep -q 'python3'; then
    prueba "sintaxis Python $(basename "$f")" python3 -c 'import pathlib, sys; compile(pathlib.Path(sys.argv[1]).read_text(), sys.argv[1], "exec")' "$f"
  else
    prueba "bash -n $(basename "$f")" bash -n "$f"
  fi
done

echo "synch"
t="$(mktemp -d)"; cd "$t"
cat > demo.cc <<'CC'
/**
 * @file demo.cc
 * @brief Comentario del archivo fuente.
 */

/** @brief Clase de demostración. */
class Example {
 public:
  void Run();

 private:
  int value_;
};

class Zulu {
 public:
  int z_;
};

class Alpha {
 public:
  int a_;
};

/** @brief Función pública de ejemplo. */
int Demo() { return 1; }
CC
cat > demo.h <<'H'
/**
 * @file demo.h
 * @author Comentario que debe conservarse
 * @brief Cabecera propia.
 */

#ifndef DEMO_H
#define DEMO_H

#endif  // DEMO_H
H
sed -n '1,/^#ifndef DEMO_H$/p' demo.h > header-comment.expected
prueba "actualiza declaraciones" synch demo.cc
sed -n '1,/^#ifndef DEMO_H$/p' demo.h > header-comment.actual
cmp -s header-comment.expected header-comment.actual && ok "conserva comentario del encabezado" || mal "conserva comentario del encabezado"
grep -q 'Función pública de ejemplo' demo.h && ok "conserva Doxygen de la función" || mal "conserva Doxygen de la función"
! grep -q '@file demo.cc\|#pragma region' demo.h && ok "omite comentario fuente y regiones" || mal "omite comentario fuente y regiones"
python3 - <<'PY' && ok "separa e indenta secciones de clase" || mal "separa e indenta secciones de clase"
from pathlib import Path
header = Path("demo.h").read_text()
assert "  public:\n    void Run();\n\n  private:\n    int value_;" in header
PY
python3 - <<'PY' && ok "mantiene el orden de clases del .cc" || mal "mantiene el orden de clases del .cc"
from pathlib import Path
header = Path("demo.h").read_text()
positions = [header.index(f"class {name} ") for name in ("Example", "Zulu", "Alpha")]
assert positions == sorted(positions)
PY

echo "syncc"
prueba "genera y actualiza las plantillas pendientes" "$raiz/tests/syncc/run.sh" "$raiz/bin/syncc"

echo "ib-update"
prueba "--force reinstala sin VERSION remota" "$raiz/tests/ib-update/run.sh" "$raiz/bin/ib-update"

echo "instalador"
prueba "instala los comandos" "$raiz/install.sh" --actualizar
[[ -x "$HOME/.local/bin/unsyncc" ]] && ok "instala unsyncc" || mal "instala unsyncc"

echo "genmake -y"
t="$(mktemp -d)"; cd "$t"
prueba "crea archivos" genmake cuadrado -y
[[ -f Makefile && -f cuadrado_main.cc ]] && ok "Makefile y main" || mal "Makefile y main"
grep -q 'Universidad de Ejemplo' cuadrado_main.cc && ok "cabecera con perfil" || mal "cabecera con perfil"
grep -q '@author Ana Pérez ana@ejemplo.edu' cuadrado_main.cc && ok "@author" || mal "@author"
prueba "compila" make
prueba "nombre no válido falla" bash -c '! genmake "a b" -y'

echo "genmake interactivo con funciones"
t="$(mktemp -d)"; cd "$t"
printf 'ej\n\ns\n\ns\n2\na\nb\nhace algo\n\n' | genmake >/dev/null 2>&1
[[ -f ej.cc && -f ej.h && -f ej_main.cc ]] && ok "archivos de funciones" || mal "archivos de funciones"
grep -q 'kCorrectNumber = 2' ej_main.cc && ok "kCorrectNumber" || mal "kCorrectNumber"
grep -q '<a> <b>' ej.cc && ok "modo de uso" || mal "modo de uso"
grep -q '^#include <iostream>' ej.cc && grep -q '^#include "ej.h"' ej.cc && ok "include local después de los del sistema" || mal "include local después de los del sistema"
line_sistema=$(grep -n '^#include <' ej_main.cc | tail -n1 | cut -d: -f1)
line_local=$(grep -n '^#include "ej.h"' ej_main.cc | cut -d: -f1)
[[ -n "$line_sistema" && -n "$line_local" && $line_sistema -lt $line_local ]] && ok "include local al final en main" || mal "include local al final en main"
grep -q '^ \* @param argc Número de argumentos recibidos' ej.h && ok "Doxygen documenta argc" || mal "Doxygen documenta argc"
grep -q '^ \* @param argv Vector con los argumentos recibidos' ej.h && ok "Doxygen documenta argv" || mal "Doxygen documenta argv"
grep -q '^ \* @param kCorrectNumber Condición que deben cumplir' ej.cc && ok "Doxygen documenta kCorrectNumber" || mal "Doxygen documenta kCorrectNumber"
grep -q '^ \* @brief PrintProgramPurpose' ej.cc && ok "Doxygen en definición por defecto" || mal "Doxygen en definición por defecto"
prueba "compila con funciones" make
echo "// mío" >> ej.cc
prueba "no toca archivos existentes" bash -c 'genmake ej -y >/dev/null; grep -q "// mío" ej.cc'

echo "nuevo"
t="$(mktemp -d)"; cd "$t"
prueba "nuevo crea carpeta" nuevo ejemplo -y
[[ -f ejemplo/Makefile ]] && ok "Makefile dentro" || mal "Makefile dentro"

echo "run y estilo"
cd ejemplo
sed -i 's/  return 0;/  std::cout << "hola\\n";\n  return 0;/' ejemplo_main.cc
salida="$(run 2>&1)"
[[ "$salida" == *"hola"* && "$salida" == *"código 0"* ]] && ok "run ejecuta" || mal "run ejecuta"
prueba "estilo --sin-color funciona" bash -c 'estilo --sin-color; [[ $? -le 1 ]]'

echo "ib-config"
prueba "--ver" ib-config --ver
prueba "--ruta" ib-config --ruta

echo
if [[ $fallos -eq 0 ]]; then echo "Todo correcto."; else echo "$fallos prueba(s) fallaron."; fi
exit $((fallos > 0))
