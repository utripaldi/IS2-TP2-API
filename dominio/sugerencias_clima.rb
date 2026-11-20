require_relative './estrategia_sugerencias'
require_relative '../proveedores/proveedor_clima'
require_relative './errores'

class SugerenciasClima < EstrategiaSugerencias
  attr_accessor :proveedor_clima

  def initialize(catalogo, repositorio_visualizaciones, proveedor_clima)
    super(catalogo, repositorio_visualizaciones)
    @proveedor_clima = proveedor_clima
  end

  def sugerir(usuario, limite = nil)
    pronostico = @proveedor_clima.obtener_pronostico
    tipo_clase = pronostico.tipo_recomendado
    candidatos = contenidos_elegibles(usuario).select { |c| c.is_a?(tipo_clase) }

    sugerencias = candidatos.map do |c|
      {
        codigo: c.codigo,
        titulo: c.titulo,
        tipo: c.tipo,
        clima: pronostico.situacion
      }
    end

    limite ? sugerencias.first(limite) : sugerencias
  rescue ErrorConsultaClima
    []
  end
end
