# Android

平台脚手架由 CI 用 `flutter create --platforms=android` 生成
（与 cnm13 同做法），生成后运行 `patch_manifest.py` 注入
audio_service 后台播放/锁屏控制所需声明。包名 org.weiruan.weiruan_music（flutter create --org org.weiruan 生成）。
