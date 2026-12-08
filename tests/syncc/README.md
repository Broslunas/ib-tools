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
sobrecarga de operadores, `@brief` en comentarios Doxygen y conservación de los
comentarios y cuerpos manuales. Las definiciones existentes no se borran ni se
mueven al retirar declaraciones y siguen el orden del `.h` al reordenarlas.
