using KSAFitnessApp.Data;
using KSAFitnessApp.Models;
using MySqlConnector;

namespace KSAFitnessApp.Services;

public class ClaseService : IClaseService
{
    private readonly IClaseRepository _repo;
    private readonly IAuthorizationService _autorizacion;

    public ClaseService(IClaseRepository repo, IAuthorizationService autorizacion)
    {
        _repo = repo;
        _autorizacion = autorizacion;
    }

    public List<Clase> Listar(string? filtro) => _repo.Listar(filtro);

    public string? Guardar(Clase c)
    {
        // Los encargados también son los entrenadores: pueden crear y editar sus clases
        if (!_autorizacion.Autorizar("Administrador,Encargado", "Clases: guardar"))
            return "No tiene permiso para guardar clases.";

        c.Nombre = c.Nombre.Trim();
        c.Instructor = c.Instructor?.Trim();

        string? error = Validar(c);
        if (error != null) return error;

        try
        {
            if (c.IdClase == 0) _repo.Insertar(c);
            else _repo.Actualizar(c);
            return null;
        }
        catch (MySqlException ex) when (ex.Number == 1142)
        {
            return "Su usuario de base de datos no tiene permiso para esta operación.";
        }
        catch (Exception ex)
        {
            return "No se pudo guardar: " + ex.Message;
        }
    }

    public string? Eliminar(int idClase)
    {
        if (!_autorizacion.Autorizar("Administrador", "Clases: eliminar"))
            return "Solo el administrador puede eliminar clases.";

        try
        {
            _repo.Eliminar(idClase);
            return null;
        }
        catch (MySqlException ex) when (ex.Number == 1451)
        {
            return "No se puede eliminar: la clase tiene inscripciones registradas.";
        }
        catch (MySqlException ex) when (ex.Number == 1142)
        {
            return "Su usuario de base de datos no tiene permiso para eliminar.";
        }
        catch (Exception ex)
        {
            return "No se pudo eliminar: " + ex.Message;
        }
    }

    private static string? Validar(Clase c)
    {
        if (c.Nombre.Length == 0 || c.Nombre.Length > 60)
            return "El nombre de la clase es obligatorio (máximo 60 caracteres).";

        if (c.Instructor != null && c.Instructor.Length > 60)
            return "El nombre del instructor no puede pasar de 60 caracteres.";

        if (c.Cupo < 1 || c.Cupo > 50)
            return "El cupo debe estar entre 1 y 50 personas.";

        // Una clase nueva no puede crearse en el pasado
        if (c.IdClase == 0 && c.Horario < DateTime.Now)
            return "El horario de una clase nueva no puede estar en el pasado.";

        // Horario del gimnasio: 5:30 a 12:00 y 14:00 a 21:30
        TimeSpan hora = c.Horario.TimeOfDay;
        bool manana = hora >= new TimeSpan(5, 30, 0) && hora < new TimeSpan(12, 0, 0);
        bool tarde = hora >= new TimeSpan(14, 0, 0) && hora < new TimeSpan(21, 30, 0);
        if (!manana && !tarde)
            return "La clase debe iniciar dentro del horario del gimnasio (5:30 a 12:00 y 14:00 a 21:30).";

        return null;
    }
}