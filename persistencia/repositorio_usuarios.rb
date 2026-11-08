require_relative './abstract_repository'

class RepositorioUsuarios < AbstractRepository
  self.table_name = :usuarios
  self.model_class = 'Usuario'

  protected

  def load_object(a_hash)
    Usuario.new(a_hash[:email], a_hash[:nombre], a_hash[:chat_id], a_hash[:username], a_hash[:id])
  end

  def changeset(usuario)
    {
      email: usuario.email,
      nombre: usuario.nombre,
      chat_id: usuario.chat_id,
      username: usuario.username
    }
  end
end
