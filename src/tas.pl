
% Fakta dasar
:- dynamic(slot/2).
:- dynamic(item/3).

% Fakta item
item(pokeball, pokeball, kosong).
item(potion, tools, heal20).
item(super_potion, tools, heal50).
item(hyper_potion, tools, heal100).

/* INISIALISASI TAS */
init_slot :-
    retractall(slot(_, _)),
    init_slot(1).

init_slot(41) :- !.
init_slot(N) :-
    assertz(slot(N, kosong)),
    N1 is N + 1,
    init_slot(N1).

init_bag :-
    init_slot,
    isi_pokeball_awal(1).

isi_pokeball_awal(21) :- !.
isi_pokeball_awal(N) :-
    retract(slot(N, _)),
    assertz(slot(N, pokeball)),
    N1 is N + 1,
    isi_pokeball_awal(N1).

/* Menampilkan Tas */
show_bag :-
    write('===================[ TAS ]==================='), nl,
    write('| Slot |           Isi Slot                 |'), nl,
    write('--------------------------------------------'), nl,
    show_slot(1),
    write('============================================'), nl.

show_slot(41) :- !.
show_slot(N) :-
    slot(N, Item),
    (N > 9 ->
    format('|  ~w  |  ', [N])
;
    format('|  0~w  |  ', [N])
    ),
    describe_item(Item),
    N1 is N + 1,
    show_slot(N1), !.
    
describe_item(pokeball) :-
    write('Pokeball : kosong'), nl,!.
describe_item(pokeball_filled(Pokemon, Level, HP)) :-
    format('Pokeball: ~w (Lv ~w, HP ~w)~n', [Pokemon, Level, HP]), !.
describe_item(kosong) :-
    write('[Kosong]'), nl,!.
describe_item(Item) :-
    format('~w~n', [Item]), !.

/* Menambah Item */
add_item(pokeball_filled(Pokemon, Level)) :-
    pokemon(Pokemon, _, _, MaxHP, _, _, _, _, _),
    add_item(pokeball_filled(Pokemon, Level, MaxHP)).
add_item(pokeball_filled(Pokemon, Level, HP)) :-
    find_empty_pokeball(N),
    retract(slot(N, pokeball)),
    assertz(slot(N, pokeball_filled(Pokemon, Level, HP))),
    format('Pokemon ~w level ~w ditambahkan ke slot ~w.~n', [Pokemon, Level, N]), !.
add_item(Item) :-
    find_empty_slot(N),
    retract(slot(N, kosong)),
    assertz(slot(N, Item)),
    format('Item ~w berhasil dimasukkan ke slot ~w.~n', [Item, N]), !.
add_item(_) :-
    write('Tas penuh! Tidak bisa menambahkan item lagi.'), nl.

find_empty_slot(N) :-
    between(1, 40, N),
    slot(N, kosong), !.
find_empty_pokeball(N) :-
    between(1, 40, N),
    slot(N, pokeball), !.

/* Menggunakan ITEM */

use_item(SlotNumber) :-
    slot(SlotNumber, Item),
    Item \= kosong,
    process_item(SlotNumber, Item),
    !.

use_item(_) :-
    write('Slot kosong atau item tidak bisa digunakan!'), nl.

process_item(_, pokeball) :-
    write('Gunakan pokeball saat menangkap Pokemon, bukan dari tas!'), nl.

process_item(_, pokeball_filled(_, _, _)) :-
    write('Gunakan command switch untuk menukar Pokemon dari pokeball.'), nl.
/*
process_item(Slot, potion) :-
    heal_pokemon(20),
    retract(slot(Slot, potion)),
    assertz(slot(Slot, kosong)),
    write('Menggunakan Potion.'), nl.

process_item(Slot, super_potion) :-
    heal_pokemon(50),
    retract(slot(Slot, super_potion)),
    assertz(slot(Slot, kosong)),
    write('Menggunakan Super Potion.'), nl.

process_item(Slot, hyper_potion) :-
    heal_pokemon(100),
    retract(slot(Slot, hyper_potion)),
    assertz(slot(Slot, kosong)),
    write('Menggunakan Hyper Potion.'), nl.
*/
process_item(_, _) :-
    write('Item tidak dapat digunakan.'), nl.

/* MENUKAR SLOT */
swap_slot(S1, S2) :-
    between(1, 40, S1),
    between(1, 40, S2),
    S1 \= S2,
    slot(S1, Item1),
    slot(S2, Item2),
    retract(slot(S1, Item1)),
    retract(slot(S2, Item2)),
    assertz(slot(S1, Item2)),
    assertz(slot(S2, Item1)),
    format('Slot ~w dan ~w berhasil ditukar.~n', [S1, S2]), !.
    
swap_slot(_, _) :-
    write('Gagal menukar. Pastikan kedua slot valid dan berbeda.'), nl.

/* Jumlah pokeball kosong */

count_pokeball_kosong(Count) :-
    findall(N, (between(1,40,N), slot(N, pokeball)), List),
    length(List, Count).

% Menghapus 1 pokeball kosong setelah dipakai menangkap (ga dipakai)
use_pokeball_kosong :-
    retract(slot(_, pokeball)), !.