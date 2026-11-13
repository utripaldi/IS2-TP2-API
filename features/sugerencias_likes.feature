# language: es
@wip
Característica: Obtener sugerencias por likes
  Como usuario
  Quiero pedir sugerencias del contenido más likeado del catálogo
  Para estar a la moda

  Antecedentes:
    Dado que existe el usuario registrado con mail "carlos@test.com", nombre "Carlos" y chat_id "123456"

  Escenario: SL1 - Contenido visualizado por el usuario no aparece entre las sugerencias
    Dado que existe la película con código "P1" y título "Inception" con likes registrados
    Y el usuario "carlos@test.com" visualizó el contenido "P1"
    Cuando el usuario "carlos@test.com" solicita sugerencias por likes
    Entonces la película "Inception" no aparece entre las sugerencias

  Escenario: SL2 - Serie o miniserie con capítulos pendientes se puede sugerir
    Dado que existe la miniserie "MS1" con título "Chernobyl" likeada
    Y el usuario "carlos@test.com" visualizó solo algunos capítulos de "MS1"
    Cuando el usuario "carlos@test.com" solicita sugerencias por likes
    Entonces la miniserie "Chernobyl" aparece entre las sugerencias

  Escenario: SL3 - Usuario que visualizó todo el catálogo recibe lista vacía
    Dado que el usuario "carlos@test.com" visualizó todos los contenidos del catálogo
    Cuando el usuario "carlos@test.com" solicita sugerencias por likes
    Entonces se devuelve una lista de sugerencias vacía

  Escenario: SL4 - Más de 5 contenidos disponibles para sugerir y se muestran solo 5
    Dado que existen 7 contenidos likeados que el usuario "carlos@test.com" no visualizó
    Cuando el usuario "carlos@test.com" solicita sugerencias por likes
    Entonces se muestran exactamente 5 sugerencias

  Escenario: SL5 - Exactamente 5 contenidos disponibles para sugerir
    Dado que existen 5 contenidos likeados que el usuario "carlos@test.com" no visualizó
    Cuando el usuario "carlos@test.com" solicita sugerencias por likes
    Entonces se muestran exactamente 5 sugerencias

  Escenario: SL6 - Menos de 5 contenidos disponibles para sugerir
    Dado que existen 3 contenidos likeados que el usuario "carlos@test.com" no visualizó
    Cuando el usuario "carlos@test.com" solicita sugerencias por likes
    Entonces se muestran exactamente 3 sugerencias

  Escenario: SL7 - Catálogo vacío devuelve lista vacía
    Dado que no hay ningún contenido registrado en el catálogo
    Cuando el usuario "carlos@test.com" solicita sugerencias por likes
    Entonces se devuelve una lista de sugerencias vacía

  Escenario: SL8 - Serie o miniserie disponible se sugiere una sola vez sin listar capítulos
    Dado que existe la serie "S1" con título "Breaking Bad" y 5 capítulos likeada
    Cuando el usuario "carlos@test.com" solicita sugerencias por likes
    Entonces la serie "Breaking Bad" se sugiere una sola vez y sin listar capítulos

  Escenario: SL9 - Rechazar sugerencias para un usuario inexistente
    Dado que no existe ningún usuario con mail "inexistente@test.com"
    Cuando el usuario "inexistente@test.com" solicita sugerencias por likes
    Entonces el sistema rechaza la solicitud de sugerencias indicando que el usuario no existe
