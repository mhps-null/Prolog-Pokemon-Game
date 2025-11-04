% ============================
%        FILE BATTLE.PL
% ============================
:- dynamic(enemy_pokemon/6). 
:- dynamic(in_battle/1).
:- dynamic(active_player/6). 
:- dynamic(defending/1).     
:- dynamic(status_effect/4). % status_effect(Target, EffectType, Value, TurnsRemaining)

battle_mode(Species,Level) :-
    pokemon(Species, _, _, MaxHP, ATK, DEF, SkillAwal, Skill10, _),
    MaxHP1 is MaxHP + ((Level-1) * 2),
    ATKnew is ATK + ((Level-1) * 1),
    DEFnew is DEF + ((Level-1) * 1),
    asserta(enemy_pokemon(Species, Level, MaxHP1, MaxHP1,ATKnew,DEFnew)),
    asserta(in_battle(wild)),
    write('Pokemon liar muncul! Bersiap untuk bertarung!'), nl, nl, 
    write('Pokemon musuh: '), write(Species), nl,
    choose_active_player.

% Memilih Pokemon utama dari party
choose_active_player :-
    findall((I, Sp, L, HP), (party_slot(I, pokeball_filled(Sp, L, HP)), HP > 0), AliveList0),
    sort(AliveList0, AliveList),
    (AliveList = [] ->
        write('Semua Pokemon sudah pingsan!'), nl,
        battle_lost
    ;
        write('Pilih Pokemon dari party:'), nl,
        forall(member((I, Sp, L, HP), AliveList),
            format('- Slot ~w: ~w (Level ~w, HP ~w)~n', [I, Sp, L, HP])),
        repeat, nl, 
        write('Masukkan nomor slot: '),
        read(Slot), nl,
        party_slot(Slot, pokeball_filled(Species, Level, HP)),
        HP > 0,
        pokemon(Species, _, _, MyHP, MyATK, MyDEF, _, _, _),
        retractall(active_player(_, _, _, _,_,_)),
        MyHP1 is MyHP + ((Level-1)*2),
        MyATK1 is MyATK + ((Level-1)*1),
        MyDEF1 is MyDEF + ((Level-1)*1),
        asserta(active_player(Species, Level, HP, MyHP1,MyATK1,MyDEF1)),
        retractall(defending(_)),
        asserta(defending(no)),
        format('Kamu memilih ~w (Level ~w, HP ~w)~n', [Species, Level, HP]),
        battle_loop
    ).

% Menampilkan status dan pilihan aksi saat battle
battle_loop :-
    nl,
    (defending(stunned) ->
    write('Pokemonmu terlalu terkejut dan gagal menyerang!'), nl,
    retractall(defending(stunned)),
    enemy_turn
    ; true),
    apply_status_effects(player),
    apply_status_effects(enemy),
    active_player(MySpecies, _, MyHP, MyMaxHP,MyATK,MyDEF),
    enemy_pokemon(EnemySpecies, _, EnemyHP, EnemyMaxHP,EnemyATK,EnemyDEF),
    format('--- HP Kamu: ~w/~w ---~n', [MyHP, MyMaxHP]),
    format('--- HP Musuh: ~w/~w ---~n', [EnemyHP, EnemyMaxHP]),
    write('Pilih aksi:'), nl,
    write('1. Serangan standar (attack)'), nl,
    write('2. Bertahan (defend)'), nl,
    write('3. Gunakan skill'), nl,
    repeat,
    write('Masukkan pilihan (1-3): '), read(Input),
    (
        Input = 1 -> attack, ! ;
        Input = 2 -> defend, ! ;
        Input = 3 ->
            % Sub-menu skill
            write('Pilih skill:'), nl,
            active_player(MySpecies, MyLevel, _, _,_,_),
            pokemon(MySpecies, _, _, _, _, _, Skill1, Skill2, _),
            write('1. '), write(Skill1), nl,
            (MyLevel >= 10 -> (write('2. '), write(Skill2), nl) ; true),
            repeat,
            write('Masukkan nomor skill (1/2): '), read(SkillInput),
            (
                SkillInput = 1 -> skill(1), ! ;
                SkillInput = 2, MyLevel >= 10 -> skill(2), ! ;
                write('Skill tidak valid, coba lagi.'), nl, fail
            )
        ;
        write('Input tidak valid, coba lagi.'), nl, fail
    ).

apply_status_effects(Target) :-
    forall(
        status_effect(Target, Type, Value, Turns),
        (
            apply_effect(Target, Type, Value),
            NewTurns is Turns - 1,
            retract(status_effect(Target, Type, Value, Turns)),
            (NewTurns > 0 -> asserta(status_effect(Target, Type, Value, NewTurns)) ; true)
        )
    ).

apply_effect(Target, burn, Damage) :-
    (Target = player ->
        active_player(S, L, HP, MaxHP, A, D),
        NewHP is max(0, HP + Damage),
        retract(active_player(S, L, HP, MaxHP, A, D)),
        asserta(active_player(S, L, NewHP, MaxHP, A, D)),
        format('~w terkena burn, kehilangan ~w HP!~n', [S, -Damage])
    ; Target = enemy ->
        enemy_pokemon(S, L, HP, MaxHP, A, D),
        NewHP is max(0, HP + Damage),
        retract(enemy_pokemon(S, L, HP, MaxHP, A, D)),
        asserta(enemy_pokemon(S, L, NewHP, MaxHP, A, D)),
        format('~w terkena burn, kehilangan ~w HP!~n', [S, -Damage])
    ).

apply_effect(player, stunned, _) :-
    asserta(defending(stunned)).

% =============================
%      Command Battle
% =============================

attack :-
    in_battle(_),
    active_player(MySpecies, MyLevel, HP, MaxHP,MyATK,MyDEF),
    enemy_pokemon(EnemySpecies, EnemyLevel, EnemyHP, EnemyMaxHP,EnemyATK,EnemyDEF),
    pokemon(MySpecies, _, MyType, _, _, _, _, _, _),
    pokemon(EnemySpecies, EnemyRarity, EnemyType, _, _, _, _, _, _),
    ( efektif_terhadap(SkillType, EnemyType, ModType) -> true ; ModType = 1 ),
    Damage is round(((1 * MyATK)/(EnemyDEF * 0.2)) * ModType),
    NewEnemyHP is EnemyHP-Damage,
    format('~w menyerang ~w!~n', [MySpecies, EnemySpecies]),
    format('Damage: ~w~n', [Damage]),
    format('HP ~w tersisa: ~w~n', [EnemySpecies, NewEnemyHP]),
    retract(enemy_pokemon(EnemySpecies, EnemyLevel, EnemyHP, EnemyMaxHP,EnemyATK,EnemyDEF)),
    asserta(enemy_pokemon(EnemySpecies, EnemyLevel, NewEnemyHP, EnemyMaxHP,EnemyATK,EnemyDEF)),
    ( NewEnemyHP =< 0 ->(
        EnemySpecies = 'mewtwo' -> end_game_win ;
        write('Pokemon musuh kalah! Kamu menang!'), nl,
        add_item(pokeball_filled(EnemySpecies, EnemyLevel, EnemyMaxHP)),
        retractall(enemy_pokemon(_,_,_,_,_,_)),
        retractall(in_battle(_)),
        base_exp_given(EnemyRarity,BaseExpGiven),
        ExpGain is BaseExpGiven + (EnemyLevel * 2),
        gain_exp_and_level_up(MySpecies, MyLevel, HP, MaxHP,MyATK,MyDEF,ExpGain),
        retractall(active_player(_,_,_,_,_,_))
    )
    ; enemy_turn
    ).

defend :-
    in_battle(_),
    active_player(MySpecies, _, _, _,_,_),
    write(MySpecies), write(' dalam posisi bertahan! Defense naik 30% untuk 1 turn.'), nl,
    retractall(defending(_)),
    asserta(defending(yes)),
    enemy_turn.

skill(N) :-
    in_battle(_),
    active_player(MySpecies, MyLevel, HP,MaxHP,MyATK,MyDEF),
    enemy_pokemon(EnemySpecies, EnemyLevel, EnemyHP, EnemyMaxHP,EnemyATK,EnemyDEF),
    pokemon(MySpecies, _, _, _, _, _, SkillAwal,Skill10, _),
    pokemon(EnemySpecies, EnemyRarity, EnemyType, _, _, _, _, _, _),
    (
        N = 1 -> SkillName = SkillAwal ;
        N = 2, MyLevel >= 10 -> SkillName = Skill10 ;
        write('Skill tidak valid atau belum tersedia.'), nl, fail
    ),
    (
        SkillName = 'tackle' -> true
    ;   SkillName = 'scratch' -> true
    ;   SkillName = 'water_gun' -> true
    ;   SkillName = 'gust' -> true
    ;   SkillName = 'quick_attack' -> true % Tambahkan efek turn order kalau ingin
    ;   SkillName = 'rock_throw' -> true
    ;   SkillName = 'ice_shard' -> true % Sama, jika ingin quick move
    ;
        SkillName = 'ember' ->
            asserta(status_effect(enemy, burn, -3, 2))
    ;   SkillName = 'fire_spin' ->
            asserta(status_effect(enemy, burn, -5, 2))
    ;   SkillName = 'bubble' ->
            % Turunkan ATK musuh permanen
            enemy_pokemon(S,E,HP,MaxHP,ATK,DEF),
            NewATK is ATK - 3,
            retract(enemy_pokemon(S,E,HP,MaxHP,ATK,DEF)),
            asserta(enemy_pokemon(S,E,HP,MaxHP,NewATK,DEF))
    ;   SkillName = 'thunder_shock' ->
            % 20% chance gagal serang pada giliran berikut
            ( random(R), R < 0.2 ->
                asserta(status_effect(player, stunned, 0, 1))
            ; true )
    ;   SkillName = 'rest' ->
            HealAmount is round(MaxHP * 0.4),
            NewHP is min(HP + HealAmount, MaxHP),
            retract(active_player(MySpecies, MyLevel, HP, MaxHP, MyATK, MyDEF)),
            asserta(active_player(MySpecies, MyLevel, NewHP, MaxHP, MyATK, MyDEF)),
            write(MySpecies), write(' memulihkan HP sebanyak '), write(HealAmount), write('.'), nl,
            enemy_turn, !
    ),
    skill(SkillName, SkillType,PowerSkill,_,_),
    ( efektif_terhadap(SkillType, EnemyType, ModType) -> true ; ModType = 1 ),
    Damage0 is ((PowerSkill * MyATK)/(EnemyDEF*0.2))*ModType,
    Damage is round(Damage0),
    NewEnemyHP is EnemyHP-Damage,
    format('~w menggunakan skill "~w"!~n', [MySpecies, SkillName]),
    format('~w menghasilkan damage sebesar ~w.~n', [MySpecies, Damage]),
    retract(enemy_pokemon(EnemySpecies, EnemyLevel, EnemyHP, EnemyMaxHP,EnemyATK,EnemyDEF)),
    asserta(enemy_pokemon(EnemySpecies, EnemyLevel, NewEnemyHP, EnemyMaxHP,EnemyATK,EnemyDEF)),
    ( NewEnemyHP =< 0 ->
    (
        EnemySpecies = 'mewtwo' -> end_game_win ;
        write('Pokemon musuh kalah! Kamu menang!'), nl,
        add_item(pokeball_filled(EnemySpecies, EnemyLevel, EnemyMaxHP)),
        retractall(enemy_pokemon(_,_,_,_,_,_)),
        retractall(in_battle(_)),
        base_exp_given(EnemyRarity,BaseExpGiven),
        ExpGain is BaseExpGiven + (EnemyLevel * 2),
        gain_exp_and_level_up(MySpecies, MyLevel, HP, MaxHP,MyATK,MyDEF,ExpGain),
        retractall(active_player(_,_,_,_,_,_))
    )
    ; enemy_turn
    ).

enemy_turn :-
    (defending(stunned) ->
    write('Pokemonmu terlalu terkejut dan gagal menyerang!'), nl,
    retractall(defending(stunned)),
    enemy_turn
    ; true),
    apply_status_effects(player),
    apply_status_effects(enemy),
    enemy_pokemon(EnemySpecies, EnemyLevel, EnemyHP, _,EnemyATK,EnemyDEF),
    active_player(MySpecies, MyLevel, MyHP, MyMaxHP,MyATK,MyDEF),
    pokemon(MySpecies, _, MyType, _, _, _, _, _, _),
    pokemon(EnemySpecies, _, EnemyType, _, _, _, SkillAwal, Skill10, _),
    ( random_between(1, 2, R), (R = 1 -> SkillUsed = SkillAwal ; (EnemyLevel >= 10 -> SkillUsed = Skill10 ; SkillUsed = SkillAwal)) ),
    skill(SkillUsed, SkillType,PowerSkill,_,_),
    ( efektif_terhadap(SkillType, EnemyType, ModType) -> true ; ModType = 1 ),
    Damage0 is ((PowerSkill * EnemyATK)/(MyDEF*0.2))*ModType,
    ( defending(_) ->
        Damage is round(Damage0 * 0.7),
        retractall(defending(_)),
        asserta(defending(no))
    ;   Damage is  round(Damage0)
    ),
    NewMyHP is MyHP-Damage,
    format('Pokemon musuh menggunakan ~w! Kamu menerima ~w damage!~n', [SkillUsed, Damage]),
    (
        NewMyHP =< 0 ->
        format('Pokemonmu ~w kalah!~n', [MySpecies]),
        retract(active_player(_, _, _, _,_,_)),
        update_party_hp(MySpecies, 0),
        choose_active_player
    ;
        retract(active_player(MySpecies, MyLevel, _, MyMaxHP)),
        asserta(active_player(MySpecies, MyLevel, NewMyHP, MyMaxHP)),
        battle_loop
    ).

update_party_hp(Species, NewHP) :-
    party_slot(I, pokeball_filled(Species, Level, _)),
    retract(party_slot(I, pokeball_filled(Species, Level, _))),
    assertz(party_slot(I, pokeball_filled(Species, Level, NewHP))), !.

battle_lost :-
    (EnemySpecies = 'mewtwo' -> end_game_win),
    write('Semua Pokemonmu telah kalah! Kamu kabur dari pertarungan...'), nl,
    retractall(enemy_pokemon(_,_,_,_,_,_)),
    retractall(in_battle(_)),
    retractall(active_player(_,_,_,_,_,_)).
end_game_lost :-
    write('================================================'), nl,
    write('SELAMAT! Kamu telah mengalahkan BOSS!'), nl,
    write('Dunia Pokemon diselamatkan!'), nl,
    write('================================================'), nl,
    exit.
end_game_win :-
    write('================================================'), nl,
    write('Semua Pokemonmu kalah... Dunia dalam bahaya!'), nl,
    write('BOSS AKHIR menang...'), nl,
    write('================================================'), nl,
    exit.

random_between(Low, High, Result) :-
    Range is High - Low + 1,
    random(R),
    IntPart is floor(R * Range),
    Result is Low + IntPart.

end_game :-
    write('=================== END GAME ==================='), nl,
    write('Kamu menghadapi boss monster legendaris: MEWTWO!'), nl,
    write('Level       : 20'), nl,
    write('HP/ATK/DEF  : 250 / 300 / 250'), nl,
    write('Skill 1     : Psychic Blast (25 Power, 20% Confuse)'), nl,
    write('Skill 2     : Mind Shock (20 Power, Area Damage, CD 2 turn)'), nl,
    write('Trait       : Immune to status effects'), nl,
    write('Boss muncul... Bersiaplah untuk bertarung!'), nl,
    asserta(pokemon(mewtwo, legendary, psychic, 250, 300, 250, psychic_blast, mind_shock, none)), 
    retractall(enemy_pokemon(_,_,_,_,_,_)),
    asserta(enemy_pokemon(mewtwo, 20, 250, 250, 300, 250)),
    asserta(in_battle(wild)),
    nl, write('Pokemon musuh: MEWTWO!'), nl,
    choose_active_player.

    %assertz(boss(mewtwo, 250, 300, 250, 0)),  CD awal skill 2 = 0