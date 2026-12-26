# Claude-Quiter

一键完全退出 Windows 版 Claude 客户端并杀死后台进程的批处理脚本。

正常退出 Claude 后，通常残留 `claude.exe` 的子进程，以及后台服务 `CoworkVMService`（`cowork-svc.exe`）。此脚本将一键杀死所有Cluade有关进程

## 文件

- `退出Claude.bat` — 主脚本（Windows）

## 用法

1. 先点 Claude 窗口右上角关闭，或直接从托盘退出 Claude。
2. 双击 `退出Claude.bat`；会弹一次 UAC 请求管理员权限。
3. 窗口会显示剩余进程列表，以及 `CoworkVMService` 的状态（正常应为 `STOPPED`）。

## 它做了什么

1. 自动提权到管理员（`CoworkVMService` 是 Windows 服务，普通权限杀不掉）。
2. `sc stop CoworkVMService` — 停止 Claude 的 Cowork 后台服务。
3. 结束 `claude.exe` 以及包内 helper：
   - `claude.exe`
   - `claude-ssh-askpass.exe`
   - `claude-ssh-proxy.exe`
   - `claude-ssh-broker.exe`
   - `claude-make-data-folder.exe`
   - `cowork-svc.exe`
   - `chrome-native-host.exe`
4. 再用 PowerShell 清理所有进程名包含 `claude` / `cowork`，或路径在 `WindowsApps\Claude_*` 下的残留进程。
5. 打印剩余进程和 `CoworkVMService` 状态。

## 说明

- 脚本针对的是通过 **Microsoft Store / MSIX** 安装的 Claude Windows 客户端（包名 `Claude_pzs8sxrjxfjjc`，路径在 `C:\Program Files\WindowsApps\Claude_*`）。
- `CoworkVMService` 是 Claude Cowork 功能（沙箱虚拟机）的后台服务，不是恶意程序。不用 Cowork 的话，可以让它不要开机自启（管理员 CMD）：

  ```cmd
  sc config CoworkVMService start= demand
  ```

  想恢复自启：`sc config CoworkVMService start= auto`。
- 强制结束会中断 Claude 正在进行的任务（聊天记录在服务端，不会丢）。
- 只是不要留下常驻进程；下次打开 Claude 时相关服务会按需重新启动。
- 使用前请确认路径与进程名和自己的 Claude 版本一致，脚本按当前 Claude 20.3155.1.0 x64 实测。
