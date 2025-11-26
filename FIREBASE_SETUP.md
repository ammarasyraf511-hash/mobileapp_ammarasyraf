# Firebase Configuration Guide

## Quick Fix for "API key not valid" Error

Your ESP32 code uses:
- **API Key**: `AIzaSyDg2S121ZeMIf-opGPXeGRVX5x0UQSrICA`
- **Database URL**: `https://assesstment-3-default-rtdb.asia-southeast1.firebasedatabase.app`
- **Project ID**: `assesstment-3`

## Step 1: Get Missing Values from Firebase Console

1. Go to: https://console.firebase.google.com/project/assesstment-3/settings/general
2. Scroll down to **"Your apps"** section
3. Look for an Android app (or create one if it doesn't exist):
   - Package name: `com.example.exercise_1a2025`
4. Copy these values:
   - **App ID** (format: `1:123456789:android:abc123...`)
   - **Sender ID** (usually a number like `123456789`)

## Step 2: Update firebase_options.dart

Open `lib/firebase_options.dart` and replace:
- `appId: '1:123456789:android:abcdef123456'` with your actual App ID
- `messagingSenderId: '123456789'` with your actual Sender ID

## Step 3: Alternative - Use flutterfire configure (Recommended)

Run this command in your project directory:
```bash
dart pub global activate flutterfire_cli
flutterfire configure --project=assesstment-3 --platforms=android
```

This will automatically:
- Download `google-services.json` to `android/app/`
- Generate correct `firebase_options.dart` with all values

## Step 4: Rebuild App

```bash
flutter clean
flutter pub get
flutter run
```

## Troubleshooting

If you still get "API key not valid":
1. Make sure the API key in `firebase_options.dart` matches: `AIzaSyDg2S121ZeMIf-opGPXeGRVX5x0UQSrICA`
2. Verify the database URL matches: `https://assesstment-3-default-rtdb.asia-southeast1.firebasedatabase.app`
3. Check that your Android app exists in Firebase Console with package: `com.example.exercise_1a2025`

