using System.Drawing;
using System.Runtime.InteropServices;

namespace PiedrasCastillo.UI.Controls
{
    public static class IconoHelper
    {
        private static Icon? _iconoCache;
        private static Image? _logoCache;

        private static string? ResolverRutaImagen()
        {
            // Sube carpetas desde bin\Debug\net8.0-windows hasta la raíz de PiedrasCastilloApp
            DirectoryInfo? dir = new DirectoryInfo(AppContext.BaseDirectory);
            while (dir != null)
            {
                string carpetaIconos = Path.Combine(dir.FullName, "iconos");
                if (Directory.Exists(carpetaIconos))
                {
                    string[] candidatos =
                    {
                        Path.Combine(carpetaIconos, "icon.jpeg"),
                        Path.Combine(carpetaIconos, "icon.jpg"),
                        Path.Combine(carpetaIconos, "icon.png"),
                        Path.Combine(carpetaIconos, "icon.ico")
                    };
                    string? encontrado = candidatos.FirstOrDefault(File.Exists);
                    if (encontrado != null) return encontrado;
                }
                dir = dir.Parent;
            }
            return null;
        }

        [DllImport("user32.dll", CharSet = CharSet.Auto)]
        private static extern bool DestroyIcon(IntPtr handle);

        public static void AplicarIcono(Form formulario)
        {
            try
            {
                if (_iconoCache == null)
                {
                    string? ruta = ResolverRutaImagen();
                    if (ruta == null) return;

                    if (ruta.EndsWith(".ico", StringComparison.OrdinalIgnoreCase))
                        _iconoCache = new Icon(ruta);
                    else
                    {
                        using var img = Image.FromFile(ruta);
                        using var bmp = new Bitmap(img, new Size(64, 64));
                        IntPtr hIcon = bmp.GetHicon();
                        _iconoCache = (Icon)Icon.FromHandle(hIcon).Clone();
                        DestroyIcon(hIcon);
                    }
                }
                if (_iconoCache != null) formulario.Icon = _iconoCache;
            }
            catch { }
        }

        public static Image? ObtenerLogo()
        {
            try
            {
                if (_logoCache == null)
                {
                    string? ruta = ResolverRutaImagen();
                    if (ruta != null) _logoCache = Image.FromFile(ruta);
                }
                return _logoCache;
            }
            catch { return null; }
        }
    }
}