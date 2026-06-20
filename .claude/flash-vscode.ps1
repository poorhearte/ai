# Flash the VS Code taskbar button until focused (Claude Code Stop/Notification hook)
$log = "$env:USERPROFILE\.claude\flash-debug.log"
"$(Get-Date -Format o)  fired" | Out-File -FilePath $log -Append -Encoding utf8
try {
  $cs = 'using System;using System.Runtime.InteropServices;public class WF{[StructLayout(LayoutKind.Sequential)]public struct FI{public uint cbSize;public IntPtr hwnd;public uint dwFlags;public uint uCount;public uint dwTimeout;}[DllImport("user32.dll")]public static extern bool FlashWindowEx(ref FI p);}'
  Add-Type -TypeDefinition $cs -ErrorAction SilentlyContinue
  $procs = @(Get-Process Code -ErrorAction SilentlyContinue | Where-Object { $_.MainWindowHandle -ne 0 })
  "  found $($procs.Count) Code window(s)" | Out-File -FilePath $log -Append -Encoding utf8
  foreach ($p in $procs) {
    $fi = New-Object WF+FI
    $fi.cbSize   = [Runtime.InteropServices.Marshal]::SizeOf([type]'WF+FI')
    $fi.hwnd     = $p.MainWindowHandle
    $fi.dwFlags  = 15
    $fi.uCount   = 0
    $fi.dwTimeout = 0
    [WF]::FlashWindowEx([ref]$fi) | Out-Null
  }
} catch {
  "  ERR: $($_.Exception.Message)" | Out-File -FilePath $log -Append -Encoding utf8
}
