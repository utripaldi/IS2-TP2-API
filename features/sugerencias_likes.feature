# language: es
@wip
Característica: Obtener sugerencias por likes
  Como usuario
  Quiero pedir sugerencias del contenido más likeado del catálogo
  Para estar a la moda

  Regla: Criterios para determinar contenido likeado
    - Películas: calificación 4 o 5 es like; 1 o 2 es dislike; 3 es neutral.
    - Miniseries: requiere mínimo 2 capítulos calificados por el usuario; promedio entre 4 y 5 es like.
    - Series: requiere mínimo 5 capítulos calificados por el usuario; promedio entre 4 y 5 es like.

  Regla: Restricciones de sugerencias al usuario
    - No se sugiere contenido que el usuario ya visualizó (en series/miniseries, solo si vio todos los capítulos).
    - Si el usuario vio solo algunos capítulos de una serie/miniserie, la serie/miniserie sí se puede sugerir.
    - Se sugieren como máximo 5 contenidos.
    - De una serie o miniserie se sugiere la obra completa y no sus capítulos sueltos.
    - Solo puede pedir sugerencias un usuario registrado.
    - Se ordenan por cantidad total de likes de mayor a menor.

  Antecedentes:
    Dado que el algoritmo de sugerencias está fijado en "likes"
    Y que existe el usuario registrado con mail "juan@test.com", nombre "Juan" y chat_id "1001"
    Y que existe el usuario registrado con mail "carlos@test.com", nombre "Carlos" y chat_id "1002"
    Y que existe el usuario registrado con mail "eduardo@test.com", nombre "Eduardo" y chat_id "1003"
    Y que existe el usuario registrado con mail "maria@test.com", nombre "Maria" y chat_id "1004"

  Escenario: SL1 - Película con calificaciones que determinan likes
    Dado que existe la película con código "P1" y título "Inception"
    Y el usuario "carlos@test.com" visualizó y calificó el contenido "P1" con 4
    Y el usuario "eduardo@test.com" visualizó y calificó el contenido "P1" con 3
    Y el usuario "maria@test.com" visualizó y calificó el contenido "P1" con 5
    Cuando el usuario "juan@test.com" solicita sugerencias
    Entonces se le recomienda la película "Inception" con 2 likes

  Escenario: SL2 - Miniserie requiere mínimo 2 capítulos calificados con promedio 4 o más para sumar like
    Dado que existe la miniserie "MS1" con título "Chernobyl" y capítulos "CAP-MS1-1", "CAP-MS1-2" y "CAP-MS1-3"
    Y el usuario "carlos@test.com" visualizó y calificó el contenido "CAP-MS1-1" con 5
    Y el usuario "carlos@test.com" visualizó y calificó el contenido "CAP-MS1-2" con 4
    Y el usuario "eduardo@test.com" visualizó y calificó el contenido "CAP-MS1-1" con 5
    Y el usuario "maria@test.com" visualizó y calificó el contenido "CAP-MS1-1" con 3
    Y el usuario "maria@test.com" visualizó y calificó el contenido "CAP-MS1-2" con 4
    Cuando el usuario "juan@test.com" solicita sugerencias
    Entonces se le recomienda la miniserie "Chernobyl" con 1 likes

  Escenario: SL3 - Serie requiere mínimo 5 capítulos calificados con promedio 4 o más para sumar like
    Dado que existe la serie "S1" con título "Breaking Bad" y los capítulos:
      | Código    | Número |
      | CAP-S1-1  | 1      |
      | CAP-S1-2  | 2      |
      | CAP-S1-3  | 3      |
      | CAP-S1-4  | 4      |
      | CAP-S1-5  | 5      |
    Y el usuario "carlos@test.com" visualizó y calificó los capítulos:
      | Capítulo | Nota |
      | CAP-S1-1 | 4    |
      | CAP-S1-2 | 4    |
      | CAP-S1-3 | 5    |
      | CAP-S1-4 | 5    |
      | CAP-S1-5 | 4    |
    Y el usuario "eduardo@test.com" visualizó y calificó los capítulos:
      | Capítulo | Nota |
      | CAP-S1-1 | 5    |
      | CAP-S1-2 | 5    |
      | CAP-S1-3 | 5    |
      | CAP-S1-4 | 5    |
    Cuando el usuario "juan@test.com" solicita sugerencias
    Entonces se le recomienda la serie "Breaking Bad" con 1 likes

  Escenario: SL4 - Sugerencias ordenadas por ranking de likes de mayor a menor
    Dado que existe la película con código "P1" y título "Inception" con 1 likes
    Y existe la película con código "P2" y título "Interstellar" con 3 likes
    Y existe la película con código "P3" y título "Oppenheimer" con 2 likes
    Cuando el usuario "juan@test.com" solicita sugerencias
    Entonces las sugerencias se presentan en el siguiente orden:
      | Posición | Título       | Likes |
      | 1        | Interstellar | 3     |
      | 2        | Oppenheimer  | 2     |
      | 3        | Inception    | 1     |

  Escenario: SL5 - Contenido totalmente visualizado por el usuario no se sugiere
    Dado que existe la película con código "P1" y título "Inception" con 2 likes
    Y existe la película con código "P2" y título "Interstellar" con 1 likes
    Y el usuario "juan@test.com" visualizó el contenido "P1"
    Cuando el usuario "juan@test.com" solicita sugerencias
    Entonces se le recomienda la película "Interstellar" con 1 likes
    Y la película "Inception" no aparece entre las sugerencias

  Escenario: SL6 - Serie o miniserie con capítulos pendientes de ver se sugiere
    Dado que existe la miniserie "MS1" con título "Chernobyl" y capítulos "CAP-MS1-1", "CAP-MS1-2" y "CAP-MS1-3"
    Y el usuario "carlos@test.com" visualizó y calificó el contenido "CAP-MS1-1" con 5
    Y el usuario "carlos@test.com" visualizó y calificó el contenido "CAP-MS1-2" con 5
    Y el usuario "juan@test.com" visualizó el contenido "CAP-MS1-1"
    Cuando el usuario "juan@test.com" solicita sugerencias
    Entonces se le recomienda la miniserie "Chernobyl" con 1 likes

  Escenario: SL7 - Serie o miniserie con todos sus capítulos visualizados no se sugiere
    Dado que existe la miniserie "MS1" con título "Chernobyl" y capítulos "CAP-MS1-1" y "CAP-MS1-2"
    Y el usuario "carlos@test.com" visualizó y calificó el contenido "CAP-MS1-1" con 5
    Y el usuario "carlos@test.com" visualizó y calificó el contenido "CAP-MS1-2" con 5
    Y el usuario "juan@test.com" visualizó el contenido "CAP-MS1-1"
    Y el usuario "juan@test.com" visualizó el contenido "CAP-MS1-2"
    Cuando el usuario "juan@test.com" solicita sugerencias
    Entonces la miniserie "Chernobyl" no aparece entre las sugerencias

  Escenario: SL8 - Máximo de 5 sugerencias cuando hay más de 5 disponibles
    Dado que existen 7 películas likeadas disponibles que el usuario "juan@test.com" no visualizó
    Cuando el usuario "juan@test.com" solicita sugerencias
    Entonces se devuelven exactamente 5 sugerencias

  Escenario: SL9 - Catálogo vacío o sin contenidos elegibles devuelve lista vacía
    Dado que el catálogo no contiene contenidos
    Cuando el usuario "juan@test.com" solicita sugerencias
    Entonces se devuelve una lista de sugerencias vacía

  Escenario: SL10 - Rechazar sugerencias para un usuario inexistente
    Dado que no existe ningún usuario con mail "inexistente@test.com"
    Cuando el usuario "inexistente@test.com" solicita sugerencias
    Entonces el sistema rechaza la solicitud de sugerencias indicando que el usuario no existe
