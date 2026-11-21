require_relative '../dominio/proveedor_fecha_hora'

class ProveedorFechaHoraReal < ProveedorFechaHora
  def hoy
    Time.now
  end
end
