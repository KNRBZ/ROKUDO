# ROKUDŌ - Build Instructions

## Prerequisites

### macOS/Linux
1. **Godot 4.1+** - Download from [godotengine.org](https://godotengine.org)
2. **iOS Export Templates** - Download from Godot after installing Godot
3. **Xcode 14+** (for iOS development)
4. **Apple Developer Account** (for code signing & deployment)

### Setup
```bash
# 1. Install Godot 4.1+
#    Download from official site or use package manager

# 2. Download iOS export templates in Godot
#    - Open Godot
#    - Go to Editor → Manage Export Templates
#    - Click "iOS" and download

# 3. Clone repository
git clone https://github.com/KNRBZ/ROKUDO.git
cd ROKUDO

# 4. Open in Godot
#    - Launch Godot
#    - Open Project → Open
#    - Select ROKUDO folder
```

## Building for iOS

### Step 1: Configure Export Settings

```
1. Project → Export
2. Select "iOS" (should already exist in export_presets.cfg)
3. Configure signing:
   - Code Sign Identity: "iPhone Developer" (debug) or "iPhone Distribution" (release)
   - Team ID: Your Apple Team ID
   - Provisioning Profile UUID: Select your provisioning profile
   - Provisioning Profile (Release): Select your distribution profile
```

### Step 2: Export as IPA

```
1. Project → Export
2. Select "iOS"
3. Click "Export Project"
4. Choose output location
5. Select "Create .ipa file for LiveContainer" or standard options
```

### Step 3: Deploy to Device

#### Option A: Using Xcode (Recommended for Development)

```bash
# 1. Export as Xcode project
#    - In export dialog, select "Export as Xcode Project"
#    - Godot creates an .xcodeproj file

# 2. Open in Xcode
open build/ROKUDO.xcodeproj

# 3. Select your device in Xcode
# 4. Set Team ID in Build Settings
# 5. Click Play (Build & Run) button
```

#### Option B: Using LiveContainer (Easier for Testing)

```bash
# 1. Install LiveContainer on your iOS device (from App Store)
# 2. Export ROKUDO as .ipa (unsigned)
# 3. Share IPA with LiveContainer app

# See: https://livecontainer.io for detailed instructions
```

#### Option C: Using Command Line

```bash
# 1. Export as Xcode project
# 2. Build with xcodebuild
xcodebuild -project build/ROKUDO.xcodeproj \
  -scheme ROKUDO \
  -configuration Release \
  -derivedDataPath build/derived \
  -destination generic/platform=iOS \
  -archivePath build/ROKUDO.xcarchive \
  archive

# 3. Export IPA
xcodebuild -exportArchive \
  -archivePath build/ROKUDO.xcarchive \
  -exportOptionsPlist ExportOptions.plist \
  -exportPath build
```

## Desktop Testing (Before iOS)

For quick iteration, test on desktop first:

```bash
# 1. Open in Godot
# 2. Project → Project Settings → Display
#    - Set window size to 1024x576 (iPhone aspect ratio)
# 3. Click Play button (F5)
# 4. Test controls with mouse (left click for touch)
```

## Troubleshooting

### Export Template Not Found
```
Error: "GLES3 target not found in templates"
Solution: Download iOS export templates
  Editor → Manage Export Templates → iOS → Download
```

### Code Signing Issues
```
Error: "Code sign identities"
Solution: 
  1. Open Xcode Preferences
  2. Accounts → Add Apple ID
  3. Download signing certificate
  4. Set Team ID in Godot export settings
```

### Device Deployment
```
Error: "Could not find device"
Solution:
  1. Connect iPhone via USB
  2. Trust the computer on iPhone
  3. Try different USB cable
  4. Restart Xcode and device
```

## Optimization Tips

### Before Export
1. Remove debug prints
2. Disable debug UI
3. Optimize texture sizes
4. Check performance profiler

### iOS-Specific
1. Use GLES3 renderer (mobile)
2. Enable texture compression (ASTC, ETC2)
3. Reduce physics tick rate if needed
4. Profile thermal performance

## Testing Checklist

- [ ] Game runs at 60 FPS
- [ ] Landscape orientation enforced
- [ ] Safe area properly handled
- [ ] Dynamic Island doesn't obscure content
- [ ] Touch controls responsive
- [ ] Audio working
- [ ] No crashes on device

## CI/CD (GitHub Actions)

Automated builds available via GitHub Actions. See `.github/workflows/` for configuration.

---

**Last Updated**: 2026-11-26
