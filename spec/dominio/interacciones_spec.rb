require 'spec_helper'
require_relative '../../dominio/interacciones'
require_relative '../../dominio/usuario'
require_relative '../../dominio/pelicula'
require_relative '../../dominio/visualizacion'
require_relative '../../dominio/errores'

describe Interacciones do
  let(:repositorio_visualizaciones) { instance_double('RepositorioVisualizaciones') }
  let(:repositorio_calificaciones) { instance_double('RepositorioCalificaciones') }
  let(:interacciones) do
    described_class.new(repositorio_visualizaciones, repositorio_calificaciones)
  end

  let(:usuario) { Usuario.new('juan@test.com', 'Juan', '1001', '@juan') }
  let(:pelicula) { Pelicula.new('P1', 'Inception', 'Acción', 2010) }
  let(:visualizacion) { Visualizacion.new(usuario, pelicula) }

  describe '#registrar_calificacion' do
    it 'registra y guarda una calificacion exitosamente' do
      allow(repositorio_visualizaciones).to receive(:buscar_visualizacion_usuario_codigo)
        .with(usuario, 'P1').and_return(visualizacion)
      allow(repositorio_calificaciones).to receive(:buscar_por_visualizacion)
        .with(visualizacion).and_return(nil)
      allow(repositorio_calificaciones).to receive(:save)

      calificacion = interacciones.registrar_calificacion(usuario, 'P1', 5)

      expect(calificacion.puntaje).to eq(5)
      expect(calificacion.visualizacion).to eq(visualizacion)
      expect(repositorio_calificaciones).to have_received(:save).with(calificacion)
    end

    it 'lanza VisualizacionInexistenteError si el usuario no vio el contenido' do
      allow(repositorio_visualizaciones).to receive(:buscar_visualizacion_usuario_codigo)
        .with(usuario, 'P1').and_return(nil)

      expect do
        interacciones.registrar_calificacion(usuario, 'P1', 5)
      end.to raise_error(VisualizacionInexistenteError)
    end

    it 'lanza CalificacionExistenteError si ya existe una calificacion para esa visualizacion' do
      allow(repositorio_visualizaciones).to receive(:buscar_visualizacion_usuario_codigo)
        .with(usuario, 'P1').and_return(visualizacion)
      calificacion_previa = double('Calificacion')
      allow(repositorio_calificaciones).to receive(:buscar_por_visualizacion)
        .with(visualizacion).and_return(calificacion_previa)

      expect do
        interacciones.registrar_calificacion(usuario, 'P1', 5)
      end.to raise_error(CalificacionExistenteError)
    end
  end

  describe '#reset' do
    it 'elimina todas las calificaciones y visualizaciones' do
      expect(repositorio_calificaciones).to receive(:delete_all)
      expect(repositorio_visualizaciones).to receive(:delete_all)

      interacciones.reset
    end
  end

  describe '#consultar_likes' do
    it 'devuelve los contenidos likeados segun las calificaciones del usuario' do
      otro_usuario = double('Usuario', email: 'otro@test.com')
      calificacion_usuario = double('Calificacion', visualizacion: visualizacion)
      otra_visualizacion = double('Visualizacion', usuario: otro_usuario)
      otra_calificacion = double('Calificacion', visualizacion: otra_visualizacion)
      contenido_likeado = double('Contenido likeado')
      contenido_no_likeado = double('Contenido no likeado')
      allow(repositorio_calificaciones).to receive(:all)
        .and_return([calificacion_usuario, otra_calificacion])
      allow(contenido_likeado).to receive(:usuario_dio_like?)
        .with([calificacion_usuario]).and_return(true)
      allow(contenido_no_likeado).to receive(:usuario_dio_like?)
        .with([calificacion_usuario]).and_return(false)

      resultado = interacciones.consultar_likes(
        usuario, [contenido_likeado, contenido_no_likeado]
      )

      expect(resultado).to eq([contenido_likeado])
    end
  end

  describe 'metricas de contenidos' do
    let(:contenido) { double('Contenido', codigo: 'P1') }
    let(:contenido2) { double('Contenido', codigo: 'P2') }
    let(:usuario1) { double('Usuario', email: 'u1@test.com') }
    let(:usuario2) { double('Usuario', email: 'u2@test.com') }

    let(:calif1) { double('Calificacion', visualizacion: double('Vis', usuario: usuario1)) }
    let(:calif2) { double('Calificacion', visualizacion: double('Vis', usuario: usuario2)) }

    before do
      allow(repositorio_calificaciones).to receive(:all).and_return([calif1, calif2])
    end

    describe '#likes_por_contenidos' do
      it 'devuelve mapa de likes para multiples contenidos agrupando una sola vez' do
        allow(contenido).to receive(:usuario_dio_like?).with([calif1]).and_return(true)
        allow(contenido).to receive(:usuario_dio_like?).with([calif2]).and_return(false)

        allow(contenido2).to receive(:usuario_dio_like?).with([calif1]).and_return(false)
        allow(contenido2).to receive(:usuario_dio_like?).with([calif2]).and_return(false)

        likes = interacciones.likes_por_contenidos([contenido, contenido2])

        expect(likes['P1']).to eq(1)
        expect(likes['P2']).to eq(0)
      end
    end

    describe '#metricas_por_contenidos' do
      it 'devuelve mapa de metricas para multiples contenidos agrupando una sola vez' do
        allow(contenido).to receive(:usuario_dio_like?).with([calif1]).and_return(true)
        allow(contenido).to receive(:usuario_dio_like?).with([calif2]).and_return(false)
        allow(contenido).to receive(:usuario_dio_dislike?).with([calif1]).and_return(false)
        allow(contenido).to receive(:usuario_dio_dislike?).with([calif2]).and_return(true)

        allow(contenido2).to receive(:usuario_dio_like?).with([calif1]).and_return(false)
        allow(contenido2).to receive(:usuario_dio_like?).with([calif2]).and_return(false)
        allow(contenido2).to receive(:usuario_dio_dislike?).with([calif1]).and_return(false)
        allow(contenido2).to receive(:usuario_dio_dislike?).with([calif2]).and_return(false)

        metricas = interacciones.metricas_por_contenidos([contenido, contenido2])

        expect(metricas['P1']).to eq({ likes: 1, dislikes: 1 })
        expect(metricas['P2']).to eq({ likes: 0, dislikes: 0 })
      end
    end
  end
end
