# language: es
@wip
Característica: Reporte de calificaciones

  Como dueño 
  Quiero un reporte de calificaciones 
  Para tener métrica de valoración del contenido

  Reglas:
  - El reporte incluye todas las películas, series y miniseries del catálogo.
  - El reporte no incluye los capítulos de las series ni de las miniseries.
  - Los contenidos se agrupan por tipo: películas, series y miniseries.

  Escenario: RC1 - Reporte con una película calificada
    Dado que existen las películas, con los siguientes datos:
      | Código | Título    | Género          | Año  | Likes | Dislikes |
      | P1     | Inception | Ciencia Ficción | 2010 | 3     | 2        |
    Cuando se pide el reporte de calificaciones
    Entonces se obtienen las siguientes películas:
      | Código | Título    | Género          | Año  | Likes | Dislikes |
      | P1     | Inception | Ciencia Ficción | 2010 | 3     | 2        |

  Escenario: RC2 - Reporte con varias películas
    Dado que existen las películas, con los siguientes datos:
      | Código | Título           | Género          | Año  | Likes | Dislikes |
      | P1     | Inception        | Ciencia Ficción | 2010 | 3     | 2        |
      | P2     | El Padrino       | Drama           | 1972 | 5     | 0        |
    Cuando se pide el reporte de calificaciones
    Entonces se obtienen las siguientes películas:
      | Código | Título           | Género          | Año  | Likes | Dislikes |
      | P1     | Inception        | Ciencia Ficción | 2010 | 3     | 2        |
      | P2     | El Padrino       | Drama           | 1972 | 5     | 0        |

  Escenario: RC3 - Reporte con una película que no tiene calificaciones
    Dado que existen las películas, con los siguientes datos:
      | Código | Título    | Género          | Año  | Likes | Dislikes |
      | P1     | Inception | Ciencia Ficción | 2010 | 0     | 0        |
    Cuando se pide el reporte de calificaciones
    Entonces se obtienen las siguientes películas:
      | Código | Título    | Género          | Año  | Likes | Dislikes |
      | P1     | Inception | Ciencia Ficción | 2010 | 0     | 0        |

  Escenario: RC4 - Reporte con una serie cuyos capítulos tienen calificaciones
    Dado que existe la serie, con los siguientes datos:
      | Código | Título          | Género | Año  | Likes | Dislikes |
      | S1     | Stranger Things | Terror | 2016 | 2     | 1        |
    Cuando se pide el reporte de calificaciones
    Entonces se obtienen las siguientes series:
      | Código | Título          | Género | Año  | Likes | Dislikes |
      | S1     | Stranger Things | Terror | 2016 | 2     | 1        |

  Escenario: RC5 - Reporte con varias series, cada una con sus datos
    Dado que existen las series, con los siguientes datos:
      | Código | Título          | Género | Año  | Likes | Dislikes |
      | S1     | Stranger Things | Terror | 2016 | 2     | 1        |
      | S2     | Dark            | Drama  | 2017 | 6     | 3        |
    Cuando se pide el reporte de calificaciones
    Entonces se obtienen las siguientes series:
      | Código | Título          | Género | Año  | Likes | Dislikes |
      | S1     | Stranger Things | Terror | 2016 | 2     | 1        |
      | S2     | Dark            | Drama  | 2017 | 6     | 3        |

  Escenario: RC6 - Reporte con una serie cuyos capítulos no tienen calificaciones
    Dado que existe la serie, con los siguientes datos:
      | Código | Título          | Género | Año  | Likes | Dislikes |
      | S1     | Stranger Things | Terror | 2016 | 0     | 0        |
    Cuando se pide el reporte de calificaciones
    Entonces se obtienen las siguientes series:
      | Código | Título          | Género | Año  | Likes | Dislikes |
      | S1     | Stranger Things | Terror | 2016 | 0     | 0        |

  Escenario: RC7 - Reporte con una miniserie cuyos capítulos tienen calificaciones
    Dado que existe la miniserie, con los siguientes datos:
      | Código | Título    | Género | Año  | Likes | Dislikes |
      | MS1    | Chernobyl | Drama  | 2019 | 1     | 1        |
    Cuando se pide el reporte de calificaciones
    Entonces se obtienen las siguientes miniseries:
      | Código | Título    | Género | Año  | Likes | Dislikes |
      | MS1    | Chernobyl | Drama  | 2019 | 1     | 1        |

  Escenario: RC8 - Reporte con varias miniseries, cada una con sus datos
    Dado que existe la miniserie, con los siguientes datos:
      | Código | Título    | Género | Año  | Likes | Dislikes |
      | MS1    | Chernobyl | Drama  | 2019 | 1     | 1        |
      | MS2    | Cosmos    | Drama  | 2019 | 2     | 1        |
    Cuando se pide el reporte de calificaciones
    Entonces se obtienen las siguientes miniseries:
      | Código | Título    | Género | Año  | Likes | Dislikes |
      | MS1    | Chernobyl | Drama  | 2019 | 1     | 1        |
      | MS2    | Cosmos    | Drama  | 2019 | 2     | 1        |

  Escenario: RC9 - Reporte con una miniserie cuyos capítulos no tienen calificaciones
    Dado que existe la miniserie, con los siguientes datos:
      | Código | Título    | Género | Año  | Likes | Dislikes |
      | MS1    | Chernobyl | Drama  | 2019 | 0     | 0        |
    Cuando se pide el reporte de calificaciones
    Entonces se obtienen las siguientes miniseries:
      | Código | Título    | Género | Año  | Likes | Dislikes |
      | MS1    | Chernobyl | Drama  | 2019 | 0     | 0        |

  Escenario: RC10 - Reporte con películas, series y miniseries agrupadas por tipo
    Dado que existen las películas, con los siguientes datos:
      | Código | Título    | Género          | Año  | Likes | Dislikes |
      | P1     | Inception | Ciencia Ficción | 2010 | 3     | 1        |
    Y que existe la serie, con los siguientes datos:
      | Código | Título          | Género | Año  | Likes | Dislikes |
      | S1     | Stranger Things | Terror | 2016 | 2     | 0        |
    Y que existe la miniserie, con los siguientes datos:
      | Código | Título    | Género | Año  | Likes | Dislikes |
      | MS1    | Chernobyl | Drama  | 2019 | 0     | 2        |
    Cuando se pide el reporte de calificaciones
    Entonces se obtienen las siguientes películas:
      | Código | Título    | Género          | Año  | Likes | Dislikes |
      | P1     | Inception | Ciencia Ficción | 2010 | 3     | 1        |
    Y se obtienen las siguientes series:
      | Código | Título          | Género | Año  | Likes | Dislikes |
      | S1     | Stranger Things | Terror | 2016 | 2     | 0        |
    Y se obtienen las siguientes miniseries:
      | Código | Título    | Género | Año  | Likes | Dislikes |
      | MS1    | Chernobyl | Drama  | 2019 | 0     | 2        |

  Escenario: RC11 - Reporte con el catálogo vacío
    Dado que no existen contenidos en el catálogo
    Cuando se pide el reporte de calificaciones
    Entonces se obtiene vacio