    :- dynamic(cell/3).
    :- dynamic(move_count/1).
    :- dynamic(pokemon_pos/4). % pokemon_pos(X,Y,Nama_Pokemon,Level)

    % Base map 8x8
    init_map:-
        set_random_seed,
        retractall(cell(_,_,_)),
        init_player,
        init_grass,
        init_pokemon_C,
        init_pokemon_else,
        show_map.
        
    % # untuk rumput.
    init_grass :-
        place_objects('###', 32).

    % P untuk pemain.
    init_player:-
        place_objects(' P ', 1).

    init_pokemon_C :-
        findall((X, Y), (
            between(1, 8, X),
            between(1, 8, Y),
            \+ cell(X, Y, _)
        ), EmptyCells),
        place_pokemon_common(10, EmptyCells).

    init_pokemon_else :-
        findall((X, Y), (
            between(1, 8, X),
            between(1, 8, Y),
            cell(X, Y, '###')
        ), EmptyCells),
        place_pokemon_else(5, EmptyCells, rare),
        place_pokemon_else(3, EmptyCells, epic),
        place_pokemon_else(1, EmptyCells, legendary).

    place_pokemon_common(0, _) :- !.
    place_pokemon_common(_, []) :- !.
    place_pokemon_common(N, Cells) :-
        generate_wild_pokemon(Species, common, Level),
        length(Cells, Len),
        random(0, Len, Index),
        ambilIndeks(Index, Cells, (X, Y)),
        assertz(cell(X, Y, ' C ')),
        assertz(pokemon_pos(X, Y, Species,Level)),
        delete(Cells, (X, Y), Remaining),
        N1 is N - 1,
        format('~w ~d ~w~n', [Species, Level, common]),
        place_pokemon_common(N1, Remaining).

    place_pokemon_else(0, _,_) :- !.
    place_pokemon_else(_, [],_) :- !.
    place_pokemon_else(N, Cells,Rarity) :-
        generate_wild_pokemon(Species, Rarity, Level),
        length(Cells, Len),
        random(0, Len, Index),
        ambilIndeks(Index, Cells, (X, Y)),
        assertz(pokemon_pos(X, Y, Species,Level)),
        delete(Cells, (X, Y), Remaining),
        N1 is N - 1,
        format('~w ~d ~w~n', [Species, Level, Rarity]),
        place_pokemon_else(N1, Remaining, Rarity).

    place_objects(_, 0) :- !.
    place_objects(Symbol, N) :-
        findall((X, Y), (
            between(1, 8, X),
            between(1, 8, Y),
            \+ cell(X, Y, _)
        ), EmptyCells),
        length(EmptyCells, Len),
        Len >= N,  % cek cukup slot kosong
        place_from_list(Symbol, N, EmptyCells).

    place_from_list(_, 0, _) :- !.
    place_from_list(_, _, []) :- !.
    place_from_list(Symbol, N, Cells) :-
        length(Cells, Len),
        random(0, Len, Index),
        ambilIndeks(Index, Cells, (X, Y)),
        assertz(cell(X, Y, Symbol)),
        delete(Cells, (X, Y), Remaining),
        N1 is N - 1,
        place_from_list(Symbol, N1, Remaining).

    % Ambil elemen ke-N dari list, indeks mulai dari 0
    ambilIndeks(0, [X|_], X).
    ambilIndeks(N, [_|T], X):-
        N > 0,
        N1 is N - 1,
        ambilIndeks(N1, T, X).

    % Generate Pokémon liar acak dari semua spesies yang ada
    generate_wild_pokemon(Species, Rarity, Level) :-
        findall(S,
        (pokemon(S, Rarity, _, _, _, _, _, _, _),
         \+ member(S, [charmeleon, wartortle])),
        All),
        length(All, Len),
        Len > 0,
        random(0, Len, Index),
        ambilIndeks(Index, All, Species),
        random(3, 15, Level).

    % Print Map
    print_horizontal_line:-
        write('+'), forall(between(1,8,_),write('-------+')),nl.

    show_map:-
        move_count(N),
        format('Move left: ~d~n',[N]),
        
        print_horizontal_line,
        forall(between(1,8,Y),
            (
                write('|'),
                forall(between(1,8,X),
                    (
                        (cell(X,Y,Symbol)-> true ; Symbol='   '),
                        format('  ~w  |',[Symbol])
                    )
                ),
                nl,
                print_horizontal_line
            )
        ).

    % Randomizer Seed
    set_random_seed:-
        statistics(runtime,[T|_]),
        set_seed(T).

    % Move Player
    move :-
        repeat,
        write('Up           (w)'), nl,
        write('Left         (a)'), nl,
        write('Down         (s)'), nl,
        write('Right        (d)'), nl,
        write('Back to Menu (back)'), nl,
        write('Input Move: '),
        read(Opsi),
        (atom(Opsi) -> true ; write('Input harus atom, contoh: w.'), nl, fail),
        (cell(XP, YP, Symbol), (Symbol == ' P '; Symbol == '#P#';Symbol == 'P C')),
        (
            Opsi == 'w' -> Y1 is YP - 1, X1 is XP;
            Opsi == 's' -> Y1 is YP + 1, X1 is XP;
            Opsi == 'd' -> X1 is XP + 1, Y1 is YP;
            Opsi == 'a' -> X1 is XP - 1, Y1 is YP;
            Opsi == 'back' -> !,fail,menu;
            write('Input tidak valid, ulangi'), nl, fail
        ),
        (
            (X1 > 8 ; Y1 > 8 ; X1 < 1 ; Y1 < 1) ->
                (nl, write('Tidak bisa bergerak ke luar map'), nl, fail)
            ;
            (
                (cell(XP, YP, OldSymbol), (OldSymbol == ' P '; OldSymbol == '#P#' ; OldSymbol == 'P C')),
                retract(cell(XP, YP, OldSymbol)),
                (OldSymbol == '#P#' -> assertz(cell(XP, YP, '###')) ; true),
                (cell(X1, Y1, NewSymbol) ->
                    (
                        NewSymbol == '###' ->
                            (retract(cell(X1, Y1, NewSymbol)),
                            assertz(cell(X1, Y1, '#P#')))
                        ;
                        NewSymbol == ' C ' ->
                            (retract(cell(X1, Y1, NewSymbol)),
                            assertz(cell(X1, Y1, 'P C')))
                        ;
                            assertz(cell(X1, Y1, ' P '))
                    )
                ;
                    assertz(cell(X1, Y1, ' P '))
                )
            ),
            move_count(N), N1 is N - 1,
            retract(move_count(N)),
            assertz(move_count(N1)),
            (
            N1 =< 0 ->
                nl, write('Langkah habis! Memasuki fase End Game...'), nl,
                end_game, !
            ;
                true
            )
        ),
        show_map,
        (pokemon_pos(X1,Y1,Species,Level)->
        interact(X1,Y1,Species,Level) ; true),
        fail.

/* ============================
        INTERACT SYSTEM
   ============================ */

player_position(X, Y) :-
    cell(X, Y, Symbol),
    (Symbol == ' P ' ; Symbol == '#P#' ; Symbol == 'P C').

interact(X,Y,Species,Level) :-
    pokemon(Species, Rarity, _, _, _, _, _, _, _),
    write('=== KAMU BERTEMU POKEMON! ==='), nl,
    format('Kamu bertemu pokemon ~w dengan level ~d dan rarity ~w~n', [Species, Level,Rarity]),
    write('1. Bertarung'), nl,
    write('2. Tangkap'), nl,
    write('3. Kabur'), nl, write('Pilihan kamu : '),
    read(Opsi), nl, 
    handle_interaction(Opsi,X,Y, Species, Rarity, Level), !.

% interact(X,Y,Species,Level) :-
%     write('Tidak ada Pokemon di sekitarmu!'), nl.

handle_interaction(1,X,Y, Species, Rarity,Level) :-
    write('============= BERTARUNG DENGAN POKEMON! ============='), nl,
    write('Persiapkan dirimu!'), nl,
    write('Pertarungan yang epik baru saja dimulai!'), nl,
    battle_mode(Species,Level),
    retract(pokemon_pos(X,Y,Species,_)).

handle_interaction(2,X,Y, Species, Rarity, Level) :-
    count_pokeball_kosong(K),
    (K =< 0 ->
        write('Kamu tidak punya pokeball kosong! Tidak bisa menangkap!'), nl,
        handle_interaction(1,X,Y, Species, Rarity, Level)
    ;
        rarity_value(Rarity, RarityScore),
        random(0, 36, R),
        CatchRate is RarityScore + R,
        write('Hasil catch rate: '), write(CatchRate), nl,
        (CatchRate > 50 ->
            write('Kamu berhasil menangkap pokemon!'), nl,
            pokemon(Species, _, _, HP, _, _, _, _, _),
            add_item(pokeball_filled(Species, Level, HP)),
            (cell(X, Y, OldSymbol) ->
                    (
                        OldSymbol == '#P#' ->
                            (retract(cell(X, Y, _)),
                            assertz(cell(X, Y, '#P#')))
                        ;
                        OldSymbol == 'P C' ->
                            (retract(cell(X, Y, _)),
                            assertz(cell(X, Y, ' P ')))
                        ;
                            assertz(cell(X, Y, ' P '))
                    )
                ;
                    assertz(cell(X, Y, ' P '))
                ),
            show_map,
            retract(pokemon_pos(X,Y,Species,_))
        ;
            write('Kamu gagal menangkap pokemon!'), nl,
            handle_interaction(1,X,Y, Species, Rarity, Level)
        )
    ).

handle_interaction(3,X,Y, Species, _, _) :-
    write('Kamu memilih kabur!'), nl,
    write('Skill issue.'), nl,
    assertz(cell(X, Y, ' C ')).

handle_interaction(_,_,_,_, _, _) :-
    write('Input tidak valid. Masukkan angka 1, 2, atau 3!'), nl,
    interact(X,Y,Species,Level).