# language: es
@wip
Característica: Modificar mi lista (US 5.3)
  Como usuario
  Quiero quitar un contenido de mi lista personal
  Para mantenerla actualizada con lo que realmente deseo ver

  Reglas:
  - Un usuario puede remover un contenido que tenga guardado en su lista a través de su título (case insensitive).

  Antecedentes:
    Dado que existe el usuario registrado con mail "juan@test.com", nombre "Juan" y chat_id "1001"

  Escenario: ML1 - Quitar una película de la lista por título en mayúsculas
    Dado que existe la película con código "P1" y título "Inception"
    Y el usuario "juan@test.com" tiene "Inception" en su lista
    Cuando el usuario "juan@test.com" quita "INCEPTION" de su lista
    Entonces la película "Inception" no aparece en la lista de "juan@test.com"

  Escenario: ML2 - Quitar una serie o miniserie de la lista por título en minúsculas
    Dado que existe la serie "S1" con título "Breaking Bad" y capítulos "CAP-S1-1" y "CAP-S1-2"
    Y el usuario "juan@test.com" tiene "Breaking Bad" en su lista
    Cuando el usuario "juan@test.com" quita "breaking bad" de su lista
    Entonces la serie "Breaking Bad" no aparece en la lista de "juan@test.com"

  Escenario: ML3 - Intentar quitar un contenido que no está en la lista no altera la lista
    Dado que existe la película con código "P1" y título "Inception"
    Y el usuario "juan@test.com" no tiene "Inception" en su lista
    Cuando el usuario "juan@test.com" intenta quitar "Inception" de su lista
    Entonces el sistema indica que el contenido no se encontraba en la lista
    
  Escenario: ML4 - Intentar quitar un contenido con la lista vacía no altera la lista
    Dado que existe la película con código "P1" y título "Inception"
    Y la lista del usuario "juan@test.com" está vacía
    Cuando el usuario "juan@test.com" intenta quitar "Inception" de su lista
    Entonces el sistema indica que el contenido no se encontraba en la lista

  Escenario: ML5 - Rechazar quitar de la lista para un usuario inexistente
    Dado que no existe ningún usuario con mail "inexistente@test.com"
    Cuando el usuario "inexistente@test.com" intenta quitar "Inception" de su lista
    Entonces el sistema rechaza la modificacion indicando que el usuario no existe
