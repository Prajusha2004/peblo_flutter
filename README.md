# 📖 Peblo Story Buddy — Flutter App

A kid-friendly AI Story Buddy app built for the Peblo Intern Challenge.
The app narrates a story using Text-to-Speech and follows up with an
interactive, data-driven quiz.

---

## 1. 🔧 Framework Choice

**Framework:** Flutter (Dart)

**Why Flutter:**
- Single codebase that runs on Android, iOS, Web, and Windows
- Rich animation support out of the box — perfect for kid-friendly UI
- `flutter_tts` package provides native TTS on Android with zero latency
- Provider state management is simple, beginner-friendly, and performant
- Large community + excellent documentation for fast development
- Peblo's primary audience is Android users in India — Flutter's
  performance on mid-range Android devices is excellent

---

## 2. 🔄 Audio → Quiz Transition State

The transition is managed entirely inside `StoryProvider` using two enums:

```dart
enum AudioState { idle, loading, playing, done, error }
enum QuizState  { hidden, visible, wrong, correct }
```

**Flow:**
1. User taps "Read Me a Story" → `AudioState` changes to `loading`
2. After 500ms delay → changes to `playing`, TTS begins speaking
3. `flutter_tts` fires `setCompletionHandler()` when audio ends
4. Inside that callback → `AudioState` set to `done`,
   `QuizState` set to `visible`
5. `notifyListeners()` triggers UI rebuild → quiz smoothly slides in
   using `FadeInUp` animation from `animate_do`

This ensures the quiz **never appears before the story finishes.**

---

## 3. 🧩 Data-Driven Quiz

The quiz is **never hardcoded.** It is built from a JSON object:

```json
{
  "question": "What colour was Pip the Robot's lost gear?",
  "options": ["Red", "Green", "Blue", "Yellow"],
  "answer": "Blue"
}
```

**How it works:**
- `QuizQuestion.fromJson()` parses the JSON into a Dart object
- The UI renders options using a dynamic loop:

```dart
...quiz.options.map((option) => _buildOptionButton(option))
```

- This means **3, 4, or 5 options work automatically** with zero
  code changes
- Swap the JSON object for any question and the entire UI
  updates instantly
- Ready to receive questions from a real backend API in the future

---

## 4. 💾 Caching Approach

**Current implementation (Native TTS):**
- `flutter_tts` uses the device's built-in TTS engine
- No network call is made — the story text is passed directly
  to the engine
- This means it works **completely offline** with zero latency
- No caching needed since nothing is fetched

**If ElevenLabs or remote audio was used:**
- Audio would be fetched once and saved to local device storage
  using `path_provider`
- On subsequent plays, the cached file would be loaded directly
- Cache would be invalidated only when story content changes
- This avoids re-fetching on every play and works offline after
  first load

---

## 5. ⚠️ Audio Loading & Failure States

Five states are handled explicitly:

| State | What happens |
|-------|-------------|
| `idle` | "Read Me a Story" button shown |
| `loading` | Spinner + "Getting the story ready... ✨" |
| `playing` | Volume icon + "Reading story..." |
| `done` | "Great listening! Now answer the question!" |
| `error` | "Oops! Something went wrong" + Retry button |

**Error handling:**
- `flutter_tts` errors are caught via `setErrorHandler()`
- Any exceptions in `playStory()` are caught with try/catch
- User is shown a friendly message with a retry button
- App never crashes or hangs on failure

---

## 6. 📊 Performance Profiling

**Tools used:** Flutter DevTools (Performance tab)

**What was measured:**
- Frame rendering time during confetti animation
- Widget rebuild count when quiz state changes
- Memory usage during TTS playback

**Optimizations made:**
- Used `const` constructors on all static widgets to prevent
  unnecessary rebuilds
- `Consumer<StoryProvider>` wraps only the screen that needs
  to rebuild — not the entire app
- Confetti particle count kept at 30 (not 100+) to maintain 60fps
  on mid-range devices
- `SingleChildScrollView` used instead of `ListView` to avoid
  expensive list rendering for a simple single-screen layout

**Result:** Animations run consistently at 60fps with no jank
during confetti or shake animations.

---

## 7. 📱 Optimization for Mid-Range Android (≈3GB RAM)

Peblo's primary audience is children on mid-range Android devices.
Every decision was made with this in mind:

- **Native TTS** — no heavy audio library, no network dependency
- **`const` widgets** — Flutter skips rebuilding widgets that
  never change
- **Minimal packages** — only 4 dependencies, all lightweight
- **No heavy images** — buddy character uses emoji + colored
  circle instead of large PNG/SVG assets
- **Provider over BLoC** — simpler and lighter for a single-screen app
- **30 confetti particles** — enough for delight, not enough to
  drop frames
- **`notifyListeners()` called selectively** — only when state
  actually changes, not on every frame

---

## 8. 🤖 AI Usage & Judgment

**Where AI was used:**
- Generating boilerplate code structure for Provider setup
- Suggesting the `animate_do` package for animations
- Helping debug the `Shake` widget compatibility issue on web

**One suggestion I rejected:**
AI suggested using `BLoC` for state management. I rejected this
because BLoC adds significant boilerplate (events, states, blocs)
that is overkill for a single-screen app. Provider achieves the
same result with far less complexity — better for performance
and maintainability on a small project.

**What didn't work & how I fixed it:**
The `Shake` widget from `animate_do` threw an error on web/Windows
because it relies on platform-specific implementations. I replaced
it with a custom `AnimationController` using `Transform.translate`
and `SingleTickerProviderStateMixin` — a pure Flutter solution
that works on all platforms and gives full control over the
shake intensity and timing.

---

## 🚀 How to Run

```bash
# Install dependencies
flutter pub get

# Run on Android
flutter run

# Run on Chrome (web)
flutter run -d chrome
```

## 📁 Project Structure

```
lib/
├── main.dart                  # App entry point
├── models/
│   └── quiz_model.dart        # Quiz JSON data model
├── providers/
│   └── story_provider.dart    # All state management
├── screens/
│   └── story_screen.dart      # Main screen layout
└── widgets/
    ├── buddy_widget.dart       # AI buddy character
    ├── story_card.dart         # Story text display
    └── quiz_card.dart          # Data-driven quiz UI
```