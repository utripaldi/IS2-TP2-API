require_relative './abstract_repository'

class RepositorioPeliculas < AbstractRepository
  self.table_name = :peliculas
  self.model_class = 'Pelicula'

  def buscar_por_codigo(codigo)
    pelicula = dataset.first(codigo: codigo.to_s)
    pelicula.nil? ? nil : load_object(pelicula)
  end

  protected

  def load_object(a_hash)
    pelicula = Pelicula.new(a_hash[:codigo], a_hash[:titulo], a_hash[:genero], a_hash[:anio])
    pelicula.id = a_hash[:id]
    pelicula.actualizar_fecha_hora(a_hash[:fecha_hora_actualizacion])
    pelicula
  end

  def changeset(pelicula)
    {
      codigo: pelicula.codigo,
      titulo: pelicula.titulo,
      genero: pelicula.genero,
      anio: pelicula.anio,
      fecha_hora_actualizacion: pelicula.fecha_hora_actualizacion
    }
  end
end
