---
name: ios-app-from-starter
description: Create a new iOS app from this starter. Use when the user asks to adopt, copy or rename the iOSStarter for a new product.
---

# Create an iOS app from iOSStarter

1. Work on a clean copy without `.git`, `.build` or DerivedData. Start a new Git repository afterwards.
2. From a clean working tree, run `scripts/rename_app.sh NewName com.company.newname`. It renames the target, scheme, `.xcodeproj` and bundle ID, and updates the CI and TestFlight workflows.
3. Check `git diff`. Package names (StarterCore, CatalogFeature, SettingsFeature, DesignSystem) stay as they are.
4. Replace the catalog feature and the README product description. Do not add demo data back into live paths.
5. Run `swift test` and the simulator build from README.md on macOS. If you cannot run them, say so explicitly.
6. For Firebase, follow docs/FIREBASE.md. Never commit GoogleService-Info.plist or credentials.
