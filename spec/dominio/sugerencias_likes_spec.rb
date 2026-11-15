require 'spec_helper'
require_relative '../../dominio/sugerencias_likes'

describe SugerenciasLikes do
  let(:catalogo) { instance_double('Catalogo') }
  let(:repositorio_visualizaciones) { instance_double('RepositorioVisualizaciones') }
  let(:repositorio_calificaciones) { instance_double('RepositorioCalificaciones') }
  let(:usuario) { double('Usuario', email: 'juan@test.com') }

  let(:sugerencias_likes) do
    described_class.new(catalogo, repositorio_visualizaciones, repositorio_calificaciones)
  end

  it 'devuelve lista vacia si el catalogo no tiene contenidos' do
    allow(repositorio_visualizaciones).to receive(:buscar_por_usuario).with(usuario).and_return([])
    allow(catalogo).to receive(:todos_los_contenidos).and_return([])
    allow(repositorio_calificaciones).to receive(:all).and_return([])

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
    allow(peli_no_vista).to receive(:usuario_dio_like?).and_return(true)

    allow(catalogo).to receive(:todos_los_contenidos).and_return([peli_vista, peli_no_vista])

    otro_usr = double('User', email: 'otro@test.com')
    calif_otro = double('Calificacion', visualizacion: double('Vis', usuario: otro_usr))
    allow(repositorio_calificaciones).to receive(:all).and_return([calif_otro])

    sugerencias = sugerencias_likes.sugerir(usuario)
    expect(sugerencias.size).to eq(1)
    expect(sugerencias.first[:titulo]).to eq('Matrix')
    expect(sugerencias.first[:likes]).to eq(1)
  end

  it 'ordena sugerencias por cantidad de likes de mayor a menor y permite limitar' do
    allow(repositorio_visualizaciones).to receive(:buscar_por_usuario).with(usuario).and_return([])

    contenidos = (1..6).map do |i|
      contenido = double("Contenido_#{i}", codigo: "C#{i}", titulo: "Titulo #{i}")
      allow(contenido).to receive(:totalmente_visualizada_por?).and_return(false)
      contenido
    end

    allow(catalogo).to receive(:todos_los_contenidos).and_return(contenidos)

    usuarios_likers = (1..6).map { |i| double("User_#{i}", email: "user#{i}@test.com") }
    calificaciones = usuarios_likers.map do |usr|
      double('Calificacion', visualizacion: double('Vis', usuario: usr))
    end
    allow(repositorio_calificaciones).to receive(:all).and_return(calificaciones)

    contenidos.each_with_index do |c, idx|
      likes_count = idx + 1
      allow(c).to receive(:usuario_dio_like?) do |califs_usr|
        usr_idx = usuarios_likers.index(califs_usr.first.visualizacion.usuario)
        usr_idx < likes_count
      end
    end

    sugerencias = sugerencias_likes.sugerir(usuario, 5)

    titulos_esperados = ['Titulo 6', 'Titulo 5', 'Titulo 4', 'Titulo 3', 'Titulo 2']
    expect(sugerencias.size).to eq(5)
    expect(sugerencias.map { |s| s[:titulo] }).to eq(titulos_esperados)
    expect(sugerencias.map { |s| s[:likes] }).to eq([6, 5, 4, 3, 2])
  end
end
