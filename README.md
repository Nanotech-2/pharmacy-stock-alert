# pharmacy_stock_alert

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.

## Setup for this project (quick)

1. Install Git (required by Flutter tools invoked by the project):

	 - Using winget (recommended on Windows):

		 ```powershell
		 winget install --id Git.Git -e --source winget
		 ```

	 - Or download: https://git-scm.com/download/win

	 Verify:

	 ```powershell
	 git --version
	 ```

2. Create the launcher icon file `assets/icon.png` (recommended 512×512 PNG). Two safe ways:

	 - One-line PowerShell (no script policy change needed):

		 ```powershell
		 $base64 = Get-Content -Raw .\assets\icon.png.base64; [IO.File]::WriteAllBytes('.\assets\icon.png',[Convert]::FromBase64String($base64))
		 ```

	 - Or use certutil:

		 ```powershell
		 certutil -decode .\assets\icon.png.base64 .\assets\icon.png
		 ```

	 If you prefer to run the provided script, run it with bypass:

	 ```powershell
	 powershell -ExecutionPolicy Bypass -NoProfile -File .\scripts\decode_icon.ps1
	 ```

3. Get dependencies and generate platform icons:

	 ```powershell
	 flutter pub get
	 dart run flutter_launcher_icons:main
	 ```

Notes:
- Replace `assets/icon.png` with a real 512×512 pharmacy-style PNG when available for best results.
- If `dart run` is unavailable, `flutter pub run flutter_launcher_icons:main` also works (deprecated notice is expected).
- To check for newer package versions: `flutter pub outdated`.

If you want, I can add a simple SVG pharmacy icon and a script to export a PNG from it — tell me and I'll add it.

### Automatic Git installer (optional)

I added a helper PowerShell script at `scripts/install_git_winget.ps1` that will try to install Git via `winget` if available. To run it (may require admin privileges):

```powershell
powershell -ExecutionPolicy Bypass -NoProfile -File .\scripts\install_git_winget.ps1
```

If the script cannot run or `winget` is not available, install Git manually from https://git-scm.com/download/win or via Chocolatey: `choco install git -y`.
