#ifndef PRUEBA_SYNCC_H
#define PRUEBA_SYNCC_H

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
