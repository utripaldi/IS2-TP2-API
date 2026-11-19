# language: es
@wip
Característica: Agregar a mi lista (US 5.1)
  Como usuario
  Quiero agregar una película, serie o miniserie a mi lista
  Para guardarla y recordarla para verla más adelante

  Reglas:
  - Se agrega cualquier contenido completo (película, serie o miniserie). No se agregan capítulos.
  - Si el contenido ya se encuentra en la lista del usuario, no se duplica.
  - Hasta 20 contenidos máximo. Si ya hay 20 no deja agregar más.
  - Se agregan por título (case insensitive).

  Antecedentes:
    Dado que existe el usuario registrado con mail "juan@test.com", nombre "Juan" y chat_id "1001"

  Escenario: AL1 - Agregar una película a la lista por título en minúsculas
    Dado que existe la película con código "P1" y título "Inception"
    Cuando el usuario "juan@test.com" agrega "inception" a su lista
    Entonces la película "Inception" aparece en la lista de "juan@test.com"

  Escenario: AL2 - Agregar una serie a la lista por título en mayúsculas
    Dado que existe la serie "S1" con título "Breaking Bad" y capítulos "CAP-S1-1" y "CAP-S1-2"
    Cuando el usuario "juan@test.com" agrega "BREAKING BAD" a su lista
    Entonces la serie "Breaking Bad" aparece en la lista de "juan@test.com"

  Escenario: AL3 - Agregar una miniserie a la lista por título
    Dado que existe la miniserie "MS1" con título "Chernobyl" y capítulos "CAP-MS1-1" y "CAP-MS1-2"
    Cuando el usuario "juan@test.com" agrega "Chernobyl" a su lista
    Entonces la miniserie "Chernobyl" aparece en la lista de "juan@test.com"

  Escenario: AL4 - No se duplican contenidos si ya se encuentran en la lista
    Dado que existe la película con código "P1" y título "Inception"
    Y el usuario "juan@test.com" tiene en su lista "Inception"
    Cuando el usuario "juan@test.com" agrega "Inception" a su lista
    Entonces la película "Inception" no se duplica en la lista de "juan@test.com"

  Escenario: AL5 - Se permite agregar hasta un máximo de 20 contenidos
    Dado que el usuario "juan@test.com" tiene 19 contenidos en su lista
    Y existe la película con código "P20" y título "Titanic"
    Cuando el usuario "juan@test.com" agrega "Titanic" a su lista
    Entonces la película "Titanic" aparece en la lista de "juan@test.com"
    Y la lista de "juan@test.com" contiene exactamente 20 contenidos

  Escenario: AL6 - Si ya hay 20 contenidos no deja agregar más
    Dado que el usuario "juan@test.com" tiene 20 contenidos en su lista
    Y existe la película con código "P21" y título "Avatar"
    Cuando el usuario "juan@test.com" intenta agregar "Avatar" a su lista
    Entonces el sistema rechaza la solicitud

  Escenario: AL7 - Rechazar cuando el contenido no existe en el catálogo
    Dado que no existe ningún contenido con título "Inexistente"
    Cuando el usuario "juan@test.com" intenta agregar "Inexistente" a su lista
    Entonces el sistema rechaza la solicitud

  Escenario: AL8 - Rechazar agregar a la lista para un usuario inexistente
    Dado que no existe ningún usuario con mail "inexistente@test.com"
    Y existe la película con código "P1" y título "Inception"
    Cuando el usuario "inexistente@test.com" intenta agregar "Inception" a su lista
    Entonces el sistema rechaza la solicitud