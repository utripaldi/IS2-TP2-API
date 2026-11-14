require_relative './abstract_repository'
require_relative './repositorio_usuarios'
require_relative './repositorio_peliculas'
require_relative './repositorio_capitulos'
require_relative '../dominio/calificacion'

class RepositorioCalificaciones < AbstractRepository
  self.table_name = :calificaciones
  self.model_class = 'Calificacion'

  def buscar_por_usuario_y_contenido(email, codigo)
    calificacion = dataset.first(email: email, contenido: codigo.to_s)
    calificacion.nil? ? nil : load_object(calificacion)
  end

  protected

  def load_object(a_hash)
    usuario = RepositorioUsuarios.new.buscar_por_email(a_hash[:email])
    contenido = RepositorioPeliculas.new.buscar_por_codigo(a_hash[:contenido]) ||
                RepositorioCapitulos.new.buscar_por_codigo(a_hash[:contenido])
    Calificacion.new(usuario, contenido, a_hash[:puntaje], a_hash[:id])
  end

  def changeset(calificacion)
    {
      email: calificacion.usuario.email,
      contenido: calificacion.contenido.codigo,
      puntaje: calificacion.puntaje
    }
  end
end
