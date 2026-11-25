require 'spec_helper'
require_relative '../../proveedores/proveedor_fecha_hora_real'
require_relative '../../dominio/calificacion'
require_relative '../../dominio/miniserie'
require_relative '../../dominio/visualizacion'
require_relative '../../dominio/errores'
require_relative '../../proveedores/proveedor_fecha_hora_fija'

describe Miniserie do
  let(:proveedor_fecha) { ProveedorFechaHoraReal.new }
  let(:codigo) { 'MS1' }
  let(:titulo) { 'Chernobyl' }
  let(:genero) { 'Drama' }
  let(:anio) { 2016 }

  it 'deberia tener codigo, titulo, genero y anio' do
    miniserie = Miniserie.new(codigo, titulo, genero, anio)
    expect(miniserie.codigo).to eq(codigo)
    expect(miniserie.titulo).to eq(titulo)
    expect(miniserie.genero).to eq(genero)
    expect(miniserie.anio).to eq(anio)
  end

  it 'deberia lanzar DatoInvalidoError si el codigo es nulo o vacio' do
    expect { Miniserie.new(nil, titulo, genero, anio) }.to raise_error(DatoInvalidoError)
    expect { Miniserie.new('', titulo, genero, anio) }.to raise_error(DatoInvalidoError)
  end

  it 'deberia lanzar DatoInvalidoError si el titulo es nulo o vacio' do
    expect { Miniserie.new(codigo, nil, genero, anio) }.to raise_error(DatoInvalidoError)
    expect { Miniserie.new(codigo, '', genero, anio) }.to raise_error(DatoInvalidoError)
  end

  it 'deberia lanzar DatoInvalidoError si el genero es nulo o vacio' do
    expect { Miniserie.new(codigo, titulo, nil, anio) }.to raise_error(DatoInvalidoError)
    expect { Miniserie.new(codigo, titulo, '', anio) }.to raise_error(DatoInvalidoError)
  end

  it 'deberia lanzar DatoInvalidoError si el anio es nulo o no es un entero' do
    expect { Miniserie.new(codigo, titulo, genero, nil) }.to raise_error(DatoInvalidoError)
    expect { Miniserie.new(codigo, titulo, genero, '') }.to raise_error(DatoInvalidoError)
  end

  describe '#usuario_dio_like?' do
    let(:miniserie) { described_class.new(codigo, titulo, genero, anio) }

    def crear_calificacion_capitulo(cod_capitulo, puntaje)
      capitulo = Capitulo.new(cod_capitulo, 1)
      unless miniserie.capitulos.key?(cod_capitulo)
        miniserie.agregar_capitulo(capitulo, proveedor_fecha.obtener_fecha_hora)
      end
      usuario = double('Usuario', email: 'u@test.com')
      visualizacion = Visualizacion.new(usuario, capitulo)
      Calificacion.new(visualizacion, puntaje)
    end

    it 'es false si el usuario califico menos de 2 capitulos aunque tenga un 5' do
      calificacion_cinco = crear_calificacion_capitulo('CAP1', 5)

      expect(miniserie.usuario_dio_like?([calificacion_cinco])).to be false
    end

    it 'es true si califico al menos 2 capitulos y el promedio es mayor o igual a 4.0' do
      calificacion_cinco = crear_calificacion_capitulo('CAP1', 5)
      calificacion_cuatro = crear_calificacion_capitulo('CAP2', 4)

      expect(miniserie.usuario_dio_like?([calificacion_cinco, calificacion_cuatro])).to be true
    end

    it 'ignora calificaciones de capitulos que no pertenecen a esta miniserie' do
      calificacion_propia = crear_calificacion_capitulo('CAP1', 5)
      contenido_ajeno = double('Contenido', codigo: 'CAP_AJENO')
      usuario = double('Usuario', email: 'u@test.com')
      vis_ajena = Visualizacion.new(usuario, contenido_ajeno)
      calificacion_ajena = Calificacion.new(vis_ajena, 5)

      expect(miniserie.usuario_dio_like?([calificacion_propia, calificacion_ajena])).to be false
    end

    it 'es false si califico al menos 2 capitulos pero el promedio es menor a 4.0' do
      calificacion_tres = crear_calificacion_capitulo('CAP1', 3)
      calificacion_cuatro = crear_calificacion_capitulo('CAP2', 4)

      expect(miniserie.usuario_dio_like?([calificacion_tres, calificacion_cuatro])).to be false
    end
  end

  describe '#usuario_dio_dislike?' do
    let(:miniserie) { described_class.new(codigo, titulo, genero, anio) }

    def crear_calificacion_capitulo(cod_capitulo, puntaje)
      capitulo = Capitulo.new(cod_capitulo, 1)
      unless miniserie.capitulos.key?(cod_capitulo)
        miniserie.agregar_capitulo(capitulo, proveedor_fecha.obtener_fecha_hora)
      end
      usuario = double('Usuario', email: 'u@test.com')
      visualizacion = Visualizacion.new(usuario, capitulo)
      Calificacion.new(visualizacion, puntaje)
    end

    it 'es false si el usuario califico menos de 2 capitulos aunque tenga un 1' do
      calificacion_uno = crear_calificacion_capitulo('CAP1', 1)

      expect(miniserie.usuario_dio_dislike?([calificacion_uno])).to be false
    end

    it 'es true si califico al menos 2 capitulos y el promedio es menor o igual a 2.0' do
      calificacion_uno = crear_calificacion_capitulo('CAP1', 1)
      calificacion_dos = crear_calificacion_capitulo('CAP2', 2)

      expect(miniserie.usuario_dio_dislike?([calificacion_uno, calificacion_dos])).to be true
    end

    it 'ignora calificaciones de capitulos que no pertenecen a esta miniserie' do
      calificacion_propia = crear_calificacion_capitulo('CAP1', 1)
      contenido_ajeno = double('Contenido', codigo: 'CAP_AJENO')
      usuario = double('Usuario', email: 'u@test.com')
      vis_ajena = Visualizacion.new(usuario, contenido_ajeno)
      calificacion_ajena = Calificacion.new(vis_ajena, 1)

      expect(miniserie.usuario_dio_dislike?([calificacion_propia, calificacion_ajena])).to be false
    end

    it 'es false si califico al menos 2 capitulos pero el promedio es mayor a 2.0' do
      calificacion_tres = crear_calificacion_capitulo('CAP1', 3)
      calificacion_dos = crear_calificacion_capitulo('CAP2', 2)

      expect(miniserie.usuario_dio_dislike?([calificacion_tres, calificacion_dos])).to be false
    end
  end

  describe '#totalmente_visualizada_por?' do
    let(:miniserie) { described_class.new(codigo, titulo, genero, anio) }
    let(:capitulo_uno) { Capitulo.new('CAP1', 1) }
    let(:capitulo_dos) { Capitulo.new('CAP2', 2) }

    before do
      miniserie.agregar_capitulo(capitulo_uno, proveedor_fecha.obtener_fecha_hora)
      miniserie.agregar_capitulo(capitulo_dos, proveedor_fecha.obtener_fecha_hora)
    end

    it 'es true si todos sus capitulos fueron visualizados' do
      expect(miniserie.totalmente_visualizada_por?(%w[CAP1 CAP2 CAP3])).to be true
    end

    it 'es false si le quedan capitulos sin visualizar' do
      expect(miniserie.totalmente_visualizada_por?(%w[CAP1])).to be false
    end

    it 'es false si no visualizo ningun capitulo' do
      expect(miniserie.totalmente_visualizada_por?([])).to be false
    end
  end
  describe '#contiene?' do
    let(:miniserie) { described_class.new(codigo, titulo, genero, anio) }

    before do
      miniserie.agregar_capitulo(Capitulo.new('CAP1', 1), proveedor_fecha.obtener_fecha_hora)
    end

    it 'es true si el codigo pertenece a uno de sus capitulos' do
      expect(miniserie.contiene?('CAP1')).to be true
    end

    it 'es false si el codigo no pertenece a ninguno de sus capitulos' do
      expect(miniserie.contiene?('CAP9')).to be false
    end
  end

  describe '#detalle' do
    let(:miniserie) { described_class.new(codigo, titulo, genero, anio) }

    it 'devuelve el detalle del capitulo de la miniserie' do
      miniserie.agregar_capitulo(Capitulo.new('CAP1', 1), proveedor_fecha.obtener_fecha_hora)

      detalle = miniserie.detalle('CAP1')

      expect(detalle.titulo).to eq('Chernobyl')
      expect(detalle.capitulo).to eq(1)
      expect(detalle.descripcion).to eq('el capítulo 1 de Chernobyl')
    end
  end

  it 'deberia actualizar su fecha al agregar un capitulo nuevo' do
    fecha_antigua = Time.new(2026, 1, 1, 10, 0)
    fecha_reciente = Time.new(2026, 6, 1, 12, 0)
    proveedor_fecha = ProveedorFechaHoraFija.new(fecha_antigua)
    miniserie = Miniserie.new(codigo, titulo, genero, anio)

    miniserie.agregar_capitulo(Capitulo.new('C1', 1), proveedor_fecha.obtener_fecha_hora)
    expect(miniserie.fecha_hora_actualizacion).to eq(fecha_antigua)

    proveedor_fecha.fecha_hora = fecha_reciente
    miniserie.agregar_capitulo(Capitulo.new('C2', 2), proveedor_fecha.obtener_fecha_hora)

    expect(miniserie.fecha_hora_actualizacion).to eq(fecha_reciente)
  end
end
