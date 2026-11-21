require_relative '../dominio/errores'
require_relative '../dominio/capitulo'
require_relative '../dominio/capitulo_nuevo'

class MapeadorCapitulo
  def self.desde_json(datos, codigo_contenido)
    CapituloNuevo.new(
      codigo_contenido: codigo_contenido,
      titulo: datos[:titulo],
      genero: datos[:genero],
      anio: datos[:anio],
      capitulo: Capitulo.new(datos[:codigo_capitulo], datos[:numero]),
      temporada: datos[:temporada]
    )
  rescue DatoInvalidoError
    nil
  end
end
