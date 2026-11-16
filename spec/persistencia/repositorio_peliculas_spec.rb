require 'integration_helper'
require_relative '../../dominio/pelicula'
require_relative '../../persistencia/repositorio_peliculas'

describe RepositorioPeliculas do
  let(:repositorio) { RepositorioPeliculas.new }

  it 'deberia guardar y asignar id si la pelicula es nueva' do
    pelicula = Pelicula.new('P1', 'Inception', 'Sci-Fi', 2010)
    repositorio.save(pelicula)
    expect(pelicula.id).not_to be_nil
  end

  it 'deberia recuperar todas las peliculas' do
    cantidad_de_peliculas_iniciales = repositorio.all.size
    pelicula = Pelicula.new('P2', 'The Matrix', 'Sci-Fi', 1999)
    repositorio.save(pelicula)
    expect(repositorio.all.size).to be(cantidad_de_peliculas_iniciales + 1)
  end

  it 'deberia recuperar una pelicula por codigo' do
    pelicula = Pelicula.new('P3', 'Interstellar', 'Sci-Fi', 2014)
    repositorio.save(pelicula)
    pelicula_recuperada = repositorio.buscar_por_codigo('P3')
    expect(pelicula_recuperada).not_to be_nil
    expect(pelicula_recuperada.titulo).to eq('Interstellar')
  end

  it 'deberia recuperar la fecha y hora de incorporacion de una pelicula' do
    antes_de_guardar = Time.now
    pelicula = Pelicula.new('P4', 'Avatar', 'Sci-Fi', 2009)

    repositorio.save(pelicula)
    pelicula_recuperada = repositorio.buscar_por_codigo('P4')

    expect(pelicula_recuperada.created_on).to be_a(Time)
    expect(pelicula_recuperada.created_on)
      .to be_between(antes_de_guardar - 1, Time.now + 1)
  end
end
