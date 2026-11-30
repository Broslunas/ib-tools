/**
 * @file animal.h
 * @author Ejemplo de prueba
 * @date Nov 30 2026
 * @brief
 */

#ifndef ANIMAL_H
#define ANIMAL_H

#pragma region SYNCH GENERATED DECLARATIONS

/** @brief Tipo base para animales. */
class Animal {
  public:
  /** @brief Crea un animal con una edad. */
 explicit Animal(const int edad);
  /** @brief Destructor virtual. */
 virtual ~Animal();
  /** @brief Emite el sonido del animal. */
 virtual void Hablar() const;
  protected:
  int edad_;
};

/** @brief Animal doméstico que ladra. */
class Perro: public Animal {
  public:
  /** @brief Crea un perro con una edad. */
 explicit Perro(const int edad);
  /** @brief Emite el ladrido. */
 void Hablar() const override;
};

#pragma endregion SYNCH GENERATED DECLARATIONS

#endif  // ANIMAL_H
