# iOSStarter

Reusable SwiftUI starter inspired by Netanel6/AndroidStarter and Netanel6/WebStarter.
Native iOS 17+, Swift Observation, NavigationStack, async/await, injected repositories,
removable offline catalog, appearance settings and macOS CI.

## Run on a Mac
Install Xcode 15+ and select its command-line tools. Install XcodeGen:

```sh
brew install xcodegen
xcodegen generate
open iOSStarter.xcodeproj
```

Select the iOSStarter scheme and an installed iPhone simulator, then Run.
For a physical iPhone, set your development team and a unique bundle identifier.
No backend, credentials or signing account is needed for the simulator demo.

## Validate
```sh
swift test
xcodegen generate
xcodebuild -project iOSStarter.xcodeproj -scheme iOSStarter -sdk iphonesimulator -destination 'generic/platform=iOS Simulator' CODE_SIGNING_ALLOWED=NO build
```

## Adopt
Copy the folder excluding .git, .build and generated Xcode projects. Change the name,
scheme and bundle identifier in project.yml; regenerate the project. Update CI's project
and scheme arguments. Replace the catalog feature and this README's product description.
Initialize a new Git repository. There is no automatic rename script in this version.

DemoCatalogRepository is wired in StarterApp. To use HTTP, inject RemoteCatalogRepository
with a complete HTTPS endpoint returning an array of {id,title,summary}. Errors never
silently become demo results. There is no production backend or authentication configured.

Firebase is intentionally optional, not installed in this starter. Follow docs/FIREBASE.md
when adopting for the vehicle logbook. No vehicle-specific code is included.

## Validation status
Core tests, XcodeGen generation and the unsigned iOS simulator build passed on macos-15\nin [GitHub Actions run 47434853027](https://github.com/Netanel6/iOSStarter/actions/runs/47434853027),\nfor code commit 34ce5c9. No interactive simulator session, UI automation or physical-device\ntesting has been performed. Those checks remain necessary before product use.

See docs/ARCHITECTURE.md, docs/FIREBASE.md and AGENTS.md.
