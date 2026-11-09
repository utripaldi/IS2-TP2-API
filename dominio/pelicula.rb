require_relative './errores'

class Pelicula
  attr_reader :codigo, :titulo, :genero, :anio, :updated_on, :created_on
  attr_accessor :id

  def initialize(codigo, titulo, genero, anio, id = nil)
    @codigo = codigo
    @titulo = titulo
    @genero = genero
    @anio = anio
    @id = id
  end
end
