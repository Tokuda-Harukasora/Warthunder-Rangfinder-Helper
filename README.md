# War Thunder 测距助手 (Rangefinder Helper)

一个简单轻量的安卓应用：在（战争雷霆等游戏的）地图上量取两点之间的像素距离，结合比例尺换算为两点间的实际直线距离（米）。

## 功能

- 输入两点间水平距离 X（像素）与垂直距离 Y（像素）
- 输入比例尺：每 p 像素代表 N 米
- 一键计算实际直线距离：`距离 = √(X² + Y²) × N ÷ p`
- 计算后比例尺**保留不清零**，可连续多次测量
- X、Y 与比例尺输入框均带「清空」按钮
- 结果显示保留两位小数，单位为米

## 下载

从 [Releases](https://github.com/Tokuda-Harukasora/Warthunder-Rangfinder-Helper/releases/latest) 页面下载最新 APK，直接安装即可（minSdk 24 / Android 7.0+）。

## 使用说明

1. 打开应用，在地图上量取两点间的水平/垂直像素距离，填入 X 与 Y
2. 按地图比例尺填写「每 p 像素 = N 米」
3. 点击「计算直线距离」，得到两点间直线距离（米）
4. 比例尺会保留，重新输入 X/Y 即可继续测量下一次距离

## 从源码构建

本项目不使用 Gradle，直接调用 Android SDK 命令行工具构建：

```powershell
powershell -ExecutionPolicy Bypass -File build.ps1
```

依赖：

- Android SDK（build-tools 34.0.0 与 36.1.0、platforms;android-34）
- JDK 17+（开发环境使用 Android Studio 自带 JBR）

构建产物输出到 `dist\Rangefinder-v1.0.apk`（debug 签名）。

## 项目结构

```
AndroidManifest.xml                         应用清单
build.ps1                                   命令行构建脚本（aapt2 → javac → d8 → 打包 → 签名）
src/com/example/rangefinder/MainActivity.java  核心计算逻辑（勾股定理 + 比例尺换算）
res/layout/activity_main.xml                界面布局
res/values/strings.xml                      应用名称
res/mipmap/ic_launcher.png                  应用图标
tools/make_icon.py                          图标生成脚本（纯标准库）
tools/package_apk.py                        APK 打包脚本
```

## 许可

[GPL-3.0](LICENSE)
