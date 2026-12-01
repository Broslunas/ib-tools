# Probar `syncc`

Desde la raíz del repositorio:

```bash
tests/syncc/run.sh
```

Para probarlo manualmente con el encabezado de ejemplo:

```bash
cd tests/syncc
syncc prueba_syncc.h
```

Para probar la copia instalada en `~/.local/bin`:

```bash
tests/syncc/run.sh ~/.local/bin/syncc
```

El caso comprueba la creación del `.cc`, funciones libres, métodos, constructor,
sobrecarga de operadores, actualización de etiquetas `TODO` y conservación de
una implementación manual.
