require_relative './errores'

class Miniserie
  attr_reader :codigo, :titulo, :genero, :anio, :capitulos, :updated_on, :created_on
  attr_accessor :id

  def initialize(codigo, titulo, genero, anio, id = nil)
    @codigo = codigo
    @titulo = titulo
    @genero = genero
    @anio = anio
    @id = id
    @capitulos = {}
  end

  def agregar_capitulo(capitulo)
    if capitulo.codigo_miniserie != @codigo
      raise DatoInvalidoError,
            'El capítulo no pertenece a la miniserie'
    end
    if @capitulos.key?(capitulo.codigo)
      raise DatoInvalidoError,
            'El capítulo ya existe en la miniserie'
    end

    @capitulos[capitulo.codigo] = capitulo
  end
end
