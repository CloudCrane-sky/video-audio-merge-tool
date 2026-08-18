# 音视频合并工具

简单易用的 Windows 音视频处理工具集，基于 FFmpeg。

## 功能

本工具包含两个独立脚本：

1. **合并音视频.bat** - 批量合并同名的 .mp4 视频和 .m4a 音频文件
2. **concat_videos.ps1** - 拼接多个视频文件为一个视频

## 环境要求

- Windows 系统
- FFmpeg（需自行下载）

## 安装步骤

### 1. 下载 FFmpeg

前往 [FFmpeg 官网](https://ffmpeg.org/download.html) 下载 Windows 版本，或使用以下链接：
- [FFmpeg Windows 构建版](https://www.gyan.dev/ffmpeg/builds/)

### 2. 配置 FFmpeg

下载后解压，将 `ffmpeg.exe`、`ffplay.exe`、`ffprobe.exe` 放入工具目录下的 `ffmpeg_bin` 文件夹：

```
新建文件夹/
├── ffmpeg_bin/
│   ├── ffmpeg.exe
│   ├── ffplay.exe
│   └── ffprobe.exe
├── 合并音视频.bat
├── concat_videos.ps1
└── README.md
```

## 使用方法

### 合并音视频（.mp4 + .m4a）

**适用场景**：你有一堆同名的 .mp4 视频文件和 .m4a 音频文件，需要批量合并。

**使用步骤**：
1. 确保视频文件名与音频文件名一致（例如：`video1.mp4` 配 `video1.m4a`）
2. 将包含这些文件的**文件夹**拖到 `合并音视频.bat` 图标上
3. 等待处理完成，合并后的 .mkv 文件会输出到该文件夹下的 `merged` 子文件夹

**示例**：
```
输入文件夹/
├── lecture01.mp4
├── lecture01.m4a
├── lecture02.mp4
└── lecture02.m4a

处理后 →

输入文件夹/
├── merged/
│   ├── lecture01.mkv
│   └── lecture02.mkv
├── lecture01.mp4（保留原文件）
├── lecture01.m4a（保留原文件）
...
```

### 拼接多个视频

**适用场景**：将多个视频片段按顺序拼接成一个完整视频。

**使用步骤**：
1. 右键点击 `concat_videos.ps1`，选择"使用 PowerShell 运行"
2. 在弹出的文件选择对话框中，按住 Ctrl 或 Shift 多选要拼接的视频
3. 脚本会自动按文件名自然排序（P2 会排在 P10 前面）
4. 输出文件保存在第一个视频所在的文件夹，文件名格式：`merged_20260818_143000.mkv`

**或者**直接将多个视频文件拖到 `concat_videos.ps1` 上（需先创建对应的 .bat 启动器）。

## 技术细节

- 默认使用**无损拷贝**模式（`-c copy`），速度快且不损失画质
- 如果编码格式不兼容导致失败，会自动降级到重新编码模式
- 输出格式统一为 .mkv（兼容性好，支持多音轨）
- 原始文件不会被修改或删除

## 常见问题

**Q: 为什么拖文件夹到 bat 上没反应？**  
A: 检查 `ffmpeg_bin` 文件夹是否存在且包含三个 .exe 文件。

**Q: 可以处理其他格式吗？**  
A: `concat_videos.ps1` 支持 .mkv, .mp4, .mov, .flv, .avi, .ts, .wmv, .webm；`合并音视频.bat` 目前只支持 .mp4 + .m4a 组合。

**Q: 拼接视频时顺序不对？**  
A: 脚本会按文件名自然排序。建议统一命名格式，如 `part_01.mp4`, `part_02.mp4`。

## 许可

本工具脚本为开源项目。FFmpeg 遵循 LGPL/GPL 许可证，请遵守其使用条款。
