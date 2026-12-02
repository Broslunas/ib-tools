#!/usr/bin/env bash
# Caso de prueba de syncc. Uso: tests/syncc/run.sh [ruta/a/syncc]
set -euo pipefail

syncc="${1:-$(cd "$(dirname "${BASH_SOURCE[0]}")/../../bin" && pwd)/syncc}"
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

int Sumar(const int primero, const int segundo);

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
grep -q 'int Sumar(const int primero, const int segundo)' calculos.cc
grep -q '@param segundo, TODO' calculos.cc
grep -q '@return TODO' calculos.cc
grep -q 'Contador::Contador(const int inicial)' calculos.cc
grep -q 'void Contador::Incrementar()' calculos.cc
grep -q 'int Contador::Valor() const' calculos.cc
grep -q 'Contador::operator+(const Contador& otro) const' calculos.cc
grep -q '  // TODO' calculos.cc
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
path.write_text(source)
PY
"$syncc" calculos.h >/dev/null
test "$(grep -c 'Contador::Contador(const int inicial)' calculos.cc)" -eq 1
grep -q 'Contador::Contador(const int inicial) : valor_{inicial}, respaldo_{inicial} {}' calculos.cc

# Los métodos privados no se generan, pero sus implementaciones existentes se
# conservan porque siguen estando declarados en el encabezado.
cat >> calculos.cc <<'CC'

int Contador::Interno() const {
  return valor_;
}
CC

# Si se cambia el nombre de un parámetro en el header, se actualiza la plantilla.
sed -i 's/segundo/segundo_nuevo/g' calculos.h
"$syncc" calculos.h >/dev/null
grep -q '@param segundo_nuevo, TODO' calculos.cc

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

# Las definiciones siguen el orden del header cuando se reordenan después.
python3 - <<'PY'
from pathlib import Path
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

# Al retirar declaraciones, también desaparecen sus definiciones gestionadas.
python3 - <<'PY'
from pathlib import Path
path = Path("calculos.h")
header = path.read_text()
header = header.replace("int Sumar(const int primero, const long segundo_nuevo);\n\n", "")
header = header.replace("  void Incrementar();\n", "")
path.write_text(header)
PY
"$syncc" calculos.h >/dev/null
! grep -q 'Sumar(' calculos.cc
! grep -q 'Contador::Incrementar()' calculos.cc
grep -q 'int Contador::Interno() const' calculos.cc

# Una ejecución sin cambios no modifica el resultado.
cp calculos.cc calculos.cc.expected
"$syncc" calculos.h >/dev/null
cmp -s calculos.cc.expected calculos.cc

echo "syncc: caso correcto"
