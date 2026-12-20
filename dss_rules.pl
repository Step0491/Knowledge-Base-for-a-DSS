% =========================================================================
% DECISION RULES: dss_rules.pl
% Non-redundant 4-layer Pure Prolog rules using every dataset attribute.
% =========================================================================

:- consult('knowledge_base.pl').

% -------------------------------------------------------------------------
% LEVEL 0: MAIN COMPATIBILITY RULE (4 DISTINCT, NON-REDUNDANT LAYERS)
% -------------------------------------------------------------------------

recommendable(TrackId, UserId) :-
    time_of_day_fit(TrackId, UserId),   % Layer 1: time_of_day, loudness_db, acousticness
    biometrics_fit(TrackId, UserId),    % Layer 2: HR - RestingHR, stress, bpm, energy
    context_fit(TrackId, UserId),       % Layer 3: activity, instrumentalness, danceability, valence
    safe(TrackId, UserId).              % Layer 4: negation-as-failure safety barriers

% -------------------------------------------------------------------------
% LAYER 1: TIME OF DAY FIT (uses time_of_day, loudness_db, acousticness)
% -------------------------------------------------------------------------

time_of_day_fit(TrackId, UserId) :-
    user(UserId, _, _, _, _, _, TimeOfDay, _, _),
    track(TrackId, _, _, _, _, _, _, _, Acoustic, _, Loudness, _),
    time_rule(TimeOfDay, Acoustic, Loudness).

time_rule(night, Acoustic, Loudness) :-
    !,
    Loudness =< -18.0,
    Acoustic >= 0.70.
time_rule(evening, _, Loudness) :-
    !,
    Loudness =< -11.0.
time_rule(afternoon, _, Loudness) :-
    !,
    Loudness =< -5.0.
time_rule(_, _, _).

% -------------------------------------------------------------------------
% LAYER 2: BIOMETRICS FIT (uses HR, RestingHR, Stress, BPM, Energy)
% -------------------------------------------------------------------------

hr_delta(UserId, Delta) :-
    user(UserId, _, _, HR, RestingHR, _, _, _, _),
    Delta is HR - RestingHR.

biometrics_fit(TrackId, UserId) :-
    user(UserId, _, _, _, _, Stress, _, Goal, _),
    hr_delta(UserId, Delta),
    track(TrackId, _, _, _, BPM, _, Energy, _, _, _, _, _),
    bio_rule(Delta, Stress, Goal, BPM, Energy).

% High stress with elevated HR relative to resting baseline
bio_rule(Delta, Stress, _, BPM, Energy) :-
    Stress >= 65.0,
    Delta >= 35.0,
    !,
    BPM =< 95.0,
    Energy =< 0.50.

% High heart rate during active workout goal
bio_rule(Delta, Stress, workout_boost, BPM, Energy) :-
    Stress < 65.0,
    Delta >= 55.0,
    !,
    BPM >= 120.0,
    Energy >= 0.70.

% Elevated heart rate during recovery (cool down)
bio_rule(Delta, Stress, _, BPM, Energy) :-
    Stress < 65.0,
    Delta >= 55.0,
    !,
    BPM =< 105.0,
    Energy =< 0.60.

% Near resting heart rate (study, sleep, calm rest)
bio_rule(Delta, _, _, BPM, Energy) :-
    Delta < 20.0,
    !,
    BPM =< 95.0,
    Energy =< 0.55.

% Moderate activation (active commute, light movement)
bio_rule(_, _, _, BPM, Energy) :-
    BPM >= 70.0,
    BPM =< 120.0,
    Energy =< 0.70.

% -------------------------------------------------------------------------
% LAYER 3: ACTIVITY CONTEXT FIT (uses activity, inst, dance, acoustic, valence)
% -------------------------------------------------------------------------

context_fit(TrackId, UserId) :-
    user(UserId, _, Activity, _, _, _, _, _, _),
    track(TrackId, _, _, _, BPM, Valence, Energy, Dance, Acoustic, Inst, _, _),
    context_rule(Activity, BPM, Valence, Energy, Dance, Acoustic, Inst).

context_rule(high_stress_work, _, _, _, _, Acoustic, Inst) :-
    !,
    Inst >= 0.70,
    Acoustic >= 0.70.
context_rule(deep_focus_study, BPM, _, _, Dance, _, Inst) :-
    !,
    Inst >= 0.70,
    Dance =< 0.70,
    BPM >= 70.0,
    BPM =< 95.0.
context_rule(cardio_running, _, _, _, Dance, _, _) :-
    !,
    Dance >= 0.45.
context_rule(post_workout_recovery, _, Valence, _, _, Acoustic, _) :-
    !,
    Acoustic >= 0.40,
    Valence >= 0.45.
context_rule(sleep_preparation, BPM, _, Energy, _, _, Inst) :-
    !,
    Inst >= 0.85,
    BPM =< 64.0,
    Energy =< 0.20.
context_rule(active_commute, _, Valence, _, Dance, _, _) :-
    !,
    Dance >= 0.55,
    Valence >= 0.65.
context_rule(_, _, _, _, _, _, _).

% -------------------------------------------------------------------------
% LAYER 4: SAFETY BARRIERS (Negation as Failure)
% -------------------------------------------------------------------------

safe(TrackId, UserId) :-
    \+ too_loud_when_stressed(TrackId, UserId),
    \+ too_intense_when_tired(TrackId, UserId).

too_loud_when_stressed(TrackId, UserId) :-
    user(UserId, _, _, _, _, Stress, _, _, _),
    Stress >= 75.0,
    hr_delta(UserId, Delta),
    Delta >= 40.0,
    track(TrackId, _, _, _, BPM, _, _, _, _, _, Loudness, _),
    ( BPM > 75.0 ; Loudness > -14.0 ).

too_intense_when_tired(TrackId, UserId) :-
    user(UserId, _, Activity, _, _, Stress, _, _, _),
    Activity == high_stress_work,
    Stress > 80.0,
    track(TrackId, _, _, _, _, _, Energy, _, _, _, _, _),
    Energy > 0.35.

% -------------------------------------------------------------------------
% RANKING: TEMPO + GENRE HIERARCHY + MOOD + TAG + DURATION
% -------------------------------------------------------------------------

goal_target_bpm(stress_relief, 65.0).
goal_target_bpm(workout_boost, 145.0).
goal_target_bpm(study_focus, 80.0).
goal_target_bpm(pre_sleep, 55.0).
goal_target_bpm(recovery, 80.0).
goal_target_bpm(commute_energy, 110.0).

goal_tag(stress_relief, stress_reduction).
goal_tag(stress_relief, relaxing).
goal_tag(workout_boost, cardio_peak_performance).
goal_tag(workout_boost, cadence_lock).
goal_tag(study_focus, deep_focus).
goal_tag(pre_sleep, sleep_induction).
goal_tag(recovery, post_workout_recovery).
goal_tag(commute_energy, active_commute).

duration_fit(stress_relief, D)  :- D >= 240, !.
duration_fit(study_focus, D)    :- D >= 240, !.
duration_fit(pre_sleep, D)      :- D >= 240, !.
duration_fit(_, D)              :- D >= 180, D =< 320.

% Direct genre match = 25, same genre_family = 12, otherwise = 0
genre_score(Genre, PreferredGenres, 25.0) :-
    in_list(Genre, PreferredGenres),
    !.
genre_score(Genre, PreferredGenres, 12.0) :-
    genre_family(Genre, Family),
    in_list(Pref, PreferredGenres),
    genre_family(Pref, Family),
    !.
genre_score(_, _, 0.0).

% 0-100 score: tempo (40) + genre/hierarchy (25) + mood/inst (20) + tag (10) + duration (5)
track_score(TrackId, UserId, Score) :-
    user(UserId, _, _, _, _, _, _, Goal, PreferredGenres),
    track(TrackId, _, _, Genre, BPM, Valence, _, _, _, Inst, _, Duration),
    ( goal_target_bpm(Goal, TargetBPM) -> true ; TargetBPM = 80.0 ),
    TempoScore is max(0.0, 40.0 - abs(BPM - TargetBPM) * 0.65),
    genre_score(Genre, PreferredGenres, GenreScore),
    MoodScore is (Valence * 10.0) + (Inst * 10.0),
    ( (goal_tag(Goal, Tag), track_tag(TrackId, Tag)) -> TagBonus = 10.0 ; TagBonus = 0.0 ),
    ( duration_fit(Goal, Duration) -> DurBonus = 5.0 ; DurBonus = 0.0 ),
    Score is min(100.0, TempoScore + GenreScore + MoodScore + TagBonus + DurBonus).

ranked_tracks(UserId, RankedPairs) :-
    findall(Score-TId, (
        recommendable(TId, UserId),
        track_score(TId, UserId, Score)
    ), Pairs),
    Pairs \= [],
    keysort(Pairs, AscPairs),
    reverse_list(AscPairs, RankedPairs).

best_track(UserId, BestTrackId, BestScore) :-
    ranked_tracks(UserId, [BestScore-BestTrackId|_]).

% -------------------------------------------------------------------------
% 3-STEP GRADUAL CALM PLAYLIST (Entry -> Bridge -> Target)
% -------------------------------------------------------------------------

calm_playlist(UserId, [T1, T2, T3]) :-
    user(UserId, _, _, CurrentHR, _, _, _, _, _),
    track(T1, _, _, _, BPM1, _, Eng1, _, _, Inst1, _, _),
    abs(BPM1 - CurrentHR) =< 18.0,
    Eng1 =< 0.60,
    Inst1 >= 0.75,

    track(T2, _, _, _, BPM2, _, Eng2, _, _, Inst2, _, _),
    BPM2 >= 80.0, BPM2 =< 95.0,
    Eng2 =< 0.50, Inst2 >= 0.70,
    T2 \= T1,

    track(T3, _, _, _, BPM3, _, Eng3, _, _, Inst3, _, _),
    BPM3 =< 68.0,
    Eng3 =< 0.25, Inst3 >= 0.85,
    T3 \= T1, T3 \= T2,

    BPM1 >= BPM2,
    BPM2 >= BPM3,
    !.

% -------------------------------------------------------------------------
% PORTABLE LIST HELPERS
% -------------------------------------------------------------------------

in_list(X, [X|_]).
in_list(X, [_|T]) :-
    in_list(X, T).

reverse_list(List, Rev) :-
    reverse_acc(List, [], Rev).

reverse_acc([], Acc, Acc).
reverse_acc([H|T], Acc, Rev) :-
    reverse_acc(T, [H|Acc], Rev).
