using KSAFitnessApp.Models;

namespace KSAFitnessApp.Services;

/// <summary>
/// Toda la lógica de permisos está aquí. Cada control lleva en su Tag los roles
/// que pueden usarlo, por ejemplo: Tag = "Administrador,Encargado".
/// Un control sin Tag es libre para todos los roles.
/// </summary>
public class AuthorizationService : IAuthorizationService
{
    private readonly Sesion _sesion;
    private readonly ILogService _log;

    public AuthorizationService(Sesion sesion, ILogService log)
    {
        _sesion = sesion;
        _log = log;
    }

    public bool EstaPermitido(string? rolesPermitidos)
    {
        if (string.IsNullOrWhiteSpace(rolesPermitidos)) return true;

        return rolesPermitidos
            .Split(',', StringSplitOptions.RemoveEmptyEntries | StringSplitOptions.TrimEntries)
            .Any(r => string.Equals(r, _sesion.Rol.ToString(), StringComparison.OrdinalIgnoreCase));
    }

    public bool Autorizar(string? rolesPermitidos, string recurso)
    {
        bool ok = EstaPermitido(rolesPermitidos);
        if (!ok) _log.AccesoDenegado(_sesion.Usuario, _sesion.Rol.ToString(), recurso);
        return ok;
    }

    public void AplicarFiltro(Control contenedor)
    {
        foreach (Control c in contenedor.Controls)
        {
            if (c.Tag is string roles && !string.IsNullOrWhiteSpace(roles))
            {
                bool permitido = EstaPermitido(roles);
                c.Enabled = permitido;                      // retroalimentación visual: control gris
                if (!permitido)
                    _log.AccesoDenegado(_sesion.Usuario, _sesion.Rol.ToString(), $"Control '{c.Name}' deshabilitado");
            }

            if (c is MenuStrip ms) FiltrarMenu(ms.Items);
            if (c.HasChildren) AplicarFiltro(c);            // contenedores anidados (Panel, FlowLayoutPanel)
        }
    }

    private void FiltrarMenu(ToolStripItemCollection items)
    {
        foreach (ToolStripItem item in items)
        {
            if (item.Tag is string roles && !string.IsNullOrWhiteSpace(roles))
            {
                bool permitido = EstaPermitido(roles);
                item.Enabled = permitido;
                if (!permitido)
                    _log.AccesoDenegado(_sesion.Usuario, _sesion.Rol.ToString(), $"Menú '{item.Name}' deshabilitado");
            }

            if (item is ToolStripMenuItem mi && mi.HasDropDownItems)
                FiltrarMenu(mi.DropDownItems);
        }
    }
}