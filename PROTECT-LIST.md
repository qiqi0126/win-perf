# 保护清单（示例模板）

> 这是通用占位模板。请把示例进程名、路径替换为你自己机器上需要永久保护的对象。

## 一、示例：受保护应用 A

| 类别 | 示例内容 |
|---|---|
| 进程 | `ProtectedApp.exe` |
| 安装目录 | `%LOCALAPPDATA%\Programs\ProtectedApp\` |
| 数据目录 | `%APPDATA%\ProtectedApp\`、`%LOCALAPPDATA%\ProtectedApp\` |
| 计划任务 | `\ProtectedApp Autostart` |
| 服务 | `ProtectedApp_Service`（如有） |

## 二、示例：受保护应用 B

| 类别 | 示例内容 |
|---|---|
| 进程 | `RemoteTool.exe` |
| 安装目录 | `<应用安装目录>` |
| 服务 | `RemoteTool_Service`（如有） |
| 数据目录 | `%APPDATA%\RemoteTool\`、`%LOCALAPPDATA%\RemoteTool\` |

## 三、禁止行为（对上述对象一律适用）

1. 不结束进程（无论 `Stop-Process` / `taskkill` / 任务管理器）
2. 不停止、不修改、不卸载其服务
3. 不禁用、不修改其计划任务
4. 不修改其安装目录与数据目录下的任何文件（含配置、缓存、日志）
5. 不清理其产生的临时文件、崩溃转储、日志
6. 不修改其注册表项
7. 不重启、不关机、不注销
8. 不设置任何自动清理/自动优化程序、计划任务或开机脚本，使上述任何一条被自动触发
9. 不把上述目录加入任何清理工具的目标范围

## 四、如何在主脚本中配置

打开 `scripts/perf-maintain.ps1`，修改以下两行示例正则：

```powershell
$ProtectProcessRegex = '^(ProtectedApp|ProtectedApp_Service|RemoteTool|RemoteTool_Service)$'
$ProtectPathRegex    = 'ProtectedApp|RemoteTool'
```

任何后续修改都不得删除或削弱这两道过滤。