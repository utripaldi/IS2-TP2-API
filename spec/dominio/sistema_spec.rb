require 'spec_helper'
require_relative '../../dominio/sistema'
require_relative '../../dominio/usuario'
require_relative '../../dominio/errores'
require_relative '../../persistencia/repositorio_usuarios'

describe 'Sistema' do
  let(:usuario_repositorio) { instance_double(RepositorioUsuarios) }
  let(:pelicula_repositorio) { instance_double(RepositorioPeliculas) }
  let(:miniserie_repositorio) { instance_double(RepositorioMiniseries) }
  let(:capitulo_repositorio) { instance_double(RepositorioCapitulos) }
  let(:serie_repositorio) { instance_double(RepositorioCapitulos) }
  let(:sistema) do
    Sistema.new(usuario_repositorio, pelicula_repositorio, miniserie_repositorio,
                capitulo_repositorio, serie_repositorio)
  end

  it 'deberia crear un usuario con nombre, email, chat_id y username' do
    allow(usuario_repositorio).to receive(:save).and_return(true)
    allow(usuario_repositorio).to receive(:buscar_por_email)
      .with('juan@mail.com')
      .and_return(nil)

    usuario = sistema.crear_usuario('juan@mail.com', 'Juan', '123456', '@juan')

    expect(usuario.nombre).to eq('Juan')
    expect(usuario.email).to eq('juan@mail.com')
    expect(usuario.chat_id).to eq('123456')
    expect(usuario.username).to eq('@juan')
    expect(usuario_repositorio).to have_received(:save).with(usuario)
  end

  it 'deberia rechazar el registro si el mail ya existe' do
    usuario_existente = Usuario.new('juan@mail.com', 'Juan', '123456', '@juan')
    allow(usuario_repositorio).to receive(:buscar_por_email)
      .with('juan@mail.com')
      .and_return(usuario_existente)
    allow(usuario_repositorio).to receive(:save)

    expect do
      sistema.crear_usuario('juan@mail.com', 'Juan', '123456', '@juan')
    end.to raise_error(UsuarioExistenteError)

    expect(usuario_repositorio).not_to have_received(:save)
  end

  it 'deberia buscar un usuario por chat_id' do
    usuario = Usuario.new('juan@mail.com', 'Juan', '123456', '@juan')
    allow(usuario_repositorio).to receive(:buscar_por_chat_id)
      .with('123456')
      .and_return(usuario)

    resultado = sistema.buscar_usuario_por_chat_id('123456')

    expect(resultado).to eq(usuario)
  end

  it 'deberia devolver nil si el usuario no existe por chat_id' do
    allow(usuario_repositorio).to receive(:buscar_por_chat_id)
      .with('inexistente')
      .and_return(nil)

    resultado = sistema.buscar_usuario_por_chat_id('inexistente')

    expect(resultado).to be_nil
  end

  it 'deberia crear una pelicula con codigo, titulo, genero y año' do
    allow(pelicula_repositorio).to receive(:save).and_return(true)
    allow(pelicula_repositorio).to receive(:buscar_por_codigo).with('P1')

    lista = [{codigo: 'P1', titulo: 'Inception', genero: 'Drama', anio: 2010}]
    cargadas = sistema.crear_peliculas(lista)

    expect(cargadas[0]).to eq('P1')
  end

  it 'deberia omitir peliculas con codigo duplicado' do
    allow(pelicula_repositorio).to receive(:save).and_return(true)
    allow(pelicula_repositorio).to receive(:buscar_por_codigo)
      .with('P1')
      .and_return(Pelicula.new('P1', 'Inception', 'Drama', 2010))
    allow(pelicula_repositorio).to receive(:buscar_por_codigo).with('P2')

    lista = [
      {codigo: 'P1', titulo: 'Inception', genero: 'Drama', anio: 2010},
      {codigo: 'P2', titulo: 'The Matrix', genero: 'Sci-Fi', anio: 1999}
    ]
    cargadas = sistema.crear_peliculas(lista)

    expect(cargadas).to eq(['P2'])
  end

  it 'deberia omitir peliculas con datos incompletos' do
    allow(pelicula_repositorio).to receive(:save).and_return(true)
    allow(pelicula_repositorio).to receive(:buscar_por_codigo).with('P1')
    allow(pelicula_repositorio).to receive(:buscar_por_codigo).with('P2')

    lista = [
      {codigo: 'P1', titulo: 'Inception', genero: 'Drama', anio: 2010},
      {codigo: '', titulo: 'Inception', genero: 'Sci-Fi', anio: 1999},
      {codigo: 'P2', titulo: '', genero: 'Sci-Fi', anio: 1999},
      {codigo: 'P2', titulo: 'Inception', genero: '', anio: 1999},
      {codigo: 'P2', titulo: 'Inception', genero: 'Sci-Fi', anio: nil}
    ]
    cargadas = sistema.crear_peliculas(lista)

    expect(cargadas).to eq(['P1'])
  end

  it 'deberia devolver todos los usuarios' do
    usuario1 = Usuario.new('juan@mail.com', 'Juan', '123456', '@juan')
    usuario2 = Usuario.new('carlos@mail.com', 'Carlos', '8392839', '@carlos')
    allow(usuario_repositorio).to receive(:all).and_return([usuario1, usuario2])
    usuarios_recuperados = sistema.usuarios
    expect(usuarios_recuperados).to contain_exactly(usuario1, usuario2)
  end

  it 'deberia devolver todas las peliculas' do
    pelicula1 = Pelicula.new('P1', 'Titanic', 'Drama', 2000)
    pelicula2 = Pelicula.new('P2', 'Inception', 'Drama', 2010)
    allow(pelicula_repositorio).to receive(:all).and_return([pelicula1, pelicula2])
    peliculas_recuperadas = sistema.peliculas
    expect(peliculas_recuperadas).to contain_exactly(pelicula1, pelicula2)
  end

  it 'deberia registrar los capitulos de una miniserie' do
    allow(miniserie_repositorio).to receive(:save).and_return(true)
    allow(capitulo_repositorio).to receive(:buscar_por_codigo).with('CAP1')
    allow(capitulo_repositorio).to receive(:buscar_por_codigo).with('CAP2')
    allow(miniserie_repositorio).to receive(:buscar_por_codigo).with('M1')
    allow(miniserie_repositorio).to receive(:buscar_por_codigo).with('M2')

    lista = [
      {codigo_miniserie: 'M1', codigo_capitulo: 'CAP1', numero: 1, titulo: 'Miniserie 1',
       genero: 'Drama', anio: 2020},
      {codigo_miniserie: 'M2', codigo_capitulo: 'CAP2', numero: 1, titulo: 'Miniserie 2',
       genero: 'Drama', anio: 2020}
    ]
    cargadas = sistema.registrar_capitulos_miniserie(lista)

    expect(cargadas).to eq(%w[CAP1 CAP2])
  end

  it 'deberia devolver todas las miniseries' do
    miniserie1 = Miniserie.new('M1', 'Titanic', 'Drama', 2000)
    miniserie1.agregar_capitulo(Capitulo.new('C1', 1))
    miniserie2 = Miniserie.new('M2', 'Inception', 'Drama', 2010)
    miniserie2.agregar_capitulo(Capitulo.new('C2', 1))
    allow(miniserie_repositorio).to receive(:all).and_return([miniserie1, miniserie2])
    miniseries_recuperadas = sistema.miniseries
    expect(miniseries_recuperadas).to contain_exactly(miniserie1, miniserie2)
  end
end
