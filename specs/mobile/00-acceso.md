# 00 — Acceso (contraseña una vez, luego huella)

Fuente: `src/modules/auth/LoginView.jsx`, `src/context/AuthContext.jsx`, `POST /platform-admin/login` (`PlatformAuthController`, `PlatformAdminLoginDto`).

La web sigue pidiendo correo y contraseña cada vez que el token del navegador no está. En el teléfono la contraseña se usa para **crear** la sesión. Después, abrir la app pide la huella del dispositivo.

La huella no se envía al servidor y no sustituye al JWT. Solo autoriza al teléfono a usar el token que ya guardó.

## Guardar la sesión

Tras un login correcto el teléfono guarda, en almacenamiento seguro del sistema (Keychain en iOS, Keystore en Android):

- `token`
- `admin` (`id`, `name`, `username`, `email`)

No guarda la contraseña. No la guarda en texto plano ni en preferencias sin cifrar.

## Pantalla de login

Se muestra cuando no hay token, o cuando el token fue rechazado.

- Marca de Absolute Systems, título "Entra a la consola" y la línea "Absolute Admin · administra POS, Comanda y Agro desde el teléfono".
- Campo **Correo**. El API lo llama `identifier`: acepta username o email (`findFirst` por `username` o `email`).
- Campo **Contraseña**.
- Botón **Ingresar**. Vacío cualquiera de los dos: "Ingresa tu correo y contraseña." y no llama al API.
- Mientras espera: "Ingresando..." y el botón deshabilitado.

`POST /platform-admin/login` con `{ identifier, password }`.

| Resultado | Qué hace la app |
|---|---|
| 200 `{ token, admin }` | Guarda la sesión y abre [01 — Todas las apps](01-hub.md) |
| 401 | Muestra "Usuario o contraseña incorrectos" (admin inexistente, inactivo o contraseña mala: el servidor usa el mismo texto) |
| Otro error | Muestra `message` del servidor |

El login está limitado por `ThrottleBrowserLogin`. Si el servidor responde 429, se muestra ese mensaje y no se borra una sesión anterior que no exista.

## Huella a partir del segundo acceso

Al terminar el primer login no hay otro paso. La próxima vez que la app entra en primer plano y ya hay token:

1. Si el dispositivo tiene biometría (huella o, si el sistema no tiene huella, el método biométrico que ofrezca), se muestra el candado de la app y el diálogo del sistema.
2. Biometría correcta: se abre el hub con el token guardado. No hay otro `POST /platform-admin/login`.
3. El usuario cancela el diálogo: se queda en el candado. Botón **Entrar con contraseña**, que muestra el login. Un login correcto **reemplaza** el token.
4. El sistema agota los intentos: mismo camino, **Entrar con contraseña**.

El candado también aparece al volver de segundo plano. El token no se borra por bloquear la pantalla: solo deja de usarse hasta que la huella (o la contraseña) lo autorice.

Teléfono sin biometría configurada: después del primer login la app abre directo el hub hasta que el token venza o se cierre sesión. En [Configuración](14-configuracion.md) se lee que este dispositivo no tiene huella.

## Cuándo vuelve la contraseña

- **Cerrar sesión** (desde el menú): borra token y admin. El siguiente arranque es el login.
- **401** en cualquier llamada, incluido el primer `GET /admin/apps` al abrir: el token venció (12 h) o se invalidó. Se borra la sesión y se muestra el login. La huella no sirve para alargar esas 12 horas.
- Un login nuevo con contraseña vuelve a dejar la huella como puerta del token recién guardado.
