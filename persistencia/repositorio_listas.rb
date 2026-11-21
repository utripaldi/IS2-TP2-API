require_relative './abstract_repository'
require_relative '../dominio/lista'
require_relative './repositorio_peliculas'
require_relative './repositorio_miniseries'
require_relative './repositorio_series'

class RepositorioListas < AbstractRepository
  self.table_name = :items_lista
  self.model_class = 'Lista'

  def initialize(catalogo = nil)
    super()
    @catalogo = catalogo
  end

  def buscar_por_usuario(usuario)
    return Lista.new(usuario) if usuario&.id.nil?

    codigos = dataset.where(usuario_id: usuario.id).map(:codigo_contenido)
    contenidos = codigos.map { |codigo| buscar_contenido(codigo) }.compact
    Lista.new(usuario, contenidos)
  end

  def save(lista)
    usuario = lista.usuario
    return lista if usuario&.id.nil?

    sincronizar_items(usuario.id, lista.contenidos.map(&:codigo))
    lista
  end

  protected

  def load_object(a_hash)
    a_hash
  end

  def changeset(a_hash)
    a_hash
  end

  private

  def sincronizar_items(usuario_id, codigos_actuales)
    if codigos_actuales.empty?
      dataset.where(usuario_id: usuario_id).delete
    else
      dataset.where(usuario_id: usuario_id)
             .exclude(codigo_contenido: codigos_actuales)
             .delete
    end

    insertar_nuevos_codigos(usuario_id, codigos_actuales)
  end

  def insertar_nuevos_codigos(usuario_id, codigos_actuales)
    codigos_guardados = dataset.where(usuario_id: usuario_id).map(:codigo_contenido)
    (codigos_actuales - codigos_guardados).each do |codigo|
      dataset.insert(
        usuario_id: usuario_id,
        codigo_contenido: codigo
      )
    end
  end

  def buscar_contenido(codigo)
    if @catalogo
      @catalogo.todos_los_contenidos.find { |c| c.codigo == codigo }
    else
      RepositorioPeliculas.new.buscar_por_codigo(codigo) ||
        RepositorioMiniseries.new.buscar_por_codigo(codigo) ||
        RepositorioSeries.new.buscar_por_codigo(codigo)
    end
  end
end
