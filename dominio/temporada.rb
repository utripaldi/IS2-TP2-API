require_relative './errores'
require_relative './capitulo'

class Temporada
  attr_reader :capitulos, :numero, :updated_on, :created_on
  attr_accessor :id

  def initialize(numero, id = nil)
    @numero = Integer(numero, exception: false)
    @capitulos = {}

    @id = id

    validar_parametros
  end

  def agregar_capitulo(capitulo)
    raise DatoInvalidoError, 'El capítulo no es válido' unless capitulo.is_a?(Capitulo)

    if @capitulos.key?(capitulo.codigo)
      raise DatoInvalidoError,
            'El capítulo ya existe'
    end

    @capitulos[capitulo.codigo] = capitulo
  end

  def validar_numero(numero)
    raise DatoInvalidoError if numero.nil? || !numero.is_a?(Integer) || numero <= 0
  end

  def validar_parametros
    validar_numero(@numero)
  end
end
