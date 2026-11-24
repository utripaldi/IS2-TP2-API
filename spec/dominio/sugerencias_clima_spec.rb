require 'spec_helper'
require_relative '../../dominio/sugerencias_clima'
require_relative '../../proveedores/proveedor_clima_mock'
require_relative '../../dominio/pelicula'
require_relative '../../dominio/miniserie'
require_relative '../../dominio/serie'

describe SugerenciasClima do
  let(:catalogo) { instance_double('Catalogo') }
  let(:repositorio_visualizaciones) { instance_double('RepositorioVisualizaciones') }
  let(:proveedor_clima) { ProveedorClimaMock.new }
  let(:usuario) { double('Usuario', email: 'juan@test.com') }

  let(:pelicula) { Pelicula.new('P1', 'Inception', 'Ciencia Ficción', 2010) }
  let(:miniserie) { Miniserie.new('MS1', 'Chernobyl', 'Drama', 2019) }
  let(:serie) { Serie.new('S1', 'Breaking Bad', 'Drama', 2008) }

  subject(:sugerencias_clima) do
    described_class.new(catalogo, repositorio_visualizaciones, proveedor_clima)
  end

  before(:each) do
    allow(repositorio_visualizaciones).to receive(:buscar_por_usuario).with(usuario).and_return([])
    allow(catalogo).to receive(:todos_los_contenidos).and_return([pelicula, miniserie, serie])
  end

  it 'sugiere peliculas cuando el pronostico indica lluvia hoy' do
    proveedor_clima.forzar(:lluvia_hoy)
    sugerencias = sugerencias_clima.sugerir(usuario)

    expect(sugerencias.size).to eq(1)
    expect(sugerencias.first).to be_a(SugerenciaClima)
    expect(sugerencias.first.titulo).to eq('Inception')
    expect(sugerencias.first.tipo).to eq(:pelicula)
    expect(sugerencias.first.clima).to eq(:lluvia_hoy)
  end

  it 'sugiere miniseries cuando el pronostico indica lluvia dos dias' do
    proveedor_clima.forzar(:lluvia_2_dias)
    sugerencias = sugerencias_clima.sugerir(usuario)

    expect(sugerencias.size).to eq(1)
    expect(sugerencias.first).to be_a(SugerenciaClima)
    expect(sugerencias.first.titulo).to eq('Chernobyl')
    expect(sugerencias.first.tipo).to eq(:miniserie)
    expect(sugerencias.first.clima).to eq(:lluvia_2_dias)
  end

  it 'sugiere series cuando el pronostico indica lluvia tres dias' do
    proveedor_clima.forzar(:lluvia_3_dias)
    sugerencias = sugerencias_clima.sugerir(usuario)

    expect(sugerencias.size).to eq(1)
    expect(sugerencias.first).to be_a(SugerenciaClima)
    expect(sugerencias.first.titulo).to eq('Breaking Bad')
    expect(sugerencias.first.tipo).to eq(:serie)
    expect(sugerencias.first.clima).to eq(:lluvia_3_dias)
  end

  it 'sugiere peliculas cuando el pronostico indica despejado' do
    proveedor_clima.forzar(:despejado)
    sugerencias = sugerencias_clima.sugerir(usuario)

    expect(sugerencias.size).to eq(1)
    expect(sugerencias.first).to be_a(SugerenciaClima)
    expect(sugerencias.first.titulo).to eq('Inception')
    expect(sugerencias.first.tipo).to eq(:pelicula)
    expect(sugerencias.first.clima).to eq(:despejado)
  end

  it 'no sugiere contenidos que el usuario ya vio totalmente' do
    vis_usuario = [double('Visualizacion', contenido: double('Contenido', codigo: 'P1'))]
    allow(repositorio_visualizaciones).to receive(:buscar_por_usuario).with(usuario)
                                                                      .and_return(vis_usuario)
    proveedor_clima.forzar(:despejado)
    sugerencias = sugerencias_clima.sugerir(usuario)

    expect(sugerencias).to be_empty
  end

  it 'limita la cantidad de sugerencias al limite indicado' do
    peliculas = (1..7).map do |i|
      Pelicula.new("P#{i}", "Peli #{i}", 'Acción', 2020)
    end
    allow(catalogo).to receive(:todos_los_contenidos).and_return(peliculas)
    proveedor_clima.forzar(:despejado)

    sugerencias = sugerencias_clima.sugerir(usuario, 5)
    expect(sugerencias.size).to eq(5)
  end

  it 'devuelve lista vacia si no hay contenidos del tipo solicitado en el catalogo' do
    allow(catalogo).to receive(:todos_los_contenidos).and_return([pelicula])
    proveedor_clima.forzar(:lluvia_3_dias)

    expect(sugerencias_clima.sugerir(usuario)).to be_empty
  end

  it 'devuelve lista vacia si el proveedor de clima falla' do
    allow(proveedor_clima).to receive(:obtener_pronostico)
      .and_raise(ErrorConsultaClima)

    expect(sugerencias_clima.sugerir(usuario)).to eq([])
  end
end
