/** @brief Función visible para otros archivos.
 * @param valor Valor de entrada.
 */
int FuncionPublica(const int valor) {
  return AyudantePrivado(valor);
}

// SYNCH: ignore
/** @brief Función interna que no se exporta al .h. */
int AyudantePrivado(const int valor) {
  return valor * 2;
}
