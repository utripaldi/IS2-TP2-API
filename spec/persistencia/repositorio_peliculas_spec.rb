require 'integration_helper'
require_relative '../../dominio/pelicula'
require_relative '../../persistencia/repositorio_peliculas'
require_relative '../../proveedores/proveedor_fecha_hora_fija'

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

  it 'deberia recuperar la fecha de actualizacion de una pelicula' do
    fecha = Time.new(2026, 1, 1, 10, 0)
    proveedor_fecha = ProveedorFechaHoraFija.new(fecha)
    pelicula = Pelicula.new('P4', 'Avatar', 'Sci-Fi', 2009)
    pelicula.actualizar_fecha_hora(proveedor_fecha.obtener_fecha_hora)

    repositorio.save(pelicula)
    pelicula_recuperada = repositorio.buscar_por_codigo('P4')

    expect(pelicula_recuperada.fecha_hora_actualizacion).to eq(fecha)
  end
end
