require_relative './errores'
require_relative './capitulo'

class CapituloNuevo
  attr_reader :codigo_contenido, :titulo, :genero, :anio, :capitulo, :temporada

  # rubocop:disable Metrics/ParameterLists
  def initialize(codigo_contenido:, titulo:, genero:, anio:, capitulo:, temporada: nil)
    @codigo_contenido = codigo_contenido
    @titulo = titulo
    @genero = genero
    @anio = anio
    @capitulo = capitulo
    @temporada = temporada

    validar_parametros
  end
  # rubocop:enable Metrics/ParameterLists

  private

  def validar_parametros
    raise DatoInvalidoError, 'El capítulo no es válido' unless capitulo.is_a?(Capitulo)
  end
end
