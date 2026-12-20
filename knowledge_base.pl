% =========================================================================
% KNOWLEDGE BASE: knowledge_base.pl
% Complete Spotify audio features, genre hierarchy, tags, and user profiles.
% =========================================================================

% genre_family(Genre, Family).
genre_family(ambient, calm_family).
genre_family(classical, calm_family).
genre_family(lofi, focus_family).
genre_family(jazz, focus_family).
genre_family(cinematic, focus_family).
genre_family(acoustic, melodic_family).
genre_family(indie, melodic_family).
genre_family(pop, melodic_family).
genre_family(deep_house, electronic_family).
genre_family(synthwave, electronic_family).
genre_family(electronic, electronic_family).
genre_family(techno, electronic_family).
genre_family(rock, intense_family).
genre_family(metal, intense_family).

% track(Id, Title, Artist, Genre, BPM, Valence, Energy, Danceability, Acousticness, Instrumentalness, LoudnessDb, DurationS).
:- dynamic track/12.

track(weightless_ambient, 'Weightless Ambient Drift', 'NeuroHarmonics', ambient, 60.0, 0.35, 0.12, 0.15, 0.92, 0.96, -22.5, 320).
track(clair_de_lune, 'Clair de Lune (Debussy)', 'Sinfonia Chambers', classical, 64.0, 0.42, 0.18, 0.22, 0.98, 0.94, -20.1, 305).
track(delta_sleep_stream, 'Delta Wave Binaural Serenade', 'SomnoLab', ambient, 55.0, 0.25, 0.08, 0.10, 0.95, 0.99, -24.8, 360).
track(gymnopedie_no1, 'Gymnopedie No. 1 (Satie)', 'Aura Piano Quartet', classical, 66.0, 0.38, 0.15, 0.28, 0.99, 0.95, -21.4, 210).
track(peaceful_mind_breeze, 'Peaceful Mind Breeze', 'Zenith Soundscapes', ambient, 68.0, 0.48, 0.22, 0.30, 0.88, 0.91, -19.2, 280).
track(lofi_study_rain, 'Raindrops on University Library', 'Coffeehouse Chill', lofi, 76.0, 0.52, 0.34, 0.62, 0.74, 0.89, -16.0, 225).
track(analog_warmth_lofi, 'Analog Cassette Memory', 'BeatFoundry', lofi, 80.0, 0.58, 0.38, 0.65, 0.68, 0.86, -15.2, 215).
track(nordic_dawn_acoustic, 'Nordic Dawn Acoustic Solitude', 'Fjord String Ensemble', acoustic, 82.0, 0.62, 0.36, 0.48, 0.91, 0.78, -17.5, 240).
track(solitary_cello_resonance, 'Resonant Cello in D Minor', 'Klara Varga', classical, 72.0, 0.32, 0.28, 0.25, 0.96, 0.98, -18.7, 275).
track(midnight_tokyo_chill, 'Midnight Tokyo Neon Lights', 'Urban Lo-Fi Collective', lofi, 84.0, 0.60, 0.40, 0.68, 0.55, 0.84, -14.8, 198).
track(golden_hour_jazz, 'Golden Hour Muted Trumpet', 'Blue Note Quintet', jazz, 88.0, 0.65, 0.42, 0.58, 0.82, 0.88, -16.2, 260).
track(floating_synths_reverie, 'Floating Synth Reverie', 'Astral Projection', ambient, 90.0, 0.50, 0.45, 0.50, 0.42, 0.92, -14.5, 310).
track(deep_work_flowstate, 'Neural Flowstate Synapses', 'Cortex Audio', electronic, 92.0, 0.54, 0.50, 0.60, 0.30, 0.95, -13.8, 340).
track(sunlit_coastal_drive, 'Sunlit Coastal Drive', 'Pacific Wave', indie, 98.0, 0.72, 0.55, 0.64, 0.45, 0.35, -11.5, 210).
track(morning_coffee_acoustic, 'Morning Brew Guitar Serenade', 'Oliver Vance', acoustic, 100.0, 0.75, 0.52, 0.62, 0.78, 0.25, -12.0, 195).
track(steady_stride_groove, 'Steady Stride Metropolitan', 'Metro Beats', deep_house, 108.0, 0.68, 0.62, 0.75, 0.22, 0.70, -10.5, 250).
track(city_lights_pulse, 'City Lights Pulse', 'Veloce', electronic, 115.0, 0.70, 0.68, 0.72, 0.15, 0.65, -9.8, 230).
track(retro_synthwave_highway, 'Retro Highway 1984', 'Neon Horizons', synthwave, 120.0, 0.74, 0.76, 0.70, 0.10, 0.80, -8.5, 265).
track(aerobic_pulse_house, 'Aerobic Equilibrium', 'Strobe Collective', deep_house, 124.0, 0.78, 0.80, 0.82, 0.08, 0.50, -7.9, 280).
track(euphoric_run_anthem, 'Euphoric Peak Elevation', 'Apex Runner', pop, 128.0, 0.85, 0.88, 0.78, 0.05, 0.12, -6.2, 215).
track(high_cadence_velocity, 'High Cadence Velocity', 'Pulse Dynamics', electronic, 135.0, 0.76, 0.89, 0.74, 0.04, 0.60, -6.5, 245).
track(techno_stamina_engine, 'Subterranean Stamina Loop', 'Klangwerk', techno, 140.0, 0.62, 0.92, 0.77, 0.02, 0.90, -6.0, 315).
track(adrenaline_rush_rock, 'Overdrive Ignition', 'Iron Vanguard', rock, 150.0, 0.80, 0.95, 0.60, 0.03, 0.15, -5.1, 200).
track(sprint_finish_metal, 'Apex Power Surge', 'Titanium Core', metal, 165.0, 0.58, 0.98, 0.45, 0.01, 0.40, -4.2, 190).
track(cool_down_sunset_chords, 'Cool Down Sunset Chords', 'Solaris Lounge', deep_house, 102.0, 0.66, 0.52, 0.68, 0.40, 0.75, -12.5, 270).
track(breathe_exhale_acoustic, 'Breathe and Exhale', 'Mira Chen', acoustic, 74.0, 0.55, 0.28, 0.40, 0.94, 0.70, -18.0, 220).
track(cinematic_horizon_glow, 'Cinematic Horizon Glow', 'Nordic Orchestra', cinematic, 86.0, 0.64, 0.46, 0.35, 0.85, 0.92, -15.0, 330).
track(ambient_horizon_drift, 'Ambient Horizon', 'Lumen Sound', ambient, 105.0, 0.45, 0.55, 0.52, 0.35, 0.88, -13.0, 240).
track(andante_strings_suite, 'Andante Strings Suite', 'Clara Rossi', classical, 85.0, 0.48, 0.38, 0.38, 0.75, 0.90, -16.5, 255).
track(sleep_prelude_lullaby, 'Twilight Sleep Prelude', 'SomnoLab', ambient, 58.0, 0.30, 0.10, 0.18, 0.96, 0.97, -23.0, 350).

% track_tag(TrackId, Tag).
:- dynamic track_tag/2.

track_tag(weightless_ambient, stress_reduction).
track_tag(weightless_ambient, relaxing).
track_tag(weightless_ambient, sleep_induction).
track_tag(weightless_ambient, anxiety_relief).
track_tag(clair_de_lune, stress_reduction).
track_tag(clair_de_lune, deep_focus).
track_tag(clair_de_lune, recovery_cooling).
track_tag(clair_de_lune, calming).
track_tag(delta_sleep_stream, sleep_induction).
track_tag(delta_sleep_stream, relaxing).
track_tag(delta_sleep_stream, hr_deceleration).
track_tag(gymnopedie_no1, stress_reduction).
track_tag(gymnopedie_no1, deep_focus).
track_tag(gymnopedie_no1, peaceful).
track_tag(gymnopedie_no1, heart_rate_stabilization).
track_tag(peaceful_mind_breeze, stress_reduction).
track_tag(peaceful_mind_breeze, relaxation).
track_tag(peaceful_mind_breeze, recovery_cooling).
track_tag(lofi_study_rain, deep_focus).
track_tag(lofi_study_rain, alpha_wave_stimulation).
track_tag(lofi_study_rain, mild_relaxation).
track_tag(lofi_study_rain, work_flow).
track_tag(analog_warmth_lofi, deep_focus).
track_tag(analog_warmth_lofi, concentration).
track_tag(analog_warmth_lofi, stress_reduction).
track_tag(nordic_dawn_acoustic, relaxation).
track_tag(nordic_dawn_acoustic, positive_mood).
track_tag(nordic_dawn_acoustic, deep_focus).
track_tag(solitary_cello_resonance, deep_focus).
track_tag(solitary_cello_resonance, emotional_resonance).
track_tag(solitary_cello_resonance, stress_downregulation_intermediate).
track_tag(midnight_tokyo_chill, deep_focus).
track_tag(midnight_tokyo_chill, smooth_transition).
track_tag(midnight_tokyo_chill, mood_elevation).
track_tag(golden_hour_jazz, positive_mood).
track_tag(golden_hour_jazz, creative_flow).
track_tag(golden_hour_jazz, stress_reduction).
track_tag(floating_synths_reverie, deep_focus).
track_tag(floating_synths_reverie, stress_downregulation_entry).
track_tag(floating_synths_reverie, cognitive_pacing).
track_tag(deep_work_flowstate, deep_focus).
track_tag(deep_work_flowstate, endurance_study).
track_tag(deep_work_flowstate, distraction_blocking).
track_tag(sunlit_coastal_drive, active_commute).
track_tag(sunlit_coastal_drive, mood_elevation).
track_tag(sunlit_coastal_drive, vitality_boost).
track_tag(morning_coffee_acoustic, active_commute).
track_tag(morning_coffee_acoustic, morning_activation).
track_tag(morning_coffee_acoustic, stress_reduction).
track_tag(steady_stride_groove, active_commute).
track_tag(steady_stride_groove, walking_cadence).
track_tag(steady_stride_groove, moderate_tempo).
track_tag(city_lights_pulse, active_commute).
track_tag(city_lights_pulse, cardio_warmup).
track_tag(city_lights_pulse, mood_elevation).
track_tag(retro_synthwave_highway, performance_boost).
track_tag(retro_synthwave_highway, cardio_cadence).
track_tag(retro_synthwave_highway, arousal_elevation).
track_tag(aerobic_pulse_house, cardio_peak_performance).
track_tag(aerobic_pulse_house, aerobic_endurance).
track_tag(aerobic_pulse_house, cadence_sync).
track_tag(euphoric_run_anthem, cardio_peak_performance).
track_tag(euphoric_run_anthem, rpe_reduction).
track_tag(euphoric_run_anthem, motivation_boost).
track_tag(high_cadence_velocity, cardio_peak_performance).
track_tag(high_cadence_velocity, tempo_entrainment_cardio).
track_tag(high_cadence_velocity, high_arousal).
track_tag(techno_stamina_engine, cardio_peak_performance).
track_tag(techno_stamina_engine, anaerobic_drive).
track_tag(techno_stamina_engine, cadence_lock).
track_tag(adrenaline_rush_rock, performance_boost).
track_tag(adrenaline_rush_rock, hiit_intervals).
track_tag(adrenaline_rush_rock, maximal_exertion).
track_tag(sprint_finish_metal, cardio_peak_performance).
track_tag(sprint_finish_metal, anaerobic_peak).
track_tag(sprint_finish_metal, maximum_arousal).
track_tag(cool_down_sunset_chords, post_workout_recovery).
track_tag(cool_down_sunset_chords, hr_deceleration).
track_tag(cool_down_sunset_chords, active_commute).
track_tag(breathe_exhale_acoustic, post_workout_recovery).
track_tag(breathe_exhale_acoustic, stress_reduction).
track_tag(breathe_exhale_acoustic, respiratory_entrainment).
track_tag(cinematic_horizon_glow, deep_focus).
track_tag(cinematic_horizon_glow, positive_mood).
track_tag(cinematic_horizon_glow, emotional_balance).
track_tag(ambient_horizon_drift, calm_transition).
track_tag(ambient_horizon_drift, moderate_tempo).
track_tag(ambient_horizon_drift, relaxing).
track_tag(andante_strings_suite, post_workout_recovery).
track_tag(andante_strings_suite, calm_focus).
track_tag(andante_strings_suite, instrumental).
track_tag(sleep_prelude_lullaby, sleep_induction).
track_tag(sleep_prelude_lullaby, stress_reduction).
track_tag(sleep_prelude_lullaby, relaxing).

% user(Id, Name, Activity, HeartRate, RestingHR, Stress, TimeOfDay, Goal, PreferredGenres).
:- dynamic user/9.

user(user_sarah, 'Sarah Miller', high_stress_work, 114.0, 62.0, 84.0, afternoon, stress_relief, [ambient, classical, lofi]).
user(user_alex, 'Alex Chen', cardio_running, 146.0, 58.0, 45.0, morning, workout_boost, [electronic, synthwave, techno, pop]).
user(user_marco, 'Marco Rossi', deep_focus_study, 74.0, 64.0, 32.0, morning, study_focus, [lofi, classical, ambient, electronic]).
user(user_elena, 'Elena Rostova', post_workout_recovery, 122.0, 60.0, 48.0, evening, recovery, [acoustic, ambient, deep_house]).
user(user_david, 'David Becker', sleep_preparation, 68.0, 59.0, 22.0, night, pre_sleep, [ambient, classical]).
user(user_clara, 'Clara Dupont', active_commute, 96.0, 65.0, 38.0, morning, commute_energy, [indie, acoustic, pop, deep_house]).
