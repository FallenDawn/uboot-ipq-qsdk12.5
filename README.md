# AX3600 Recovery U-Boot

独立开发的 Xiaomi AX3600（Qualcomm IPQ807x）恢复型 U-Boot 项目。

## 当前开发策略

以 [uBootKit - Qualcomm IPQ Platform U-Boot](https://github.com/chenxin527/uboot-qsdk12.5-build) 为平台底座，固定上游版本见 [UPSTREAM.lock](UPSTREAM.lock)。不直接移植旧 IPQ60xx HTTPD 的整套实现，因为当前 uBootKit 已经具备新版 failsafe Web 框架和大部分高级恢复处理器。

## 已确认的底座能力

上游目标列表明确包含 `ipq807x_xiaomi_ax3600`，现有代码中已经存在：

- DHCP、failsafe Web UI 和网络配置。
- NAND 几何信息、SMEM 分区表信息读取。
- SMEM 分区和原始 NAND 读取备份。
- ART、CDT、U-Boot 上传与写入处理器。
- MIBIB 分区表解析/重载与 NAND 单镜像处理器。
- FIT initramfs 上传后从 RAM 启动。
- 手机端适配的 Web 管理界面。

这些是上游代码能力，不代表 AX3600 每一种写入路径都已完成设备级验证。具体审查见 [AX3600 recovery feature audit](docs/AX3600-RECOVERY-AUDIT.md)。

## 开发阶段

| 阶段 | 内容 | 状态 |
|---|---|---|
| 1 | 固定并审查 AX3600 IPQ807x/QSDK 12.5 底座 | 已完成初审 |
| 2 | 建立固定上游版本的 AX3600 CI 编译验证 | 已加入工作流，待首次运行 |
| 3 | 核对 AX3600 实际 NAND / SMEM / MIBIB 分区布局 | 等待设备只读信息 |
| 4 | ART 完整备份、校验与恢复保护 | 待设备布局验证 |
| 5 | CDT、U-Boot 双分区容量与写入保护 | 待设备布局验证 |
| 6 | MIBIB / 全 NAND IMG 设备专用验证 | 待设备布局验证 |
| 7 | FIT initramfs RAM 启动验证 | 待设备实测 |
| 8 | 完整恢复流程和发布 | 未发布 |

## CI 编译验证

GitHub Actions 工作流：`.github/workflows/ax3600-baseline-build.yml`

它会从固定 commit 拉取上游源码并编译 `xiaomi_ax3600`，只保留构建日志作为 Actions artifact。**该工作流不会发布或提供可刷写 U-Boot 二进制。**

## 设备信息采集

在 AX3600 当前运行的 QWRT 系统中执行以下只读命令：

```sh
cat /proc/mtd
cat /proc/cmdline
dmesg | grep -i nand
fw_printenv
```

分享 `fw_printenv` 前，请先遮盖 MAC 地址、序列号、密码、密钥和 token；保留分区名、地址、大小、启动槽位及非敏感启动参数。

还需要确认 ART 备份文件能够完整导出并计算 SHA-256。不要在布局确认前尝试 ART、CDT、MIBIB、U-Boot 或全 NAND 写入。

## 安全原则

1. 不从其他 IPQ60xx 设备推断 AX3600 的分区偏移、大小或写入目标。
2. 先做只读识别和备份，再开放任何破坏性操作。
3. ART 无线校准数据必须有可验证的设备原始备份。
4. 全 NAND IMG 写入必须匹配 AX3600 专用镜像布局，不能只依赖通用文件头判断。
5. initramfs 路径必须保持 RAM-only，不得写入 NAND。
6. 完成真实设备验证前，不发布标注为可刷写的 Release。

## License

本项目计划按 GPL-2.0 发布。上游 uBootKit 使用 GPL-2.0；导入或修改其代码时保留原有版权、许可证和修改声明。
