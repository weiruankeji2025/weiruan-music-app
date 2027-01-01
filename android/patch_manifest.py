"""CI 生成安卓脚手架后注入 audio_service 所需声明。

- 权限：INTERNET / FOREGROUND_SERVICE /
  FOREGROUND_SERVICE_MEDIA_PLAYBACK / POST_NOTIFICATIONS / WAKE_LOCK
- AudioService 前台服务（mediaPlayback）+ MediaButtonReceiver
- MainActivity 改为继承 AudioServiceActivity（audio_service 要求）
"""
import pathlib
import re

manifest = pathlib.Path("android/app/src/main/AndroidManifest.xml")
text = manifest.read_text()

perms = """
    <uses-permission android:name="android.permission.INTERNET"/>
    <uses-permission android:name="android.permission.FOREGROUND_SERVICE"/>
    <uses-permission android:name="android.permission.FOREGROUND_SERVICE_MEDIA_PLAYBACK"/>
    <uses-permission android:name="android.permission.POST_NOTIFICATIONS"/>
    <uses-permission android:name="android.permission.WAKE_LOCK"/>
"""
if "FOREGROUND_SERVICE_MEDIA_PLAYBACK" not in text:
    text = text.replace("<application", perms + "    <application", 1)

service = """
        <service android:name="com.ryanheise.audioservice.AudioService"
            android:foregroundServiceType="mediaPlayback"
            android:exported="true">
            <intent-filter>
                <action android:name="android.media.session.MediaButtonReceiver"/>
            </intent-filter>
        </service>
        <receiver android:name="com.ryanheise.audioservice.MediaButtonReceiver"
            android:exported="true">
            <intent-filter>
                <action android:name="android.intent.action.MEDIA_BUTTON"/>
            </intent-filter>
        </receiver>
"""
if "AudioService" not in text:
    text = text.replace("</application>", service + "    </application>", 1)
manifest.write_text(text)

# MainActivity: FlutterActivity -> AudioServiceActivity
for kt in pathlib.Path("android/app/src/main/kotlin").rglob("MainActivity.kt"):
    src = kt.read_text()
    src = src.replace(
        "import io.flutter.embedding.android.FlutterActivity",
        "import com.ryanheise.audioservice.AudioServiceActivity",
    ).replace(": FlutterActivity()", ": AudioServiceActivity()")
    kt.write_text(src)
    print("patched", kt)
print("manifest patched")
