# Caso 5: clase declarada en el `.h`

Este es el patrón habitual cuando una clase ya está en la cabecera y el `.cc`
solo contiene las implementaciones. Sirve para ver el límite actual: `synch`
no puede deducir los atributos de la clase leyendo solo sus métodos definidos
fuera de ella, así que muestra un aviso y no inventa una clase.

```bash
synch circulo.cc
```
