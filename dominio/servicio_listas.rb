require_relative './errores'
require_relative './lista'
require_relative './resultado_agregar_lista'

class ServicioListas
  def initialize(repositorio_usuarios, catalogo, repositorio_listas)
    @repositorio_usuarios = repositorio_usuarios
    @catalogo = catalogo
    @repositorio_listas = repositorio_listas
  end

  def agregar_a_mi_lista(email, titulo)
    usuario = @repositorio_usuarios.buscar_por_email(email)
    raise UsuarioInexistenteError if usuario.nil?

    contenido = @catalogo.buscar_por_titulo(titulo)
    raise ContenidoInexistenteError if contenido.nil?

    lista = @repositorio_listas.buscar_por_usuario(usuario)
    agregado = lista.agregar(contenido)
    @repositorio_listas.save(lista) if agregado
    ResultadoAgregarLista.new(contenido, lista.cantidad, agregado)
  end

  def obtener_lista(email)
    usuario = @repositorio_usuarios.buscar_por_email(email)
    raise UsuarioInexistenteError if usuario.nil?

    @repositorio_listas.buscar_por_usuario(usuario)
  end

  def reset
    @repositorio_listas&.delete_all
  end
end
