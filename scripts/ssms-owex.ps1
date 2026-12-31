# Launch SSMS with network-only credentials (equivalent of runas /netonly),
# reading the password from the OWEX_PASSWORD environment variable.
# runas.exe itself cannot accept a password on the command line, so this calls
# CreateProcessWithLogonW directly with LOGON_NETCREDENTIALS_ONLY.

$user = 'jason.mcnair@owex.corp'
$exe  = 'C:\Program Files (x86)\Microsoft SQL Server Management Studio 20\Common7\IDE\Ssms.exe'

if (-not $env:OWEX_PASSWORD) {
    Write-Error 'Environment variable OWEX_PASSWORD is not set.'
    exit 1
}

Add-Type -TypeDefinition @'
using System;
using System.Runtime.InteropServices;

public static class NetOnly {
    [StructLayout(LayoutKind.Sequential, CharSet = CharSet.Unicode)]
    struct STARTUPINFO {
        public int cb;
        public string lpReserved, lpDesktop, lpTitle;
        public int dwX, dwY, dwXSize, dwYSize, dwXCountChars, dwYCountChars, dwFillAttribute, dwFlags;
        public short wShowWindow, cbReserved2;
        public IntPtr lpReserved2, hStdInput, hStdOutput, hStdError;
    }

    [StructLayout(LayoutKind.Sequential)]
    struct PROCESS_INFORMATION {
        public IntPtr hProcess, hThread;
        public int dwProcessId, dwThreadId;
    }

    [DllImport("advapi32.dll", SetLastError = true, CharSet = CharSet.Unicode)]
    static extern bool CreateProcessWithLogonW(string user, string domain, string password,
        int logonFlags, string app, string cmdLine, int creationFlags, IntPtr env,
        string cwd, ref STARTUPINFO si, out PROCESS_INFORMATION pi);

    [DllImport("kernel32.dll")] static extern bool CloseHandle(IntPtr h);

    public static void Start(string user, string password, string exe) {
        var si = new STARTUPINFO();
        si.cb = Marshal.SizeOf(si);
        PROCESS_INFORMATION pi;
        const int LOGON_NETCREDENTIALS_ONLY = 2;
        if (!CreateProcessWithLogonW(user, null, password, LOGON_NETCREDENTIALS_ONLY,
                exe, null, 0, IntPtr.Zero, null, ref si, out pi))
            throw new System.ComponentModel.Win32Exception(Marshal.GetLastWin32Error());
        CloseHandle(pi.hProcess);
        CloseHandle(pi.hThread);
    }
}
'@

[NetOnly]::Start($user, $env:OWEX_PASSWORD, $exe)
