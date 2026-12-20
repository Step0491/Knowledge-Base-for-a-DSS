% =========================================================================
% DECISION RULES: dss_rules.pl
% Pure Prolog rules using Prolog's native backward chaining inference.
% =========================================================================

:- consult('knowledge_base.pl').

% -------------------------------------------------------------------------
% LEVEL 0: MAIN COMPATIBILITY RULE
% -------------------------------------------------------------------------

% A track is recommendable if it satisfies all four constraints:
% activity pace, study focus, safety limits, and pre-sleep rules.
recommendable(TrackId, UserId) :-
    activity(TrackId, UserId),
    study(TrackId, UserId),
    safe(TrackId, UserId),
    sleep(TrackId, UserId).

% -------------------------------------------------------------------------
% LEVEL 1: FOUR DECISION CONSTRAINTS
% -------------------------------------------------------------------------

% 1. Activity and Biometric Pace Match
activity(TrackId, UserId) :-
    high_stress(UserId),
    !,
    calm_track(TrackId).

activity(TrackId, UserId) :-
    intense_workout(UserId),
    !,
    workout_track(TrackId).

activity(TrackId, UserId) :-
    before_sleep(UserId),
    !,
    sleep_track(TrackId).

activity(TrackId, UserId) :-
    normal_state(UserId),
    balanced_track(TrackId).

% 2. Study Focus Protection (no lyrics when studying)
study(TrackId, UserId) :-
    studying(UserId),
    !,
    no_lyrics_track(TrackId).

study(_, _).

% 3. Safety Checks (Negation as Failure)
safe(TrackId, UserId) :-
    \+ too_fast_when_stressed(TrackId, UserId),
    \+ too_intense_when_tired(TrackId, UserId).

% 4. Pre-Sleep Routine Ceiling
sleep(TrackId, UserId) :-
    before_sleep(UserId),
    !,
    gentle_for_sleep(TrackId).

sleep(_, _).

% -------------------------------------------------------------------------
% LEVEL 2: USER STATE RECOGNITION
% -------------------------------------------------------------------------

high_stress(UserId) :-
    user(UserId, _, _, HR, Stress, Goal, _),
    ( Goal == stress_relief
    ; HR >= 100.0, Stress >= 65.0 ).

intense_workout(UserId) :-
    user(UserId, _, Activity, HR, _, Goal, _),
    ( Goal == workout_boost
    ; Activity == cardio_running, HR >= 120.0 ).

before_sleep(UserId) :-
    user(UserId, _, Activity, _, _, Goal, _),
    ( Goal == pre_sleep
    ; Activity == sleep_preparation ).

studying(UserId) :-
    user(UserId, _, Activity, _, _, Goal, _),
    ( Activity == deep_focus_study
    ; Goal == study_focus ).

normal_state(UserId) :-
    \+ high_stress(UserId),
    \+ intense_workout(UserId),
    \+ before_sleep(UserId).

% -------------------------------------------------------------------------
% LEVEL 3: TRACK CATEGORIES & SAFETY BLOCKS
% -------------------------------------------------------------------------

calm_track(TrackId) :-
    track(TrackId, _, _, _, BPM, _, Energy, Inst),
    BPM =< 75.0,
    Energy =< 0.35,
    Inst >= 0.70.

workout_track(TrackId) :-
    track(TrackId, _, _, _, BPM, _, Energy, _),
    BPM >= 120.0,
    Energy >= 0.70.

sleep_track(TrackId) :-
    track(TrackId, _, _, _, BPM, _, Energy, Inst),
    BPM =< 64.0,
    Energy =< 0.20,
    Inst >= 0.85.

no_lyrics_track(TrackId) :-
    track(TrackId, _, _, _, BPM, _, Energy, Inst),
    Inst >= 0.70,
    BPM >= 70.0,
    BPM =< 95.0,
    Energy =< 0.55.

balanced_track(TrackId) :-
    track(TrackId, _, _, _, BPM, Valence, Energy, _),
    BPM >= 70.0,
    BPM =< 115.0,
    Energy =< 0.65,
    Valence >= 0.40.

gentle_for_sleep(TrackId) :-
    track(TrackId, _, _, _, BPM, _, Energy, _),
    BPM =< 68.0,
    Energy =< 0.30.

too_fast_when_stressed(TrackId, UserId) :-
    user(UserId, _, _, HR, Stress, _, _),
    HR > 110.0,
    Stress > 75.0,
    track(TrackId, _, _, _, BPM, _, Energy, _),
    ( BPM > 100.0 ; Energy > 0.60 ).

too_intense_when_tired(TrackId, UserId) :-
    user(UserId, _, Activity, _, Stress, _, _),
    Activity == high_stress_work,
    Stress > 80.0,
    track(TrackId, _, _, _, _, _, Energy, _),
    Energy > 0.50.

% -------------------------------------------------------------------------
% LEVEL 4: SCORING AND RANKING
% -------------------------------------------------------------------------

goal_target_bpm(stress_relief, 65.0).
goal_target_bpm(workout_boost, 145.0).
goal_target_bpm(study_focus, 80.0).
goal_target_bpm(pre_sleep, 55.0).
goal_target_bpm(recovery, 80.0).
goal_target_bpm(commute_energy, 110.0).

% Simple 0-100 score: tempo closeness (50) + genre match (25) + audio mood (25)
track_score(TrackId, UserId, Score) :-
    user(UserId, _, _, _, _, Goal, PreferredGenres),
    track(TrackId, _, _, Genre, BPM, Valence, _, Inst),
    ( goal_target_bpm(Goal, TargetBPM) -> true ; TargetBPM = 80.0 ),
    TempoScore is max(0.0, 50.0 - abs(BPM - TargetBPM) * 0.8),
    ( in_list(Genre, PreferredGenres) -> GenreBonus = 25.0 ; GenreBonus = 0.0 ),
    AudioScore is (Valence * 15.0) + (Inst * 10.0),
    Score is min(100.0, TempoScore + GenreBonus + AudioScore).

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
% LEVEL 5: 3-STEP GRADUAL CALM PLAYLIST
% -------------------------------------------------------------------------

% Builds a 3-track sequence (entry -> bridge -> target) with decreasing BPM
% to gradually calm down a stressed user instead of an abrupt drop.
calm_playlist(UserId, [T1, T2, T3]) :-
    user(UserId, _, _, CurrentHR, _, _, _),
    track(T1, _, _, _, BPM1, _, Eng1, Inst1),
    abs(BPM1 - CurrentHR) =< 18.0,
    Eng1 =< 0.60,
    Inst1 >= 0.75,

    track(T2, _, _, _, BPM2, _, Eng2, Inst2),
    BPM2 >= 80.0, BPM2 =< 95.0,
    Eng2 =< 0.50, Inst2 >= 0.70,
    T2 \= T1,

    track(T3, _, _, _, BPM3, _, Eng3, Inst3),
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
