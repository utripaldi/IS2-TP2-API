require_relative './errores'

class Capitulo
  attr_reader :codigo, :temporada_id, :numero, :updated_on, :created_on
  attr_accessor :id

  def initialize(codigo, numero, temporada_id = nil, id = nil, created_on = nil)
    @codigo = codigo
    @numero = Integer(numero, exception: false)
    @temporada_id = temporada_id
    @id = id
    @created_on = created_on

    validar_parametros
  end

  def validar_codigo(codigo)
    raise DatoInvalidoError unless codigo.is_a?(String) && !codigo.strip.empty?
  end

  def validar_numero(numero)
    raise DatoInvalidoError unless numero.is_a?(Integer) && numero.positive?
  end

  def validar_parametros
    validar_codigo(@codigo)
    validar_numero(@numero)
  end
end
