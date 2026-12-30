# Raw Torque : Offroad 2.0 — Benchmarking Procedures

This document defines repeatable CPU, GPU, memory, loading, and thermal measurement procedures for desktop and Android devices.

## 1. Benchmark Scenarios

1. **Stationary vehicle** — Idle rig in Mossgate garage pad (baseline draw calls & physics cost).
2. **Dense vegetation** — Driving through forest chunk corridor with instanced trees and verges.
3. **Technical rock crawling** — Low-range articulation across rock garden obstacles.
4. **Mud and water crossings** — Deep mud deformation + river ford with reflections.
5. **Heavy rain + headlights** — GPU rain particles + volumetric beams + wet shaders.
6. **Large terrain loading** — Streaming chunk ring transitions and memory eviction.
7. **Multiple vehicles** — Fleet instantiation / multi-rig physics solver stress test.
8. **Extended thermal load** — 30-minute physical-device sustained session (Android).

## 2. Running the Headless Benchmark Suite

```sh
godot --headless --path game --fixed-fps 60 --script res://../benchmarks/bench_runner.gd
```

Wait: inside Godot `res://` resolves to `game/`, so run using the absolute script path or copy/invoke from `game/`:

```sh
godot --headless --path game --fixed-fps 60 --script ../benchmarks/bench_runner.gd
```

## 3. Android Profiling Tools (₹0 Cost)

- **Perfetto:** Capture CPU scheduling, frame timeline, and thermal state on Android 10+.
  ```sh
  adb shell perfetto -c /data/local/tmp/rt_trace.pbtxt --txt -o /data/misc/perfetto-traces/rt.perfetto-trace
  ```
- **Android GPU Inspector (AGI):** Capture GPU frame slices, shader cost, and bandwidth on supported Adreno/Mali GPUs.
- **Reference device:** vivo V25 Pro (or comparable mid-range ARM64 Android device) running 30-minute sustained sessions before claiming device-verified FPS.

## 4. Target Performance Budgets

See `benchmarks/budgets.json` for machine-readable thresholds across Entry-level, Budget, Mid-range, High-end, and Flagship Android tiers.

| Category | Target FPS | 1% Low Min | Max Physics Step | Max RAM |
| :--- | :--- | :--- | :--- | :--- |
| Entry-level | Usable min (24+) | 18 FPS | 6.0 ms | 512 MB |
| Budget | Sustained 30 FPS | 24 FPS | 4.5 ms | 768 MB |
| Mid-range | 30–60 FPS | 28 FPS | 3.5 ms | 1024 MB |
| High-end | Stable 60 FPS | 50 FPS | 2.5 ms | 1536 MB |
| Flagship | 60 FPS enhanced | 55 FPS | 2.0 ms | 2048 MB |

> **Note:** Desktop headless runs verify solver timing, memory growth, and allocation stability, **not** physical Android GPU FPS. Device FPS remains unverified until hardware sessions are recorded.
