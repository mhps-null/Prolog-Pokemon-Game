% ============================
%        FILE party.pl
% ============================

:- dynamic(party_slot/2).
:- dynamic(current_exp/2).

party_slot(1, kosong).
party_slot(2, kosong).
party_slot(3, kosong).
party_slot(4, kosong).

% Inisialisasi party: 4 slot
init_party :-
    retractall(party_slot(_, _)),
    init_party(1).

init_party(5) :- !.
init_party(N) :-
    assertz(party_slot(N, kosong)),
    N1 is N + 1,
    init_party(N1).

% Swap atau pindah Pokemon antara party <-> tas
set_party(IdxParty, IdxBag) :-
    between(1,4,IdxParty),
    between(1,40,IdxBag),
    party_slot(IdxParty, PItem),
    slot(IdxBag, BItem),
    (   % CASE 1: Party slot terisi, Tas slot terisi -> tukar
        PItem = pokeball_filled(SpP, LpP, HPpP),
        BItem = pokeball_filled(SpB, LbB, HPbB)
    ->  retract(party_slot(IdxParty, PItem)),
        retract(slot(IdxBag, BItem)),
        assertz(party_slot(IdxParty, pokeball_filled(SpB, LbB, HPbB))),
        assertz(slot(IdxBag, pokeball_filled(SpP, LpP, HPpP))),
        write('Menukar Pokemon '), write(SpP),
        write(' di party dengan '), write(SpB), write(' di tas.'), nl
    ;   % CASE 2: Party slot kosong, Tas slot terisi -> pindah
        PItem = kosong,
        BItem = pokeball_filled(SpB, LbB, HPbB)
    ->  retract(party_slot(IdxParty, kosong)),
        retract(slot(IdxBag, pokeball_filled(SpB, LbB, HPbB))),
        assertz(party_slot(IdxParty, pokeball_filled(SpB, LbB, HPbB))),
        assertz(slot(IdxBag, kosong)),
        write('Memindahkan Pokemon '), write(SpB),
        write(' dari tas ke party slot '), write(IdxParty), write('.'), nl
    ;   write('Gagal swap. Pastikan party slot & tas slot valid dan berisi Pokemon.'), nl
    ).

show_party :-
    write('===================[ Party ]==================='), nl,
    see_party(1),
    write('==============================================='), nl.
see_party(5) :- !.
see_party(N) :-
    party_slot(N, Item),
    format('|  ~w  |  ', [N]),
    show_pokemon(Item),
    N1 is N + 1,
    see_party(N1), !.

show_pokemon(pokeball_filled(Pokemon, Level, HP)) :-
    format('Pokeball: ~w (Lv ~w, HP ~w)~n', [Pokemon, Level, HP]).
show_pokemon(kosong) :-
    write('[Kosong]'), nl,!.

handle_opsi2 :-
    show_party,
    show_bag,
    write('Tolong masukkan indeks party dan indeks bag'), nl,
    write('Masukan indeks party : '),
    read(IdxParty), nl,
    write('Masukan indeks bag : '),
    read(IdxBag),
    (IdxParty >= 1, IdxParty =< 4 ->
        (IdxBag >= 1, IdxBag =< 40 ->
            set_party(IdxParty, IdxBag) ;
            writeln('Index Bag tidak dalam rentang 1-40.')
        )
    ;
        writeln('Index Party tidak dalam rentang 1-4.')
    ).


party :-
    write('Berikut adalah opsi untuk party'), nl,
    write('1. Show Party'), nl,
    write('2. Set Party'), nl,
    write('Pilih opsi 1-2 : '),
    read(Opsi),
    (Opsi =:= 1 -> 
        show_party, fail
    ; Opsi =:= 2 ->
        handle_opsi2
    ;
        writeln('Opsi tidak dikenal')
    ), menu.

% Heal semua Pokemon di party sebanyak Percent%
/*
heal_party(Percent) :-
    heal_party(1, Percent).

heal_party(5, _) :- !.
heal_party(N, Percent) :-
    party_slot(N, pokeball_filled(Pokemon, Level, HP, MaxHP)),
    HealAmount is (MaxHP * Percent) harus ada garismiring 2 100,
    NewHP is min(MaxHP, HP + HealAmount),
    retract(party_slot(N, pokeball_filled(Pokemon, Level, HP, MaxHP))),
    assertz(party_slot(N, pokeball_filled(Pokemon, Level, NewHP, MaxHP))),
    N1 is N + 1,
    heal_party(N1, Percent).
heal_party(N, Percent) :-
    N1 is N + 1,
    heal_party(N1, Percent).

% Heal penuh semua Pokemon di party (dipakai di PokéCenter)
heal_party_full :-
    heal_party_full(1).

heal_party_full(5) :- !.
heal_party_full(N) :-
    party_slot(N, pokeball_filled(Pokemon, Level, _)),
    retract(party_slot(N, pokeball_filled(Pokemon, Level, _,))),
    assertz(party_slot(N, pokeball_filled(Pokemon, Level, MaxHP))),
    N1 is N + 1,
    heal_party_full(N1).
heal_party_full(N) :-
    N1 is N + 1,
    heal_party_full(N1).
*/

% Pilih Pokemon berikutnya jika yang aktif mati
select_next_player :-
    findall((I, PK), (party_slot(I, pokeball_filled(PK, L, HP)), HP > 0), ListAlive),
    (   ListAlive = []
    ->  battle_lost
    ;   ListAlive = [(I, pokeball_filled(PK, L, HP))|_]
    ->  retractall(active_player(_)),
        assertz(active_player(pokeball_filled(PK, L, HP, _))),
        write('Memilih Pokemon '), write(PK),
        write(' (slot '), write(I), write(') sebagai pengganti.'), nl
    ).
% Mengatur EXP, leveling, dan evolusi
gain_exp_and_level_up(Pokemon, Level, MyHP, MaxHP,MyATK,MyDEF,ExpGain) :-
    (   retract(current_exp(Pokemon, ExpNow)) -> true ; ExpNow = 0 ),
    NewExp is ExpNow + ExpGain,
    pokemon(Pokemon, Rarity, _, _, _, _, _, _, EvolInfo),
    base_exp_rarity(Rarity, BaseReq),
    RequiredExp is BaseReq * Level,
    (   NewExp >= RequiredExp
    ->  
        NewLevel is Level + 1,
        NewHP is MyHP + 2,
        NewMaxHP is MaxHP + 2,
        NewATK is MyATK + 1,
        NewDEF is MyDEF + 1,
        party_slot(Partyidx, pokeball_filled(MySpecies, Level, MyHP)),
        retract(active_player(MySpecies, Level, MyHP, MyMaxHP,MyATK,MyDEF)),
        assertz(active_player(MySpecies, NewLevel,NewHP, NewMaxHP,NewATK,NewDEF)),
        retract(party_slot(Partyidx, pokeball_filled(MySpecies, Level, MyHP))),
        assertz(party_slot(Partyidx, pokeball_filled(MySpecies, NewLevel, NewHP))),
        write('Pokemon '), write(Pokemon), write(' naik ke level '), write(NewLevel), write('!'), nl,
        write('Stats baru: HP='), write(NewMaxHP),
        write(', ATK='), write(NewATK), write(', DEF='), write(NewDEF), nl,
        show_map,
        (   EvolInfo = evolves_to(NewSpecies, EvoLvl), NewLevel >= EvoLvl
        ->  evolve_pokemon_in_party_or_active(Pokemon, NewSpecies, NewLevel)
        ;   true
        ),
        RemainingExp is NewExp - RequiredExp,
        assertz(current_exp(Pokemon, RemainingExp))
    ;   assertz(current_exp(Pokemon, NewExp)),
        write('Pokemon '), write(Pokemon), write(' menerima '), write(ExpGain), write(' EXP.'), nl
    ).

% Proses evolusi (baik di party maupun yang aktif)
evolve_pokemon_in_party_or_active(OldSp, NewSp, NewLvl) :-
    (   active_player(pokeball_filled(OldSp, _, HP))
    ->  pokemon(NewSp, _, _, BaseHP, _, _, _, _, _),
        NewMaxHP is BaseHP + (NewLvl - 1) * 2,
        retract(active_player(_)),
        assertz(active_player(pokeball_filled(NewSp, NewLvl, NewMaxHP))),
        write('Pokemon '), write(OldSp), write(' berevolusi menjadi '), write(NewSp), write('!'), nl
    ;   findall(I, party_slot(I, pokeball_filled(OldSp, _, _)), [Idx|_]),
        party_slot(Idx, pokeball_filled(OldSp, Lp, HP)),
        retract(party_slot(Idx, pokeball_filled(OldSp, Lp, HP))),
        pokemon(NewSp, _, _, BaseHP2, _, _, _, _, _),
        NewMaxHP2 is BaseHP2 + (NewLvl - 1) * 2,
        assertz(party_slot(Idx, pokeball_filled(NewSp, NewLvl, NewMaxHP2))),
        write('Pokemon '), write(OldSp), write(' di party slot '), write(Idx),
        write(' berevolusi menjadi '), write(NewSp), write('!'), nl
    ).