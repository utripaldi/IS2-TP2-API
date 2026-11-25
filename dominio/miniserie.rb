require_relative './errores'
require_relative './calificacion'
require_relative './contenido'
require_relative './detalle_miniserie'
require_relative './temporada'

class Miniserie < Contenido
  TEMPORADA_UNICA = 1
  MINIMO_CAPITULOS_CALIFICADOS = 2

  attr_reader :temporada

  def initialize(codigo, titulo, genero, anio, id = nil)
    super(codigo, titulo, genero, anio, id)
    @temporada = Temporada.new(TEMPORADA_UNICA)
  end

  def tipo
    :miniserie
  end

  def contiene?(codigo)
    capitulos.key?(codigo.to_s)
  end

  def detalle(codigo)
    DetalleMiniserie.new(titulo: titulo, capitulo: capitulos[codigo.to_s].numero)
  end

  def elemento_visualizado(codigo)
    capitulos[codigo.to_s]
  end

  def usuario_dio_like?(calificaciones_usuario)
    promedio = promedio_calificaciones(calificaciones_usuario)
    return false if promedio.nil?

    Calificacion.like?(promedio)
  end

  def usuario_dio_dislike?(calificaciones_usuario)
    promedio = promedio_calificaciones(calificaciones_usuario)
    return false if promedio.nil?

    Calificacion.dislike?(promedio)
  end

  def totalmente_visualizada_por?(codigos_vistos)
    return false if capitulos.empty?

    capitulos.keys.all? { |cod_cap| codigos_vistos.include?(cod_cap) }
  end

  def agregar_capitulo(capitulo, fecha_hora)
    temporada.agregar_capitulo(capitulo)
    actualizar_fecha_hora(fecha_hora)
  end

  def capitulos
    temporada.capitulos
  end

  def temporada=(temporada)
    validar_temporada(temporada)
    @temporada = temporada
  end

  private

  def promedio_calificaciones(calificaciones_usuario)
    califs = calificaciones_usuario.select do |calificacion|
      capitulos.keys.any? { |codigo| calificacion.visualizacion.contenido?(codigo) }
    end
    return nil if califs.size < MINIMO_CAPITULOS_CALIFICADOS

    califs.sum(&:puntaje).to_f / califs.size
  end

  def validar_temporada(temporada)
    return if temporada.is_a?(Temporada) && temporada.numero == TEMPORADA_UNICA

    raise DatoInvalidoError, 'La miniserie debe tener una única temporada número 1'
  end
end
