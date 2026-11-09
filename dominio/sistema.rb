class Sistema
  def initialize(repositorio_usuarios, repositorio_peliculas)
    @repositorio_usuarios = repositorio_usuarios
    @repositorio_peliculas = repositorio_peliculas
  end

  def reset
    @repositorio_usuarios.delete_all
    @repositorio_peliculas.delete_all
  end

  def crear_usuario(email, nombre, chat_id, username)
    raise UsuarioExistenteError if @repositorio_usuarios.buscar_por_email(email)

    usuario = Usuario.new(email, nombre, chat_id, username)
    @repositorio_usuarios.save(usuario)
    usuario
  end

  def crear_peliculas(lista_peliculas)
    cargadas = []

    lista_peliculas.each do |pelicula|
      pelicula_obj = Pelicula.new(pelicula[:codigo], pelicula[:titulo], pelicula[:genero],
                                  pelicula[:anio])

      next if @repositorio_peliculas.buscar_por_codigo(pelicula_obj.codigo)

      @repositorio_peliculas.save(pelicula_obj)
      cargadas << pelicula_obj.codigo
    rescue DatoInvalidoError
      next
    end
    cargadas
  end

  def buscar_usuario_por_chat_id(chat_id)
    @repositorio_usuarios.buscar_por_chat_id(chat_id)
  end

  def usuarios
    @repositorio_usuarios.all
  end

  def peliculas
    @repositorio_peliculas.all
  end
end
