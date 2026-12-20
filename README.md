# Knowledge Base for a Decision Support System (DSS)

**Author:** Stefano Colella (865075)  
**Course:** Fundamentals of AI (9 CFU) — Master's Degree in Computer Science, University of Bari Aldo Moro

A Pure Prolog Decision Support System that recommends suitable music tracks by combining **all** Spotify audio attributes and smartwatch telemetry across 4 distinct, non-redundant decision layers plus a genre-hierarchy ranking.

---

## Project Structure

```text
Knowledge-Base-for-a-DSS/
├── data/
│   ├── spotify_tracks.json        # Raw track dataset (30 tracks, all audio attributes)
│   └── smartwatch_biometrics.json # Raw user profiles (6 users, all telemetry fields)
├── knowledge_base.pl              # genre_family/2, track/12, track_tag/2, user/9
├── dss_rules.pl                   # 4 non-redundant layers, hierarchy scoring, 3-step playlist
├── main.pl                        # Startup overview, trace_filter/1, recommend/1, tests
├── DSS_Project_Documentation.odt  # Editable project documentation (ODT)
└── DSS_Project_Documentation.pdf  # Project documentation (PDF)
```

---

## The 4 Non-Redundant Layers (`dss_rules.pl`)

```prolog
recommendable(TrackId, UserId) :-
    time_of_day_fit(TrackId, UserId),   % Layer 1: time_of_day, loudness_db, acousticness
    biometrics_fit(TrackId, UserId),    % Layer 2: HR - RestingHR, stress, bpm, energy
    context_fit(TrackId, UserId),       % Layer 3: activity, inst, danceability, acoustic, valence
    safe(TrackId, UserId).              % Layer 4: negation-as-failure safety barriers
```

* **`time_of_day_fit/2`**: uses `time_of_day` (`night`, `evening`, `afternoon`, `morning`) to enforce `loudness_db` and `acousticness` limits.
* **`biometrics_fit/2`**: computes relative heart-rate elevation `HR - RestingHR` combined with `stress_level` and `goal`.
* **`context_fit/2`**: applies activity-specific constraints using `instrumentalness`, `danceability`, `acousticness`, and `valence`.
* **`safe/2`**: uses negation as failure (`\+`) to block tracks that are too fast, loud, or intense during severe stress/exhaustion.

**Ranking (`track_score/3`, 0–100):**
* Tempo closeness (`40` pts)
* Genre preference with hierarchy `genre_family/2` (`25` exact, `12` same family, `0` otherwise)
* Mood & instrumentalness (`20` pts)
* Semantic `track_tag/2` match (`10` pts) + `duration_s` fit (`5` pts)

On Sarah (`user_sarah`), every single layer genuinely narrows the pool: `30 -> 29 -> 17 -> 13 -> 8`.

---

## How to Run and Test (SWI-Prolog)

Start SWI-Prolog from the project directory (automatically prints all 6 users, first 5 tracks, and commands):
```bash
swipl -s main.pl
```

```prolog
?- trace_filter(user_sarah).       % Track count after each of the 4 layers
?- recommend(user_sarah).          % Layer trace, best track, and top 5 matches
?- top_tracks(user_sarah).         % Top 5 compatible tracks for a user
?- recommend_playlist(user_sarah). % Build 3-step gradual calm playlist
?- check_custom(115, 62, 80, afternoon, high_stress_work, stress_relief, [ambient]).
?- demo.                           % Run sample recommendations
?- run_tests.                      % Run all 10 unit tests
```
