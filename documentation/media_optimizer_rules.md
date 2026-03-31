🏗️ MASTER DESIGN DOCUMENT: Fitness Media Optimizer (Flutter Desktop)
Context: This document defines the architectural standards, technology stack, and engineering principles for the "Fitness Media Optimizer" project. All code generation must strictly adhere to these guidelines.

1. PROJECT OVERVIEW
A high-performance Desktop application (macOS & Windows) for batch processing media assets. Core Philosophy: Local-first (Edge Computing), Privacy-focused, High-performance. Primary Goal: Convert raw camera footage (500+ files) into optimized assets (H.265/WebP) and synchronize paths with a JSON manifest.

2. TECHNOLOGY STACK
Framework: Flutter (Latest Stable) for Desktop (macOS/Windows).

Language: Dart (Strict Linting enabled).

State Management: Riverpod (using Notifiers & code generation).

Media Engine: FFmpeg (integrated as a Sidecar Binary, NOT ffmpeg_kit).

AI Inference: ONNX Runtime (via onnxruntime package) using DirectML (Windows) / CoreML (macOS).

Local Database: Hive (for persisting user settings/presets).

File System: file_picker, path_provider, desktop_drop.

3. ARCHITECTURE (CLEAN ARCHITECTURE)
The project must follow strictly separated layers.

3.1. Layer Separation
Domain Layer (Core):

Pure Dart. NO Flutter dependencies. NO external libraries (except fpdart/equatable).

Contains: Entities, ValueObjects, Repository Interfaces, UseCases.


Rule: Use Cases must interact only with Repository Interfaces.

Data Layer (Infrastructure):

Implementations of Repositories.

Data Sources:

FFmpegCLIDataSource (Process.run wrappers).

FileSystemDataSource (File I/O).

ONNXLocalDataSource (AI Inference).

Contains DTOs (Data Transfer Objects) mapping JSON/Binary to Entities.

Presentation Layer (UI):

State: Riverpod Providers (AsyncNotifier).

Logic: ViewModels/Controllers.

UI: Flutter Widgets.

Rule: UI never calls Data Layer directly. It uses UseCases/Providers.

3.2. Dependency Injection
Use Riverpod for all DI.

Repositories and Data Sources must be injected via Providers to allow mocking and testing.

4. CONCURRENCY & PERFORMANCE
Main thread (UI) must NEVER be blocked.

4.1. The "Background Worker" Pattern
For batch processing (e.g., 500 videos), do NOT spawn a new Isolate for every file.

Requirement: Implement a long-living Worker Isolate that accepts a stream of commands (Command Pattern) via SendPort.


Memory Management: When passing raw image bytes between isolates, use TransferableTypedData to avoid memory copying overhead.

4.2.
Strategy Table 
JSON Parsing: Isolate.run()

Batch FFmpeg: Long-living Worker Isolate.

AI Inference: Isolate Pool + ONNX Runtime.

File I/O: Async/await in Main Isolate (non-blocking).

5. MEDIA PROCESSING PIPELINE
5.1.
FFmpeg Integration (Sidecar Binary) 
Do not use FFI or plugins for general transcoding. Use Process.start / Process.run.

Video Standard:

Codec: libx265 (HEVC).

Tag: -tag:v hvc1 (Required for Apple compatibility).

Container: .mp4.

Quality: User-configurable CRF (Default: 28).

Audio: -an (Remove audio) by default.

FPS: 24.

Image Standard:

Format: WebP.

Resize: Smart resize (max-width 800px).

5.2.
AI Super-Resolution (Upscaling) 

Model: Real-ESRGAN-General-x4v3 (Quantized to int8 if possible).


Tiling: Implement "Tiling" mechanism to process high-res images in chunks (128x128 or 256x256) to avoid GPU OOM.

Pre/Post-Processing: Isolate heavy logic (Normalization -> Inference -> De-normalization -> Tile Merging).

5.3.
Atomic Writes 
Always write output to a temporary file (.tmp).

Rename to the final filename only after success.

6. DESIGN PATTERNS 


Strategy: For "Completion Actions" (e.g., Open Folder, Show Notification, Upload to Cloud).

Command: For queuing files. Each file process is a Command object (VideoEncodeCommand, ImageUpscaleCommand).

Observer: For real-time progress updates from the Worker Isolate to the UI.

7. PLATFORM SPECIFICS & SECURITY
7.1. macOS Sandboxing 

Entitlements:

com.apple.security.files.user-selected.read-write: Boolean true.

com.apple.security.app-sandbox: Boolean false (during dev), true (production).


Binary Bundling: The ffmpeg binary must be placed in Contents/MacOS/ and have chmod +x permissions.

7.2. Windows
Place ffmpeg.exe and onnxruntime.dll alongside the main executable.

8. CONFIGURATION & MANIFEST
Manifest Sync: The app acts as the "Source of Truth". It reads exercises_manifest.json, matches filename (stem) to id, and updates paths.

Settings Persistence: User preferences (CRF, Output Dir) are saved in Hive.

⚠️ CRITICAL RULES FOR AI GENERATION

No ffmpeg_kit: Always generate code using Process.run and custom path resolution for the binary.

No Logic in UI: Widgets must only consume Providers. Logic goes to UseCases/Notifiers.

Error Handling: Use Either<Failure, Success> (fpdart) for domain return types.

Batching: If implementing a loop for >10 items, automatically suggest an Isolate/Stream approach.