require_relative './errores'

class Capitulo
  attr_reader :codigo, :codigo_miniserie, :numero, :updated_on, :created_on
  attr_accessor :id

  def initialize(codigo, codigo_miniserie, numero, id = nil)
    @codigo = codigo
    @numero = numero.to_s.strip.empty? ? nil : numero.to_i
    @codigo_miniserie = codigo_miniserie
    @id = id

    validar_parametros
  end

  def validar_codigo(codigo)
    raise DatoInvalidoError if codigo.nil? || codigo.strip.empty?
  end

  def validar_codigo_miniserie(codigo_miniserie)
    raise DatoInvalidoError if codigo_miniserie.nil? || codigo_miniserie.strip.empty?
  end

  def validar_numero(numero)
    raise DatoInvalidoError if numero.nil? || !numero.is_a?(Integer)
  end

  def validar_parametros
    validar_codigo(@codigo)
    validar_codigo_miniserie(@codigo_miniserie)
    validar_numero(@numero)
  end
end
