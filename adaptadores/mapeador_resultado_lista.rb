class MapeadorResultadoLista
  def self.to_json(resultado)
    contenido = resultado.contenido
    respuesta = {
      codigo: contenido.codigo,
      titulo: contenido.titulo,
      tipo: contenido.tipo,
      cantidad: resultado.cantidad
    }
    respuesta[:agregado] = resultado.agregado? if resultado.respond_to?(:agregado?)
    respuesta
  end
end
