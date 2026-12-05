# IDAPlugins

IDA Pro 9.5 插件. 已有 9.5 构建的直接使用上游发布包. 没有 9.5 构建的由 GitHub Actions 按 [HexRaysSA/ida-sdk](https://github.com/HexRaysSA/ida-sdk) `v9.5.0-release` 编译.

| 插件 | 来源 |
| --- | --- |
| hrtng | [KasperskyLab/hrtng v3.9.118](https://github.com/KasperskyLab/hrtng/releases/tag/v3.9.118) 的 `hrtng-ida9.5.zip` |
| BinDiff / BinExport | [Lil-Ran/build-bindiff-for-ida-9](https://github.com/Lil-Ran/build-bindiff-for-ida-9) `release-20261102-1` 的 Windows x64 / IDA 9.5 包 |
| Hex-Rays CodeXplorer | 本仓库 Actions, 源码 [REhints/HexRaysCodeXplorer](https://github.com/REhints/HexRaysCodeXplorer) `dc482673` |
| SigMaker | 本仓库 Actions, 源码 [A200K/IDA-Pro-SigMaker](https://github.com/A200K/IDA-Pro-SigMaker) `ec2f1f66` |
| ScyllaHide / idahide | 本仓库 Actions, 源码 [TKazer/ScyllaHide-For-IDA9.0RC](https://github.com/TKazer/ScyllaHide-For-IDA9.0RC) `7e919815`, 按 IDA SDK 9.5 编译 |
| augur | 本仓库 Actions, 源码 [0xdea/augur](https://github.com/0xdea/augur) `v1.2.1` (`db9cfd58`). 命令行程序 `augur.exe`, 不放进 IDA 的 plugins 目录 |
| haruspex | 本仓库 Actions, 源码 [0xdea/haruspex](https://github.com/0xdea/haruspex) `v1.2.1` (`a5a79be3`). 命令行程序 `haruspex.exe`, 不放进 IDA 的 plugins 目录 |

Actions 只在手动触发时编译, 每次选择一个目标. 插件产物在 artifact 里, 安装位置是 `%APPDATA%\Hex-Rays\IDA Pro\plugins`, 不覆盖 IDA 安装目录里的官方插件.
