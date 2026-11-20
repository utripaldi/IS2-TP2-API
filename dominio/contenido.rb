require_relative './errores'

class Contenido
  attr_reader :codigo, :titulo, :genero, :anio, :fecha_hora_actualizacion, :updated_on, :created_on
  attr_accessor :id

  def initialize(codigo, titulo, genero, anio, id = nil)
    @codigo = codigo
    @titulo = titulo
    @genero = genero
    @anio = Integer(anio, exception: false)
    @id = id
    @fecha_hora_actualizacion = nil

    validar_parametros
  end

  def actualizar_fecha_hora(fecha_hora)
    @fecha_hora_actualizacion = fecha_hora
  end

  def usuario_dio_like?(_calificaciones_usuario)
    raise NotImplementedError, "#{self.class} debe implementar #usuario_dio_like?"
  end

  def usuario_dio_dislike?(_calificaciones_usuario)
    raise NotImplementedError, "#{self.class} debe implementar #usuario_dio_dislike?"
  end

  def totalmente_visualizada_por?(_codigos_vistos)
    raise NotImplementedError, "#{self.class} debe implementar #totalmente_visualizada_por?"
  end

  def tipo
    raise NotImplementedError, "#{self.class} debe implementar #tipo"
  end

  def contiene?(_codigo)
    raise NotImplementedError, "#{self.class} debe implementar #contiene?"
  end

  def detalle(_codigo)
    raise NotImplementedError, "#{self.class} debe implementar #detalle"
  end

  def elemento_visualizado(_codigo)
    raise NotImplementedError, "#{self.class} debe implementar #elemento_visualizado"
  end

  def titulo_coincide?(otro_titulo)
    return true if otro_titulo.nil?
    return true if otro_titulo.is_a?(String) && otro_titulo.strip.empty?

    titulo == otro_titulo
  end

  private

  def validar_codigo(codigo)
    raise DatoInvalidoError if codigo.nil? || codigo.strip.empty?
  end

  def validar_titulo(titulo)
    raise DatoInvalidoError if titulo.nil? || titulo.strip.empty?
  end

  def validar_genero(genero)
    raise DatoInvalidoError if genero.nil? || genero.strip.empty?
  end

  def validar_anio(anio)
    raise DatoInvalidoError if anio.nil? || !anio.is_a?(Integer)
  end

  def validar_parametros
    validar_codigo(@codigo)
    validar_titulo(@titulo)
    validar_genero(@genero)
    validar_anio(@anio)
  end
end
