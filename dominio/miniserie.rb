require_relative './errores'

class Miniserie
  attr_reader :codigo, :titulo, :genero, :anio, :capitulos, :updated_on, :created_on
  attr_accessor :id

  def initialize(codigo, titulo, genero, anio, id = nil)
    @codigo = codigo
    @titulo = titulo
    @genero = genero
    @anio = anio.to_s.strip.empty? ? nil : anio.to_i
    @id = id
    @capitulos = {}

    validar_parametros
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
