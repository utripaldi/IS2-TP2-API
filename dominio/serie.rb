require_relative './errores'
require_relative './contenido'
require_relative './temporada'

class Serie < Contenido
  attr_reader :temporadas

  def initialize(codigo, titulo, genero, anio, id = nil)
    super(codigo, titulo, genero, anio, id)
    @temporadas = {}
  end

  def agregar_capitulo(capitulo, num_temporada)
    num_temporada = Integer(num_temporada, exception: false)
    if num_temporada.nil? || num_temporada <= 0
      raise DatoInvalidoError, 'El número de temporada debe ser un entero positivo'
    end

    @temporadas[num_temporada] = Temporada.new(num_temporada) if temporadas[num_temporada].nil?

    @temporadas[num_temporada].agregar_capitulo(capitulo)
  end

  def temporadas=(temporadas)
    validar_temporadas(temporadas)
    @temporadas = temporadas
  end

  def capitulos_temporada(num_temporada)
    @temporadas[num_temporada].capitulos
  end

  private

  def validar_temporadas(temporadas)
    return if temporadas.is_a?(Hash) && temporadas.values.all? do |temporada|
      temporada.is_a?(Temporada)
    end

    raise DatoInvalidoError, 'La miniserie debe tener una única temporada número 1'
  end
end
