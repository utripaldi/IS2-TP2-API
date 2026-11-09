require_relative './errores'
require_relative './contenido'

class Pelicula < Contenido
  def initialize(codigo, titulo, genero, anio, id = nil)
    super(codigo, titulo, genero, anio, id)
  end
end
