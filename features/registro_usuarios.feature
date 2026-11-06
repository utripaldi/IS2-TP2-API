# language: es
Característica: Registro de usuario en el bot de Telegram

Como usuario
Quiero registrarme con mi mail
Para acceder a las funcionalidades del bot desde Telegram
	
	Background:
		Dado un usuario que interactúa desde la cuenta de Telegram "@usuario123" con Chat ID "123456789"

	@wip
	Escenario: R1 - Registro exitoso con datos válidos
		Dado que no hay ningun usuario registrado en el sistema
		Cuando me registro con el mail "carlos@netflix.com" y el nombre "Carlos"
		Entonces se crea el usuario "Carlos" asociado al mail "carlos@netflix.com"

	@wip
	Escenario: R2 - Intento de registro con un mail previamente registrado
		Dado que ya existe un usuario registrado con el mail "carlos@netflix.com"
		Cuando me registro con el mail "carlos@netflix.com" y el nombre "Carlos"
		Entonces no se crea el usuario

	@wip
	Escenario: R3 - Intento de registro sin nombre
		Dado que no hay ningun usuario registrado en el sistema
		Cuando me registro con el mail "carlos@netflix.com" y el nombre ""
		Entonces no se crea el usuario

	@wip
	Escenario: R4 - Intento de registro sin mail
		Dado que no hay ningun usuario registrado en el sistema
		Cuando me registro con el mail "" y el nombre "Carlos"
		Entonces no se crea el usuario

	@wip
	Escenario: R5 - Intento de registro con mail sin arroba
		Dado que no hay ningun usuario registrado en el sistema
		Cuando me registro con el mail "laura.mail.com" y el nombre "Laura"
		Entonces no se crea el usuario

	@wip
	Escenario: R6 - Intento de registro con mail sin dominio
		Dado que no hay ningun usuario registrado en el sistema
		Cuando me registro con el mail "laura@netflix" y el nombre "Laura"
		Entonces no se crea el usuario

	@wip
	Escenario: R7 - Intento de registro con mail con caracteres especiales
		Dado que no hay ningun usuario registrado en el sistema
		Cuando me registro con el mail "lau,ra@netflix.com" y el nombre "Laura"
		Entonces no se crea el usuario

