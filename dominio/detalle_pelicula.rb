require_relative './detalle_contenido'

class DetallePelicula < DetalleContenido
  def descripcion
    titulo
  end
end
