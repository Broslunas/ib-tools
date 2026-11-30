#include "circulo.h"

double Circulo::Area() const {
  return 3.14159 * radio_ * radio_;
}

void Circulo::CambiarRadio(const double nuevo_radio) {
  radio_ = nuevo_radio;
}
