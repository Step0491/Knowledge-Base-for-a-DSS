% =========================================================================
% MAIN ENTRY POINT: main.pl
% Dataset overview, layer-by-layer trace, recommendations, and unit tests.
% =========================================================================

:- consult('dss_rules.pl').
:- initialization(show_overview).

% show_users
% Prints all smartwatch user profiles in the knowledge base.
show_users :-
    format('~n--- USERS IN KNOWLEDGE BASE ---~n'),
    forall(user(Id, Name, Act, HR, RHR, Stress, Time, Goal, Genres), (
        Delta is HR - RHR,
        format('  ~w : ~w | act=~w | time=~w | HR=~0f (rest ~0f, +~0f) | stress=~0f | goal=~w | genres=~w~n',
               [Id, Name, Act, Time, HR, RHR, Delta, Stress, Goal, Genres])
    )).

% show_tracks
% Prints the first 5 tracks in the knowledge base as a quick sample.
show_tracks :-
    findall(Id, track(Id, _, _, _, _, _, _, _, _, _, _, _), Ids),
    length(Ids, Total),
    format('~n--- SAMPLE TRACKS (first 5 of ~w) ---~n', [Total]),
    findall(track(Id, Title, Genre, BPM, Eng, Dance, Ac, Inst, Loud, Dur),
            track(Id, Title, _, Genre, BPM, _, Eng, Dance, Ac, Inst, Loud, Dur),
            Tracks),
    print_track_sample(Tracks, 1, 5).

print_track_sample([], _, _).
print_track_sample(_, N, Limit) :- N > Limit, !.
print_track_sample([track(Id, Title, Genre, BPM, Eng, Dance, Ac, Inst, Loud, Dur)|Rest], N, Limit) :-
    format('  ~w. ~w ("~w") [~w] | ~0f BPM | E:~2f | D:~2f | Ac:~2f | Inst:~2f | ~1f dB | ~ws~n',
           [N, Id, Title, Genre, BPM, Eng, Dance, Ac, Inst, Loud, Dur]),
    N1 is N + 1,
    print_track_sample(Rest, N1, Limit).

% show_overview
% Automatically prints dataset summary and available commands on load.
show_overview :-
    show_users,
    show_tracks,
    help.

% trace_filter(+UserId)
% Shows how many tracks survive EACH of the 4 non-redundant layers!
trace_filter(UserId) :-
    user(UserId, Name, Act, HR, RHR, Stress, Time, Goal, _),
    Delta is HR - RHR,
    findall(T, track(T, _, _, _, _, _, _, _, _, _, _, _), L0),
    findall(T, (in_list(T, L0), time_of_day_fit(T, UserId)), L1),
    findall(T, (in_list(T, L1), biometrics_fit(T, UserId)), L2),
    findall(T, (in_list(T, L2), context_fit(T, UserId)), L3),
    findall(T, (in_list(T, L3), safe(T, UserId)), L4),
    length(L0, N0), length(L1, N1), length(L2, N2), length(L3, N3), length(L4, N4),
    format('~n--- 4-LAYER FILTER TRACE FOR ~w (~w) ---~n', [Name, UserId]),
    format('  Profile: act=~w | time=~w | HR=~0f (rest ~0f, +~0f) | stress=~0f | goal=~w~n',
           [Act, Time, HR, RHR, Delta, Stress, Goal]),
    format('  [0] All tracks in KB:        ~w~n', [N0]),
    format('  [1] After time_of_day_fit:   ~w  (time=~w, loudness/acoustic)~n', [N1, Time]),
    format('  [2] After biometrics_fit:    ~w  (HR delta +~0f, stress=~0f)~n', [N2, Delta, Stress]),
    format('  [3] After context_fit:       ~w  (act=~w, inst/dance/acoustic/valence)~n', [N3, Act]),
    format('  [4] After safe (negation):   ~w  (blocks loud/fast/intense when stressed)~n', [N4]).

% top_tracks(+UserId)
% Prints the top 5 compatible tracks ranked for UserId.
top_tracks(UserId) :-
    user(UserId, Name, _, _, _, _, _, _, _),
    format('~n--- TOP 5 TRACKS FOR ~w (~w) ---~n', [Name, UserId]),
    ( ranked_tracks(UserId, Ranked)
    -> print_top_n(Ranked, 1, 5)
    ;  format('  [!] No compatible tracks found.~n')
    ).

print_top_n([], _, _).
print_top_n(_, N, Limit) :- N > Limit, !.
print_top_n([Score-TId|Rest], N, Limit) :-
    track(TId, Title, Artist, Genre, BPM, _, Eng, _, _, Inst, Loud, Dur),
    format('  ~w. ~w ("~w" - ~w) [~w] | Score: ~1f | ~0f BPM | E:~2f | Inst:~2f | ~1f dB | ~ws~n',
           [N, TId, Title, Artist, Genre, Score, BPM, Eng, Inst, Loud, Dur]),
    N1 is N + 1,
    print_top_n(Rest, N1, Limit).

% recommend(+UserId)
% Prints layer funnel, best track, and top 5 compatible matches.
recommend(UserId) :-
    trace_filter(UserId),
    user(UserId, Name, _, _, _, _, _, _, _),
    format('~n========================================================================~n'),
    ( ranked_tracks(UserId, [Score-TrackId|Rest])
    -> track(TrackId, Title, Artist, Genre, BPM, Valence, Energy, Dance, Ac, Inst, Loud, Dur),
       format(' RECOMMENDED FOR ~w: "~w" by ~w [~w]~n', [Name, Title, Artist, Genre]),
       format(' Score: ~1f / 100.0 | ~0f BPM | E:~2f | Val:~2f | D:~2f | Ac:~2f | Inst:~2f | ~1f dB | ~ws~n',
              [Score, BPM, Energy, Valence, Dance, Ac, Inst, Loud, Dur]),
       format('~n Top 5 Compatible Tracks:~n'),
       print_top_n([Score-TrackId|Rest], 1, 5)
    ;  format(' [!] No compatible track found for ~w.~n', [Name])
    ),
    format('========================================================================~n~n').

% recommend_playlist(+UserId)
% Prints a 3-step gradual calm playlist (entry -> bridge -> target).
recommend_playlist(UserId) :-
    user(UserId, Name, _, HR, RHR, Stress, _, _, _),
    Delta is HR - RHR,
    format('~n--- 3-STEP GRADUAL CALM PLAYLIST FOR ~w (HR: ~0f, +~0f over rest, Stress: ~0f) ---~n',
           [Name, HR, Delta, Stress]),
    ( calm_playlist(UserId, [T1, T2, T3])
    -> track(T1, Title1, _, _, BPM1, _, Eng1, _, _, _, _, _),
       track(T2, Title2, _, _, BPM2, _, Eng2, _, _, _, _, _),
       track(T3, Title3, _, _, BPM3, _, Eng3, _, _, _, _, _),
       format('  1. [Entry]  ~w (~0f BPM, Energy: ~2f)~n', [Title1, BPM1, Eng1]),
       format('  2. [Bridge] ~w (~0f BPM, Energy: ~2f)~n', [Title2, BPM2, Eng2]),
       format('  3. [Target] ~w (~0f BPM, Energy: ~2f)~n', [Title3, BPM3, Eng3]),
       format('  Tempo curve: ~0f -> ~0f -> ~0f BPM~n~n', [BPM1, BPM2, BPM3])
    ;  format('  [!] Could not build a 3-step playlist for this profile.~n~n')
    ).

% check_custom(+HR, +RestingHR, +Stress, +TimeOfDay, +Activity, +Goal, +Genres)
check_custom(HR, RHR, Stress, TimeOfDay, Activity, Goal, Genres) :-
    retractall(user(custom_user, _, _, _, _, _, _, _, _)),
    HRF is float(HR),
    RHRF is float(RHR),
    StressF is float(Stress),
    assertz(user(custom_user, 'Custom User', Activity, HRF, RHRF, StressF, TimeOfDay, Goal, Genres)),
    recommend(custom_user).

% demo
demo :-
    recommend(user_sarah),
    recommend_playlist(user_sarah),
    recommend(user_alex),
    recommend(user_marco).

% run_tests
run_tests :-
    format('~n[*] Running 4-Layer Pure Prolog Test Suite...~n'),

    % 1. Sarah (afternoon, stress 84, HR+52, high_stress_work)
    best_track(user_sarah, T1, _),
    track(T1, _, _, _, BPM1, _, Eng1, _, Ac1, Inst1, Loud1, _),
    BPM1 =< 75.0, Eng1 =< 0.35, Ac1 >= 0.70, Inst1 >= 0.70, Loud1 =< -14.0,
    format('  [+] Test 1 (Sarah - Stress/Acoustic/Quiet): PASSED (~w)~n', [T1]),

    % 2. Alex (morning, HR+88, cardio_running)
    best_track(user_alex, T2, _),
    track(T2, _, _, _, BPM2, _, Eng2, Dance2, _, _, _, _),
    BPM2 >= 120.0, Eng2 >= 0.70, Dance2 >= 0.45,
    format('  [+] Test 2 (Alex - Cardio/Energy/Danceability): PASSED (~w)~n', [T2]),

    % 3. Marco (morning, HR+10, deep_focus_study)
    best_track(user_marco, T3, _),
    track(T3, _, _, _, BPM3, _, Eng3, Dance3, _, Inst3, _, _),
    BPM3 >= 70.0, BPM3 =< 95.0, Eng3 =< 0.55, Dance3 =< 0.70, Inst3 >= 0.70,
    format('  [+] Test 3 (Marco - Study/No-Lyrics/Low-Dance): PASSED (~w)~n', [T3]),

    % 4. David (night, HR+9, sleep_preparation)
    best_track(user_david, T4, _),
    track(T4, _, _, _, BPM4, _, Eng4, _, Ac4, Inst4, Loud4, _),
    BPM4 =< 64.0, Eng4 =< 0.20, Ac4 >= 0.70, Inst4 >= 0.85, Loud4 =< -18.0,
    format('  [+] Test 4 (David - Night/Quiet/Sleep): PASSED (~w)~n', [T4]),

    % 5. Elena (evening, HR+62, post_workout_recovery)
    best_track(user_elena, T5, _),
    track(T5, _, _, _, BPM5, Val5, Eng5, _, Ac5, _, Loud5, _),
    BPM5 =< 105.0, Eng5 =< 0.60, Val5 >= 0.45, Ac5 >= 0.40, Loud5 =< -11.0,
    format('  [+] Test 5 (Elena - Evening/Recovery/Acoustic): PASSED (~w)~n', [T5]),

    % 6. Clara (morning, HR+31, active_commute)
    best_track(user_clara, T6, _),
    track(T6, _, _, _, BPM6, Val6, Eng6, Dance6, _, _, _, _),
    BPM6 >= 70.0, BPM6 =< 120.0, Eng6 =< 0.70, Dance6 >= 0.55, Val6 >= 0.65,
    format('  [+] Test 6 (Clara - Commute/Upbeat/Danceable): PASSED (~w)~n', [T6]),

    % 7. Gradual calm playlist monotonic tempo decrease
    calm_playlist(user_sarah, [P1, P2, P3]),
    track(P1, _, _, _, PB1, _, _, _, _, _, _, _),
    track(P2, _, _, _, PB2, _, _, _, _, _, _, _),
    track(P3, _, _, _, PB3, _, _, _, _, _, _, _),
    PB1 >= PB2, PB2 >= PB3,
    format('  [+] Test 7 (Gradual Calm Playlist): PASSED (~0f -> ~0f -> ~0f BPM)~n', [PB1, PB2, PB3]),

    % 8. Safety barrier blocks fast/loud rock for stressed Sarah
    \+ safe(adrenaline_rush_rock, user_sarah),
    format('  [+] Test 8 (Safety Barrier - Sarah + Rock Blocked): PASSED~n'),

    % 9. Context barrier blocks vocal pop for studying Marco
    \+ context_fit(euphoric_run_anthem, user_marco),
    format('  [+] Test 9 (Study Context Barrier - Marco + Vocal Pop Blocked): PASSED~n'),

    % 10. Genre hierarchy bonus: exact (25) > family (12) > none (0)
    genre_score(ambient, [ambient], GExact),
    genre_score(classical, [ambient], GFamily),
    genre_score(rock, [ambient], GNone),
    GExact > GFamily, GFamily > GNone,
    format('  [+] Test 10 (Genre Hierarchy Bonus): PASSED (~0f > ~0f > ~0f)~n', [GExact, GFamily, GNone]),

    format('[SUCCESS] All 10 Pure Prolog tests passed!~n~n').

help :-
    format('~nAvailable Prolog Commands:~n'),
    format('  ?- show_users.                     - List all users and biometrics.~n'),
    format('  ?- show_tracks.                    - List first 5 tracks with all features.~n'),
    format('  ?- trace_filter(user_sarah).       - Show track count after each of the 4 layers.~n'),
    format('  ?- recommend(user_sarah).          - Show 4-layer trace, best track & top 5.~n'),
    format('  ?- top_tracks(user_sarah).         - List top 5 compatible tracks for user.~n'),
    format('  ?- recommend_playlist(user_sarah). - Build 3-step gradual calm playlist.~n'),
    format('  ?- check_custom(115, 62, 80, afternoon, high_stress_work, stress_relief, [ambient]).~n'),
    format('  ?- demo.                           - Run sample recommendations.~n'),
    format('  ?- run_tests.                      - Run all 10 unit tests.~n~n').
