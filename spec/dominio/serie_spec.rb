require 'spec_helper'
require_relative '../../proveedores/proveedor_fecha_hora_real'
require_relative '../../dominio/calificacion'
require_relative '../../dominio/serie'
require_relative '../../dominio/visualizacion'
require_relative '../../dominio/errores'
require_relative '../../proveedores/proveedor_fecha_hora_fija'

describe Serie do
  let(:proveedor_fecha) { ProveedorFechaHoraReal.new }
  let(:codigo) { 'S1' }
  let(:titulo) { 'Breaking Bad' }
  let(:genero) { 'Drama' }
  let(:anio) { 2008 }

  it 'deberia tener codigo, titulo, genero y anio' do
    serie = Serie.new(codigo, titulo, genero, anio)
    expect(serie.codigo).to eq(codigo)
    expect(serie.titulo).to eq(titulo)
    expect(serie.genero).to eq(genero)
    expect(serie.anio).to eq(anio)
  end

  it 'deberia lanzar DatoInvalidoError si el codigo es nulo o vacio' do
    expect { Serie.new(nil, titulo, genero, anio) }.to raise_error(DatoInvalidoError)
    expect { Serie.new('', titulo, genero, anio) }.to raise_error(DatoInvalidoError)
  end

  it 'deberia lanzar DatoInvalidoError si el titulo es nulo o vacio' do
    expect { Serie.new(codigo, nil, genero, anio) }.to raise_error(DatoInvalidoError)
    expect { Serie.new(codigo, '', genero, anio) }.to raise_error(DatoInvalidoError)
  end

  it 'deberia lanzar DatoInvalidoError si el genero es nulo o	vacio' do
    expect { Serie.new(codigo, titulo, nil, anio) }.to raise_error(DatoInvalidoError)
    expect { Serie.new(codigo, titulo, '', anio) }.to raise_error(DatoInvalidoError)
  end

  it 'deberia lanzar DatoInvalidoError si el anio es nulo o no es un entero' do
    expect { Serie.new(codigo, titulo, genero, nil) }.to raise_error(DatoInvalidoError)
    expect { Serie.new(codigo, titulo, genero, '') }.to raise_error(DatoInvalidoError)
  end

  it 'deberia poder agregar un capitulo a una temporada' do
    serie = Serie.new(codigo, titulo, genero, anio)
    capitulo = Capitulo.new('C1', 1)
    num_temporada = 1
    serie.agregar_capitulo(capitulo, num_temporada, proveedor_fecha.obtener_fecha_hora)
    expect(serie.temporadas[num_temporada].capitulos.values).to include(capitulo)
  end

  it 'deberia lanzar DatoInvalidoError si se intenta agregar un capitulo nulo' do
    serie = Serie.new(codigo, titulo, genero, anio)
    num_temporada = 1
    expect do
      serie.agregar_capitulo(nil, num_temporada, proveedor_fecha.obtener_fecha_hora)
    end.to raise_error(DatoInvalidoError)
  end

  it 'deberia lanzar DatoInvalidoError si se intenta agregar un
   capitulo con codigo existente en la misma temporada' do
    serie = Serie.new(codigo, titulo, genero, anio)
    capitulo = Capitulo.new('C1', 1)
    num_temporada = 1
    serie.agregar_capitulo(capitulo, num_temporada, proveedor_fecha.obtener_fecha_hora)
    capitulo_repetido = Capitulo.new('C1', 1)
    expect do
      serie.agregar_capitulo(capitulo_repetido, num_temporada, proveedor_fecha.obtener_fecha_hora)
    end.to raise_error(DatoInvalidoError)
  end

  describe '#usuario_dio_like?' do
    let(:serie) { described_class.new(codigo, titulo, genero, anio) }

    def crear_calificacion_serie(cod_capitulo, puntaje, num_temporada = 1)
      capitulo = Capitulo.new(cod_capitulo, 1)
      serie.agregar_capitulo(capitulo, num_temporada, proveedor_fecha.obtener_fecha_hora)
      usuario = double('Usuario', email: 'u@test.com')
      visualizacion = Visualizacion.new(usuario, capitulo)
      Calificacion.new(visualizacion, puntaje)
    end

    it 'es false si el usuario califico menos de 5 capitulos aunque todos tengan 5' do
      calificaciones = (1..4).map { |i| crear_calificacion_serie("CAP#{i}", 5) }

      expect(serie.usuario_dio_like?(calificaciones)).to be false
    end

    it 'es true si califico al menos 5 capitulos y el promedio es mayor o igual a 4.0' do
      calificaciones = [
        crear_calificacion_serie('CAP1', 4),
        crear_calificacion_serie('CAP2', 4),
        crear_calificacion_serie('CAP3', 5),
        crear_calificacion_serie('CAP4', 5),
        crear_calificacion_serie('CAP5', 4)
      ]

      expect(serie.usuario_dio_like?(calificaciones)).to be true
    end

    it 'ignora calificaciones de capitulos que no pertenecen a esta serie' do
      calificaciones_propias = (1..4).map { |i| crear_calificacion_serie("CAP#{i}", 5) }
      contenido_ajeno = double('Contenido', codigo: 'CAP_AJENO')
      usuario = double('Usuario', email: 'u@test.com')
      vis_ajena = Visualizacion.new(usuario, contenido_ajeno)
      calificacion_ajena = Calificacion.new(vis_ajena, 5)

      calificaciones = calificaciones_propias + [calificacion_ajena]

      expect(serie.usuario_dio_like?(calificaciones)).to be false
    end

    it 'es false si califico al menos 5 capitulos pero el promedio es menor a 4.0' do
      calificaciones = [
        crear_calificacion_serie('CAP1', 3),
        crear_calificacion_serie('CAP2', 4),
        crear_calificacion_serie('CAP3', 4),
        crear_calificacion_serie('CAP4', 3),
        crear_calificacion_serie('CAP5', 4)
      ]

      expect(serie.usuario_dio_like?(calificaciones)).to be false
    end
  end

  describe '#usuario_dio_dislike?' do
    let(:serie) { described_class.new(codigo, titulo, genero, anio) }

    def crear_calificacion_serie(cod_capitulo, puntaje, num_temporada = 1)
      capitulo = Capitulo.new(cod_capitulo, 1)
      serie.agregar_capitulo(capitulo, num_temporada, proveedor_fecha.obtener_fecha_hora)
      usuario = double('Usuario', email: 'u@test.com')
      visualizacion = Visualizacion.new(usuario, capitulo)
      Calificacion.new(visualizacion, puntaje)
    end

    it 'es false si el usuario califico menos de 5 capitulos aunque todos tengan 1' do
      calificaciones = (1..4).map { |i| crear_calificacion_serie("CAP#{i}", 1) }

      expect(serie.usuario_dio_dislike?(calificaciones)).to be false
    end

    it 'es true si califico al menos 5 capitulos y el promedio es menor o igual a 2.0' do
      calificaciones = [
        crear_calificacion_serie('CAP1', 1),
        crear_calificacion_serie('CAP2', 2),
        crear_calificacion_serie('CAP3', 2),
        crear_calificacion_serie('CAP4', 1),
        crear_calificacion_serie('CAP5', 2)
      ]

      expect(serie.usuario_dio_dislike?(calificaciones)).to be true
    end

    it 'ignora calificaciones de capitulos que no pertenecen a esta serie' do
      calificaciones_propias = (1..4).map { |i| crear_calificacion_serie("CAP#{i}", 1) }
      contenido_ajeno = double('Contenido', codigo: 'CAP_AJENO')
      usuario = double('Usuario', email: 'u@test.com')
      vis_ajena = Visualizacion.new(usuario, contenido_ajeno)
      calificacion_ajena = Calificacion.new(vis_ajena, 1)

      calificaciones = calificaciones_propias + [calificacion_ajena]

      expect(serie.usuario_dio_dislike?(calificaciones)).to be false
    end

    it 'es false si califico al menos 5 capitulos pero el promedio es mayor a 2.0' do
      calificaciones = [
        crear_calificacion_serie('CAP1', 3),
        crear_calificacion_serie('CAP2', 2),
        crear_calificacion_serie('CAP3', 3),
        crear_calificacion_serie('CAP4', 2),
        crear_calificacion_serie('CAP5', 3)
      ]

      expect(serie.usuario_dio_dislike?(calificaciones)).to be false
    end
  end

  describe '#totalmente_visualizada_por?' do
    let(:serie) { described_class.new(codigo, titulo, genero, anio) }

    before do
      serie.agregar_capitulo(Capitulo.new('CAP1', 1), 1, proveedor_fecha.obtener_fecha_hora)
      serie.agregar_capitulo(Capitulo.new('CAP2', 2), 1, proveedor_fecha.obtener_fecha_hora)
      serie.agregar_capitulo(Capitulo.new('CAP3', 1), 2, proveedor_fecha.obtener_fecha_hora)
    end

    it 'es true si todos sus capitulos de todas las temporadas fueron visualizados' do
      expect(serie.totalmente_visualizada_por?(%w[CAP1 CAP2 CAP3 CAP4])).to be true
    end

    it 'es false si le quedan capitulos sin visualizar en alguna temporada' do
      expect(serie.totalmente_visualizada_por?(%w[CAP1 CAP2])).to be false
    end

    it 'es false si no visualizo ningun capitulo' do
      expect(serie.totalmente_visualizada_por?([])).to be false
    end
  end

  describe '#contiene?' do
    let(:serie) { described_class.new(codigo, titulo, genero, anio) }

    before do
      serie.agregar_capitulo(Capitulo.new('CAP1', 1), 2, proveedor_fecha.obtener_fecha_hora)
    end

    it 'es true si el codigo pertenece a un capitulo de alguna temporada' do
      expect(serie.contiene?('CAP1')).to be true
    end

    it 'es false si el codigo no pertenece a ningun capitulo' do
      expect(serie.contiene?('CAP9')).to be false
    end
  end

  describe '#detalle' do
    let(:serie) { described_class.new(codigo, titulo, genero, anio) }

    it 'devuelve el detalle del capitulo con su temporada' do
      serie.agregar_capitulo(Capitulo.new('CAP1', 3), 2, proveedor_fecha.obtener_fecha_hora)

      detalle = serie.detalle('CAP1')

      expect(detalle.titulo).to eq('Breaking Bad')
      expect(detalle.capitulo).to eq(3)
      expect(detalle.temporada).to eq(2)
      expect(detalle.descripcion).to eq('el capítulo 3 de la temporada 2 de Breaking Bad')
    end
  end

  it 'deberia actualizar su fecha al agregar un capitulo nuevo' do
    fecha_antigua = Time.new(2026, 1, 1, 10, 0)
    fecha_reciente = Time.new(2026, 6, 1, 12, 0)
    proveedor_fecha = ProveedorFechaHoraFija.new(fecha_antigua)
    serie = Serie.new(codigo, titulo, genero, anio)

    serie.agregar_capitulo(Capitulo.new('C1', 1), 1, proveedor_fecha.obtener_fecha_hora)
    expect(serie.fecha_hora_actualizacion).to eq(fecha_antigua)

    proveedor_fecha.fecha_hora = fecha_reciente
    serie.agregar_capitulo(Capitulo.new('C2', 2), 1, proveedor_fecha.obtener_fecha_hora)

    expect(serie.fecha_hora_actualizacion).to eq(fecha_reciente)
  end
end
