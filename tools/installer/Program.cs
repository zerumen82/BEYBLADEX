using System;
using System.Diagnostics;
using System.IO;
using System.IO.Compression;
using System.Runtime.InteropServices;
using System.Text;

namespace BeybladeXSetup
{
    static class Program
    {
        const string MAGIC = "BXYPAY01";      // 8 bytes al final: [size int64][magic 8]
        const string GAME_EXE = "BeybladeX.exe";

        [DllImport("user32.dll", CharSet = CharSet.Unicode)]
        static extern int MessageBoxW(IntPtr hWnd, string text, string caption, uint type);

        static void Log(string text)
        {
            try
            {
                File.AppendAllText(Path.Combine(Path.GetTempPath(), "bxy_setup.log"),
                    DateTime.Now.ToString("HH:mm:ss.fff") + " " + text + System.Environment.NewLine);
            }
            catch { }
        }

        static void Say(string text, string caption = "BeybladeX")
        {
            MessageBoxW(IntPtr.Zero, text, caption, 0x40); // MB_ICONINFORMATION
        }

        static void Fail(string text)
        {
            MessageBoxW(IntPtr.Zero, text, "BeybladeX - Error", 0x10);
            Environment.Exit(1);
        }

        static byte[] ReadPayload(string self)
        {
            using var fs = File.OpenRead(self);
            if (fs.Length < 16) return null;
            fs.Seek(-16, SeekOrigin.End);
            var footer = new byte[16];
            fs.Read(footer, 0, 16);
            var magic = Encoding.ASCII.GetString(footer, 8, 8);
            if (magic != MAGIC) return null;
            long size = BitConverter.ToInt64(footer, 0);
            if (size <= 0 || size > fs.Length) return null;
            fs.Seek(fs.Length - 16 - size, SeekOrigin.Begin);
            var buf = new byte[size];
            int read = 0;
            while (read < size)
            {
                int n = fs.Read(buf, read, (int)(size - read));
                if (n <= 0) break;
                read += n;
            }
            return buf;
        }

        static void MakeShortcut(string lnkPath, string target, string workDir, string iconPath)
        {
            var t = Type.GetTypeFromProgID("WScript.Shell");
            if (t == null) return;
            dynamic shell = Activator.CreateInstance(t);
            dynamic sc = shell.CreateShortcut(lnkPath);
            sc.TargetPath = target;
            sc.WorkingDirectory = workDir;
            sc.IconLocation = iconPath + ",0";
            sc.Description = "BeybladeX";
            sc.Save();
        }

        [STAThread]
        static int Main(string[] args)
        {
            Log("args: " + string.Join("|", args));
            string silent = Array.Exists(args, a => a == "/S" || a == "--silent") ? "1" : "0";
            string nolaunch = Array.Exists(args, a => a == "/NOLAUNCH") ? "1" : "0";
            string self = Process.GetCurrentProcess().MainModule.FileName;
            Log("self: " + self + " silent=" + silent);
            byte[] payload = ReadPayload(self);
            Log("payload bytes: " + (payload == null ? -1 : payload.Length));
            if (payload == null)
            {
                Fail("Este instalador no lleva el juego incrustado.\nVuelve a descargarlo completo.");
                return 1;
            }

            string dir = Path.Combine(
                Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData),
                "Programs", "BeybladeX");
            string exePath = Path.Combine(dir, GAME_EXE);
            try
            {
                Directory.CreateDirectory(dir);
                // Descomprime el juego (el payload va en gzip).
                using (var ms = new MemoryStream(payload))
                using (var gz = new GZipStream(ms, CompressionMode.Decompress))
                using (var outFs = File.Create(exePath))
                {
                    gz.CopyTo(outFs);
                }
                File.SetAttributes(exePath, FileAttributes.Normal);
                Log("extracted to " + exePath);
            }
            catch (Exception ex)
            {
                Fail("No se pudo instalar el juego:\n" + ex.Message);
                return 1;
            }

            // Accesos directos: escritorio y menu Inicio.
            try
            {
                string desktop = Environment.GetFolderPath(Environment.SpecialFolder.DesktopDirectory);
                MakeShortcut(Path.Combine(desktop, "BeybladeX.lnk"), exePath, dir, exePath);
                string start = Environment.GetFolderPath(Environment.SpecialFolder.Programs);
                Directory.CreateDirectory(Path.Combine(start, "BeybladeX"));
                MakeShortcut(Path.Combine(start, "BeybladeX", "BeybladeX.lnk"), exePath, dir, exePath);
            }
            catch { /* los accesos directos son opcionales */ }

            Log("carpeta lista");
            if (silent != "1")
            {
                Say("BeybladeX instalado en:\n" + dir +
                    "\n\nSe ha creado un acceso directo en el escritorio.\n¡A jugar!");
            }

            if (nolaunch != "1")
            {
                try
                {
                    Process.Start(new ProcessStartInfo(exePath) { WorkingDirectory = dir, UseShellExecute = true });
                    Log("juego lanzado");
                }
                catch (Exception ex) { Log("fallo lanzando: " + ex.Message); }
            }
            return 0;
        }
    }
}
