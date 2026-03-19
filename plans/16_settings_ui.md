# 16 — Settings & UI Design — IMPLEMENTED

## Why This Plan Exists
The settings screen needs expansion for new features: text scaling, camera sensitivity, language selection, and individual volume sliders. Mobile and desktop layouts differ.

## Current Settings
- Master volume slider
- BGM volume slider
- SFX volume slider

## Proposed Settings Screen

### Audio Tab
| Setting | Control | Default | Range |
|---------|---------|---------|-------|
| Master Volume | Slider | 100% | 0-100% |
| Music Volume | Slider | 80% | 0-100% |
| SFX Volume | Slider | 80% | 0-100% |
| Ambient Volume | Slider | 60% | 0-100% |

### Display Tab
| Setting | Control | Default | Range |
|---------|---------|---------|-------|
| Text Scale | Slider | 1.0x | 1.0x - 2.0x |
| Screen Shake | Toggle | Off | On/Off |
| Show FPS | Toggle | Off | On/Off (debug) |

### Gameplay Tab
| Setting | Control | Default | Range |
|---------|---------|---------|-------|
| Default Game Speed | Dropdown | 1x | 1x / 2x / 3x |
| Auto-Start Waves | Toggle | Off | On/Off |
| Camera Sensitivity | Slider | 50% | 0-100% |
| Camera Edge Pan | Toggle | On | On/Off (desktop only) |

### Language Tab
| Setting | Control | Default |
|---------|---------|---------|
| Language | Dropdown | English |
| Options | | English, Español |

### Privacy Tab (Mobile Only)
| Setting | Control | Default |
|---------|---------|---------|
| Analytics | Toggle | On |
| Privacy Policy | Link | Opens browser |

## Layout Differences

### Desktop (1280×720)
- Full settings panel centered on screen
- Tabs on left side, content on right
- Mouse-friendly sliders and dropdowns

### Mobile
- Full-screen settings
- Tabs at top (horizontal scroll)
- Touch-friendly large sliders and toggle buttons
- Back button at top-left

## Questions

1. **Tab organization**: Single scrollable page vs tabbed layout? Tabbed keeps things organized but adds navigation complexity.
A: Tabbed.

2. **Reset to defaults**: Should there be a "Reset All Settings" button?
A: No.

3. **Settings persistence**: Settings save immediately on change, or require a "Save" button?
A: Save immediately.

4. **Accessibility**: Should there be a high-contrast mode or colorblind mode toggle?
A: No.

5. **Mobile side panel**: The 240px side panel needs to work on phone screens. Options:
   - Collapsible drawer (swipe from right edge)
   - Bottom bar with essential buttons, expandable
   - Overlay panel that appears on tower tap
   Which approach for mobile?
A: Collapsible drawer.