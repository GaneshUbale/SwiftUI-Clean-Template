# SwiftUI Clean Template

A small SwiftUI starter app with a working example feature. The Items feature loads cached items from SwiftData, then refreshes them from JSONPlaceholder when online. Replace the sample endpoint and feature with your own app.

## Architecture

The app follows MVVM with Clean Architecture. Presentation renders UI state and forwards user actions; the Domain layer owns business rules and defines the contracts it needs; the Data layer obtains, stores, and maps external data to domain models.

The dependency rule points inward: Presentation calls Domain use cases, and Data implements Domain contracts. Keep the Domain layer independent of SwiftUI, UIKit, networking clients, and persistence frameworks. A typical request flows from a View to its ViewModel, through a Use Case and repository protocol, to a Data-layer repository and data source; the result is mapped to a domain model and returned to the UI.

## Architecture Diagram

```text
+-----------------------------------------------------------------------+
|                         PRESENTATION LAYER                            |
|                                                                       |
|   +--------------------+           +--------------------------+       |
|   |    SwiftUI View    | --------> |        ViewModel         |       |
|   | (Declarative UI)   | <-------- | (@Observable / State)    |       |
|   +--------------------+           +-------------+------------+       |
+---------------------------------------------------|-------------------+
                                                    | Calls
                                                    v
+-----------------------------------------------------------------------+
|                            DOMAIN LAYER                               |
|               (Pure Swift - No UIKit/SwiftUI imports)                 |
|                                                                       |
|   +--------------------+           +--------------------------+       |
|   |      Use Case      | --------> |   Repository Protocol    |       |
|   |  (Business Logic)  |           |       (Interface)        |       |
|   +---------+----------+           +-------------^------------+       |
|             |                                    |                    |
|             v                                    | Implements         |
|   +--------------------+                         |                    |
|   |      Entities      |                         |                    |
|   | (Core Data Models) |                         |                    |
|   +--------------------+                         |                    |
+--------------------------------------------------|--------------------+
                                                   |
+--------------------------------------------------|--------------------+
|                             DATA LAYER            |                    |
|                                                  |                    |
|   +--------------------+           +-------------+------------+       |
|   |   Data Sources     | <-------- | Repository Implementation |       |
|   | (API / SwiftData)  |           |      (DTO -> Entity)      |       |
|   +--------------------+           +--------------------------+       |
+-----------------------------------------------------------------------+
```

The Dependency Rule: Dependencies only point inward toward the Domain layer. The Domain layer never imports SwiftUI, UIKit, URLSession, or database frameworks.

## Layer Responsibilities

| Layer        | Components                                     | Responsibilities                                                                                          |
| ------------ | ---------------------------------------------- | --------------------------------------------------------------------------------------------------------- |
| Presentation | Views, ViewModels                              | Renders UI state and forwards user actions. ViewModels hold observable state and invoke use cases.        |
| Domain       | Entities, Use Cases, Repository Protocols      | Contains core business rules and models. Defines what data is needed without knowing where it comes from. |
| Data         | Repository Implementations, DTOs, Data Sources | Fetches raw data, maps DTOs to domain entities, and handles persistence and caching.                      |

## Folder Structure

The tree below reflects the folders and files currently in the project:

```text
SwiftUICleanTemplate/
├── Configuration/                     — Development, staging, and production xcconfig files
└── Sources/
    ├── App/
    │   ├── AppDIContainer.swift
    │   └── SwiftUICleanTemplateApp.swift
    ├── Core/
    │   ├── Extensions/                  — Swift/SwiftUI type extensions (empty)
    │   ├── Constants/
    │   │   ├── AppConstants.swift          - Defines the root `enum AppConstants {}`
    │   │   ├── AppConstants+API.swift      - Networking, timeouts, endpoints
    │   │   ├── AppConstants+Storage.swift  - UserDefaults, Keychain, SwiftData keys
    │   │   └── AppConstants+Design.swift   - Global spacing, corner radii, animations
    │   ├── Network/
    │   │   ├── APIClient.swift
    │   │   ├── AppEnvironment.swift
    │   │   ├── NetworkConfigFactory.swift
    │   │   ├── NetworkConfiguration.swift
    │   │   └── NetworkError.swift
    │   └── Storage/                     (empty)
    ├── Data/
    │   ├── DataSources/
    │   │   ├── ItemLocalDataSource.swift  — SwiftData reads and writes
    │   │   └── ItemRemoteDataSource.swift — API requests and DTO mapping
    │   ├── Models/
    │   │   └── ItemRecord.swift          — SwiftData persistence model
    │   ├── DTOs/
    │   │   └── ItemDTO.swift
    │   └── Repositories/
    │       └── ItemRepository.swift
    ├── Domain/
    │   ├── Entities/
    │   │   └── Item.swift
    │   ├── Interfaces/
    │   │   └── ItemRepositoryProtocol.swift
    │   └── UseCases/                    — Business-logic orchestration and contracts
    │       └── FetchItemsUseCaseProtocol.swift
    ├── Presentation/
    │   ├── Components/
    │   │   ├── Controls/                — Reusable interactive controls (buttons, sliders, pickers); empty
    │   │   └── Views/                   — Reusable display views (cards, cells, banners); empty
    │   ├── Features/
    │   │   └── SampleItem/
    │   │       ├── ItemDetailView.swift
    │   │       ├── ItemListView.swift
    │   │       ├── ItemListViewModel.swift
    │   │       └── ItemRoute.swift
    │   ├── Styles/                      — SwiftUI ButtonStyle, TextStyle, and ViewStyle implementations; empty
    │   └── ViewModifiers/               — Custom .modifier(…) extensions; empty
    └── SupportFiles/
        └── Assets.xcassets/
            ├── AccentColor.colorset/
            │   └── Contents.json
            ├── AppIcon.appiconset/
            │   └── Contents.json
            └── Contents.json
```

### Keeping dependencies clean

Repository and service protocols belong in Domain; their network or persistence implementations belong in Data. Keep API request/response DTOs in Data when they represent an external API schema, and map them to stable Domain models there. This keeps changes to a backend or storage system from leaking into business logic.

The `Services/` and `Repositories/` names can vary by project. In this template, the existing `Sources/Domain/Interfaces` contains repository contracts, while `Sources/Data/Repositories` contains their implementations.

## Current example

The Items feature demonstrates an offline-first read flow:

1. The repository reads persisted `ItemRecord` values from SwiftData and maps them to Domain `Item` values.
2. The UI displays those local values without waiting for a network request.
3. A refresh pulls JSONPlaceholder todos and upserts them into SwiftData.
4. Local edits are persisted and retained when remote refreshes arrive. The sample API is read-only, so local edits are not sent to a server.

`ItemRepository` coordinates two data sources: `ItemLocalDataSource` owns SwiftData operations, while `ItemRemoteDataSource` owns API requests and DTO mapping. SwiftData types stay in the Data layer; the Domain `Item` remains independent of SwiftData. The current files are grouped by layer:

- `Sources/App` — app entry point and dependency composition.
- `Sources/Core` — shared infrastructure, such as networking and storage.
- `Sources/Domain` — app concepts, repository contracts, and use cases.
- `Sources/Data` — API models and repository implementations.
- `Sources/Presentation` — feature views, view models, and navigation.

The sample uses remote IDs as stable local identifiers. If adapting this pattern to another product, define the product's identity, deletion, conflict, and synchronization rules before adding write-back sync.

This structure is intentionally small. When the app grows, organize feature-specific code together where that improves navigation, while keeping the dependency rule intact.

## Network environments

The project has Debug and Release build configurations for each environment:

| Scheme | Run, Test, Analyze | Profile, Archive |
| --- | --- | --- |
| `SwiftUICleanTemplate` (dev) | `Debug-Dev` | `Release-Dev` |
| `SwiftUICleanTemplate-Staging` | `Debug-Staging` | `Release-Staging` |
| `SwiftUICleanTemplate-Production` | `Debug-Prod` | `Release-Prod` |

Select one of these shared schemes in Xcode. Each action uses its matching build configuration, and each configuration points to the environment's `.xcconfig`, which supplies `APP_ENVIRONMENT` and `API_BASE_URL`. `NetworkConfigFactory` validates these values before the API client is created.

Production currently points to `https://jsonplaceholder.typicode.com`. Staging and dev use the non-routable `https://staging.invalid` and `https://dev.invalid` placeholders. Replace those values in `SwiftUICleanTemplate/Configuration/Staging.xcconfig` and `SwiftUICleanTemplate/Configuration/Development.xcconfig` with the corresponding service URLs before using those environments.

## Starting a feature

1. Add the feature's views and view model under `Sources/Presentation/Features`.
2. Use a `NavigationStack` and SwiftUI navigation links for the feature's navigation.
3. Add domain and data types only when the feature needs them.
4. Add dependencies to `AppDIContainer` and pass them into the feature's entry view.

Prefer SwiftUI's local `.sheet` and `.alert` modifiers for feature-level presentation. Add shared presentation infrastructure only if multiple features genuinely need it.
