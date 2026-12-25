# 通用回滚示例（需管理员 PowerShell）
# 本文件只保留通用写法；具体注册表值、服务名、任务名、网卡名请按自己的机器修改后再执行。

# 示例 1：恢复开机启动项（将 <APP_NAME> 与 <APP_PATH> 替换为实际值）
# New-ItemProperty -Path 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Run' -Name '<APP_NAME>' -Value '"<APP_PATH>"' -PropertyType String -Force

# 示例 2：恢复服务启动类型
# Set-Service -Name '<SERVICE_NAME>' -StartupType Automatic

# 示例 3：恢复视觉特效为"最佳性能"
# Set-ItemProperty -Path 'HKCU:\Control Panel\Desktop' -Name UserPreferencesMask -Value ([byte[]](0x9E,0x1E,0x07,0x80,0x12,0x00,0x00,0x00)) -Type Binary
# Set-ItemProperty -Path 'HKCU:\Control Panel\Desktop' -Name DragFullWindows -Value '1' -Type String
# Set-ItemProperty -Path 'HKCU:\Control Panel\Desktop' -Name MenuShowDelay -Value '400' -Type String

# 示例 4：重新启用被禁用的计划任务
# Enable-ScheduledTask -TaskPath '\Microsoft\Windows\Application Experience\' -TaskName 'PcaPatchDbTask'

# 示例 5：关闭游戏模式
# Set-ItemProperty 'HKCU:\Software\Microsoft\GameBar' -Name AutoGameModeEnabled -Value 0

# 示例 6：恢复内存压缩 / 页面合并
# Enable-MMAgent -MemoryCompression
# Enable-MMAgent -PageCombining

# 示例 7：恢复 Windows Search
# Set-Service -Name 'WSearch' -StartupType Automatic; Start-Service 'WSearch'

# 示例 8：关闭小部件 / Copilot 按钮
# Set-ItemProperty 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced' -Name TaskbarDa -Value 0
# Set-ItemProperty 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced' -Name TaskbarMn -Value 0

# 示例 9：恢复 DNS（将 <DNS_SERVER> 替换为你的网关或 DNS 地址）
# Set-DnsClientServerAddress -InterfaceAlias '<ADAPTER_NAME>' -ServerAddresses <DNS_SERVER>

Write-Host '回滚示例已加载；请按注释自行选择要执行的命令。' -ForegroundColor Green