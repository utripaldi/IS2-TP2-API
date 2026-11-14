require_relative './errores'
require_relative './mensajes'
require_relative './visualizacion'

class GestorVisualizaciones
  def initialize(repositorio_usuarios, repositorio_peliculas, # rubocop:disable Metrics/ParameterLists
                 repositorio_miniseries, repositorio_series,
                 repositorio_visualizaciones, notificador)
    @repositorio_usuarios = repositorio_usuarios
    @repositorio_peliculas = repositorio_peliculas
    @repositorio_miniseries = repositorio_miniseries
    @repositorio_series = repositorio_series
    @repositorio_visualizaciones = repositorio_visualizaciones
    @notificador = notificador
  end

  def registrar(email, codigo)
    usuario = @repositorio_usuarios.buscar_por_email(email)
    raise UsuarioInexistenteError unless usuario

    visualizacion = registrar_pelicula(usuario, codigo) ||
                    registrar_miniserie(usuario, codigo) ||
                    registrar_serie(usuario, codigo)
    raise ContenidoInexistenteError unless visualizacion

    visualizacion
  end

  private

  def registrar_pelicula(usuario, codigo)
    pelicula = @repositorio_peliculas.buscar_por_codigo(codigo)
    return unless pelicula

    mensaje = Mensajes.registro_visualizacion_pelicula(usuario, pelicula)
    guardar_y_notificar(usuario, pelicula, mensaje)
  end

  def registrar_miniserie(usuario, codigo)
    @repositorio_miniseries.all.each do |miniserie|
      capitulo = miniserie.capitulos[codigo.to_s]
      next unless capitulo

      mensaje = Mensajes.registro_visualizacion_miniserie(usuario, miniserie, capitulo)
      return guardar_y_notificar(usuario, capitulo, mensaje)
    end
    nil
  end

  def registrar_serie(usuario, codigo)
    @repositorio_series.all.each do |serie|
      serie.temporadas.each_value do |temporada|
        capitulo = temporada.capitulos[codigo.to_s]
        next unless capitulo

        mensaje = Mensajes.registro_visualizacion_serie(usuario, serie, temporada, capitulo)
        return guardar_y_notificar(usuario, capitulo, mensaje)
      end
    end
    nil
  end

  def guardar_y_notificar(usuario, contenido, mensaje)
    visualizacion = Visualizacion.new(usuario, contenido)
    @repositorio_visualizaciones.save(visualizacion)
    @notificador.notificar_visualizacion(usuario, mensaje, contenido.codigo)
    visualizacion
  end
end
