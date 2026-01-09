# AnimationSuite Session Notes - December 29, 2025

## Project Location
`/Users/stephanemagne/Source/WIP/AnimationShell/Modules/Utilities/AnimationSuite/Sources/AnimationSuite`

## Key Refactoring Completed

### Mental Model Shift
- **Old**: "Stages" - confusing, unclear what they represented
- **New**: "Transitions between stops" - N screens = N-1 transitions = N stops

```
Stops:           [0]        [1]        [2]        [3]
                  |          |          |          |
Transitions:      └─────0────┘──────1───┘─────2────┘
```

### Renamed Components
- `AnimationSuiteStage` → `AnimationSuiteTransition`
- `StageConfiguration` → `TransitionConfiguration`
- `introSubstage`/`outroSubstage` → `enterSubstage`/`exitSubstage`
- `totalLength` → `totalDuration`

### Key Files
- `AnimationSuite.swift` - main orchestrator, owns transitions/stops/totalDuration
- `AnimationSuiteTransition.swift` - individual transition with substages
- `AnimationProgressView.swift` - view wrapper with animation helpers on `AnimationProgress`
- `TransitionConfiguration.swift` - config for enter/exit overlap
- `OnboardingDemoView.swift` - demo with seasonal backgrounds, content, page flip

### Animation Helpers (on `AnimationProgress`)
```swift
progress.animateToNextStop(rate: 1.0, curve: .easeInOut)
progress.animateToPreviousStop(rate: 1.0)
progress.animateToStop(at: index, rate: 1.0)
progress.animateToEnd(rate: 1.0, curve: .linear)
progress.animateToStart(rate: 3.0)
```

### AnimationCurve Enum
```swift
enum AnimationCurve {
    case linear, easeIn, easeOut, easeInOut
    case custom((TimeInterval) -> Animation)  // escape hatch
}
```

### OnboardingDemoView Structure
- **Background**: Stacked images with diagonal wipe (`DiagonalWipeImageView`)
- **Content**: Title/subtitle/icon with staggered enter/exit timing ("breath" between screens)
- **Page Flip**: `FlipView` showing page numbers 1→2→3→4 with colors matching seasons
- **Controls**: Slider + buttons using `AnimationProgress` helpers

### Content Timing (in OnboardingContent)
- `exitCompletesAt: 0.4` - outgoing exits by 40% of transition
- `enterStartsAt: 0.5` - incoming starts at 50% of transition
- Creates 10% "breath" where no text visible

### Screen/Transition Mapping
```swift
// Screen N uses:
let enterTransition = screenIndex > 0 ? transitions[screenIndex - 1] : nil
let exitTransition = screenIndex < screens.count - 1 ? transitions[screenIndex] : nil
```

## Next Task: ScrollView-Driven Onboarding

Create a new version of `OnboardingDemoView` that:
1. Uses a horizontal paginating `ScrollView` instead of button controls
2. Maps scroll offset to `animationSuite.progress`
3. Gives interactive feel - user swipes to progress through screens
4. Same visual effects (background wipe, content fade, page flip)

### Implementation Approach
- Use `ScrollView(.horizontal)` with `.scrollTargetBehavior(.paging)`
- Track scroll offset with `GeometryReader` or `.onScrollGeometryChange`
- Convert offset to 0...1 progress: `progress = offset / (contentWidth - screenWidth)`
- Update `progress.interactiveValue` as user scrolls
- Consider: invisible scroll content vs actual screen content (screens are driven by progress, not scroll position)

### Key Consideration
The visual content should NOT scroll - it's driven by AnimationSuite progress.
The ScrollView is just an invisible gesture area to capture swipe/scroll offset.
