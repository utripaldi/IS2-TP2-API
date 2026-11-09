require_relative './errores'
require_relative './contenido'

class Miniserie < Contenido
  attr_reader :capitulos

  def initialize(codigo, titulo, genero, anio, id = nil)
    super(codigo, titulo, genero, anio, id)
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
