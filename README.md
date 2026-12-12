# KSA Fitness App: menú dinámico por roles

Aplicación de escritorio (Windows Forms, C# y .NET 10) del Proyecto Integrador **KSA Fitness App**, para la gestión del gimnasio KSA Gym Fitness.

Esta entrega corresponde a **POO II, Semana 7, Tarea 1**: personalización dinámica del menú principal según el rol del usuario, con CRUD de las tablas **Socios** y **Clases**.

**Autor:** Grupo #4 · **Carrera:** Ingeniería de Software, Uniandes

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

### Menú del Administrador

### Menú del Encargado

### Menú de Consulta

### Socios con rol Encargado (Eliminar deshabilitado)

### Socios con rol Consulta (solo lectura)

### Clases (CRUD)

### Registro de accesos denegados (`seguridad.log`)