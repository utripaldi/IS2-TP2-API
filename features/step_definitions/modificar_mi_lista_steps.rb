def quitar_de_lista(email, titulo)
  delete '/lista',
         { email: email, titulo: titulo }.to_json,
         { 'CONTENT_TYPE' => 'application/json' }
end

def respuesta_modificar_lista
  JSON.parse(last_response.body, symbolize_names: true)
rescue JSON::ParserError
  {}
end

def contenido_en_lista?(email, titulo)
  lista = servicio_listas_test.obtener_lista(email)
  lista.contenidos.any? { |contenido| contenido.titulo.casecmp?(titulo) }
end

Dado('el usuario {string} tiene {string} en su lista') do |email, titulo|
  agregar_a_lista(email, titulo)
  expect(last_response.status).to eq(201)
  expect(contenido_en_lista?(email, titulo)).to be true
end

Dado('el usuario {string} no tiene {string} en su lista') do |email, titulo|
  expect(contenido_en_lista?(email, titulo)).to be false
end

Dado('la lista del usuario {string} está vacía') do |email|
  lista = servicio_listas_test.obtener_lista(email)
  expect(lista.contenidos).to be_empty
end

Cuando('el usuario {string} quita {string} de su lista') do |email, titulo|
  @email_modificar_lista = email
  @titulo_modificar_lista = titulo
  quitar_de_lista(email, titulo)
end

Cuando('el usuario {string} intenta quitar {string} de su lista') do |email, titulo|
  @email_modificar_lista = email
  @titulo_modificar_lista = titulo
  quitar_de_lista(email, titulo)
end

Entonces(/^la (?:película|serie) "([^"]+)" no aparece en la lista de "([^"]+)"$/) do |titulo, email|
  expect(last_response.status).to eq(200)
  expect(contenido_en_lista?(email, titulo)).to be false
end

Entonces('el sistema indica que el contenido no se encontraba en la lista') do
  expect(last_response.status).to eq(404)
  expect(respuesta_modificar_lista[:codigo_error]).to eq('contenido_no_en_lista')
  expect(contenido_en_lista?(@email_modificar_lista, @titulo_modificar_lista)).to be false
end

Entonces('el sistema rechaza la modificacion indicando que el usuario no existe') do
  expect(last_response.status).to eq(404)
  expect(respuesta_modificar_lista[:codigo_error]).to eq('usuario_inexistente')
end
