#ifndef CIRCULO_H
#define CIRCULO_H

class Circulo {
 public:
  explicit Circulo(const double radio) : radio_(radio) {}
  double Area() const;
  void CambiarRadio(const double nuevo_radio);

 private:
  double radio_;
};

#endif  // CIRCULO_H
