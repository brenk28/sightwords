# Sight Words - Godot 4 Conversion Plan

This document outlines the phased conversion of the Sight Words web application
(React/TypeScript) to a native Godot 4.x application using GDScript.

## Architecture Overview

### Current Stack (Web)
- React 18 + TypeScript frontend
- Tailwind CSS + shadcn/ui components
- Web Speech API for TTS
- localStorage for persistence
- Vite build system

### Target Stack (Godot)
- Godot 4.2+ with GDScript
- Native Control-based UI (built programmatically)
- DisplayServer TTS API for text-to-speech
- ConfigFile (user://) for persistence
- Autoload singletons for global state

### Project Structure
```
godot/
├── project.godot              # Project configuration
├── icon.svg                   # App icon
├── scenes/
│   └── main.tscn             # Main scene (minimal, UI built in code)
├── scripts/
│   ├── main.gd               # Main scene controller & layout builder
│   ├── word_display.gd       # Word display component (CenterContainer)
│   ├── settings_panel.gd     # Settings overlay (Control)
│   └── autoload/
│       ├── game_state.gd     # Global state management singleton
│       └── tts_manager.gd    # Text-to-speech manager singleton
```

---

## Phase 1: Project Setup & Core Architecture

- [x] Create Godot 4.x project with `project.godot`
- [x] Configure window settings (800x600, canvas_items stretch, expand aspect)
- [x] Set up GL Compatibility renderer for broad platform support
- [x] Create app icon (`icon.svg`)
- [x] Add `.gitignore` for Godot-specific files
- [x] Create `GameState` autoload singleton (`scripts/autoload/game_state.gd`)
  - [x] Define default word list (matching React app's 69 default words)
  - [x] Implement `words`, `current_index`, and settings state variables
  - [x] Define signals: `word_changed`, `index_changed`, `settings_changed`
  - [x] Implement `next_word()` with sequential and random modes
  - [x] Implement `get_current_word()`, `get_word_count()`, `reset_index()`

## Phase 2: Word Display & Navigation

- [x] Create minimal `main.tscn` scene with root Control node
- [x] Implement `main.gd` scene controller
  - [x] Build full UI layout programmatically in `_ready()`
  - [x] Create header with title ("Sight Words") and settings button
  - [x] Create footer with hint text and word counter
  - [x] Coordinate between word display, settings, and state
- [x] Create `word_display.gd` component (extends CenterContainer)
  - [x] Build styled card panel (white, rounded corners, shadow)
  - [x] Large centered word label (96pt font)
  - [x] Click-to-advance (gui_input on display area)
  - [x] Spacebar-to-advance (_unhandled_input)
  - [x] Empty state handling ("No words added yet")
- [x] Implement auto-advance timer (3-second interval via `_process`)

## Phase 3: Settings UI & Persistence

- [x] Create `settings_panel.gd` full-screen overlay (extends Control)
  - [x] Semi-transparent background overlay with click-to-dismiss
  - [x] Styled center panel (white, rounded, scrollable)
  - [x] Header with title and close button
  - [x] Word list section: TextEdit for one-word-per-line editing
  - [x] Display options: CheckBox for random order and auto-advance
  - [x] Speech settings section with enable toggle
  - [x] Speech rate slider (0.5x - 2.0x) with live label
  - [x] Speech pitch slider (0.5 - 2.0) with live label
  - [x] Voice selection dropdown (OptionButton)
  - [x] Save Changes button (indigo styled)
  - [x] Reset to Default button
- [x] Implement ConfigFile persistence in `GameState`
  - [x] `save_settings()` - serialize all state to `user://settings.cfg`
  - [x] `load_settings()` - deserialize from ConfigFile on startup
  - [x] Persist: words, random_order, auto_advance, speech settings

## Phase 4: Text-to-Speech, Animations & Polish

- [x] Create `TTSManager` autoload singleton (`scripts/autoload/tts_manager.gd`)
  - [x] Enumerate system voices via `DisplayServer.tts_get_voices()`
  - [x] Auto-select English voice on startup (with fallback to first available)
  - [x] Restore saved voice preference from GameState
  - [x] Implement `speak(text)` using `DisplayServer.tts_speak()`
  - [x] Support configurable rate, pitch, and volume
  - [x] Implement `stop()` to cancel current speech
  - [x] Voice selection by name and ID
  - [x] `is_supported()` check for platforms without TTS
- [x] Integrate TTS into word advancement flow
  - [x] Speak current word on each advance (click/spacebar/auto)
  - [x] Respect `speech_enabled` toggle from settings
  - [x] Stop current speech before starting new utterance
- [x] Word transition animations
  - [x] Fade-in animation on word change (Tween, 0.3s ease-out)
- [x] Toast notification system
  - [x] "Settings saved" toast on successful save
  - [x] Styled panel at bottom-center, auto-dismiss with fade-out
- [x] UI polish
  - [x] Indigo color scheme matching React app (#4F46E5)
  - [x] Styled card with rounded corners and drop shadow
  - [x] Consistent font sizing and color scheme
  - [x] Proper input handling (settings blocks spacebar from word advance)
  - [x] Settings panel speech controls visibility toggle

---

## Feature Parity Checklist

| Feature | React Web App | Godot App |
|---------|:---:|:---:|
| Word display (large, centered) | ✅ | ✅ |
| Click to advance | ✅ | ✅ |
| Spacebar to advance | ✅ | ✅ |
| Sequential word order | ✅ | ✅ |
| Random word order | ✅ | ✅ |
| Auto-advance (3s timer) | ✅ | ✅ |
| Text-to-speech | ✅ | ✅ |
| Adjustable speech rate | ✅ | ✅ |
| Adjustable speech pitch | ✅ | ✅ |
| Voice selection | ✅ | ✅ |
| Editable word list | ✅ | ✅ |
| Reset to default words | ✅ | ✅ |
| Persistent settings | ✅ | ✅ |
| Word counter (N of M) | ✅ | ✅ |
| Settings modal/overlay | ✅ | ✅ |
| Fade-in animation | ✅ | ✅ |
| Toast notifications | ✅ | ✅ |

## Running the Godot Project

1. Install Godot 4.2+ from https://godotengine.org/download
2. Open Godot and click "Import"
3. Navigate to the `godot/` directory and select `project.godot`
4. Click "Import & Edit"
5. Press F5 (or the Play button) to run
