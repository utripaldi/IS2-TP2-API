require_relative './errores'

class Capitulo
  attr_reader :codigo, :codigo_miniserie, :numero, :updated_on, :created_on
  attr_accessor :id

  def initialize(codigo, codigo_miniserie, numero, id = nil)
    @codigo = codigo
    @numero = numero
    @codigo_miniserie = codigo_miniserie
    @id = id
  end
end
