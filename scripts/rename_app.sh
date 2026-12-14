#!/usr/bin/env bash
# Renames the app target, scheme, Xcode project and bundle identifier by editing the committed project directly.
# Usage: scripts/rename_app.sh NewName com.company.newname
# Run from the repository root with a clean working tree. Review git diff before committing.
# Package names (StarterCore, CatalogFeature, SettingsFeature, DesignSystem) are not changed.
set -euo pipefail

OLD_NAME="iOSStarter"
OLD_BUNDLE="com.example.iosstarter"
OLD_PROJECT="$OLD_NAME.xcodeproj"
OLD_SCHEME="xcshareddata/xcschemes/$OLD_NAME.xcscheme"
FILES=(
  "$OLD_PROJECT/project.pbxproj"
  "$OLD_PROJECT/$OLD_SCHEME"
  .github/workflows/ci.yml
  .github/workflows/testflight.yml
  docs/TESTFLIGHT.md
)

if [ $# -ne 2 ]; then
  echo "Usage: $0 NewName com.company.newname" >&2
  exit 2
fi
NEW_NAME="$1"
NEW_BUNDLE="$2"

if [[ ! "$NEW_NAME" =~ ^[A-Za-z][A-Za-z0-9]*$ ]]; then
  echo "NewName must start with a letter and contain only letters and digits." >&2
  exit 2
fi
if [[ ! "$NEW_BUNDLE" =~ ^[A-Za-z][A-Za-z0-9-]*(\.[A-Za-z0-9-]+)+$ ]]; then
  echo "Bundle identifier must look like com.company.app (letters, digits, hyphens)." >&2
  exit 2
fi
if [ ! -d "$OLD_PROJECT" ]; then
  echo "Run this script from the repository root (missing $OLD_PROJECT)." >&2
  exit 1
fi
if [ -n "$(git status --porcelain)" ]; then
  echo "Working tree is not clean. Commit or stash your changes first." >&2
  exit 1
fi

for f in "${FILES[@]}"; do
  perl -pi -e "s/\Q$OLD_NAME\E/$NEW_NAME/g; s/\Q$OLD_BUNDLE\E/$NEW_BUNDLE/g" "$f"
done

git mv "$OLD_PROJECT" "$NEW_NAME.xcodeproj"
git mv "$NEW_NAME.xcodeproj/$OLD_SCHEME" "$NEW_NAME.xcodeproj/xcshareddata/xcschemes/$NEW_NAME.xcscheme"

echo "Renamed to $NEW_NAME.xcodeproj with bundle ID $NEW_BUNDLE. Review git diff before committing."
echo "Open the project in Xcode once and check the target, scheme and signing settings."
