require_relative './errores'
require_relative './contenido'
require_relative './detalle_serie'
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

  def contiene?(codigo)
    codigos_capitulos.include?(codigo.to_s)
  end

  def detalle(codigo)
    temporada = temporada_de(codigo)
    capitulo = temporada.capitulos[codigo.to_s]
    DetalleSerie.new(titulo: titulo, capitulo: capitulo.numero, temporada: temporada.numero)
  end

  def elemento_visualizado(codigo)
    temporada_de(codigo).capitulos[codigo.to_s]
  end

  def usuario_dio_like?(calificaciones_usuario)
    promedio = promedio_calificaciones(calificaciones_usuario)
    return false if promedio.nil?

    promedio >= 4.0
  end

  def usuario_dio_dislike?(calificaciones_usuario)
    promedio = promedio_calificaciones(calificaciones_usuario)
    return false if promedio.nil?

    promedio <= 2.0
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

  def promedio_calificaciones(calificaciones_usuario)
    codigos_propios = codigos_capitulos
    califs = calificaciones_usuario.select do |c|
      codigos_propios.include?(c.visualizacion.contenido.codigo)
    end
    return nil if califs.size < MINIMO_CAPITULOS_CALIFICADOS

    califs.sum(&:puntaje).to_f / califs.size
  end

  def temporada_de(codigo)
    temporadas.values.find { |temporada| temporada.capitulos.key?(codigo.to_s) }
  end

  def validar_temporadas(temporadas)
    temporadas.is_a?(Hash) && temporadas.values.all? do |temporada|
      temporada.is_a?(Temporada)
    end
  end
end
