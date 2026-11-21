require_relative '../dominio/proveedor_clima'
require_relative '../dominio/pronostico'

class ProveedorClimaMock < ProveedorClima
  PROBABILIDADES_POR_SITUACION = {
    lluvia_3_dias: [70, 70, 70],
    lluvia_2_dias: [70, 70, 0],
    lluvia_hoy: [70, 0, 0],
    despejado: [0, 0, 0]
  }.freeze

  def initialize
    super()
    @pronostico = Pronostico.new(0, 0, 0)
  end

  def forzar(situacion)
    clave = situacion.to_s.to_sym
    prob = PROBABILIDADES_POR_SITUACION.fetch(clave)
    @pronostico = Pronostico.new(prob[0], prob[1], prob[2])
  end

  def obtener_pronostico
    @pronostico
  end
end
