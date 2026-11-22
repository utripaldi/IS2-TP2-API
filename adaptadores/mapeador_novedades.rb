class MapeadorNovedades
  def self.to_json(novedades)
    novedades.map do |contenido|
      {
        codigo: contenido.codigo,
        titulo: contenido.titulo,
        anio: contenido.anio,
        tipo: contenido.tipo
      }
    end
  end
end
