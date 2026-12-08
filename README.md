# TorrentFlow

**A native-powered Android torrent downloader built with Flutter, Dart, and C++.**

<sub>Project Status: In Development</sub>

## Overview

TorrentFlow is an Android torrent downloader developed using Flutter and Dart, with a native C++ downloading engine powered by [libtorrent](https://github.com/arvidn/libtorrent).

The project explores integrating a native C++ library into a Flutter application through Dart FFI, combining Flutter's cross-platform UI capabilities with the performance and functionality of a native torrent engine.

## Features

- **Magnet Link Support:** Add torrents using magnet links.
- **Torrent File Support:** Load and add `.torrent` files.
- **Torrent Downloading:** Download torrent content using the native libtorrent engine.
- **Download Interface:** View and manage torrent downloads.
- **Native Integration:** Connect Flutter and Dart with a C++ engine using Dart FFI.
- **Local Database:** SQLite and Drift integration for local data storage.

*Some features and components are still under development.*

## Technologies Used

| Technology | Purpose |
|---|---|
| Flutter | Application UI |
| Dart | Application logic |
| C++ | Native torrent engine integration |
| libtorrent | Torrent downloading engine |
| Dart FFI | Dart-to-C++ communication |
| SQLite | Local database |
| Drift ORM | Database management |
| Android NDK | Native Android development |
| CMake | Native build configuration |
| Git & GitHub | Version control |

## Architecture

TorrentFlow uses a combination of Flutter and native C++ components.

**Application flow:**

1. Flutter provides the user interface.
2. Dart handles application logic and communicates with the native layer.
3. Dart FFI connects Dart with the C++ implementation.
4. The native C++ layer communicates with libtorrent to handle torrent downloading.

## Project Structure

```text
TorrentFlow/
├── android/
│   └── app/src/main/cpp/
├── lib/
│   ├── app/
│   ├── core/
│   │   ├── database/
│   │   ├── storage/
│   │   └── torrent_engine/
│   ├── features/
│   └── shared/
├── native/
│   └── libtorrent/
├── windows/
├── test/
├── pubspec.yaml
└── README.md
```

## Getting Started

### Prerequisites

- Flutter SDK
- Dart SDK
- Android Studio or Android SDK
- Android NDK
- CMake
- A compatible Android device or emulator

### Installation

**1. Clone the repository**

```bash
git clone --recurse-submodules https://github.com/byousaf742-del/Torrentflow.git
```

**2. Navigate to the project directory**

```bash
cd Torrentflow
```

**3. Install Flutter dependencies**

```bash
flutter pub get
```

**4. Configure the native libtorrent dependency**

Build and configure the libtorrent native library for your Android target ABI using the required Android NDK and CMake setup.

**5. Run the application**

```bash
flutter run
```

*Note: The native libtorrent build configuration and setup requirements must be completed before the application can be built and run successfully on another machine.*

## Development Status

TorrentFlow is an ongoing personal development project.

The current implementation includes torrent downloading functionality, magnet link and `.torrent` file support, and Flutter-to-C++ integration.

Further work includes improving download management, local data persistence, and overall application functionality.

## Third-Party Library

TorrentFlow uses [libtorrent](https://github.com/arvidn/libtorrent), an open-source BitTorrent implementation maintained by its contributors.

