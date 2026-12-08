# AI NEXUS 10K — Android Starter

**One Android home for discovering AI tools, services, and future integrations.**

AI NEXUS 10K is an early-stage Android client for a planned platform that will organize AI tools and connect them through secure backend services. This repository currently provides a lightweight directory interface and a GitHub Actions workflow for building a debug APK.

> **Project status:** Starter/demo build. The app currently contains sample directory entries. It is not yet connected to live third-party services and does not contain 10,000 verified or working integrations. The “10K” name describes the project target, not the current number of integrations.

## Current features

- Dark-themed Android interface
- Search through the sample AI integration directory
- Browse sample integrations by category
- Lightweight Android project structure
- GitHub Actions workflow to build a debug APK

## Device and build requirements

| Item | Setting |
|---|---|
| Application ID | `com.ainexus.tenk` |
| Minimum Android version | Android 6.0 (API 23) |
| Compile / target SDK | 35 |
| Java | 17 |
| Gradle | 8.9 |

The app is intended to be suitable for modest Android devices, including phones with 4 GB RAM. Actual performance depends on the device and future features added.

## Build the APK with GitHub Actions

You do not need to install Android Studio on your phone to use the included cloud build workflow.

1. Download and extract this project ZIP.
2. Sign in to GitHub and create a **new repository** (for example, `AI-NEXUS-10K-Android`).
3. Upload the extracted project files and folders to the repository's `main` branch. Keep the `.github/workflows/build-apk.yml` file in place.
4. Open the repository's **Actions** tab.
5. Select **Build AI NEXUS Android APK** and run the workflow if it has not started automatically.
6. Wait for the workflow to finish successfully.
7. Open the completed workflow run and download the artifact named **AI-NEXUS-10K-debug-apk**.
8. Extract the downloaded artifact ZIP and install `app-debug.apk` on your Android device. Android may ask you to allow installation from that source.

A debug APK is for testing. A public release should use a properly configured signed release build and a secure release process.

## Build locally

Requirements: JDK 17, Android SDK Platform 35, and Gradle 8.9.

From the project root, run:

```bash
gradle assembleDebug
```

The generated APK should be at:

```text
app/build/outputs/apk/debug/app-debug.apk
```

## Planned development roadmap

These are future development goals, not features that are already implemented:

1. **Backend API:** Build a secure service layer (for example, Python/FastAPI).
2. **Integration registry:** Store provider names, categories, capabilities, status, and documentation links.
3. **Provider adapters:** Implement and test individual APIs and supported MCP servers.
4. **Authentication:** Add secure user sign-in and provider authorization (OAuth where supported).
5. **AI orchestration:** Route user tasks to suitable connected tools with permission checks.
6. **Scale and monitoring:** Add database storage, caching, logging, rate limits, and health checks.
7. **Catalog growth:** Expand toward 10,000 entries while clearly distinguishing listed, tested, and live integrations.

## Suggested architecture

```text
Android app
    |
    v
Secure HTTPS API
    |
    +-- Authentication and authorization
    +-- Integration registry and search
    +-- AI task orchestration
    +-- Provider / MCP adapters
    |
    v
Database, cache, logs, and monitoring
    |
    v
Approved third-party AI services
```

## Security notes

- **Never** hard-code API keys, passwords, OAuth secrets, or private tokens in the Android app.
- Do not commit secrets or `.env` files to GitHub.
- Keep provider credentials on a secured backend and encrypt them at rest.
- Use HTTPS, least-privilege permissions, rate limits, and explicit user consent for integrations.
- Connect only to services and systems you are authorized to use, and follow each provider's terms.

## Repository contents

```text
AI-NEXUS-10K-Android/
├── .github/workflows/build-apk.yml  # GitHub Actions APK build
├── app/
│   ├── build.gradle.kts
│   └── src/main/
│       ├── AndroidManifest.xml
│       └── java/com/ainexus/tenk/MainActivity.kt
├── build.gradle.kts
├── gradle.properties
├── settings.gradle.kts
└── README.md
```

## Contributing

For now, keep changes focused and test that the debug APK builds. When adding an integration, document its provider, required permissions, data handling, API status, and test coverage. Do not describe an integration as live until it has been connected and verified.

## License

No license has been specified yet. Add a `LICENSE` file before distributing or accepting external contributions, and confirm that you have rights to use any third-party names, logos, and code included in the project.
