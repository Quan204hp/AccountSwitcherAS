# Account Switcher AS

Theos tweak starter project. GitHub Actions builds a Debian package (`.deb`) and extracts `AccountSwitcherAS.dylib` as downloadable workflow artifacts.

## Repository layout

Keep `Makefile`, `control`, `Filter.plist`, and `Tweak.xm` in the repository root. Keep the workflow at `.github/workflows/build.yml`.

## Before building

1. In `Filter.plist`, replace `com.example.targetapp` with the target app's actual bundle identifier.
2. Commit all files to the repository's `main` branch.
3. Open the repository's **Actions** tab and select **Build Account Switcher AS**. A push to `main` also triggers a build.
4. Open the completed run and download **AccountSwitcherAS-build** under Artifacts. It contains the `.deb` and `AccountSwitcherAS.dylib` if the build succeeds.

## Important

This is source code, not a prebuilt or tested binary. The workflow has not yet been run against the target app/device. The tweak currently provides the account organizer UI/storage; it does not implement automatic logout/login for a particular game. The bundle identifier must be set correctly before use.
