namespace Velin.Windows;

internal static class Program
{
    [STAThread] static void Main(string[] args) { ApplicationConfiguration.Initialize(); if(args.Length==2&&args[0]=="--apply-update"){Environment.ExitCode=UpdateInstaller.Apply(args[1]);return;} using var single = new Mutex(true, "Local\\VELIN.Assistant", out var first); if (!first) { MessageBox.Show("VELIN is already running. Use its tray icon or Ctrl+Alt+Space."); return; } try { using var state = new Controller(); using var main = new MainForm(state); using var overlay = new OverlayForm(state); state.Main = main; state.Overlay = overlay; Application.Run(main); state.Updates.InstallPendingOnQuit(); } catch (Exception e) { MessageBox.Show(e.Message, "VELIN could not start", MessageBoxButtons.OK, MessageBoxIcon.Error); } }
}
