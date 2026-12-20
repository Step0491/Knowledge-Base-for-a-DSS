% =========================================================================
% MAIN ENTRY POINT: main.pl
% Simple user queries, demonstration, and unit tests in Pure Prolog.
% =========================================================================

:- consult('dss_rules.pl').
:- initialization(show_overview).

% show_users
% Prints all smartwatch user profiles in the knowledge base.
show_users :-
    format('~n--- USERS IN KNOWLEDGE BASE ---~n'),
    forall(user(Id, Name, Act, HR, Stress, Goal, Genres),
           format('  ~w : ~w | act=~w | HR=~0f | stress=~0f | goal=~w | genres=~w~n',
                  [Id, Name, Act, HR, Stress, Goal, Genres])).

% show_tracks
% Prints the first 5 tracks in the knowledge base as a quick sample.
show_tracks :-
    findall(track(Id, Title, Artist, Genre, BPM, Val, Eng, Inst),
            track(Id, Title, Artist, Genre, BPM, Val, Eng, Inst),
            Tracks),
    length(Tracks, Total),
    format('~n--- SAMPLE TRACKS (first 5 of ~w) ---~n', [Total]),
    print_track_sample(Tracks, 1, 5).

print_track_sample([], _, _).
print_track_sample(_, N, Limit) :- N > Limit, !.
print_track_sample([track(Id, Title, _, Genre, BPM, _, Eng, Inst)|Rest], N, Limit) :-
    format('  ~w. ~w ("~w") [~w] | ~0f BPM | E:~2f | Inst:~2f~n',
           [N, Id, Title, Genre, BPM, Eng, Inst]),
    N1 is N + 1,
    print_track_sample(Rest, N1, Limit).

% show_overview
% Automatically prints dataset summary and available commands on load.
show_overview :-
    show_users,
    show_tracks,
    help.

% top_tracks(+UserId)
% Prints the top 5 compatible tracks ranked for UserId.
top_tracks(UserId) :-
    user(UserId, Name, _, _, _, _, _),
    format('~n--- TOP 5 TRACKS FOR ~w (~w) ---~n', [Name, UserId]),
    ( ranked_tracks(UserId, Ranked)
    -> print_top_n(Ranked, 1, 5)
    ;  format('  [!] No compatible tracks found.~n')
    ).

print_top_n([], _, _).
print_top_n(_, N, Limit) :- N > Limit, !.
print_top_n([Score-TId|Rest], N, Limit) :-
    track(TId, Title, Artist, Genre, BPM, _, Eng, Inst),
    format('  ~w. ~w ("~w" - ~w) [~w] | Score: ~1f | ~0f BPM | E:~2f | Inst:~2f~n',
           [N, TId, Title, Artist, Genre, Score, BPM, Eng, Inst]),
    N1 is N + 1,
    print_top_n(Rest, N1, Limit).

% recommend(+UserId)
% Finds and prints the best track for UserId, its reason, and top 5 matches.
recommend(UserId) :-
    user(UserId, Name, Activity, HR, Stress, Goal, _),
    format('~n========================================================================~n'),
    format(' MUSIC DECISION SUPPORT SYSTEM~n'),
    format('========================================================================~n'),
    format(' User: ~w (~w)~n', [Name, UserId]),
    format(' Activity: ~w | Heart Rate: ~0f BPM | Stress: ~0f/100 | Goal: ~w~n', [Activity, HR, Stress, Goal]),
    ( ranked_tracks(UserId, [Score-TrackId|Rest])
    -> track(TrackId, Title, Artist, Genre, BPM, Valence, Energy, Inst),
       format(' -> Recommended: "~w" by ~w [~w]~n', [Title, Artist, Genre]),
       format(' -> Score: ~1f / 100.0 | BPM: ~0f | Energy: ~2f | Valence: ~2f | Instrumental: ~2f~n',
              [Score, BPM, Energy, Valence, Inst]),
       explain_reason(UserId, BPM, Inst),
       format('~n Top 5 Compatible Tracks for ~w:~n', [Name]),
       print_top_n([Score-TrackId|Rest], 1, 5)
    ;  format(' [!] No compatible track found.~n')
    ),
    format('========================================================================~n~n').

explain_reason(UserId, BPM, Inst) :-
    high_stress(UserId),
    !,
    format(' -> Reason: High stress detected; selected slow (~0f BPM) instrumental (~2f) track.~n', [BPM, Inst]).
explain_reason(UserId, BPM, _) :-
    intense_workout(UserId),
    !,
    format(' -> Reason: Intense workout detected; selected fast (~0f BPM) energetic track.~n', [BPM]).
explain_reason(UserId, _, Inst) :-
    studying(UserId),
    !,
    format(' -> Reason: Study session detected; selected lyric-free (~2f) steady track.~n', [Inst]).
explain_reason(UserId, BPM, _) :-
    before_sleep(UserId),
    !,
    format(' -> Reason: Pre-sleep routine detected; selected very slow (~0f BPM) gentle track.~n', [BPM]).
explain_reason(_, BPM, _) :-
    format(' -> Reason: Balanced state; selected moderate (~0f BPM) positive track.~n', [BPM]).

% recommend_playlist(+UserId)
% Prints a 3-step gradual calm playlist (entry -> bridge -> target).
recommend_playlist(UserId) :-
    user(UserId, Name, _, HR, Stress, _, _),
    format('~n--- 3-STEP GRADUAL CALM PLAYLIST FOR ~w (HR: ~0f BPM, Stress: ~0f/100) ---~n',
           [Name, HR, Stress]),
    ( calm_playlist(UserId, [T1, T2, T3])
    -> track(T1, Title1, _, _, BPM1, _, Eng1, _),
       track(T2, Title2, _, _, BPM2, _, Eng2, _),
       track(T3, Title3, _, _, BPM3, _, Eng3, _),
       format('  1. [Entry]  ~w (~0f BPM, Energy: ~2f)~n', [Title1, BPM1, Eng1]),
       format('  2. [Bridge] ~w (~0f BPM, Energy: ~2f)~n', [Title2, BPM2, Eng2]),
       format('  3. [Target] ~w (~0f BPM, Energy: ~2f)~n', [Title3, BPM3, Eng3]),
       format('  Tempo curve: ~0f -> ~0f -> ~0f BPM~n~n', [BPM1, BPM2, BPM3])
    ;  format('  [!] Could not build a 3-step playlist for this profile.~n~n')
    ).

% check_custom(+HR, +Stress, +Activity, +Goal, +Genres)
% Allows testing custom smartwatch values in one line from the Prolog prompt.
check_custom(HR, Stress, Activity, Goal, Genres) :-
    retractall(user(custom_user, _, _, _, _, _, _)),
    HRF is float(HR),
    StressF is float(Stress),
    assertz(user(custom_user, 'Custom User', Activity, HRF, StressF, Goal, Genres)),
    recommend(custom_user).

% demo
% Runs three representative cases and a 3-step gradual playlist.
demo :-
    recommend(user_sarah),
    recommend_playlist(user_sarah),
    recommend(user_alex),
    recommend(user_marco).

% run_tests
% Pure Prolog test suite covering positive cases, negative barriers, and scoring.
run_tests :-
    format('~n[*] Running Pure Prolog Test Suite...~n'),

    % 1. Sarah (high stress) -> slow, low-energy, instrumental
    best_track(user_sarah, T1, _),
    track(T1, _, _, _, BPM1, _, Eng1, Inst1),
    BPM1 =< 75.0, Eng1 =< 0.35, Inst1 >= 0.70,
    format('  [+] Test 1 (Stress Relief - Sarah): PASSED (~w)~n', [T1]),

    % 2. Alex (running) -> fast, high-energy
    best_track(user_alex, T2, _),
    track(T2, _, _, _, BPM2, _, Eng2, _),
    BPM2 >= 120.0, Eng2 >= 0.70,
    format('  [+] Test 2 (Workout Boost - Alex): PASSED (~w)~n', [T2]),

    % 3. Marco (studying) -> steady tempo, lyric-free
    best_track(user_marco, T3, _),
    track(T3, _, _, _, BPM3, _, Eng3, Inst3),
    Inst3 >= 0.70, BPM3 >= 70.0, BPM3 =< 95.0, Eng3 =< 0.55,
    format('  [+] Test 3 (Study Focus - Marco): PASSED (~w)~n', [T3]),

    % 4. David (pre-sleep) -> very slow, very low energy
    best_track(user_david, T4, _),
    track(T4, _, _, _, BPM4, _, Eng4, Inst4),
    BPM4 =< 64.0, Eng4 =< 0.20, Inst4 >= 0.85,
    format('  [+] Test 4 (Pre-Sleep - David): PASSED (~w)~n', [T4]),

    % 5. Elena (recovery) -> balanced moderate track
    best_track(user_elena, T5, _),
    track(T5, _, _, _, BPM5, Val5, Eng5, _),
    BPM5 >= 70.0, BPM5 =< 115.0, Eng5 =< 0.65, Val5 >= 0.40,
    format('  [+] Test 5 (Recovery - Elena): PASSED (~w)~n', [T5]),

    % 6. Clara (commute) -> positive balanced track
    best_track(user_clara, T6, _),
    track(T6, _, _, _, BPM6, Val6, Eng6, _),
    BPM6 >= 70.0, BPM6 =< 115.0, Eng6 =< 0.65, Val6 >= 0.40,
    format('  [+] Test 6 (Commute - Clara): PASSED (~w)~n', [T6]),

    % 7. 3-step playlist monotonic tempo decrease
    calm_playlist(user_sarah, [P1, P2, P3]),
    track(P1, _, _, _, PB1, _, _, _),
    track(P2, _, _, _, PB2, _, _, _),
    track(P3, _, _, _, PB3, _, _, _),
    PB1 >= PB2, PB2 >= PB3,
    format('  [+] Test 7 (Gradual Calm Playlist): PASSED (~0f -> ~0f -> ~0f BPM)~n', [PB1, PB2, PB3]),

    % 8. Safety negative test (rock track blocked for stressed Sarah)
    \+ safe(adrenaline_rush_rock, user_sarah),
    format('  [+] Test 8 (Safety Barrier - Sarah + Rock Blocked): PASSED~n'),

    % 9. Study negative test (vocal pop track blocked for Marco)
    \+ study(euphoric_run_anthem, user_marco),
    format('  [+] Test 9 (Study Barrier - Marco + Vocal Pop Blocked): PASSED~n'),

    % 10. Genre preference increases score
    track_score(clair_de_lune, user_sarah, SWithPref),
    retractall(user(tmp_nopref, _, _, _, _, _, _)),
    assertz(user(tmp_nopref, 'NoPref', high_stress_work, 114.0, 84.0, stress_relief, [])),
    track_score(clair_de_lune, tmp_nopref, SNoPref),
    retractall(user(tmp_nopref, _, _, _, _, _, _)),
    SWithPref > SNoPref,
    format('  [+] Test 10 (Genre Preference Bonus): PASSED (~1f > ~1f)~n', [SWithPref, SNoPref]),

    format('[SUCCESS] All 10 Pure Prolog tests passed!~n~n').

help :-
    format('~nAvailable Prolog Commands:~n'),
    format('  ?- show_users.                     - List all users and their parameters.~n'),
    format('  ?- show_tracks.                    - List first 5 tracks in catalog.~n'),
    format('  ?- show_overview.                  - Print users, sample tracks, and help.~n'),
    format('  ?- recommend(user_sarah).          - Recommend best track + top 5 for user.~n'),
    format('  ?- top_tracks(user_sarah).         - List top 5 compatible tracks for user.~n'),
    format('  ?- recommend_playlist(user_sarah). - Build 3-step gradual calm playlist.~n'),
    format('  ?- check_custom(115, 80, high_stress_work, stress_relief, [ambient]).~n'),
    format('  ?- demo.                           - Run sample recommendations.~n'),
    format('  ?- run_tests.                      - Run all 10 unit tests.~n~n').
