#!/usr/bin/env bash
# Caso de prueba de syncc. Uso: tests/syncc/run.sh [ruta/a/syncc]
set -euo pipefail

syncc="${1:-$(cd "$(dirname "${BASH_SOURCE[0]}")/../../bin" && pwd)/syncc}"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
cd "$tmp"

cat > calculos.h <<'H'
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
  int valor_;
};

#endif
H

"$syncc" calculos.h >/dev/null
test -f calculos.cc
grep -q '#include "calculos.h"' calculos.cc
grep -q 'int Sumar(const int primero, const int segundo)' calculos.cc
grep -q '@param segundo, TODO' calculos.cc
grep -q '@return TODO' calculos.cc
grep -q 'Contador::Contador(const int inicial)' calculos.cc
grep -q 'void Contador::Incrementar()' calculos.cc
grep -q 'int Contador::Valor() const' calculos.cc
grep -q 'Contador::operator+(const Contador& otro) const' calculos.cc
grep -q '  // TODO' calculos.cc
! grep -q 'return {};' calculos.cc

# Si se cambia el nombre de un parámetro en el header, se actualiza la plantilla.
sed -i 's/segundo/segundo_nuevo/g' calculos.h
"$syncc" calculos.h >/dev/null
grep -q '@param segundo_nuevo, TODO' calculos.cc

# Una implementación del usuario debe conservarse y no volver a generarse.
python3 - <<'PY'
from pathlib import Path
path = Path("calculos.cc")
source = path.read_text()
source = source.replace("int Sumar(const int primero, const int segundo_nuevo) {\n  // TODO\n}",
                        "int Sumar(const int primero, const int segundo_nuevo) {\n  return primero + segundo_nuevo;\n}")
path.write_text(source)
PY
"$syncc" calculos.h >/dev/null
grep -q 'return primero + segundo_nuevo;' calculos.cc
test "$(grep -c 'Contador::Incrementar()' calculos.cc)" -eq 1

echo "syncc: caso correcto"
