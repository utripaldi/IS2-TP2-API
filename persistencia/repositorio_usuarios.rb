require_relative './abstract_repository'

class RepositorioUsuarios < AbstractRepository
  self.table_name = :usuarios
  self.model_class = 'Usuario'

  def buscar_por_email(email)
    usuario = dataset.first(email: email)
    usuario.nil? ? nil : load_object(usuario)
  end

  def buscar_por_chat_id(chat_id)
    usuario = dataset.first(chat_id: chat_id.to_s)
    usuario.nil? ? nil : load_object(usuario)
  end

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
