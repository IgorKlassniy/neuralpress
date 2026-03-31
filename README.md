# NEURALPRESS (Media Optimizer)

**High-integrity local media pipeline for repeatable asset production.**

NEURALPRESS is a desktop tool (Flutter) designed for developers and creators who need predictable, high-speed media optimization without data leaving their machine. It is not just a UI for FFmpeg; it is an architectural study in building reliable processing systems.

## 🏗 Key Architectural Pillars
- **Clean Architecture:** Strict separation between Data (FFmpeg execution), Domain (preset logic), and Presentation layers.
- **Functional Error Handling:** Leverages `fpdart` and the `Either` type to model failure paths explicitly.
- **Atomic Operations:** Uses `.tmp`-then-rename logic for outputs to minimize partial/corrupted result risk.
- **State Management:** Powered by `Riverpod` for a reactive, testable, and deterministic processing queue.

## 🛠 Setup & Installation

### Prerequisites
This project requires **FFmpeg** in the `./ffmpeg/bin` directory or available in your system `PATH`.

**Quick Setup (Windows):**
Automate provisioning of local binaries by running the provided PowerShell script:

```powershell
./setup_ffmpeg.ps1
```

If execution is blocked, run:

```powershell
Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope Process
```

The app is designed to look for local binaries first to ensure zero-dependency portability.

## 🚀 Key Features
- **Batch Processing:** Sequential media transcoding with real-time status tracking.
- **Transparent Logging:** Terminal-style console with copy-to-clipboard support for debugging.
- **Do-No-Harm Logic:** Automatically deletes output and keeps the original when the optimized result is not smaller.

## 🗺 Architecture Map
- `lib/src/features/media_optimizer/data/` - FFmpeg datasource, repository implementations, and infrastructure adapters.
- `lib/src/features/media_optimizer/domain/` - core entities and repository contracts used by business logic.
- `lib/src/features/media_optimizer/presentation/` - UI widgets, pages, and Riverpod notifiers/controllers.
- `lib/src/core/` - shared errors, services, providers, theme, and cross-cutting utilities.
- `lib/main.dart` - application bootstrap and root provider scope wiring.
