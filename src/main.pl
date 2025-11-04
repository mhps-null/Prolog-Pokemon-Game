% ============================
%        FILE MAIN.PL
% ============================

:- include('map.pl').
:- include('pokemon.pl').
:- include('tas.pl').
:- include('party.pl').
:- include('battle.pl').

% Fakta Dinamis
:- dynamic(player_name/1).
:- dynamic(game_started/0).

/* ============================
   STARTING THE GAME
   ============================ */

start :-
    game_started,
    write('Permainan sudah dimulai!'), nl, !.

start :-
    asserta(game_started),

    write('============================================================================================================================================'), nl,
    write('                                                      Selamat datang di Dunia Pokemon!                                                      '), nl,
    write('============================================================================================================================================'), nl,

    init_bag,
    init_party,
    write('Pilih 2 pokemon untukmu!'), nl,
    write('Daftar pokemon yang tersedia: '), nl, nl,
    forall(
    (pokemon(Spesies, common,_,_,_,_,_,_,_), Spesies \= charmeleon, Spesies \= wartortle),
    info_pokemon(Spesies)
    ),
    write('Input nama Pokemon 1 yang kamu pilih: '),
    get_first_pokemon(Pokemon1),
    
    pokemon(Pokemon1, _, _, HP1, _, _, _, _, _),
    add_item(pokeball_filled(Pokemon1, 1, HP1)),
    write('Input nama Pokemon 2 yang kamu pilih: '),
    get_first_pokemon(Pokemon2),
    pokemon(Pokemon2, _, _, HP2, _, _, _, _, _),
    add_item(pokeball_filled(Pokemon2, 1, HP2)),

    write('Masukkan nama pemain: '),
    read(Nama),
    asserta(player_name(Nama)),
    nl, write('Halo, '), write(Nama), write('!'), nl,
    write('Petualanganmu dimulai sekarang...'), nl, nl,

    asserta(move_count(20)),
    init_map,
    menu.

menu :-
    repeat,
    write('=========================== COMMANDS ============================'), nl,
    write('1. Move'), nl,
    write('2. Inventory'), nl,
    write('3. Help'), nl,
    write('4. Party'), nl,
    write('5. Exit'), nl,
    write('================================================================='), nl,
    write('Pilih opsi (1-5): '),
    read(Opsi), nl,
    (
        Opsi = 1 -> move ;
        Opsi = 2 -> show_bag, menu, !, fail;
        Opsi = 3 -> help, !, fail ;
        Opsi = 4 -> party, !, fail ;
        Opsi = 5 -> !, true, exit ;
        write('Input tidak valid. Masukkan angka dari 1 sampai 5!'), nl, nl, fail
    ).

help :-
    write('=========== COMMANDS ==========='), nl,
    write('P adalah posisi kamu'), nl,
    write('C adalah posisi pokemon common'), nl,
    write('# adalah posisi rumput. Hati-hati! bisa jadi di dalamnya ada pokemon kuat!'), nl,
    write('move.               : Menampilkan opsi untuk bergerak di map'), nl,
    write('inventory.          : Menampilkan inventory/isi tas yang dimiliki pemain'), nl,
    write('help.               : Menampilkan bantuan'), nl,
    write('party.              : Menampilkan opsi untuk menampilkan pokemon yang ada di party dan menukarkan pokemon di party'), nl,
    write('exit.               : Keluar dari game'), nl,
    write('================================'), nl,nl.

/* ============================
           INFO POKEMON
   ============================ */

info_pokemon(Spesies) :-
    pokemon(Spesies, Rarity, Type, HP, ATK, DEF, SkillAwal, Skill10, Evolusi),
    write('Informasi tentang '), write(Spesies), write(':'), nl,
    write('Rarity       : '), write(Rarity), nl,
    write('Type         : '), write(Type), nl,
    write('HP           : '), write(HP), nl,
    write('ATK          : '), write(ATK), nl,
    write('DEF          : '), write(DEF), nl,
    write('Skill Awal   : '), write(SkillAwal), nl,
    write('Skill Lv10   : '), write(Skill10), nl,
    ( 
        Evolusi \= none -> 
            Evolusi = evolves_to(Evo, Lvl),
            format('Evolusi ke   : ~w (pada level ~w)~n', [Evo, Lvl]),nl
        ;
            write('Tidak memiliki evolusi.'), nl ,nl
    ).

info_pokemon(_) :-
    write('Pokemon tidak ditemukan.'), nl.

get_first_pokemon(Pokemon):-
    repeat,
    read(Input),
    (
        pokemon(Input,common,_,_,_,_,_,_,_),
        Input \= charmeleon,
        Input \= wartortle
        ->
        Pokemon=Input,!
        ;
        write('Nama pokemon tidak valid. Harap masukkan nama pokemon yang tersedia: '),
        fail
    ).

rarity_value(common, 40).
rarity_value(rare, 30).
rarity_value(epic, 25).
rarity_value(legendary, 0).  % Tangkap legendary tidak bisa langsung


/* ============================
               EXIT
   ============================ */

exit :-
    retractall(player_name(_)),
    retractall(game_started),
    retractall(slot(_, _)),
    write('Game diakhiri. Sampai jumpa!'), nl.

d:-
    retractall(game_started),
    retractall(player_name(_)),
    retractall(slot(_, _)),
    asserta(game_started),
    asserta(player_name('Tester')),     % Nama player langsung di-set
    init_bag,
    add_item(pokeball_filled(charmander,1, 35)),
    add_item(pokeball_filled(pidgey,1, 30)), % langsung kasih 2 pokemon
    asserta(move_count(20)),
    init_map,
    set_party(1,1),
    set_party(2,2),
    menu.
db:-
    retractall(game_started),
    retractall(player_name(_)),
    retractall(slot(_, _)),
    asserta(game_started),
    asserta(player_name('Tester')),     % Nama player langsung di-set
    init_bag,
    add_item(pokeball_filled(charmander,1, 35)),
    add_item(pokeball_filled(pidgey,1, 30)), % langsung kasih 2 pokemon
    asserta(party_slot(1, pokeball_filled(charmander,1, 35))),
    asserta(party_slot(2, pokeball_filled(pidgey,1, 30))),
    asserta(move_count(1)),
    init_map,
    menu.

de:-
    retractall(game_started),
    retractall(player_name(_)),
    retractall(slot(_, _)),
    asserta(game_started),
    asserta(player_name('Tester')),     % Nama player langsung di-set
    init_bag,
    add_item(pokeball_filled(charmander,1, 35)),
    add_item(pokeball_filled(pidgey,1, 30)), % langsung kasih 2 pokemon
    asserta(party_slot(1, pokeball_filled(charmander,1, 35))),
    asserta(party_slot(2, pokeball_filled(pidgey,1, 30))),
    asserta(move_count(20)),
    init_map,
    menu.

