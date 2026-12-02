# @identixia/facesdk-capacitor 1.3.0-beta.5

Ionic Capacitor **bindings only** for Identixia Face SDK. Natives come from published Maven/SPM packages — not from this repository.

| Layer | Package |
| --- | --- |
| Android | `com.identixia:facesdk-bom:1.3.0` + `facesdk-engine` |
| iOS | SPM `facesdk-ios` **1.3.0** (`IdentixiaFaceEngine`) via `Package.swift` |
| This binder | `@identixia/facesdk-capacitor` **1.3.0-beta.5** |

## Install

```bash
npm install github:identixia-IDV/facesdk-ionic-capacitor#v1.3.0-beta.5
npx cap sync
```

### Android

Configure GitHub Packages credentials (`gpr.user` / `gpr.key`) for `facesdk-android`.

### iOS

`Package.swift` depends on `facesdk-ios` 1.3.0. Ensure the Capacitor iOS app resolves that SPM product (`IdentixiaFaceEngine`).

## Demo

[face-recognition-liveness-sdk-ionic-capacitor](https://github.com/identixia-IDV/face-recognition-liveness-sdk-ionic-capacitor)
