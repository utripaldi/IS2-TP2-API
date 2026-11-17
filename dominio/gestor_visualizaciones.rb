require_relative './errores'
require_relative './mensajes'
require_relative './visualizacion'

class GestorVisualizaciones
  def initialize(repositorio_usuarios, catalogo, repositorio_visualizaciones, notificador)
    @repositorio_usuarios = repositorio_usuarios
    @catalogo = catalogo
    @repositorio_visualizaciones = repositorio_visualizaciones
    @notificador = notificador
  end

  def registrar(email, codigo)
    usuario = @repositorio_usuarios.buscar_por_email(email)
    raise UsuarioInexistenteError unless usuario

    contenido = @catalogo.buscar_contenido(codigo)
    raise ContenidoInexistenteError unless contenido

    registrar_visualizacion(usuario, contenido, codigo)
  end

  private

  def registrar_visualizacion(usuario, contenido, codigo)
    elemento = contenido.elemento_visualizado(codigo)
    visualizacion = Visualizacion.new(usuario, elemento)
    @repositorio_visualizaciones.save(visualizacion)
    mensaje = Mensajes.registro_visualizacion(usuario, contenido.detalle(codigo).descripcion)
    @notificador.notificar_visualizacion(usuario, mensaje, elemento.codigo)
    visualizacion
  end
end
