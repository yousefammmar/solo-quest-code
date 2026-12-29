# Performance

**Not measured on a phone yet.** No physical phone was connected, and simulator or browser numbers would not describe one. 40 FPS is the target, not a result.

## Checked by automated test (simulated clock)

`test/motion_test.dart` covers 60, 80, 90 and 120 Hz, dropped frames, resume, mode changes and reduced motion. At 120 Hz, ten simulated seconds give 400 scene updates, within one. This shows the pacing arithmetic is right. It says nothing about what a screen really shows.

| Display | Balanced | Battery saver | Reduce motion |
|---|---|---|---|
| 120 Hz | 40, every third refresh | 30 | still |
| 80 Hz | 40, every second refresh | 27 | still |
| 60 and 90 Hz | 40 samples with in-between movement at display speed; 30 if that is too costly | 30 | still |

Under sustained load the scene drops particles and glow, then the second background layer and in-between movement, then halves its rate. It recovers after five stable seconds.

## Measure on a phone

```bash
flutter run --profile
```

The developer page is available in profile builds:

1. **Settings → Frame timing (developer) → Record.** After 30 seconds it shows the refresh rate, scene updates per second, the 95th percentile gap, UI and raster times and frames over budget. The same text is printed as `PERF`.
2. For quest scrolling, theme switching and a five-minute focus session, use the Performance and Memory views in Flutter DevTools.

| Device | Refresh rate | Mode | Scene updates/s | p95 gap | p95 UI | p95 raster | Over budget |
|---|---|---|---|---|---|---|---|
| Android phone | | | | | | | |
| iPhone | | | | | | | |

Aim on a 120 Hz screen: 39 to 41 updates per second and a gap near 25 ms.
