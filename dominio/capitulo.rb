require_relative './errores'

class Capitulo
  attr_reader :codigo, :numero, :updated_on, :created_on
  attr_accessor :id

  def initialize(codigo, numero, id = nil)
    @codigo = codigo
    @numero = numero
    @id = id
  end
end
