% =========================================================================
% KNOWLEDGE BASE: knowledge_base.pl
% Facts for Spotify audio tracks and smartwatch user profiles.
% =========================================================================

% track(Id, Title, Artist, Genre, BPM, Valence, Energy, Instrumentalness).
:- dynamic track/8.

track(weightless_ambient, 'Weightless Ambient Drift', 'NeuroHarmonics', ambient, 60.0, 0.35, 0.12, 0.96).
track(clair_de_lune, 'Clair de Lune (Debussy)', 'Sinfonia Chambers', classical, 64.0, 0.42, 0.18, 0.94).
track(delta_sleep_stream, 'Delta Wave Binaural Serenade', 'SomnoLab', ambient, 55.0, 0.25, 0.08, 0.99).
track(gymnopedie_no1, 'Gymnopedie No. 1 (Satie)', 'Aura Piano Quartet', classical, 66.0, 0.38, 0.15, 0.95).
track(peaceful_mind_breeze, 'Peaceful Mind Breeze', 'Zenith Soundscapes', ambient, 68.0, 0.48, 0.22, 0.91).
track(lofi_study_rain, 'Raindrops on University Library', 'Coffeehouse Chill', lofi, 76.0, 0.52, 0.34, 0.89).
track(analog_warmth_lofi, 'Analog Cassette Memory', 'BeatFoundry', lofi, 80.0, 0.58, 0.38, 0.86).
track(nordic_dawn_acoustic, 'Nordic Dawn Acoustic Solitude', 'Fjord String Ensemble', acoustic, 82.0, 0.62, 0.36, 0.78).
track(solitary_cello_resonance, 'Resonant Cello in D Minor', 'Klara Varga', classical, 72.0, 0.32, 0.28, 0.98).
track(midnight_tokyo_chill, 'Midnight Tokyo Neon Lights', 'Urban Lo-Fi Collective', lofi, 84.0, 0.60, 0.40, 0.84).
track(golden_hour_jazz, 'Golden Hour Muted Trumpet', 'Blue Note Quintet', jazz, 88.0, 0.65, 0.42, 0.88).
track(floating_synths_reverie, 'Floating Synth Reverie', 'Astral Projection', ambient, 90.0, 0.50, 0.45, 0.92).
track(deep_work_flowstate, 'Neural Flowstate Synapses', 'Cortex Audio', electronic, 92.0, 0.54, 0.50, 0.95).
track(sunlit_coastal_drive, 'Sunlit Coastal Drive', 'Pacific Wave', indie, 98.0, 0.72, 0.55, 0.35).
track(morning_coffee_acoustic, 'Morning Brew Guitar Serenade', 'Oliver Vance', acoustic, 100.0, 0.75, 0.52, 0.25).
track(steady_stride_groove, 'Steady Stride Metropolitan', 'Metro Beats', deep_house, 108.0, 0.68, 0.62, 0.70).
track(city_lights_pulse, 'City Lights Pulse', 'Veloce', electronic, 115.0, 0.70, 0.68, 0.65).
track(retro_synthwave_highway, 'Retro Highway 1984', 'Neon Horizons', synthwave, 120.0, 0.74, 0.76, 0.80).
track(aerobic_pulse_house, 'Aerobic Equilibrium', 'Strobe Collective', deep_house, 124.0, 0.78, 0.80, 0.50).
track(euphoric_run_anthem, 'Euphoric Peak Elevation', 'Apex Runner', pop, 128.0, 0.85, 0.88, 0.12).
track(high_cadence_velocity, 'High Cadence Velocity', 'Pulse Dynamics', electronic, 135.0, 0.76, 0.89, 0.60).
track(techno_stamina_engine, 'Subterranean Stamina Loop', 'Klangwerk', techno, 140.0, 0.62, 0.92, 0.90).
track(adrenaline_rush_rock, 'Overdrive Ignition', 'Iron Vanguard', rock, 150.0, 0.80, 0.95, 0.15).
track(sprint_finish_metal, 'Apex Power Surge', 'Titanium Core', metal, 165.0, 0.58, 0.98, 0.40).
track(cool_down_sunset_chords, 'Cool Down Sunset Chords', 'Solaris Lounge', deep_house, 102.0, 0.66, 0.52, 0.75).
track(breathe_exhale_acoustic, 'Breathe and Exhale', 'Mira Chen', acoustic, 74.0, 0.55, 0.28, 0.70).
track(cinematic_horizon_glow, 'Cinematic Horizon Glow', 'Nordic Orchestra', cinematic, 86.0, 0.64, 0.46, 0.92).
track(ambient_horizon_drift, 'Ambient Horizon', 'Lumen Sound', ambient, 105.0, 0.45, 0.55, 0.88).
track(andante_strings_suite, 'Andante Strings Suite', 'Clara Rossi', classical, 85.0, 0.48, 0.38, 0.90).
track(sleep_prelude_lullaby, 'Twilight Sleep Prelude', 'SomnoLab', ambient, 58.0, 0.30, 0.10, 0.97).

% user(Id, Name, Activity, HeartRate, StressLevel, Goal, PreferredGenres).
:- dynamic user/7.

user(user_sarah, 'Sarah Miller', high_stress_work, 114.0, 84.0, stress_relief, [ambient, classical, lofi]).
user(user_alex, 'Alex Chen', cardio_running, 146.0, 45.0, workout_boost, [electronic, synthwave, techno, pop]).
user(user_marco, 'Marco Rossi', deep_focus_study, 74.0, 32.0, study_focus, [lofi, classical, ambient, electronic]).
user(user_elena, 'Elena Rostova', post_workout_recovery, 122.0, 48.0, recovery, [acoustic, ambient, deep_house]).
user(user_david, 'David Becker', sleep_preparation, 68.0, 22.0, pre_sleep, [ambient, classical]).
user(user_clara, 'Clara Dupont', active_commute, 96.0, 38.0, commute_energy, [indie, acoustic, pop, deep_house]).
