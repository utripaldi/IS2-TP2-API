require 'spec_helper'
require_relative '../../dominio/servicio_listas'
require_relative '../../dominio/usuario'
require_relative '../../dominio/pelicula'
require_relative '../../dominio/lista'
require_relative '../../dominio/errores'

describe ServicioListas do
  let(:repositorio_usuarios) { instance_double('RepositorioUsuarios') }
  let(:catalogo) { instance_double('Catalogo') }
  let(:repositorio_listas) { instance_double('RepositorioListas') }
  let(:usuario) { Usuario.new('juan@test.com', 'Juan', '1001', '@juan') }
  let(:pelicula) { Pelicula.new('P1', 'Inception', 'Ficción', 2010) }
  let(:lista) { Lista.new(usuario) }

  subject(:servicio) { described_class.new(repositorio_usuarios, catalogo, repositorio_listas) }

  def configurar_repositorios_para_quitar
    allow(repositorio_usuarios).to receive(:buscar_por_email)
      .with('juan@test.com').and_return(usuario)
    allow(repositorio_listas).to receive(:buscar_por_usuario).with(usuario).and_return(lista)
  end

  describe '#agregar_a_mi_lista' do
    it 'agrega contenido a la lista, la guarda y devuelve el resultado' do
      allow(repositorio_usuarios).to receive(:buscar_por_email)
        .with('juan@test.com').and_return(usuario)
      allow(catalogo).to receive(:buscar_por_titulo).with('Inception').and_return(pelicula)
      allow(repositorio_listas).to receive(:buscar_por_usuario).with(usuario).and_return(lista)
      expect(repositorio_listas).to receive(:save).with(lista)

      resultado = servicio.agregar_a_mi_lista('juan@test.com', 'Inception')

      expect(resultado).to have_attributes(contenido: pelicula, cantidad: 1)
      expect(resultado.agregado?).to be true
    end

    it 'informa que un contenido repetido no fue agregado ni vuelve a guardar la lista' do
      lista.agregar(pelicula)
      allow(repositorio_usuarios).to receive(:buscar_por_email).and_return(usuario)
      allow(catalogo).to receive(:buscar_por_titulo).and_return(pelicula)
      allow(repositorio_listas).to receive(:buscar_por_usuario).and_return(lista)
      expect(repositorio_listas).not_to receive(:save)

      resultado = servicio.agregar_a_mi_lista('juan@test.com', 'Inception')

      expect(resultado.agregado?).to be false
      expect(resultado.cantidad).to eq(1)
    end

    it 'lanza UsuarioInexistenteError si el usuario no existe' do
      allow(repositorio_usuarios).to receive(:buscar_por_email)
        .with('inexistente@test.com').and_return(nil)

      expect do
        servicio.agregar_a_mi_lista('inexistente@test.com', 'Inception')
      end.to raise_error(UsuarioInexistenteError)
    end

    it 'lanza ContenidoInexistenteError si el contenido no existe en el catalogo' do
      allow(repositorio_usuarios).to receive(:buscar_por_email)
        .with('juan@test.com').and_return(usuario)
      allow(catalogo).to receive(:buscar_por_titulo).with('Desconocido').and_return(nil)

      expect do
        servicio.agregar_a_mi_lista('juan@test.com', 'Desconocido')
      end.to raise_error(ContenidoInexistenteError)
    end

    it 'lanza LimiteListaSuperadoError si la lista ya alcanzo el maximo de 20 contenidos' do
      allow(repositorio_usuarios).to receive(:buscar_por_email)
        .with('juan@test.com').and_return(usuario)
      allow(catalogo).to receive(:buscar_por_titulo).with('Inception').and_return(pelicula)
      20.times { |i| lista.agregar(Pelicula.new("PREVIA_#{i}", "Peli #{i}", 'Ficción', 2000 + i)) }
      allow(repositorio_listas).to receive(:buscar_por_usuario).with(usuario).and_return(lista)

      expect do
        servicio.agregar_a_mi_lista('juan@test.com', 'Inception')
      end.to raise_error(LimiteListaSuperadoError)
    end
  end

  describe '#obtener_lista' do
    it 'devuelve la lista con los contenidos del usuario' do
      lista.agregar(pelicula)
      allow(repositorio_usuarios).to receive(:buscar_por_email)
        .with('juan@test.com').and_return(usuario)
      allow(repositorio_listas).to receive(:buscar_por_usuario).with(usuario).and_return(lista)

      resultado = servicio.obtener_lista('juan@test.com')

      expect(resultado).to eq(lista)
      expect(resultado.contenidos).to contain_exactly(pelicula)
    end

    it 'lanza UsuarioInexistenteError si el usuario no existe' do
      allow(repositorio_usuarios).to receive(:buscar_por_email)
        .with('inexistente@test.com').and_return(nil)

      expect do
        servicio.obtener_lista('inexistente@test.com')
      end.to raise_error(UsuarioInexistenteError)
    end
  end

  describe '#quitar_de_mi_lista' do
    it 'quita el contenido, guarda la lista y devuelve el resultado' do
      lista.agregar(pelicula)
      configurar_repositorios_para_quitar
      expect(repositorio_listas).to receive(:save).with(lista)
      resultado = servicio.quitar_de_mi_lista('juan@test.com', 'INCEPTION')
      expect(resultado).to have_attributes(contenido: pelicula, cantidad: 0)
    end

    it 'lanza ContenidoNoEnListaError y no guarda si el contenido no estaba' do
      configurar_repositorios_para_quitar
      expect(repositorio_listas).not_to receive(:save)
      expect do
        servicio.quitar_de_mi_lista('juan@test.com', 'Inception')
      end.to raise_error(ContenidoNoEnListaError)
    end

    it 'lanza UsuarioInexistenteError si el usuario no existe' do
      allow(repositorio_usuarios).to receive(:buscar_por_email)
        .with('inexistente@test.com').and_return(nil)
      expect do
        servicio.quitar_de_mi_lista('inexistente@test.com',
                                    'Inception')
      end.to raise_error(UsuarioInexistenteError)
    end
  end

  describe '#reset' do
    it 'llama a delete_all en el repositorio de listas' do
      expect(repositorio_listas).to receive(:delete_all)
      servicio.reset
    end
  end
end
