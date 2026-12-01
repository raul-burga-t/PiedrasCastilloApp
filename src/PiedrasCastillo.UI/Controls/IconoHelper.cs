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
            string baseDir = @"D:\Informatica-clases\ProyectoBD\PiedrasCastilloApp\iconos";
            string[] candidatos =
            {
                Path.Combine(baseDir, "icon.jpeg"),
                Path.Combine(baseDir, "icon.jpg"),
                Path.Combine(baseDir, "icon.png"),
                Path.Combine(baseDir, "icon.ico"),
                Path.Combine(baseDir, "icon")
            };

            return candidatos.FirstOrDefault(File.Exists);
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
                    {
                        _iconoCache = new Icon(ruta);
                    }
                    else
                    {
                        using var img = Image.FromFile(ruta);
                        using var bmp = new Bitmap(img, new Size(64, 64));
                        IntPtr hIcon = bmp.GetHicon();
                        _iconoCache = (Icon)Icon.FromHandle(hIcon).Clone();
                        DestroyIcon(hIcon);
                    }
                }

                if (_iconoCache != null)
                {
                    formulario.Icon = _iconoCache;
                }
            }
            catch
            {
                // Si la ruta no existe en otra PC, continúa sin interrumpir la app
            }
        }

        public static Image? ObtenerLogo()
        {
            try
            {
                if (_logoCache == null)
                {
                    string? ruta = ResolverRutaImagen();
                    if (ruta != null)
                    {
                        _logoCache = Image.FromFile(ruta);
                    }
                }
                return _logoCache;
            }
            catch
            {
                return null;
            }
        }
    }
}