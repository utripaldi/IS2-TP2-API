# language: es
Característica: Obtener sugerencias por clima
  Como usuario
  Quiero recibir sugerencias según el clima
  Para elegir el contenido ideal según el tiempo que pasaré en casa

  Antecedentes:
    Dado que el algoritmo de sugerencias está fijado en "clima"
    Y que existe el usuario registrado con mail "juan@test.com", nombre "Juan" y chat_id "1001"
  
  Regla: Criterios para determinar sugerencias según lluvia
    - Si llueve hoy (y no mañana): se recomiendan Películas.
    - Si llueve hoy y mañana (pero no pasado mañana): se recomiendan Miniseries.
    - Si llueve hoy y los dos días siguientes (3 días seguidos o más): se recomiendan Series.
    - Si no llueve hoy: se recomiendan Películas.

    Antecedentes:
      Dado que existe la película con código "P1" y título "Inception"
      Y existe la miniserie "MS1" con título "Chernobyl" y capítulos "CAP-MS1-1" y "CAP-MS1-2"
      Y existe la serie "S1" con título "Breaking Bad" y capítulos "CAP-S1-1" y "CAP-S1-2"
  
    Escenario: CL1 - Llueve hoy y no llueve mañana y se recomiendan películas
      Dado que el pronóstico indica "lluvia_hoy"
      Cuando el usuario "juan@test.com" solicita sugerencias
      Entonces se le recomienda la película "Inception"
      Y la miniserie "Chernobyl" no aparece entre las sugerencias
      Y la serie "Breaking Bad" no aparece entre las sugerencias

    Escenario: CL2 - Llueve hoy y mañana pero no pasado mañana y se recomiendan miniseries
      Dado que el pronóstico indica "lluvia_2_dias"
      Cuando el usuario "juan@test.com" solicita sugerencias
      Entonces se le recomienda la miniserie "Chernobyl"
      Y la película "Inception" no aparece entre las sugerencias
      Y la serie "Breaking Bad" no aparece entre las sugerencias

    Escenario: CL3 - Llueve hoy y los dos días siguientes y se recomiendan series
      Dado que el pronóstico indica "lluvia_3_dias"
      Cuando el usuario "juan@test.com" solicita sugerencias
      Entonces se le recomienda la serie "Breaking Bad"
      Y la película "Inception" no aparece entre las sugerencias
      Y la miniserie "Chernobyl" no aparece entre las sugerencias

    Escenario: CL4 - No llueve hoy y se recomiendan películas
      Dado que el pronóstico indica "despejado"
      Cuando el usuario "juan@test.com" solicita sugerencias
      Entonces se le recomienda la película "Inception"
      Y la serie "Breaking Bad" no aparece entre las sugerencias

  Regla: Restricciones de sugerencias al usuario
    - Se sugieren como máximo 5 contenidos del tipo correspondiente.
    - De una serie o miniserie se sugiere la obra completa y no sus capítulos sueltos.
    - Si no hay contenidos del tipo correspondiente o el catálogo está vacío, devuelve lista vacía.

    Escenario: CL5 - Más de 5 contenidos del tipo correspondiente y se muestran solo 5
      Dado que el pronóstico indica "despejado"
      Y existen 7 películas disponibles en el catálogo
      Cuando el usuario "juan@test.com" solicita sugerencias
      Entonces se devuelven exactamente 5 sugerencias

    Escenario: CL6 - Menos de 5 contenidos del tipo correspondiente y se muestran todos
      Dado que el pronóstico indica "despejado"
      Y existen 3 películas disponibles en el catálogo
      Cuando el usuario "juan@test.com" solicita sugerencias
      Entonces se devuelven exactamente 3 sugerencias

    Escenario: CL7 - Sin contenidos del tipo correspondiente se devuelve lista vacía
      Dado que el pronóstico indica "lluvia_3_dias"
      Y existe la película con código "P1" y título "Inception"
      Pero no existen series registradas en el catálogo
      Cuando el usuario "juan@test.com" solicita sugerencias
      Entonces se devuelve una lista de sugerencias vacía

    Escenario: CL8 - Catálogo vacío devuelve lista vacía
      Dado que el catálogo no contiene contenidos
      Y el pronóstico indica "lluvia_hoy"
      Cuando el usuario "juan@test.com" solicita sugerencias
      Entonces se devuelve una lista de sugerencias vacía

    Escenario: CL9 - Rechazar sugerencias para un usuario inexistente
      Dado que el pronóstico indica "despejado"
      Y que no existe ningún usuario con mail "inexistente@test.com"
      Cuando el usuario "inexistente@test.com" solicita sugerencias
      Entonces el sistema rechaza la solicitud de sugerencias indicando que el usuario no existe

  Regla: Reintento con otro algoritmo
    - Si el usuario ya visualizó todo el contenido del tipo recomendado por el clima,
      se vuelve a ejecutar otro algoritmo de sugerencias.

    Antecedentes:
      Dado que existe la película con código "P1" y título "Inception"
      Y existe la miniserie "MS1" con título "Chernobyl" y capítulos "CAP-MS1-1" y "CAP-MS1-2"
      Y que existe el usuario registrado con mail "carlos@test.com", nombre "Carlos" y chat_id "1002"

    Escenario: CL10 - Usuario que vio todo el tipo recomendado recibe sugerencias de otro algoritmo
      Dado que el pronóstico indica "despejado"
      Y el usuario "juan@test.com" visualizó el contenido "P1"
      Y el usuario "carlos@test.com" visualizó y calificó el contenido "CAP-MS1-1" con 5
      Y el usuario "carlos@test.com" visualizó y calificó el contenido "CAP-MS1-2" con 5
      Cuando el usuario "juan@test.com" solicita sugerencias
      Entonces se le recomienda la miniserie "Chernobyl"
