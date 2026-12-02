# @identixia/facesdk-capacitor 1.3.0-beta.2

Identixia **Face LX 1.3.0-beta.2** bindings for **Ionic Capacitor** (Android + iOS).

## Install

```bash
npm install @identixia/facesdk-capacitor
npx cap sync
```

### Android

Add GitHub Packages credentials and the BOM in `android/build.gradle`:

```gradle
implementation platform("com.identixia:facesdk-bom:1.3.0")
implementation "com.identixia:facesdk-engine"
```

### iOS

Add the `facesdk-ios` 1.3.0 SPM package (IdentixiaFaceEngine) to the app target, then `pod install` if using CocoaPods.

## API

Lifecycle: `initialize`, `close`, `getStatus`, `getLicense`, `getCapabilities`, `getVersionInfo`, `getMachineCode`.

Engine: `detect`, `detectLargest`, `extractTemplate`, `compare`, `verify`, `checkLiveness`, `idvCheck`, `identify`.

Sessions: `activeLiveness*`, `tracker*`.

Matches Flutter / React Native Face LX 1.3.0-beta.2 bindings.

## Push

```bash
git init
git remote add origin https://github.com/identixia-IDV/facesdk-ionic-capacitor.git
git add .
git commit -m "Face LX 1.3.0-beta.2 Ionic Capacitor bindings"
git push -u origin main
git tag v1.3.0-beta.2 && git push origin v1.3.0-beta.2
```
