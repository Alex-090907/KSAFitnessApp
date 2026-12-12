# KSA Fitness App: menú dinámico por roles

Aplicación de escritorio (Windows Forms, C# y .NET 10) del Proyecto Integrador **KSA Fitness App**, para la gestión del gimnasio KSA Gym Fitness.

Esta entrega corresponde a **POO II, Semana 7, Tarea 1**: personalización dinámica del menú principal según el rol del usuario, con CRUD de las tablas **Socios** y **Clases**.

**Autor:** Grupo #4 · **Carrera:** Ingeniería de Software, Uniandes
**Hecho por Alexis Vera y Cesar Pillajo**

## Tecnologías
- C# con .NET 10 y Windows Forms
- MariaDB 10.4 (XAMPP) y phpMyAdmin
- MySqlConnector (paquete NuGet)

## Roles y permisos

| Módulo | Administrador | Encargado | Consulta |
|---|---|---|---|
| Socios (ver y buscar) | Sí | Sí | Sí |
| Socios (crear y editar) | Sí | Sí | No |
| Socios (eliminar) | Sí | No | No |
| Clases (ver y buscar) | Sí | Sí | Sí |
| Clases (crear y editar) | Sí | Sí | No |
| Clases (eliminar) | Sí | No | No |
| Pagos | Sí | Sí | No |
| Reportes | Sí | No | Sí |
| Análisis | Sí | No | No |
| Usuarios | Sí | No | No |

Los módulos Pagos, Reportes, Análisis y Usuarios están visibles en el menú para demostrar el filtro por rol; su pantalla se desarrolla en la siguiente etapa del proyecto.

## Arquitectura

```
KSAFitnessApp/
├── Models/     Rol, Sesion, Socio, Clase
├── Data/       Conexion y repositorios (único lugar con SQL)
├── Services/   Autenticación, autorización, log, lógica de Socios y Clases
├── FrmLogin, FrmPrincipal, FrmSocios, FrmClases
```

Flujo: **Formulario → Servicio → Repositorio → Base de datos**. Los formularios no acceden a la base de datos directamente.

**Autorización centralizada:** `IAuthorizationService` recorre los controles al cargar cada formulario y los habilita o deshabilita según el `Tag` de cada control, por ejemplo `Tag = "Administrador,Encargado"`. Un control deshabilitado queda en gris y no responde al teclado. Antes de abrir un módulo o guardar datos, el servicio vuelve a comprobar el permiso.

## Seguridad
- El rol se obtiene de la base de datos con la función `fn_rol_login`, que valida la contraseña (hash SHA-256 con sal).
- Cada rol se conecta con su propio usuario de MySQL con permisos mínimos: `ksa_admin`, `ksa_recepcion` y `ksa_consulta`.
- Todo acceso denegado queda registrado en `logs/seguridad.log` (carpeta de salida del programa).
- Consultas con parámetros: no hay concatenación de SQL, por lo que no hay inyección.

## Cómo ejecutar
1. Iniciar **MySQL** y Apache desde XAMPP.
2. En phpMyAdmin, importar `database/ksa_gym.sql`.
3. Ejecutar `database/permisos_mysql.sql` (crea los usuarios y roles de MySQL).
4. Ejecutar `database/usuarios_prueba.sql` (crea los tres usuarios de la aplicación).
5. Abrir la solución en Visual Studio, restaurar los paquetes NuGet y pulsar F5.

Si el servidor de base de datos está en otra computadora, cambiar `Servidor` en `Data/Conexion.cs`.

## Usuarios de prueba

| Usuario | Contraseña | Rol |
|---|---|---|
| `admin` | `Admin#2026` | Administrador |
| `encargado` | `Encargado#2026` | Encargado |
| `consulta` | `Consulta#2026` | Consulta |

## Evidencias

### Inicio de sesión

<img width="258" height="280" alt="Captura de pantalla 2026-12-10 161241" src="https://github.com/user-attachments/assets/c1106967-87ca-422f-9e51-0eadb18d7ea9" />

### Menú del Administrador

<img width="258" height="280" alt="Captura de pantalla 2026-12-10 161241" src="https://github.com/user-attachments/assets/eeb41bd6-4671-4d03-87a7-09adbbb74906" />

### Menú del Encargado

<img width="528" height="362" alt="Captura de pantalla 2026-12-10 161330" src="https://github.com/user-attachments/assets/09663360-7bd2-4a74-a514-43081b036aef" />

### Menú de Consulta

<img width="527" height="362" alt="Captura de pantalla 2026-12-10 161348" src="https://github.com/user-attachments/assets/806ff982-3e52-4445-8bf4-cb1df85b2cf6" />

### Socios con rol Encargado (Eliminar deshabilitado)

<img width="628" height="454" alt="Captura de pantalla 2026-12-10 161433" src="https://github.com/user-attachments/assets/e41270d8-80d3-40eb-985f-29729fbbde3d" />

### Socios con rol Consulta (solo lectura)

<img width="625" height="452" alt="Captura de pantalla 2026-12-10 161411" src="https://github.com/user-attachments/assets/e692b200-0222-49b8-ad84-e4d8046afdae" />

### Clases (CRUD)

<img width="626" height="454" alt="Captura de pantalla 2026-12-10 161509" src="https://github.com/user-attachments/assets/3bd9e59e-c7b2-425f-a942-eec61d386ad1" />

### Registro de accesos denegados (`seguridad.log`)

<img width="879" height="557" alt="Captura de pantalla 2026-12-10 161716" src="https://github.com/user-attachments/assets/73cb7b51-750d-47f1-b743-ae2e84faa9b9" />

