require_relative './abstract_repository'
require_relative './repositorio_usuarios'
require_relative './repositorio_peliculas'
require_relative './repositorio_capitulos'

class RepositorioVisualizaciones < AbstractRepository
  self.table_name = :visualizaciones
  self.model_class = 'Visualizacion'

  def buscar_visualizacion_usuario_codigo(usuario, codigo)
    visualizacion = dataset.first(email: usuario.email, contenido: codigo.to_s)
    visualizacion.nil? ? nil : load_object(visualizacion)
  end

  def buscar_por_usuario(usuario)
    dataset.where(email: usuario.email).all.map { |fila| load_object(fila) }
  end

  protected

  def load_object(a_hash)
    usuario = RepositorioUsuarios.new.buscar_por_email(a_hash[:email])
    contenido = RepositorioPeliculas.new.buscar_por_codigo(a_hash[:contenido]) ||
                RepositorioCapitulos.new.buscar_por_codigo(a_hash[:contenido])
    Visualizacion.new(usuario, contenido, a_hash[:id])
  end

  def changeset(visualizacion)
    {
      email: visualizacion.usuario.email,
      contenido: visualizacion.contenido.codigo
    }
  end
end
