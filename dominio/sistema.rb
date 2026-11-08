class Sistema
  def initialize(repositorio_usuarios)
    @repositorio_usuarios = repositorio_usuarios
  end

  def reset
    @repositorio_usuarios.delete_all
  end

  def crear_usuario(email, nombre, chat_id, username)
    raise UsuarioExistenteError if @repositorio_usuarios.buscar_por_email(email)

    usuario = Usuario.new(email, nombre, chat_id, username)
    @repositorio_usuarios.save(usuario)
    usuario
  end

  def buscar_usuario_por_chat_id(chat_id)
    @repositorio_usuarios.buscar_por_chat_id(chat_id)
  end

  def usuarios
    @repositorio_usuarios.all
  end
end
