require_relative './errores'
require_relative './contenido'
require_relative './temporada'

class Miniserie < Contenido
  TEMPORADA_UNICA = 1

  attr_reader :temporada

  def initialize(codigo, titulo, genero, anio, id = nil)
    super(codigo, titulo, genero, anio, id)
    @temporada = Temporada.new(TEMPORADA_UNICA)
  end

  def agregar_capitulo(capitulo)
    temporada.agregar_capitulo(capitulo)
  end

  def capitulos
    temporada.capitulos
  end

  def temporada=(temporada)
    validar_temporada(temporada)
    @temporada = temporada
  end

  private

  def validar_temporada(temporada)
    return if temporada.is_a?(Temporada) && temporada.numero == TEMPORADA_UNICA

    raise DatoInvalidoError, 'La miniserie debe tener una única temporada número 1'
  end
end
