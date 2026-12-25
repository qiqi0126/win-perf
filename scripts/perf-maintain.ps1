<#
  ============================================================
  Windows 分级「清理 + 性能优化」维护脚本（PowerShell 5.1 兼容）

  节奏（auto 模式）：
    · 每 10 分钟   → small
    · 每 30 分钟   → medium
    · 每 60 分钟   → large
    · 每天 00:00   → deep
    · 开机后首次   → full

  ★★ 请先配置保护清单 ★★
  修改下面的 $ProtectProcessRegex 与 $ProtectPathRegex，
  确保你不想被清理/回收/调整优先级的程序永远不会被触碰。
  ============================================================
#>

param([string]$Level = 'auto')

$ErrorActionPreference = 'SilentlyContinue'
$ProgressPreference    = 'SilentlyContinue'

$Root    = Join-Path $env:ProgramData 'WindowsPerf'
$LogDir  = Join-Path $Root 'logs'
$StatDir = Join-Path $Root 'stats'
New-Item -ItemType Directory -Force -Path $LogDir | Out-Null
New-Item -ItemType Directory -Force -Path $StatDir | Out-Null

$Now      = Get-Date
$LogFile  = Join-Path $LogDir ('maintain-' + $Now.ToString('yyyy-MM-dd') + '.log')
$StatFile = Join-Path $StatDir 'metrics.csv'

# ===== 保护清单（示例占位符，请改成自己的受保护对象） =====
$ProtectProcessRegex = '^(ProtectedApp|ProtectedApp_Service)$'
$ProtectPathRegex    = 'ProtectedApp'
$SystemProcessRegex  = '^(System|Idle|Registry|Memory Compression|dwm|MsMpEng|csrss|wininit|winlogon|services|lsass|smss|svchost|fontdrvhost|sihost|explorer|SearchHost|StartMenuExperienceHost|TextInputHost|ShellExperienceHost)$'

function Write-Log {
    param([string]$Msg)
    $line = '[' + (Get-Date -Format 'HH:mm:ss') + '] [' + $script:RunLevel + '] ' + $Msg
    Add-Content -Path $LogFile -Value $line -Encoding UTF8
}

function Test-ProtectedPath {
    param([string]$P)
    return ($P -match $ProtectPathRegex)
}

# ===== Win32 性能 API =====
$perfCs = @"
using System;
using System.Runtime.InteropServices;
public class WinPerf {
    [DllImport("psapi.dll", SetLastError=true)]
    public static extern bool EmptyWorkingSet(IntPtr hProcess);
    [DllImport("kernel32.dll", SetLastError=true)]
    public static extern IntPtr OpenProcess(uint dwDesiredAccess, bool bInheritHandle, int dwProcessId);
    [DllImport("kernel32.dll", SetLastError=true)]
    public static extern bool CloseHandle(IntPtr hObject);
    [DllImport("user32.dll")]
    public static extern IntPtr GetForegroundWindow();
    [DllImport("user32.dll", SetLastError=true)]
    public static extern uint GetWindowThreadProcessId(IntPtr hWnd, out uint lpdwProcessId);
    public static bool TrimProcess(int pid) {
        IntPtr h = OpenProcess(0x0100 | 0x0400, false, pid);
        if (h == IntPtr.Zero) { return false; }
        bool ok = EmptyWorkingSet(h);
        CloseHandle(h);
        return ok;
    }
    public static int GetForegroundPid() {
        IntPtr h = GetForegroundWindow();
        if (h == IntPtr.Zero) { return 0; }
        uint pid = 0;
        GetWindowThreadProcessId(h, out pid);
        return (int)pid;
    }
}
"@
try { Add-Type -TypeDefinition $perfCs -ErrorAction Stop } catch {}

function Clear-TempPath {
    param([string]$Path, [string]$Label, [switch]$Recurse)
    if (-not (Test-Path -LiteralPath $Path)) { return 0 }
    $before = 0
    $b = Get-ChildItem -LiteralPath $Path -Recurse -Force -ErrorAction SilentlyContinue |
         Measure-Object -Property Length -Sum -ErrorAction SilentlyContinue
    if ($b) { $before = [double]$b.Sum }
    $items = Get-ChildItem -LiteralPath $Path -Force -ErrorAction SilentlyContinue
    foreach ($it in $items) {
        if (Test-ProtectedPath $it.FullName) { continue }
        try { Remove-Item -LiteralPath $it.FullName -Recurse:$Recurse -Force -ErrorAction Stop } catch {}
    }
    $after = 0
    $a = Get-ChildItem -LiteralPath $Path -Recurse -Force -ErrorAction SilentlyContinue |
         Measure-Object -Property Length -Sum -ErrorAction SilentlyContinue
    if ($a) { $after = [double]$a.Sum }
    return [math]::Round((($before - $after) / 1MB), 1)
}

# ===== 级别判定 =====
$RunLevel = $Level
if ($Level -eq 'auto') {
    $upMin = ((Get-Date) - (Get-CimInstance Win32_OperatingSystem).LastBootUpTime).TotalMinutes
    if ($upMin -lt 6) {
        $RunLevel = 'full'
    } elseif ($Now.Minute -eq 0 -and $Now.Hour -eq 0) {
        $RunLevel = 'deep'
    } elseif ($Now.Minute -eq 0) {
        $RunLevel = 'large'
    } elseif (($Now.Minute % 30) -eq 0) {
        $RunLevel = 'medium'
    } else {
        $RunLevel = 'small'
    }
}

# ===== 可关闭的后台进程白名单（不会包含保护对象） =====
$KillList = @('WinStore.App', 'Widgets', 'WidgetService')

function Kill-BackgroundApps {
    $killed = 0
    foreach ($name in $KillList) {
        if ($name -match $ProtectProcessRegex) { continue }
        $procs = @(Get-Process -Name $name -ErrorAction SilentlyContinue)
        foreach ($p in $procs) {
            if ($p.ProcessName -match $ProtectProcessRegex) { continue }
            try {
                $ws = [math]::Round($p.WS / 1MB)
                Stop-Process -Id $p.Id -Force -ErrorAction Stop
                Write-Log ('已关闭后台: ' + $p.ProcessName + ' pid=' + $p.Id + ' (' + $ws + ' MB)')
                $killed++
            } catch {}
        }
    }
    return $killed
}

# ===== 性能优化函数 =====
function Test-PowerScheme {
    $active = (powercfg /getactivescheme) -replace '.*\((.*)\)','$1'
    if ($active -notmatch '卓越性能') {
        powercfg /setactive fd508a3f-b202-480d-9b27-b1cafeed44b8 2>&1 | Out-Null
        Write-Log '已恢复电源计划=卓越性能'
    }
}

function Clear-DnsCache {
    ipconfig /flushdns 2>&1 | Out-Null
}

function Invoke-MemoryTrim {
    param([int]$Threshold = 80)
    $os = Get-CimInstance Win32_OperatingSystem
    $usedPct = 100 - ($os.FreePhysicalMemory / $os.TotalVisibleMemorySize * 100)
    if ($usedPct -lt $Threshold) { return }
    $fgPid = 0
    try { $fgPid = [WinPerf]::GetForegroundPid() } catch {}
    $freed = 0
    $count = 0
    $candidates = Get-Process | Where-Object {
        $_.WS -gt 100MB -and
        $_.Id -ne $fgPid -and
        $_.ProcessName -notmatch $ProtectProcessRegex -and
        $_.ProcessName -notmatch $SystemProcessRegex
    }
    foreach ($p in $candidates) {
        $before = $p.WS
        $ok = $false
        try { $ok = [WinPerf]::TrimProcess($p.Id) } catch {}
        if ($ok) {
            Start-Sleep -Milliseconds 3
            $p.Refresh()
            $freed += [math]::Max(0, ($before - $p.WS))
            $count++
        }
    }
    if ($count -gt 0) {
        Write-Log ('内存回收: ' + $count + ' 个后台进程, 释放约 ' + [math]::Round($freed / 1MB) + ' MB')
    }
}

function Set-ForegroundPriority {
    $fgPid = 0
    try { $fgPid = [WinPerf]::GetForegroundPid() } catch {}
    if ($fgPid -le 4) { return }
    $p = Get-Process -Id $fgPid -ErrorAction SilentlyContinue
    if (-not $p) { return }
    if ($p.ProcessName -match $ProtectProcessRegex) { return }
    if ($p.ProcessName -match $SystemProcessRegex) { return }
    try {
        if ($p.PriorityClass -eq 'Normal' -or $p.PriorityClass -eq 'BelowNormal' -or $p.PriorityClass -eq 'Idle') {
            $p.PriorityClass = 'AboveNormal'
            Write-Log ('前台进程提权: ' + $p.ProcessName)
        }
    } catch {}
}

function Get-Hotspots {
    $s1 = @{}
    Get-Process | ForEach-Object { $s1[$_.Id] = $_.CPU }
    Start-Sleep -Milliseconds 700
    $hot = Get-Process | ForEach-Object {
        $old = $s1[$_.Id]
        if ($old -ne $null) {
            $delta = $_.CPU - $old
            if ($delta -gt 0.3) {
                [pscustomobject]@{ Name = $_.ProcessName; Id = $_.Id; CPU = [math]::Round($delta / 0.7, 0); WS = [math]::Round($_.WS / 1MB) }
            }
        }
    } | Sort-Object CPU -Descending | Select-Object -First 3
    foreach ($h in $hot) {
        Write-Log ('CPU热点: ' + $h.Name + ' ~' + $h.CPU + '% (' + $h.WS + ' MB)')
    }
}

function Update-DiskTrim {
    $marker = Join-Path $Root 'last-trim.txt'
    $need = $true
    if (Test-Path $marker) {
        $last = Get-Content $marker -ErrorAction SilentlyContinue | Select-Object -First 1
        if ($last) {
            try { if (((Get-Date) - [datetime]$last).TotalDays -lt 7) { $need = $false } } catch {}
        }
    }
    if ($need) {
        Write-Log '执行 SSD TRIM（每周一次）...'
        Optimize-Volume -DriveLetter C -ReTrim -ErrorAction SilentlyContinue
        Get-Date -Format 's' | Set-Content $marker -Encoding UTF8
        Write-Log 'SSD TRIM 完成'
    }
}

# ===== 服务规则（仅示例标准服务，绝不含保护对象） =====
$ServiceRules = @{
    'DiagTrack'              = 'Manual'
    'dmwappushservice'       = 'Manual'
    'MapsBroker'             = 'Manual'
    'RetailDemo'             = 'Manual'
    'WMPNetworkSvc'          = 'Manual'
    'WSearch'                = 'Disabled'
    'DoSvc'                  = 'Disabled'
}
$StartMap = @{ 'Disabled' = 4; 'Manual' = 3; 'Auto' = 2 }
$ScMap    = @{ 'Disabled' = 'disabled'; 'Manual' = 'demand'; 'Auto' = 'auto' }

function Check-Services {
    param([switch]$Repair)
    foreach ($svcName in $ServiceRules.Keys) {
        if ($svcName -match $ProtectProcessRegex) { continue }
        $svc = Get-CimInstance Win32_Service -Filter ("Name='" + $svcName + "'") -ErrorAction SilentlyContinue
        if (-not $svc) { continue }
        $want = $ServiceRules[$svcName]
        $regPath = 'HKLM:\SYSTEM\CurrentControlSet\Services\' + $svcName
        $cur = Get-ItemProperty -Path $regPath -Name Start -ErrorAction SilentlyContinue
        $curStart = -1
        if ($cur) { $curStart = [int]$cur.Start }
        if ($curStart -ne $StartMap[$want]) {
            if (-not $Repair) { Write-Log ('服务状态异常(未修): ' + $svcName); continue }
            $null = sc.exe config $svcName start= $ScMap[$want] 2>&1
            $chk = Get-ItemProperty -Path $regPath -Name Start -ErrorAction SilentlyContinue
            if (-not ($chk -and ([int]$chk.Start -eq $StartMap[$want]))) {
                try { Set-ItemProperty -Path $regPath -Name Start -Value $StartMap[$want] -Type DWord -ErrorAction Stop } catch {}
                $chk = Get-ItemProperty -Path $regPath -Name Start -ErrorAction SilentlyContinue
            }
            if ($chk -and ([int]$chk.Start -eq $StartMap[$want])) {
                Write-Log ('已修正服务: ' + $svcName + ' -> ' + $want)
            } else {
                Write-Log ('服务修正失败(受保护): ' + $svcName)
            }
        }
        if (($want -ne 'Manual') -and ($svc.State -eq 'Running')) {
            if (-not $Repair) { continue }
            $null = sc.exe stop $svcName 2>&1
            Write-Log ('已停止服务: ' + $svcName)
        }
    }
}

function Check-Optimizations {
    $mm = Get-MMAgent -ErrorAction SilentlyContinue
    if ($mm -and (-not $mm.MemoryCompression)) {
        try { Enable-MMAgent -MemoryCompression -ErrorAction Stop; Write-Log '已重新开启内存压缩' } catch {}
    }
    $vfx = (Get-ItemProperty 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\VisualEffects' -Name VisualFXSetting -ErrorAction SilentlyContinue).VisualFXSetting
    if ($vfx -ne 2) {
        Set-ItemProperty 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\VisualEffects' -Name VisualFXSetting -Value 2 -Type DWord -ErrorAction SilentlyContinue
        Write-Log '已恢复视觉特效=最佳性能'
    }
    $gm = (Get-ItemProperty 'HKCU:\Software\Microsoft\Windows\CurrentVersion\GameBar' -Name AutoGameModeEnabled -ErrorAction SilentlyContinue).AutoGameModeEnabled
    if ($gm -ne 1) {
        Set-ItemProperty 'HKCU:\Software\Microsoft\Windows\CurrentVersion\GameBar' -Name AutoGameModeEnabled -Value 1 -Type DWord -ErrorAction SilentlyContinue
        Write-Log '已恢复游戏模式'
    }
    Test-PowerScheme
}

function Write-Metrics {
    $os = Get-CimInstance Win32_OperatingSystem
    $freeGB  = [math]::Round($os.FreePhysicalMemory / 1MB, 2)
    $usedPct = [math]::Round(100 - ($os.FreePhysicalMemory / $os.TotalVisibleMemorySize * 100), 0)
    $procCnt = (Get-Process).Count
    $svcCnt  = (Get-Service | Where-Object { $_.Status -eq 'Running' }).Count
    if (-not (Test-Path $StatFile)) {
        Set-Content -Path $StatFile -Value 'time,level,free_mem_GB,used_pct,processes,running_services' -Encoding UTF8
    }
    $row = $Now.ToString('yyyy-MM-dd HH:mm') + ',' + $RunLevel + ',' + $freeGB + ',' + $usedPct + ',' + $procCnt + ',' + $svcCnt
    Add-Content -Path $StatFile -Value $row -Encoding UTF8
    return @{ Free = $freeGB; Used = $usedPct; Proc = $procCnt; Svc = $svcCnt }
}

# ================= 执行 =================
Write-Log '================ 开始 ================'

$killedTotal = Kill-BackgroundApps
$freedTotal = 0

if ($RunLevel -eq 'small') {
    $freedTotal += Clear-TempPath -Path (Join-Path $env:LOCALAPPDATA 'Temp') -Label '用户Temp' -Recurse
    Clear-DnsCache
    Invoke-MemoryTrim -Threshold 85
    Test-PowerScheme

} elseif ($RunLevel -eq 'medium') {
    $freedTotal += Clear-TempPath -Path (Join-Path $env:LOCALAPPDATA 'Temp') -Label '用户Temp' -Recurse
    $freedTotal += Clear-TempPath -Path (Join-Path $env:SystemRoot 'Temp') -Label 'WindowsTemp' -Recurse
    $freedTotal += Clear-TempPath -Path (Join-Path $env:LOCALAPPDATA 'D3DSCache') -Label 'DX缓存' -Recurse
    Clear-DnsCache
    Invoke-MemoryTrim -Threshold 70
    Check-Optimizations
    Check-Services -Repair

} elseif ($RunLevel -eq 'large' -or $RunLevel -eq 'deep' -or $RunLevel -eq 'full') {
    $userDirs = Get-ChildItem (Join-Path $env:SystemDrive 'Users') -Directory -ErrorAction SilentlyContinue
    foreach ($u in $userDirs) {
        $freedTotal += Clear-TempPath -Path (Join-Path $u.FullName 'AppData\Local\Temp') -Label ('Temp(' + $u.Name + ')') -Recurse
    }
    $freedTotal += Clear-TempPath -Path (Join-Path $env:SystemRoot 'Temp') -Label 'WindowsTemp' -Recurse
    $freedTotal += Clear-TempPath -Path (Join-Path $env:LOCALAPPDATA 'CrashDumps') -Label '崩溃转储' -Recurse
    $freedTotal += Clear-TempPath -Path (Join-Path $env:SystemRoot 'Minidump') -Label 'Minidump' -Recurse
    $freedTotal += Clear-TempPath -Path (Join-Path $env:SystemRoot 'LiveKernelReports') -Label 'LiveKernel' -Recurse
    $freedTotal += Clear-TempPath -Path (Join-Path $env:SystemRoot 'Logs\CBS') -Label 'CBS日志' -Recurse
    $freedTotal += Clear-TempPath -Path (Join-Path $env:SystemRoot 'Panther') -Label 'Panther日志' -Recurse
    $freedTotal += Clear-TempPath -Path (Join-Path $env:LOCALAPPDATA 'D3DSCache') -Label 'DX缓存' -Recurse
    Clear-DnsCache
    Invoke-MemoryTrim -Threshold 65
    Set-ForegroundPriority
    Get-Hotspots
    Check-Optimizations
    Check-Services -Repair

    if ($RunLevel -eq 'deep' -or $RunLevel -eq 'full') {
        try { Clear-RecycleBin -Force -ErrorAction Stop; Write-Log '回收站已清空' } catch {}
        $freedTotal += Clear-TempPath -Path (Join-Path $env:SystemRoot 'SoftwareDistribution\Download') -Label '更新缓存' -Recurse
        $oldLogs = Get-ChildItem -LiteralPath $LogDir -Filter 'maintain-*.log' -ErrorAction SilentlyContinue |
                   Where-Object { $_.LastWriteTime -lt $Now.AddDays(-14) }
        foreach ($f in $oldLogs) { Remove-Item -LiteralPath $f.FullName -Force -ErrorAction SilentlyContinue }
        if ($RunLevel -eq 'full') { Update-DiskTrim }
    }
} else {
    Write-Log ('未知级别: ' + $RunLevel + '，按 small 处理')
    $freedTotal += Clear-TempPath -Path (Join-Path $env:LOCALAPPDATA 'Temp') -Label '用户Temp' -Recurse
}

if ($RunLevel -ne 'small') {
    $m = Write-Metrics
    $protected = @(Get-Process | Where-Object { $_.ProcessName -match $ProtectProcessRegex })
    if ($ProtectProcessRegex -notmatch 'ProtectedApp' -and $protected.Count -eq 0) {
        Write-Log '【警告】未检测到受保护进程，请核对保护清单配置'
    }
    Write-Log ('完成: 释放 ' + $freedTotal + ' MB, 关闭后台 ' + $killedTotal + ' 个, 可用 ' + $m.Free + ' GB (' + $m.Used + '%), 进程 ' + $m.Proc + ', 服务 ' + $m.Svc)
} else {
    Write-Log ('小清完成: 释放 ' + $freedTotal + ' MB, 关闭后台 ' + $killedTotal + ' 个')
}
Write-Log '================ 结束 ================'