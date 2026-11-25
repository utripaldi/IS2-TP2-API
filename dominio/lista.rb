require_relative './errores'
require_relative './contenido'

class Lista
  LIMITE_MAXIMO = 20

  attr_reader :usuario, :contenidos

  def initialize(usuario, contenidos = [])
    validar_usuario(usuario)
    @usuario = usuario
    @contenidos = []
    contenidos.each { |c| agregar(c) }
  end

  def agregar(contenido)
    validar_contenido(contenido)
    return false if contiene?(contenido)

    raise LimiteListaSuperadoError if @contenidos.size >= LIMITE_MAXIMO

    @contenidos << contenido
    true
  end

  def contiene?(contenido_o_codigo)
    return false if contenido_o_codigo.nil?

    codigo = if contenido_o_codigo.is_a?(Contenido)
               contenido_o_codigo.codigo
             else
               contenido_o_codigo.to_s
             end
    @contenidos.any? { |c| c.codigo == codigo }
  end

  def cantidad
    @contenidos.size
  end

  def quitar(titulo)
    contenido = @contenidos.find { |item| item.titulo.casecmp?(titulo.to_s.strip) }
    @contenidos.delete(contenido)
  end

  private

  def validar_usuario(usuario)
    raise DatoInvalidoError if usuario.nil?
  end

  def validar_contenido(contenido)
    raise DatoInvalidoError unless contenido.is_a?(Contenido)
  end
end
