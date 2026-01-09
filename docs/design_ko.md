# 앱 빌더 (App Builder) 설계 문서

이 문서는 앱 빌더의 아키텍처, 데이터 모델 및 UI 구조에 대한 설계를 기술합니다.

## 1. 데이터 모델 (Data Models)

### 1.1 Project (SwiftData)
프로젝트는 개별 앱의 관리 단위입니다.
- `id: UUID`
- `name: String`: 앱 이름
- `bundleId: String?`: 번들 식별자
- `selectedLanguage: String`: 현재 UI에 표시할 언어 코드 (예: "ko", "en")
- `supportedLanguages: [String]`: 프로젝트에서 지원하는 언어 목록
- `createdAt: Date`
- `screenshotTools: [ScreenshotToolData]`: 프로젝트 내의 스크린샷 도구 데이터

### 1.2 ScreenshotToolData
스크린샷 도구의 인스턴스 정보입니다.
- `id: UUID`
- `title: String`: 탭 이름
- `frames: [FrameData]`: 스크린샷 프레임 목록

### 1.3 Canvas & Elements
프레임 내부의 구성을 정의합니다.
- **FrameData**:
    - `id: String`: 컴포넌트 식별용 고유 ID (예: "frame-1", "header-section")
    - `description: String?`: AI가 맥락을 파악하기 위한 프레임 설명
    - `name: String`: 프레임 이름 (레이어 구분용)
    - `size: CGSize`: 프레임 규격
    - `layoutType: LayoutType`: 배치 방식
    - `spacing: Double`: 요소 간 간격
    - `background: BackgroundStyle`: 배경 정보
    - `elements: [CanvasElement]`: 요소 목록
    - `subFrames: [FrameData]`: 재귀적 프레임 구조
- **CanvasElement**:
    - `id: String`: 요소 식별용 고유 ID
    - `description: String?`: AI가 맥락을 파악하기 위한 요소 설명 (예: "메인 타이틀 텍스트")
    - `type: ElementType` (Text, Image)
    - `frame: CGRect`: 위치 및 크기
    - `localizedContent: [String: String]`: 언어 코드별 텍스트 내용
    - `imageAssetPath: String?`: 이미지 경로
    - `style: ElementStyle`: 폰트, 색상 정보 등
    - `layoutConstraint: LayoutConstraint?`: 오토레이아웃 관련 정보

### 1.4 Enums
- **LayoutType**: `.freeFlow`, `.horizontal`, `.vertical`, `.horizontalGrid`, `.verticalGrid`

## 2. 디자인 시스템 및 UI 구조

### 2.1 메인 네비게이션
- **Sidebar**: 최근 프로젝트 및 도구 카탈로그 관리.
- **Tab Bar**: 브라우저 스타일의 탭 시스템. 각 탭은 특정 도구(스크린샷 등)의 인스턴스를 유지.

### 2.2 스크린샷 도구 UI (Figma 스타일)
- **Left Sidebar**: 레이어(Elements) 트리 및 프레임 목록.
- **Center Canvas**: 프레임들을 자유롭게 배치하고 편집하는 영역.
- **Right Sidebar (Inspector)**: 선택된 요소의 속성(폰트, 색상, 정렬 등) 편집.

## 3. 핵심 엔진 및 유틸리티

### 3.1 AutoLayout Engine
- 요소 간의 관계(Top, Bottom, Leading, Trailing, Center)를 계산하여 `CGRect`를 동적으로 산출하는 경량 엔진.

### 3.2 AI Integration Layer
- JSON 기반의 레이아웃 요약 생성기.
- 외부 API 연동을 위한 클라이언트 플러그인 구조.
- 추천 결과를 다시 `FrameData`로 변환하는 매퍼(Mapper).

## 4. 내보내기 데이터 구조 (Export Data Structure - JSON)

```json
{
  "project_info": {
    "name": "App Builder",
    "languages": ["ko", "en"]
  },
  "canvas": {
    "id": "canvas-root",
    "description": "메인 대시보드 화면 스크린샷",
    "size": { "width": 1242, "height": 2688 },
    "layout_type": "vertical",
    "children": [
      {
        "id": "frame-header",
        "type": "frame",
        "description": "상단 헤더 영역",
        "name": "HeaderSection",
        "frame": { "x": 0, "y": 0, "width": 1242, "height": 300 },
        "layout_type": "horizontal",
        "children": [
          {
            "id": "text-title",
            "type": "text",
            "description": "환영 메시지 타이틀",
            "content": { "ko": "안녕하세요", "en": "Hello" },
            "style": { "font": "System-Bold", "size": 40, "color": "#000000" }
          }
        ]
      }
    ]
  }
}
```

## 5. AI 채팅 및 MCP 확장 설계

- **MCP 환경**: 앱 내부에 MCP 서버 모드를 활성화하여 외부 AI 에이전트가 앱의 상태를 조회하거나 수정 명령을 내릴 수 있도록 설계.
- **상태 동기화**: AI가 채팅을 통해 특정 `id`의 수정을 요청하면(`updateElement(id: "text-title", color: "#FF0000")`), 앱은 해당 요소를 찾아 SwiftData 모델을 업데이트하고 즉시 반영.
- **Context 제공**: JSON 내보내기 구조의 `description` 필드를 통해 AI가 단순히 좌표만 보는 것이 아니라 설계 의도를 파악하게 함.

## 6. 사용자 인터페이스 (UI) 가이드라인
- **색상**: macOS 기본 디자인 가이드에 맞춘 세련된 Dark Mode 지원.
- **애니메이션**: 요소 추가/이동 시 부드러운 전환 효과 제공.
