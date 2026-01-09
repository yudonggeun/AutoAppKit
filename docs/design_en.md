# App Builder Design Document

This document describes the design of the App Builder's architecture, data models, and UI structure.

## 1. Data Models

### 1.1 Project (SwiftData)
A project is a management unit for an individual app.
- `id: UUID`
- `name: String`: App name
- `bundleId: String?`: Bundle identifier
- `selectedLanguage: String`: Current language code to display (e.g., "en", "ko")
- `supportedLanguages: [String]`: List of languages supported in the project.
- `createdAt: Date`
- `screenshotTools: [ScreenshotToolData]`: Screenshot tool data within the project.

### 1.2 ScreenshotToolData
Information for an instance of the Screenshot Tool.
- `id: UUID`
- `title: String`: Tab name
- `frames: [FrameData]`: List of screenshot frames.

### 1.3 Canvas & Elements
Defines the structure within a frame.
- **FrameData**:
    - `id: String`: Unique ID for component identification (e.g., "frame-1", "header-section")
    - `description: String?`: Description of the frame for AI context
    - `name: String`: Frame name (for layer organization)
    - `size: CGSize`: Frame specification
    - `layoutType: LayoutType`: Arrangement mode
    - `spacing: Double`: Spacing between elements
    - `background: BackgroundStyle`: Background information
    - `elements: [CanvasElement]`: List of elements
    - `subFrames: [FrameData]`: Recursive frame structure
- **CanvasElement**:
    - `id: String`: Unique ID for element identification
    - `description: String?`: Description of the element for AI context (e.g., "Main title text")
    - `type: ElementType` (Text, Image)
    - `frame: CGRect`: Position and size.
    - `localizedContent: [String: String]`: Text content by language code.
    - `imageAssetPath: String?`: Path to image asset.
    - `style: ElementStyle`: Font, color info, etc.
    - `layoutConstraint: LayoutConstraint?`: AutoLayout-related info.

### 1.4 Enums
- **LayoutType**: `.freeFlow`, `.horizontal`, `.vertical`, `.horizontalGrid`, `.verticalGrid`

## 2. Design System & UI Structure

### 2.1 Main Navigation
- **Sidebar**: Manage recent projects and tool catalogs.
- **Tab Bar**: Browser-style tab system. Each tab maintains an instance of a specific tool (e.g., Screenshot Tool).

### 2.2 Screenshot Tool UI (Figma-style)
- **Left Sidebar**: Layers (Elements) tree and frame list.
- **Center Canvas**: Area to freely place and edit frames.
- **Right Sidebar (Inspector)**: Edit properties (font, color, alignment, etc.) of selected elements.

## 3. Core Engines & Utilities

### 3.1 AutoLayout Engine
- A lightweight engine that dynamically calculates `CGRect` based on relationships between elements (Top, Bottom, Leading, Trailing, Center).

### 3.2 AI Integration Layer
- JSON-based layout summary generator.
- Client plugin structure for external API integration.
- Mapper to convert recommendation results back into `FrameData`.

## 4. Export Data Structure (JSON)

```json
{
  "project_info": {
    "name": "App Builder",
    "languages": ["en", "ko"]
  },
  "canvas": {
    "id": "canvas-root",
    "description": "Main dashboard screen screenshot",
    "size": { "width": 1242, "height": 2688 },
    "layout_type": "vertical",
    "children": [
      {
        "id": "frame-header",
        "type": "frame",
        "description": "Top header area",
        "name": "HeaderSection",
        "frame": { "x": 0, "y": 0, "width": 1242, "height": 300 },
        "layout_type": "horizontal",
        "children": [
          {
            "id": "text-title",
            "type": "text",
            "description": "Welcome message title",
            "content": { "en": "Hello", "ko": "안녕하세요" },
            "style": { "font": "System-Bold", "size": 40, "color": "#000000" }
          }
        ]
      }
    ]
  }
}
```

## 5. AI Chat & MCP Expansion Design

- **MCP Environment**: Enable MCP server mode within the app to allow external AI agents to query the app's state or issue modification commands.
- **State Synchronization**: When AI requests a modification via chat (e.g., `updateElement(id: "text-title", color: "#FF0000")`), the app finds the element by its `id`, updates the SwiftData model, and reflects the change immediately.
- **Context Providing**: The `description` field in the JSON export structure helps the AI understand the design intent, rather than just seeing coordinates.

## 6. User Interface (UI) Guidelines
- **Color**: Sleek Dark Mode support following macOS design guidelines.
- **Animations**: Smooth transitions when adding/moving elements.
