# AnimationSuite Open Source Preparation Notes

## Overview
Notes for preparing AnimationSuite for open source release. These ideas emerged from a session on December 29, 2025, after building several demo views that showcased the framework's capabilities.

## Naming Considerations

### Main Type: `AnimationSuite`
- Current name could be confused with Apple's testing framework (XCTest suites)
- Alternatives to consider:
  - `ProgressOrchestrator` - emphasizes coordination role
  - `AnimationTimeline` - familiar concept, but might imply keyframe-based animation
  - `SequenceAnimator` - clear, but doesn't capture the "single source of truth" aspect
  - `AnimationConductor` - orchestration metaphor
- Decision: TBD

### Transition Type: `AnimationSuiteTransition`
- Current name is verbose, especially when used repeatedly
- Alternatives:
  - Nested type: `AnimationSuite.Transition` or `AnimationSuite.Segment`
  - Standalone: `AnimationSegment`, `ProgressSegment`
- Consider: Should this even be public API, or an implementation detail?

### Progress Properties: `progress` vs `curvedProgress`
- The distinction is critical but naming may confuse newcomers
- Current: `progress` (linear), `curvedProgress` (eased)
- Alternative: `rawProgress` / `progress` (default to the one people usually want)
- Alternative: `linearProgress` / `progress`
- Consider adding documentation that clearly explains when to use which

## API Surface Review

### Initializers
Current initializers are powerful but numerous:
- `init(transitionCount:totalDuration:)`
- `init(ratios:totalDuration:)`
- `init(overlappingRanges:totalDuration:)`
- `init(transitionCount:overlapDuration:curve:totalDuration:)`
- `init(configurations:totalDuration:)`
- ...and more

**Ideas:**
- Consider a builder pattern for complex configurations
- Result builder syntax could be elegant:
  ```swift
  AnimationSuite(duration: 4.0) {
      Transition(duration: 0.35, curve: .easeOut) // Reveal
      Transition(duration: 0.40, curve: .easeInOut) // Features
      Transition(duration: 0.35, curve: .easeOut) // Celebrate
  }
  ```
- Keep simple initializers for common cases, builder for advanced

### `ProgressAnimatable` Protocol
- Currently used internally - should it be public?
- Would allow users to create custom animatable sources
- Needs documentation if exposed

### `AnimationProgress` Handle
- The `value` / `interactiveValue` / `cancel()` API is clean
- Animation helpers (`animateToNextStop`, `animateToEnd`, etc.) are intuitive
- This is a strength - preserve it

### `TransitionConfiguration`
- Enter/exit overlap configuration is powerful
- Naming could be clearer - what is being configured?
- Alternative: `SubstageConfiguration`, `OverlapConfiguration`

## Documentation Priorities

### README Must-Haves
1. **The mental model diagram** - this is essential:
   ```
   Stops:           [0]        [1]        [2]        [3]
                     |          |          |          |
   Transitions:      └────0─────┘────1─────┘────2─────┘
   ```

2. **Quick start example** - simplest possible usage

3. **Core concepts section**:
   - Single source of truth (one progress drives everything)
   - Stops = resting points, Transitions = movement between them
   - Why N screens = N-1 transitions

4. **When to use AnimationSuite** vs standard SwiftUI animations

### Example Projects
The demo views we built would make excellent examples:
- `OnboardingDemoView` - basic multi-screen with background/content coordination
- `ScrollDrivenOnboardingDemoView` - interactive scroll-driven progress
- `ParallaxOnboardingDemoView` - parallax effects
- `UnlockExperienceDemoView` - complex multi-layer orchestration with overlapping stages

Each demonstrates different capabilities:
| Demo | Key Concepts |
|------|--------------|
| OnboardingDemo | Basic transitions, enter/exit substages, rate-based animation |
| ScrollDriven | Mapping external input to progress, bidirectional sync |
| Parallax | Global progress affecting multiple layers differently |
| UnlockExperience | Overlapping transitions, staggered children, celebration effects |

### API Documentation
- Every public type/method needs doc comments
- Include code examples in doc comments
- Explain the "why" not just the "what"

## Strengths to Preserve

These aspects of the current design are strong and should be kept:

1. **Single progress value** - the core insight that makes everything work
2. **Rate-based animation** - `animateToNextStop(rate: 2.0)` is intuitive
3. **`AnimationProgressView` wrapper** - clean separation of animation driving from content
4. **Substage system** - enter/main/exit solves real problems elegantly
5. **Overlapping transitions** - enables cinematic, flowing sequences
6. **`interactiveValue` binding** - automatic animation cancellation for gestures

## Questions to Resolve

- [ ] What's the minimum iOS version to support? (Some features need iOS 17+, scroll position needs iOS 18+)
- [ ] Should demo views be included in the package or a separate example project?
- [ ] License choice: MIT? Apache 2.0?
- [ ] Package name: `AnimationSuite`? `SwiftUIAnimationSuite`? Something else?
- [ ] Should `EasingCurve` be public or use SwiftUI's `Animation` directly?

## Next Steps

1. Finalize naming decisions
2. Audit public API surface - minimize what's exposed
3. Write comprehensive doc comments
4. Create README with mental model explanation
5. Set up example project with all demos
6. Add unit tests for core logic
7. Choose license and prepare repository

---

*Notes compiled by Claude, December 29, 2025*
