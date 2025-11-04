% ============================
%  KUMPULAN FAKTA POKEMON.PL
% ============================
:- dynamic(pokemon/9).
% pokemon(Spesies, Rarity, Type, HP, ATK, DEF, SkillAwal, SkillLvl10, EvolusiKe).
pokemon(charmander, common, fire, 35, 15, 10, scratch, ember, evolves_to(charmeleon, 15)).
pokemon(squirtle, common, water, 40, 12, 15, tackle, water_gun, evolves_to(wartortle, 15)).
pokemon(pidgey, common, flying, 30, 14, 10, tackle, gust,none).
pokemon(charmeleon, common, fire, 55,25, 20, ember, fire_spin,none).
pokemon(wartortle, common, water, 60, 22,25, water_gun, bubble,none).
pokemon(pikachu, rare, electric, 30, 16, 10, thunder_shock, quick_attack,none).
pokemon(geodude, rare, rock, 30, 20, 25, tackle, rock_throw,none).
pokemon(snorlax, epic, normal, 70, 30, 20, tackle, rest,none).
pokemon(articuno, legendary, ice, 60, 28, 35, gust, ice_shard,none).
% pokemon(mewtwo, legendary, psychic, 250, 300, 250, psychic_blast, mind_shock, none).

% skill(Namaskill, Tipe, Power, Efek, Peluang).
skill(tackle, normal, 35,none,none).
skill(scratch, normal, 35,none,none).
skill(ember, fire, 40, burn_3hp_2turn, 10).
skill(water_gun, water, 40,none,none).
skill(gust, flying, 30,none,none).
skill(fire_spin, fire, 35, hp_minus5_2turn, 100).
skill(bubble, water, 30, atk_minus3_perm, 10).
skill(thunder_shock, electric, 40, paralyze, 10).
skill(quick_attack, normal, 30, first_strike, 100).
skill(rock_throw, rock, 50,none,none).
skill(rest, normal,none, heal_40_sleep, 100).
skill(ice_shard, ice, 40, first_strike, 100).
skill(psychic_blast, psychic, 200, confuse_skip_1_turn, 20).
skill(mind_shock, psychic, 300, area_damage_cooldown_2_turn, 100).

% efektif_terhadap(TipeSerangan, TipeTarget, Modifier).
% Super Efektif (1.5x)
efektif_terhadap(fire, ice, 1.5).
efektif_terhadap(water, fire, 1.5).
efektif_terhadap(water, rock, 1.5).
efektif_terhadap(electric, water, 1.5).
efektif_terhadap(electric, flying, 1.5).
efektif_terhadap(rock, fire, 1.5).
efektif_terhadap(rock, flying, 1.5).
efektif_terhadap(rock, ice, 1.5).
efektif_terhadap(ice, flying, 1.5).

% Tidak Efektif (0.5x)
efektif_terhadap(fire, water, 0.5).
efektif_terhadap(fire, rock, 0.5).
efektif_terhadap(fire, fire, 0.5).
efektif_terhadap(water, electric, 0.5).
efektif_terhadap(water, water, 0.5).
efektif_terhadap(electric, electric, 0.5).
efektif_terhadap(electric, rock, 0.5).
efektif_terhadap(flying, electric, 0.5).
efektif_terhadap(flying, rock, 0.5).
efektif_terhadap(flying, ice, 0.5).
efektif_terhadap(rock, water, 0.5).
efektif_terhadap(rock, rock, 0.5).
efektif_terhadap(ice, fire, 0.5).
efektif_terhadap(ice, rock, 0.5).
efektif_terhadap(ice, water, 0.5).
efektif_terhadap(ice, ice, 0.5).
efektif_terhadap(normal, rock, 0.5).

% Netral
efektif_terhadap(fire, fire, 1).
efektif_terhadap(water, water, 1).
efektif_terhadap(electric, electric, 1).
efektif_terhadap(flying, flying, 1).
efektif_terhadap(rock, rock, 1).
efektif_terhadap(ice, ice, 1).
efektif_terhadap(normal, normal, 1).

% base_exp_rarity(Rarity, BaseExp).
base_exp_rarity(common, 20).
base_exp_rarity(rare, 30).
base_exp_rarity(epic, 40).
base_exp_rarity(legendary, 50).
% Tabel base EXP requirement per rarity

% base_exp_given(Rarity, BaseExpGiven).
base_exp_given(common, 10).
base_exp_given(rare, 20).
base_exp_given(epic, 30).
base_exp_given(legendary, 40).


% ============================
%  KUMPULAN RULES POKEMON.PL
% ============================

bisa_evolusi(Spesies) :-
    pokemon(Spesies, _, _, _, _, _, _, _, evolves_to(_, _)).
% Rule ini memeriksa apakah Pokemon memiliki bentuk evolusi. Jika dalam faktanya ada evolves_to, maka Pokemon tersebut bisa berevolusi.

evolusi_berikutnya(Spesies, Evolusi, Level) :-
    pokemon(Spesies, _, _, _, _, _, _, _, evolves_to(Evolusi, Level)).
% Rule ini mengekstrak spesies evolusi berikutnya beserta level evolusinya dari Pokemon yang diberikan.

efektif(TipeSerangan, TipeTarget) :-
    efektif_terhadap(TipeSerangan, TipeTarget, 1.5).
tidak_efektif(TipeSerangan, TipeTarget) :-
    efektif_terhadap(TipeSerangan, TipeTarget, 0.5).
netral(TipeSerangan, TipeTarget) :-
    \+ efektif_terhadap(TipeSerangan, TipeTarget, _).
% efektif: true jika serangan super efektif terhadap target.
% tidak_efektif: true jika serangan tidak efektif.
% netral: true jika tidak termasuk efektif atau tidak efektif (misalnya normal vs normal).

base_exp_diperoleh(Spesies, Exp) :-
    pokemon(Spesies, Rarity, _, _, _, _, _, _, _),
    base_exp_given(Rarity, Exp).
% Mengambil nilai base EXP yang diberikan Pokemon jika dikalahkan, berdasarkan rarity-nya.

info_skill(NamaSkill, Tipe, Power, Efek, Peluang) :-
    skill(NamaSkill, Tipe, Power, Efek, Peluang).
% Menyediakan informasi lengkap dari suatu skill (power, efek, peluang efek).

skill_dengan_efek(NamaSkill, Efek, Peluang) :-
    skill(NamaSkill, _, _, Efek, Peluang),
    Efek \= none .
% Mengecek apakah sebuah skill memiliki efek tambahan (misal burn, paralyze, dll).

total_stats(Spesies, Total) :-
    pokemon(Spesies, _, _, HP, ATK, DEF, _, _, _),
    Total is HP + ATK + DEF.
% Menghitung kekuatan total dasar Pokemon sebagai penjumlahan HP, ATK, dan DEF.

skill_pokemon_di_level(Spesies, Level, Skill) :-
    pokemon(Spesies, _, _, _, _, _, SkillAwal, _, _),
    Level < 10,
    Skill = SkillAwal.
skill_pokemon_di_level(Spesies, Level, Skill) :-
    pokemon(Spesies, _, _, _, _, _, _, SkillLvl10, _),
    Level >= 10,
    Skill = SkillLvl10.
% Memberikan skill yang dimiliki Pokemon berdasarkan levelnya (skill awal jika <10, skill lanjutan jika >=10).

skill_efektif_terhadap(Skill, TargetType) :-
    skill(Skill, SkillType, _, _, _),
    efektif(SkillType, TargetType).
% Mengecek apakah sebuah skill memiliki keunggulan tipe terhadap tipe Pokemon target.

skill_first_strike(Skill) :-
    skill(Skill, _, _, first_strike, _).
% Menentukan apakah skill memiliki efek khusus yaitu menyerang lebih dahulu dari lawan.