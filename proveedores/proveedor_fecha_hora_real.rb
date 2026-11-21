require_relative '../dominio/proveedor_fecha_hora'

class ProveedorFechaHoraReal < ProveedorFechaHora
  def obtener_fecha_hora
    Time.now
  end
end
