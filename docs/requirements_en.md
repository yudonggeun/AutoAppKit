# App Builder Requirements Specification

This document outlines the initial requirements and future expansion plans for the App Builder macOS project.

## 1. Project Overview
- **Goal**: Develop a macOS-exclusive tool to efficiently perform repetitive and complex tasks required during app development (creating screenshots, designing layouts, etc.).
- **Key Features**: Project-based management, tabbed tool interface, AI-powered design assistance, support for various platform standards.

## 2. Functional Requirements

### 2.1 Project Management (Home Screen)
- Users can create and manage multiple app projects.
- The initial screen displays a list of projects, where users can select one to start working.

### 2.2 Project Main Screen & Tool Interface
- Tool access via a navigation bar.
- Browser-like tabbed interface: Users can add multiple tools (e.g., Screenshot Tool) as tabs to perform multiple tasks simultaneously.

### 2.3 Screenshot Tool
- **Frame System**:
    - Provide frames matching standard iOS and Android device specifications.
    - **Nested Frames**: Support a tree structure where frames can contain other frames.
    - **Component Identification & Description**: Assign unique IDs and descriptions to each frame and element. This provides AI with precise context and the purpose of each layout component.
    - Users can select or customize frame sizes.
- **Canvas Editing & Layout**:
    - Freely place text and image elements within the frame.
    - **Layout Mode Support**:
        - **Free Flow**: Coordinate-based free positioning.
        - **Linear Layout (Horizontal / Vertical)**: Automatic alignment in horizontal or vertical directions.
        - **Grid Layout (Horizontal Grid / Vertical Grid)**: Automatic alignment in grid formats.
    - **AutoLayout**: Position elements using calculated relative positioning and alignment.
- **Localization Support**:
    - UI to manage text within screenshots for multiple languages.
    - Ability to switch the currently viewed/edited language in real-time via settings or the toolbar.
- **Styling**:
    - Text: Edit content, reference and change system fonts, set colors.
    - Background: Support for solid colors, gradients, and background images.
- **Data Structuring & AI Integration**:
    - Extract layout information as a structured JSON including IDs and descriptions.
    - **AI Chat Interface (Future Expansion)**: Use MCP (Model Context Protocol) to interact with an AI in a side panel chat. Users can request modifications (e.g., "Change the color of button ID-123") through natural language.
    - Call external AI APIs using extracted info to recommend styles/layouts suitable for other devices or resolutions.
    - Automatically add new frames based on AI recommendations.
- **Export**:
    - Save generated screenshots as PNG files.

## 3. Technical Stack & Constraints
- **Platform**: macOS (SwiftUI-based)
- **Data Persistence**: SwiftData or CoreData for project information.
- **Fonts**: Requires access to fonts installed on the user's macOS system.
- **Documentation**: All work history and designs recorded in the `docs` folder in both Korean and English.

## 4. Future Scalability
- Maintain a structure that allows adding additional app development tools (Icon Generator, Resource Manager, etc.) as tabs.
