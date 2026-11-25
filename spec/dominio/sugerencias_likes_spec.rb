require 'spec_helper'
require_relative '../../dominio/sugerencias_likes'
require_relative '../../dominio/metricas_contenidos'

describe SugerenciasLikes do
  def metricas_con(likes_por_codigo)
    likes_por_codigo.each_with_object(MetricasContenidos.new) do |(codigo, likes), metricas|
      metricas.agregar(MetricaContenido.new(codigo, likes: likes))
    end
  end

  let(:catalogo) { instance_double('Catalogo') }
  let(:repositorio_visualizaciones) { instance_double('RepositorioVisualizaciones') }
  let(:interacciones) { instance_double('Interacciones') }
  let(:usuario) { double('Usuario', email: 'juan@test.com') }

  let(:sugerencias_likes) do
    described_class.new(catalogo, repositorio_visualizaciones, interacciones)
  end

  it 'devuelve lista vacia si el catalogo no tiene contenidos' do
    allow(repositorio_visualizaciones).to receive(:buscar_por_usuario).with(usuario).and_return([])
    allow(catalogo).to receive(:todos_los_contenidos).and_return([])
    allow(interacciones).to receive(:metricas_por_contenidos).with([])
                                                             .and_return(MetricasContenidos.new)

    expect(sugerencias_likes.sugerir(usuario)).to eq([])
  end

  it 'descarta contenidos totalmente visualizados por el usuario' do
    vis_usuario = [double('Visualizacion', contenido: double('Contenido', codigo: 'P1'))]
    allow(repositorio_visualizaciones).to receive(:buscar_por_usuario).with(usuario)
                                                                      .and_return(vis_usuario)

    peli_vista = double('PeliculaVista', codigo: 'P1', titulo: 'Inception')
    allow(peli_vista).to receive(:totalmente_visualizada_por?).with(['P1']).and_return(true)

    peli_no_vista = double('PeliculaNoVista', codigo: 'P2', titulo: 'Matrix')
    allow(peli_no_vista).to receive(:totalmente_visualizada_por?).with(['P1']).and_return(false)

    allow(catalogo).to receive(:todos_los_contenidos).and_return([peli_vista, peli_no_vista])
    allow(interacciones).to receive(:metricas_por_contenidos).with([peli_no_vista])
                                                             .and_return(metricas_con('P2' => 1))

    sugerencias = sugerencias_likes.sugerir(usuario)
    expect(sugerencias.size).to eq(1)
    expect(sugerencias.first).to be_a(SugerenciaLikes)
    expect(sugerencias.first.titulo).to eq('Matrix')
    expect(sugerencias.first.likes).to eq(1)
  end

  it 'ordena sugerencias por cantidad de likes de mayor a menor y permite limitar' do
    allow(repositorio_visualizaciones).to receive(:buscar_por_usuario).with(usuario).and_return([])

    contenidos = (1..6).map do |i|
      contenido = double("Contenido_#{i}", codigo: "C#{i}", titulo: "Titulo #{i}")
      allow(contenido).to receive(:totalmente_visualizada_por?).and_return(false)
      contenido
    end

    allow(catalogo).to receive(:todos_los_contenidos).and_return(contenidos)

    likes_mock = { 'C1' => 1, 'C2' => 2, 'C3' => 3, 'C4' => 4, 'C5' => 5, 'C6' => 6 }
    allow(interacciones).to receive(:metricas_por_contenidos).with(contenidos)
                                                             .and_return(metricas_con(likes_mock))

    sugerencias = sugerencias_likes.sugerir(usuario, 5)

    titulos_esperados = ['Titulo 6', 'Titulo 5', 'Titulo 4', 'Titulo 3', 'Titulo 2']
    expect(sugerencias.size).to eq(5)
    expect(sugerencias.map(&:titulo)).to eq(titulos_esperados)
    expect(sugerencias.map(&:likes)).to eq([6, 5, 4, 3, 2])
  end
end
