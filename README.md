# Knowledge Base for a Decision Support System (DSS)

**Author:** Stefano Colella (865075)  
**Course:** Fundamentals of AI (9 CFU) — Master's Degree in Computer Science, University of Bari Aldo Moro

A Pure Prolog Decision Support System that recommends suitable music tracks based on Spotify audio attributes and smartwatch telemetry (activity, heart rate, stress level, and user goal).

---

## Project Structure

```text
Knowledge-Base-for-a-DSS/
├── data/
│   ├── spotify_tracks.json        # Raw track dataset (30 tracks)
│   └── smartwatch_biometrics.json # Raw user profiles (6 users)
├── knowledge_base.pl              # Prolog facts: track/8 and user/7
├── dss_rules.pl                   # Prolog rules, safety checks, scoring, playlist
├── main.pl                        # Queries, demo, custom check, and unit tests
└── DSS_Project_Documentation.pdf  # Project documentation (PDF)
```

---

## Logic Overview

1. **Knowledge Base (`knowledge_base.pl`):**
   - `track(Id, Title, Artist, Genre, BPM, Valence, Energy, Instrumentalness).`
   - `user(Id, Name, Activity, HeartRate, StressLevel, Goal, PreferredGenres).`
2. **Decision Rules (`dss_rules.pl`):**
   - `recommendable/2` checks four simple constraints using Prolog's native backward chaining:
     - `activity/2`: matches tempo and energy to the user's state (`high_stress`, `intense_workout`, `before_sleep`, or `normal_state`).
     - `study/2`: requires instrumental, steady tracks (`Instrumentalness >= 0.70`, `70 <= BPM <= 95`) when studying.
     - `safe/2`: uses negation as failure (`\+`) to block fast or intense tracks when heart rate and stress are high.
     - `sleep/2`: enforces gentle audio limits (`BPM <= 68`, `Energy <= 0.30`) before sleep.
   - `track_score/3` ranks compatible tracks from `0` to `100` combining tempo closeness (`50`), preferred genre match (`25`), and audio mood/instrumentalness (`25`).
   - `calm_playlist/2` builds a 3-step playlist (`entry -> bridge -> target`) with decreasing BPM for stressed users.

---

## How to Run and Test (SWI-Prolog)

Start SWI-Prolog from the project directory (this automatically prints all users, the first 5 tracks, and available commands):
```bash
swipl -s main.pl
```

Run any of the following queries at the `?-` prompt:
```prolog
?- show_users.                     % List all users and parameters
?- show_tracks.                    % List first 5 tracks in catalog
?- recommend(user_sarah).          % Best track + top 5 compatible tracks for Sarah
?- top_tracks(user_sarah).         % Top 5 compatible tracks for Sarah
?- recommend_playlist(user_sarah). % Build a 3-step gradual calm playlist
?- check_custom(115, 80, high_stress_work, stress_relief, [ambient]).
?- demo.                           % Show 3 sample cases and a 3-step playlist
?- run_tests.                      % Run all 10 unit tests
?- help.                           % Show available commands
```
