# Android setup

Open `android-app/` in Android Studio with JDK 17 and install Android SDK 34. Sync Gradle. The configured `API_BASE_URL` defaults to `http://10.0.2.2:5000/` for an Android emulator. For a physical phone, use your machine's LAN IP and a network configuration suitable for development; production must use HTTPS. Run the Flask API on `0.0.0.0` for LAN testing.

This initial client provides a Compose shell and module navigation. Production authentication/session storage, upload UI, and all screens must be connected to their corresponding APIs before real users or medical data are used.
