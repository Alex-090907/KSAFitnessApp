using System.Text.RegularExpressions;
using KSAFitnessApp.Data;
using KSAFitnessApp.Models;
using MySqlConnector;

namespace KSAFitnessApp.Services;

public class SocioService : ISocioService
{
    private readonly ISocioRepository _repo;
    private readonly IAuthorizationService _autorizacion;

    public SocioService(ISocioRepository repo, IAuthorizationService autorizacion)
    {
        _repo = repo;
        _autorizacion = autorizacion;
    }

    public List<Socio> Listar(string? filtro) => _repo.Listar(filtro);

    public string? Guardar(Socio s)
    {
        if (!_autorizacion.Autorizar("Administrador,Encargado", "Socios: guardar"))
            return "No tiene permiso para guardar socios.";

        s.Cedula = s.Cedula.Trim();
        s.Nombre = s.Nombre.Trim();
        s.Apellido = s.Apellido.Trim();

        string? error = Validar(s);
        if (error != null) return error;

        try
        {
            if (s.IdSocio == 0) _repo.Insertar(s);
            else _repo.Actualizar(s);
            return null;
        }
        catch (MySqlException ex) when (ex.Number == 1062)
        {
            return "Ya existe un socio con esa cédula.";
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

    public string? Eliminar(int idSocio)
    {
        if (!_autorizacion.Autorizar("Administrador", "Socios: eliminar"))
            return "Solo el administrador puede eliminar socios.";

        try
        {
            _repo.Eliminar(idSocio);
            return null;
        }
        catch (MySqlException ex) when (ex.Number == 1451)
        {
            return "No se puede eliminar: el socio tiene membresías, pagos o asistencias registradas.";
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

    private static string? Validar(Socio s)
    {
        if (s.Cedula.Length != 10 || !s.Cedula.All(char.IsDigit))
            return "La cédula debe tener exactamente 10 dígitos.";

        if (s.Nombre.Length == 0 || s.Nombre.Length > 60)
            return "El nombre es obligatorio (máximo 60 caracteres).";

        if (s.Apellido.Length == 0 || s.Apellido.Length > 60)
            return "El apellido es obligatorio (máximo 60 caracteres).";

        if (!string.IsNullOrWhiteSpace(s.Telefono) && !Regex.IsMatch(s.Telefono.Trim(), @"^\d{7,15}$"))
            return "El teléfono debe tener entre 7 y 15 dígitos, solo números.";

        if (!string.IsNullOrWhiteSpace(s.Correo))
        {
            string c = s.Correo.Trim();
            if (c.Length > 80 || !Regex.IsMatch(c, @"^[^@\s]+@[^@\s]+\.[^@\s]+$"))
                return "El correo no tiene un formato válido.";
        }

        return null;
    }
}