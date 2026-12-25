# 测试与验证 / Testing & Verification — WinPerf

## 简体中文

发布前对脚本做了静态验证（详见 [docs/TESTING.md](docs/TESTING.md)）：

| 检查 | 结果 |
| --- | --- |
| `scripts/perf-maintain.ps1` PowerShell AST 解析 | ✅ 0 语法错误 |
| `rollback.ps1` PowerShell AST 解析 | ✅ 0 语法错误 |
| `task-AutoMaintain.xml` XML 解析 | ✅ 合法 XML |
| 敏感信息扫描（路径 / 用户名 / 令牌 / 私钥） | ✅ 0 命中 |
| 在真机上执行清理 / 优化 | ⏸ 发布前刻意不执行，避免改动系统状态；请按 README 在测试机核对后使用 |

### 测试边界

发布前与 CI 仅做静态校验（PowerShell AST、XML 解析、必需文件与隐私扫描），刻意不执行清理、优先级调整或 TRIM，以免影响运行环境。真实机器上的效果需由使用者在测试环境自行执行 `-Level small` 并检查日志。

### 复现命令

```bash
pwsh -NoProfile -File ./tests/verify.ps1
```

## English

Static verification completed before release (see [docs/TESTING.md](docs/TESTING.md)):

| Check | Result |
| --- | --- |
| PowerShell AST parse of `scripts/perf-maintain.ps1` | ✅ 0 syntax errors |
| PowerShell AST parse of `rollback.ps1` | ✅ 0 syntax errors |
| XML parse of `task-AutoMaintain.xml` | ✅ Valid XML |
| Secret / personal-path scan | ✅ 0 hits |
| Running cleanup on a real machine during publication | ⏸ Deliberately skipped to avoid changing system state; review README and test on a lab machine first |

### Test boundary

Pre-release and CI checks are static only (PowerShell AST, XML parsing, required-file and privacy scans). Cleanup, priority changes and TRIM are deliberately not executed so the host is untouched. Real-world effects should be validated by users running `-Level small` on a lab machine and reviewing logs.

### Reproduce

```bash
pwsh -NoProfile -File ./tests/verify.ps1
```
