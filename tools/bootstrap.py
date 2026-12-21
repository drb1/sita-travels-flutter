"""Generate Flutter Android/Web wrappers with branding and release signing."""
from pathlib import Path
from PIL import Image
import json
import re
import shutil
import subprocess
import tempfile

root = Path(__file__).resolve().parents[1]
flutter = shutil.which("flutter")
if not flutter:
    raise SystemExit("Install Flutter stable and put flutter on PATH.")
with tempfile.TemporaryDirectory() as temporary:
    project = Path(temporary) / "sita_travels"
    subprocess.run(
        [flutter, "create", "--no-pub", "--empty",
         "--platforms=android,web", "--org=com.sitatravels", str(project)],
        check=True,
    )
    for folder in ("android", "web"):
        if not (root / folder).exists():
            shutil.copytree(project / folder, root / folder)

manifest = root / "android/app/src/main/AndroidManifest.xml"
s = manifest.read_text()
if "android.permission.INTERNET" not in s:
    s = re.sub(r"(<manifest[^>]*>)",
        r'\1\n    <uses-permission android:name="android.permission.INTERNET" />',
        s, count=1)
s = re.sub(r'android:label="[^"]+"', 'android:label="Sita Travels"', s, count=1)
manifest.write_text(s)

gradle = root / "android/app/build.gradle.kts"
if not gradle.exists():
    raise SystemExit("Expected Flutter Kotlin Gradle template. Check Flutter version.")
s = gradle.read_text()
s = re.sub(r'applicationId\s*=\s*"[^"]+"',
    'applicationId = "com.sitatravels.mobile"', s)
s = re.sub(r'compileSdk\s*=\s*[^\n]+', 'compileSdk = 36', s)
s = re.sub(r'targetSdk\s*=\s*[^\n]+', 'targetSdk = 36', s)
s = re.sub(r'minSdk\s*=\s*[^\n]+', 'minSdk = 24', s)
if "releaseKeyPropertiesFile" not in s:
    s = "import java.util.Properties\nimport java.io.FileInputStream\n\n" + s
    s = s.replace("android {", """val releaseKeyProperties = Properties()
val releaseKeyPropertiesFile = rootProject.file("key.properties")
if (releaseKeyPropertiesFile.exists()) {
    FileInputStream(releaseKeyPropertiesFile).use {
        releaseKeyProperties.load(it)
    }
}

android {""", 1)
    s = s.replace("    buildTypes {", """    signingConfigs {
        if (releaseKeyPropertiesFile.exists()) {
            create("release") {
                storeFile = file(releaseKeyProperties.getProperty("storeFile"))
                storePassword = releaseKeyProperties.getProperty("storePassword")
                keyAlias = releaseKeyProperties.getProperty("keyAlias")
                keyPassword = releaseKeyProperties.getProperty("keyPassword")
            }
        }
    }
    buildTypes {""", 1)
    default_signing = 'signingConfig = signingConfigs.getByName("debug")'
    if default_signing not in s:
        raise SystemExit("Release signing template changed; inspect Gradle file.")
    s = s.replace(default_signing,
        'signingConfig = signingConfigs.findByName("release")', 1)
    s += """
tasks.configureEach {
    if (name == "bundleRelease" || name == "assembleRelease") {
        doFirst {
            check(releaseKeyPropertiesFile.exists()) {
                "Missing android/key.properties release signing configuration"
            }
        }
    }
}
"""
gradle.write_text(s)

logo = Image.open(root / "assets/logo.png").convert("RGBA")
w, h = logo.size
icon = logo.crop((int(w*0.05), 0, int(w*0.95), int(h*0.84)))
for density, size in (("mdpi", 48), ("hdpi", 72), ("xhdpi", 96),
                      ("xxhdpi", 144), ("xxxhdpi", 192)):
    path = root / ("android/app/src/main/res/mipmap-" + density + "/ic_launcher.png")
    path.parent.mkdir(parents=True, exist_ok=True)
    icon.resize((size,size), Image.Resampling.LANCZOS).save(path)
for name,size in (("Icon-192.png",192),("Icon-512.png",512),
                  ("Icon-maskable-192.png",192),("Icon-maskable-512.png",512)):
    destination = root/"web/icons"/name
    destination.parent.mkdir(parents=True, exist_ok=True)
    icon.resize((size,size), Image.Resampling.LANCZOS).save(destination)
icon.resize((48,48), Image.Resampling.LANCZOS).save(root/"web/favicon.png")

html = root/"web/index.html"
html.write_text(html.read_text().replace(
    "sita_travels", "Sita Travels").replace(
    "A new Flutter project.", "Book travel with Sita Travels."))
path = root/"web/manifest.json"
data = json.loads(path.read_text())
data.update(name="Sita Travels",short_name="Sita Travels",
            description="Sita Travels booking companion",
            theme_color="#087b4d",background_color="#ffffff")
path.write_text(json.dumps(data,indent=2))
print("Android and Web scaffolds ready. Run flutter pub get.")
