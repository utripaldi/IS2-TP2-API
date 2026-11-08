Dado(
  'un usuario que interactúa desde la cuenta de Telegram {string} con Chat ID {string}'
) do |cuenta, chat_id|
  @username = cuenta
  @chat_id = chat_id
end

Dado('que no hay ningun usuario registrado en el sistema') do
  RepositorioUsuarios.new.delete_all
end

Dado('que ya existe un usuario registrado con el mail {string}') do |email|
  RepositorioUsuarios.new.delete_all
  request_body = { email: email, nombre: 'Usuario', chat_id: @chat_id, username: @username }.to_json
  Faraday.post('/usuarios', request_body, { 'Content-Type' => 'application/json' })
end

Cuando('me registro con el mail {string} y el nombre {string}') do |email, nombre|
  @usuarios_antes_del_registro = RepositorioUsuarios.new.all.size
  request_body = {
    email: email,
    nombre: nombre,
    chat_id: @chat_id,
    username: @username
  }.to_json
  @response = Faraday.post('/usuarios', request_body, { 'Content-Type' => 'application/json' })
end

Entonces('se crea el usuario {string} asociado al mail {string}') do |nombre, email|
  expect(@response.status).to eq(201)

  usuario = RepositorioUsuarios.new.all.find { |u| u.email == email }
  expect(usuario).not_to be_nil
  expect(usuario.nombre).to eq(nombre)
end

Entonces('no se crea el usuario') do
  expect(@response.status).to be >= 400
  expect(RepositorioUsuarios.new.all.size).to eq(@usuarios_antes_del_registro)
end
