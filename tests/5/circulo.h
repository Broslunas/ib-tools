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

#pragma region SYNCH GENERATED DECLARATIONS



#pragma endregion SYNCH GENERATED DECLARATIONS

#endif  // CIRCULO_H
