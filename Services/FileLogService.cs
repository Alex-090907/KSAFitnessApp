namespace KSAFitnessApp.Services;

/// <summary>Registra los eventos de seguridad en el archivo logs\seguridad.log.</summary>
public class FileLogService : ILogService
{
    private static readonly object Candado = new();
    private readonly string _ruta;

    public FileLogService()
    {
        string carpeta = Path.Combine(AppContext.BaseDirectory, "logs");
        Directory.CreateDirectory(carpeta);
        _ruta = Path.Combine(carpeta, "seguridad.log");
    }

    public void AccesoDenegado(string usuario, string rol, string recurso) =>
        Escribir($"ACCESO_DENEGADO | usuario={usuario} | rol={rol} | recurso={recurso}");

    public void Info(string mensaje) => Escribir($"INFO | {mensaje}");

    private void Escribir(string linea)
    {
        try
        {
            lock (Candado)
                File.AppendAllText(_ruta, $"{DateTime.Now:yyyy-MM-dd HH:mm:ss} | {linea}{Environment.NewLine}");
        }
        catch
        {
            // Un fallo al escribir el log nunca debe tumbar la aplicación
        }
    }
}