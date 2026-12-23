# OpenWrt x86/64 完整固件自动构建

面向 VMware / Intel N5105，基于 OpenWrt 25.12.7，使用 GitHub Actions 编译完整 EFI + SquashFS 固件，并把固件发布到 GitHub Releases。



## 默认参数

- OpenWrt：`v25.12.7`（可在 Actions Variables 修改）
- Target：`x86/64`
- EFI：启用
- Rootfs：SquashFS
- 自定义软件源：`https://github.com/harryzhaozy/luci-packages.git`
- 固件输出：`bin/targets/x86/64/`

> 注意：你当前系统的包版本来自自定义构建环境。新固件必须使用同一 OpenWrt 分支、同一架构，并且自定义 feed 中确实包含对应包及其依赖。首次构建前建议先只启用 `base` 配置，确认工具链和 feed 正常，再逐步启用全部软件。



## 构建选项

- `base`：基础系统 + LuCI + 常用网络/存储组件，不加入第三方软件。
- `full`：额外启用 `config/packages-full.txt` 中的第三方软件包。
- `custom_ref`：可选，指定 `harryzhaozy/luci-packages` 的分支或 tag；留空使用 `main`。
- `openwrt_ref`：可选，指定 OpenWrt tag/branch；留空使用仓库变量 `OPENWRT_REF`，默认 `v25.12.7`。

## 推荐先设置的仓库 Variables

`Settings → Secrets and variables → Actions → Variables`：

| 名称 | 默认值 | 说明 |
|---|---|---|
| `OPENWRT_REF` | `v25.12.6` | OpenWrt tag/branch |
| `CUSTOM_FEED_URL` | `https://github.com/harryzhaozy/luci-packages.git` | 自定义软件源 |
| `CUSTOM_FEED_NAME` | `custom` | feed 名称 |

不需要设置 GitHub Token；workflow 使用 `GITHUB_TOKEN` 发布 Release。

## 重要：自定义 feed 结构

OpenWrt feed 根目录应包含一个或多个软件包目录，每个软件包目录中有 `Makefile`，例如：

```text
luci-packages/
  luci-app-xxx/
    Makefile
  xxx/
    Makefile
```

如果你的 `luci-packages` 仓库并非这种 feed 结构（例如软件包放在 `packages/` 子目录），需要调整 `.github/workflows/build.yml` 中的 feed 接入方式。不要仅凭仓库名称判断结构。

## 软件包清单

- `config/packages-base.txt`：基础包。
- `config/packages-full.txt`：额外包。每行一个 OpenWrt `CONFIG_PACKAGE` 名称；`#` 开头为注释。
- 包名必须是 OpenWrt 构建系统识别的包名，不是 LuCI 菜单显示名称。
- `luci-i18n-*` 翻译包如果在对应 feed 中没有单独 Makefile，可能由 LuCI 构建系统自动生成或不提供；构建失败时先检查包是否存在，不要盲目添加。

## 重要风险与升级说明

1. **不要直接把新固件刷到唯一设备上。** 先在 VMware 克隆虚拟机或做快照，验证网络、Passwall、Docker、存储挂载和 LuCI。
2. SquashFS 固件升级通常不能保证保留所有第三方包的可写层状态；本项目把选定软件直接编入固件，升级后无需从 ASU 重新解析这些包。
3. 不要把旧系统完整 `/etc` 覆盖到新版本。先备份 `/etc/config`，升级后按需恢复。


## 构建产物

成功后会：
- 上传固件、校验文件和构建信息到 Actions Artifact；
- 在手动触发且 `publish_release=true` 时创建 GitHub Release；
- 生成 `sha256sums`。

默认不自动覆盖设备，也不执行远程刷机。
