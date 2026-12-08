#!/usr/bin/env bash
# Caso de prueba de syncc. Uso: tests/syncc/run.sh [ruta/a/syncc]
set -euo pipefail

syncc="${1:-$(cd "$(dirname "${BASH_SOURCE[0]}")/../../bin" && pwd)/syncc}"
unsyncc="$(dirname "$syncc")/unsyncc"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
cd "$tmp"

cat > calculos.h <<'H'
/**
 * Universidad de Ejemplo
 * @file calculos.h
 * @author Ada Ejemplo <ada@example.edu>
 */
#ifndef CALCULOS_H
#define CALCULOS_H

/**
 * Función de suma documentada sin la etiqueta breve.
 * @param primero primer valor escrito en el encabezado
 */
int Sumar(const int primero, const int segundo);

/**
 * @brief TODO
 * TODO
 */
void Reset();

class Contador {
 public:
  explicit Contador(const int inicial);
  void Incrementar();
  int Valor() const;
  Contador operator+(const Contador& otro) const;

 private:
  int Interno() const;
  int valor_;
  int respaldo_;
};

#endif
H

"$syncc" calculos.h >/dev/null
test -f calculos.cc
grep -q '#include "calculos.h"' calculos.cc
head -n 3 calculos.cc | grep -q 'Universidad de Ejemplo'
head -n 4 calculos.cc | grep -q '@file calculos.cc'
head -n 5 calculos.cc | grep -q '@brief TODO'
grep -q 'int Sumar(const int primero, const int segundo)' calculos.cc
grep -q 'void Reset()' calculos.cc
grep -q '@param segundo, TODO' calculos.cc
grep -q '@return TODO' calculos.cc
grep -q '@brief TODO' calculos.cc
grep -q 'Función de suma documentada sin la etiqueta breve.' calculos.cc
grep -q '@param primero primer valor escrito en el encabezado' calculos.cc
grep -q 'Contador::Contador(const int inicial)' calculos.cc
grep -q 'void Contador::Incrementar()' calculos.cc
grep -q 'int Contador::Valor() const' calculos.cc
grep -q 'Contador::operator+(const Contador& otro) const' calculos.cc
grep -q '  // TODO' calculos.cc
python3 - <<'PY'
from pathlib import Path
import re
comments = re.findall(r"/\*\*[\s\S]*?\*/", Path("calculos.cc").read_text())
assert comments and all("@brief" in comment for comment in comments)
assert not re.search(r"@brief TODO\s*\n\s*\*\s+TODO(?:\s*\n)", Path("calculos.cc").read_text())
PY
! grep -q 'return {};' calculos.cc
! grep -q 'SYNCC: managed' calculos.cc

# Una implementación de constructor con inicializadores entre llaves debe
# reconocerse como existente y conservarse, sin generar otro constructor.
python3 - <<'PY'
from pathlib import Path
path = Path("calculos.cc")
source = path.read_text().replace(
    "Contador::Contador(const int inicial) {\n  // TODO\n}",
    "Contador::Contador(const int inicial) : valor_{inicial}, respaldo_{inicial} {}",
)
source = source.replace(
    "int Sumar(const int primero, const int segundo)",
    "/// Documentación de línea escrita por una persona.\n/// Segunda línea conservada.\nint Sumar(const int primero, const int segundo)",
)
source += '\n[[maybe_unused]] const char* kDoxygenText = "/** esto es texto, no un comentario */";\n'
path.write_text(source)
PY
"$syncc" calculos.h >/dev/null
test "$(grep -c 'Contador::Contador(const int inicial)' calculos.cc)" -eq 1
grep -q 'Contador::Contador(const int inicial) : valor_{inicial}, respaldo_{inicial} {}' calculos.cc
grep -q '/// @brief TODO Documentación de línea escrita por una persona.' calculos.cc
grep -q '/// Segunda línea conservada.' calculos.cc
grep -Fq '[[maybe_unused]] const char* kDoxygenText = "/** esto es texto, no un comentario */";' calculos.cc

# Los métodos privados no se generan, pero sus implementaciones existentes se
# conservan porque siguen estando declarados en el encabezado.
cat >> calculos.cc <<'CC'

int Contador::Interno() const {
  return valor_;
}
CC

# Si se cambia el nombre de un parámetro, el comentario previo se conserva.
python3 - <<'PY'
from pathlib import Path
path = Path("calculos.cc")
source = path.read_text()
source = source.replace(
    " * @brief TODO\n * Función de suma documentada sin la etiqueta breve.\n * @param primero primer valor escrito en el encabezado\n * @param segundo, TODO\n * @return TODO\n */",
    " * @brief Descripción escrita por una persona.\n * @param primero explicación propia del primer parámetro\n * @param segundo explicación propia del segundo parámetro\n * @return resultado explicado por una persona\n */",
)
path.write_text(source)
PY
sed -i 's/segundo/segundo_nuevo/g' calculos.h
"$syncc" calculos.h >/dev/null
grep -q '@brief Descripción escrita por una persona.' calculos.cc
grep -q '@param segundo explicación propia del segundo parámetro' calculos.cc

# Si cambia el tipo de un parámetro, actualiza la plantilla existente en vez
# de añadir otra definición con la firma nueva.
sed -i 's/const int segundo_nuevo/const long segundo_nuevo/g' calculos.h
"$syncc" calculos.h >/dev/null
test "$(grep -c 'Sumar(const int primero' calculos.cc)" -eq 1
grep -q 'Sumar(const int primero, const long segundo_nuevo)' calculos.cc
! grep -q 'Sumar(const int primero, const int segundo_nuevo)' calculos.cc

# Una implementación del usuario debe conservarse y no volver a generarse.
python3 - <<'PY'
from pathlib import Path
path = Path("calculos.cc")
source = path.read_text()
source = source.replace("int Sumar(const int primero, const long segundo_nuevo) {\n  // TODO\n}",
                        "int Sumar(const int primero, const long segundo_nuevo) {\n  return primero + segundo_nuevo;\n}")
source = source.replace("int Sumar(const int primero, const long segundo_nuevo) {",
                        "int Sumar(const int primero,\n             const long segundo_nuevo) {")
path.write_text(source)
PY
"$syncc" calculos.h >/dev/null
grep -q 'return primero + segundo_nuevo;' calculos.cc
test "$(grep -c 'Contador::Incrementar()' calculos.cc)" -eq 1
test "$(grep -c 'Sumar(const int primero' calculos.cc)" -eq 1
! grep -A2 'Sumar(const int primero' calculos.cc | grep -q '// TODO'

# Las definiciones siguen el orden del header al reordenar las declaraciones.
python3 - <<'PY'
from pathlib import Path
source_path = Path("calculos.cc")
source = source_path.read_text().replace(
    " * @brief TODO\n * @return TODO\n */\nint Contador::Valor()",
    " * @brief Descripción manual de Valor.\n * @return TODO\n */\nint Contador::Valor()",
)
source_path.write_text(source)
path = Path("calculos.h")
header = path.read_text()
header = header.replace("  void Incrementar();\n  int Valor() const;",
                        "  int Valor() const;\n  void Incrementar();")
path.write_text(header)
PY
"$syncc" calculos.h >/dev/null
python3 - <<'PY'
from pathlib import Path
source = Path("calculos.cc").read_text()
assert source.index("Contador::Valor() const") < source.index("Contador::Incrementar()")
assert source.index("Descripción manual de Valor.") < source.index("Contador::Valor() const")
assert "return primero + segundo_nuevo;" in source
PY

# Un método implementado por el usuario también cambia de firma in situ.
python3 - <<'PY'
from pathlib import Path
path = Path("calculos.cc")
source = path.read_text()
source = source.replace("int Contador::Valor() const {\n  // TODO\n}",
                        "int Contador::Valor() const {\n  return 7;\n}")
path.write_text(source)
path = Path("calculos.h")
header = path.read_text().replace("  int Valor() const;", "  long Valor() const;")
path.write_text(header)
PY
"$syncc" calculos.h >/dev/null
grep -q 'long Contador::Valor() const' calculos.cc
grep -q 'return 7;' calculos.cc
! grep -q 'int Contador::Valor() const' calculos.cc
test "$(grep -c 'Contador::Valor() const' calculos.cc)" -eq 1
g++ -std=c++17 -Wall -Wextra -Wno-return-type -Wno-unused-parameter -c calculos.cc -o calculos.o

# Al retirar declaraciones, se conserva todo el código existente del .cc.
python3 - <<'PY'
from pathlib import Path
path = Path("calculos.h")
header = path.read_text()
header = header.replace("int Sumar(const int primero, const long segundo_nuevo);\n\n", "")
header = header.replace("  void Incrementar();\n", "")
path.write_text(header)
PY
"$syncc" calculos.h >/dev/null
grep -q 'Sumar(const int primero' calculos.cc
grep -q 'Contador::Incrementar()' calculos.cc
grep -q 'int Contador::Interno() const' calculos.cc

# Una ejecución sin cambios no modifica el resultado.
cp calculos.cc calculos.cc.expected
"$syncc" calculos.h >/dev/null
cmp -s calculos.cc.expected calculos.cc

# syncc crea snapshots antes de modificar el .cc, conserva cinco y unsyncc
# permite recuperar snapshots sucesivos.
cat > version.h <<'H'
long Version(int value);
H
cat > version.cc <<'CC'
int Version(int value) {
  return value;
}
CC
cp version.cc version.before
"$syncc" version.h >/dev/null
test "$(find .syncc-backups/version.cc -maxdepth 1 -type f -name '*.cc' | wc -l)" -eq 1
"$unsyncc" version.cc >/dev/null
cmp -s version.before version.cc
for type in long int long int long int; do
  printf '%s Version(int value);\n' "$type" > version.h
  "$syncc" version.h >/dev/null
done
test "$(find .syncc-backups/version.cc -maxdepth 1 -type f -name '*.cc' | wc -l)" -eq 5
"$unsyncc" version.cc >/dev/null
grep -q '^long Version(int value)' version.cc
"$unsyncc" version.cc >/dev/null
grep -q '^int Version(int value)' version.cc

# Si no se puede guardar una copia, syncc aborta sin tocar el .cc.
cat > bloqueado.h <<'H'
long Bloqueado();
H
cat > bloqueado.cc <<'CC'
int Bloqueado() {
  return 3;
}
CC
cp bloqueado.cc bloqueado.expected
mkdir -p .syncc-backups
printf 'colisión de ruta\n' > .syncc-backups/bloqueado.cc
if "$syncc" bloqueado.h >/dev/null 2>&1; then
  echo "syncc debía abortar sin crear la copia" >&2
  exit 1
fi
cmp -s bloqueado.expected bloqueado.cc

echo "syncc: caso correcto"
