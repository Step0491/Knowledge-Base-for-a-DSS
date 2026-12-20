# Knowledge Base for a Decision Support System (DSS)

**Author:** Stefano Colella (865075)  
**Course:** Fundamentals of AI (9 CFU) — Master's Degree in Computer Science, University of Bari Aldo Moro

A Pure Prolog Decision Support System that recommends music tracks using all Spotify audio attributes and smartwatch biometrics across four non-redundant filtering layers plus a genre-aware ranking.

---

## Project Structure

```text
Knowledge-Base-for-a-DSS/
├── data/
│   ├── spotify_tracks.json        # Raw dataset (30 tracks)
│   └── smartwatch_biometrics.json # Raw dataset (6 users)
├── knowledge_base.pl              # genre/2, track/12, track_tag/2, user/9
├── dss_rules.pl                   # 4 layers + scoring & ranking
├── main.pl                        # Startup overview, trace, recommend, tests
├── DSS_Project_Documentation.odt  # Editable documentation (ODT)
└── DSS_Project_Documentation.pdf  # Documentation (PDF)
```

---

## Rules Flowchart

```mermaid
flowchart TD
    R["recommendable(Track, User)"] --> D["1. daytime/2"]
    R --> B["2. biometrics/2"]
    R --> C["3. context/2"]
    R --> S["4. safe/2"]

    D --> D1["night: loudness <= -18 dB, acoustic >= 0.70"]
    D --> D2["evening: loudness <= -11 dB"]
    D --> D3["afternoon: loudness <= -5 dB"]
    D --> D4["morning: unrestricted"]

    B --> B1["high stress + HR delta >= 35: BPM <= 95, E <= 0.50"]
    B --> B2["workout + HR delta >= 55: BPM >= 120, E >= 0.70"]
    B --> B3["recovery + HR delta >= 55: BPM <= 105, E <= 0.60"]
    B --> B4["resting HR delta < 20: BPM <= 95, E <= 0.55"]
    B --> B5["other: 70 <= BPM <= 120, E <= 0.70"]

    C --> C1["high_stress_work: inst >= 0.70, acoustic >= 0.70"]
    C --> C2["deep_focus_study: inst >= 0.70, dance <= 0.70, 70-95 BPM"]
    C --> C3["cardio_running: dance >= 0.45"]
    C --> C4["post_workout_recovery: acoustic >= 0.40, valence >= 0.45"]
    C --> C5["sleep_preparation: inst >= 0.85, BPM <= 64, E <= 0.20"]
    C --> C6["active_commute: dance >= 0.55, valence >= 0.65"]

    S --> S1["not too_loud_when_stressed"]
    S --> S2["not too_intense_when_tired"]

    R --> RK["track_score/3 (0-100) -> ranked_tracks/2 -> best_track/3"]
```

---

## Ranking (`track_score/3`, 0–100)

* **Tempo closeness (40 pts):** `max(0, 40 - |BPM - TargetBPM| * 0.65)`
* **Genre hierarchy (25 pts):** `25` exact preferred genre, `12` same `genre/2` category, `0` otherwise
* **Mood & instrumentalness (20 pts):** `Valence * 10 + Instrumentalness * 10`
* **Tag & duration fit (15 pts):** `+10` matching `track_tag/2`, `+5` suitable `duration_s`

---

## Sample Results (SWI-Prolog 11.0.0)

| User ID | Layer Funnel (0→1→2→3→4) | Best Track | Score |
| :--- | :---: | :--- | :---: |
| `sarah` | 30 → 29 → 17 → 13 → 8 | *Clair de Lune (Debussy)* | 92.9 |
| `alex` | 30 → 30 → 7 → 7 → 7 | *Subterranean Stamina Loop* | 92.0 |
| `marco` | 30 → 30 → 17 → 11 → 11 | *Analog Cassette Memory* | 94.4 |
| `elena` | 30 → 21 → 21 → 13 → 13 | *Breathe and Exhale* | 88.6 |
| `david` | 30 → 8 → 8 → 4 → 4 | *Delta Wave Binaural Serenade* | 92.4 |
| `clara` | 30 → 30 → 17 → 6 → 6 | *Steady Stride Metropolitan* | 92.5 |

---

## How to Run (SWI-Prolog)

```bash
swipl -s main.pl
```

At startup `main.pl` prints all 6 users, the first 5 tracks, and the available commands:

```prolog
?- trace_filter(sarah).   % Track count after each of the 4 layers
?- recommend(sarah).      % Layer trace, best track, and top 5
?- top_tracks(sarah).     % Top 5 compatible tracks
?- check_custom(115, 62, 80, afternoon, high_stress_work, stress_relief, [ambient]).
?- demo.                  % Sample recommendations
?- run_tests.             % Run all 9 unit tests
```
