require_relative '../dominio/errores'
require_relative '../dominio/pelicula'

class MapeadorPelicula
  def self.desde_json(datos)
    Pelicula.new(datos[:codigo], datos[:titulo], datos[:genero], datos[:anio])
  rescue DatoInvalidoError
    nil
  end
end
