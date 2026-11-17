require_relative './errores'
require_relative './contenido'
require_relative './temporada'

class Serie < Contenido
  MINIMO_CAPITULOS_CALIFICADOS = 5

  attr_reader :temporadas

  def initialize(codigo, titulo, genero, anio, id = nil)
    super(codigo, titulo, genero, anio, id)
    @temporadas = {}
  end

  def created_on
    capitulos = temporadas.values.flat_map { |temporada| temporada.capitulos.values }
    capitulos.map(&:created_on).compact.max
  end

  def tipo
    :serie
  end

  def usuario_dio_like?(calificaciones_usuario)
    codigos_propios = codigos_capitulos
    calificaciones_propias = calificaciones_usuario.select do |c|
      codigos_propios.include?(c.visualizacion.contenido.codigo)
    end
    return false if calificaciones_propias.size < MINIMO_CAPITULOS_CALIFICADOS

    promedio = calificaciones_propias.sum(&:puntaje).to_f / calificaciones_propias.size
    promedio >= 4.0
  end

  def totalmente_visualizada_por?(codigos_vistos)
    codigos_propios = codigos_capitulos
    return false if codigos_propios.empty?

    codigos_propios.all? { |cod_cap| codigos_vistos.include?(cod_cap) }
  end

  def codigos_capitulos
    temporadas.values.flat_map { |temporada| temporada.capitulos.keys }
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
    temporadas.is_a?(Hash) && temporadas.values.all? do |temporada|
      temporada.is_a?(Temporada)
    end
  end
end
