# PNGs sem uso

Gerado em 30/12/2026, depois da Parte 1. **Nada foi apagado.**

Como foi medido: nos sprites dos lutadores, registrei em execução cada arquivo que `FighterSprites` pede para os 18 lutadores (inclui os usados só para alinhar os pés). Nas outras pastas, procurei o caminho ou o nome do arquivo no código, nas cenas e nos dados (sem `tests/`, `tools/` e `docs/`).

## Resumo

| Pasta em `assets/` | PNGs | Em uso | Sem uso | Conferir |
|---|---:|---:|---:|---:|
| `achievements` | 136 | 136 | 0 | 0 |
| `avatars` | 59 | 59 | 0 | 0 |
| `boats` | 12 | 0 | 12 | 0 |
| `buildings` | 26 | 0 | 26 | 0 |
| `effects` | 10 | 10 | 0 | 0 |
| `enemies` | 29 | 0 | 29 | 0 |
| `expo.icon` | 1 | 0 | 1 | 0 |
| `furniture` | 34 | 0 | 34 | 0 |
| `icons` | 199 | 105 | 0 | 94 |
| `images` | 26 | 1 | 25 | 0 |
| `items` | 28 | 17 | 0 | 11 |
| `legacy-art` | 6 | 0 | 6 | 0 |
| `npc-portraits` | 10 | 0 | 10 | 0 |
| `npc-walk` | 32 | 10 | 22 | 0 |
| `npcs` | 33 | 0 | 33 | 0 |
| `sea` | 50 | 0 | 50 | 0 |
| `skins-v2` | 104 | 0 | 104 | 0 |
| `sprites-v2` | 367 | 314 | 53 | 0 |
| `sprites-v2-extra` | 668 | 668 | 0 | 0 |
| `stage-layers` | 71 | 71 | 0 | 0 |
| `textures` | 23 | 0 | 23 | 0 |
| `ui` | 9 | 0 | 9 | 0 |
| **Total** | **1933** | **1391** | **437** | **105** |

Os sem uso somam 6.0 MB e os a conferir, 0.1 MB.

## Antes de apagar

- Testes como `test_assets_ledger.gd` conferem a contagem por pasta: atualize `docs/ASSETS_LEDGER.md` junto.
- `tests/data/test_pc_interface.gd` exige `walk1`, `walk2` e `strong` em `sprites-v2` para os lutadores: apagar esses `walk1`/`strong` sem uso faz o teste falhar até ele ser ajustado.
- Há também `.webp` sem uso fora desta lista (ex.: `stageN_dusk` e `stageN_night`).
- Arte sem uso pode ser necessária para o que ainda não foi feito (mundo aberto, loja, barcos, móveis).
- Apague cada `.png` junto com o `.png.import`, faça em um commit separado e rode os testes.
- "Conferir" = a pasta é carregada por nome montado em tempo de execução e não achei o nome no código.

## Sem uso (437)

- `assets/boats/` (12): boat_down_1, boat_down_2, boat_down_3, boat_left_1, boat_left_2, boat_left_3, boat_right_1, boat_right_2, boat_right_3, boat_up_1, boat_up_2, boat_up_3
- `assets/buildings/` (26): casa1, casa2, casa3, casa4, casa5, casa6, iglu, nb_barraca, nb_casa_pedra, nb_casa_pequena1, nb_casa_pequena2, nb_casa_vermelha, nb_cassino, nb_cassino_gigante, nb_hotel, nb_igreja, nb_lanchonete, nb_loja24, nb_madeira, nb_sorvete, nb_tijolo1, nb_tijolo2, predio1, predio2, predio3, torre_desafios
- `assets/enemies/` (29): bat_0, bat_1, bat_2, bat_3, bat_4, bat_5, bat_6, bat_7, bat_8, bat_9, dark_00, dark_02, dark_04, dark_05, dark_06, dark_09, dark_10, dark_11, slime_0, slime_1, slime_2, slime_3, slime_4, slime_5, slime_6, slime_7, slime_8, slime_9, spider
- `assets/expo.icon/Assets/` (1): grid
- `assets/furniture/` (34): barrel, bed_blue, bed_double, bed_red, bed_red_double, bookshelf, cas_bar, cas_bottles, cas_cards, cas_dice, cas_flip, cas_roulette, cas_slot, cas_vase, cas_vault, chair, chair_l, chair_r, clock, counter, crate, display, fridge, lamp, plant, rug, shelf, sideboard, sofa, table, table_cloth, table_round, tvstand, wardrobe
- `assets/images/` (15): android-icon-background, android-icon-foreground, android-icon-monochrome, expo-badge, expo-badge-white, expo-logo, favicon, game-logo-text-gold, icon, logo-glow, react-logo, react-logo@2x, react-logo@3x, splash-icon, tutorial-web
- `assets/images/logo/` (4): logo-full-transparent, logo-icon-transparent, logo-icon-white, logo-text-transparent
- `assets/images/tabIcons/` (6): explore, explore@2x, explore@3x, home, home@2x, home@3x
- `assets/legacy-art/screens/` (6): historia, inicio, jogar, opcoes, sair, versus
- `assets/npc-portraits/` (5): footman, hood, moai, monk, tank_dog
- `assets/npc-portraits/meme-kin/` (5): espinho, gemada, penumbra, polen, violeta
- `assets/npc-walk/` (22): w1_1, w1_2, w1_4, w1_5, w1_7, w2_0, w2_2, w2_3, w2_4, w2_6, w2_7, w3_0, w3_1, w3_3, w3_4, w3_5, w3_7, w4_1, w4_2, w4_3, w4_5, w4_6
- `assets/npcs/` (33): c00, c01, c02, c03, c04, c05, c06, c07, c08, c09, c10, c11, c12, c13, c14, c15, c16, c17, c18, c19, c20, c21, c22, c23, meme_azulao, meme_bebe_risonho, meme_corvao, meme_gato_arco_iris, meme_gato_bocao, meme_rei_dourado, meme_seis_sete, meme_shiba_manso, meme_vermelhao
- `assets/sea/creatures/` (13): angel_fish, baleine, banc_anchois, baudroief, cleaner, clownfish, crabe, meduse_bleue, meduse_rose, meduse_violette, murene, pieuvre, turtle
- `assets/sea/cutscene-src/` (6): char_bubbles, mer_8_1, mer_8_chars1, tf_atlantis_tiles, water_splash, waterball_impact
- `assets/sea/emoji/` (4): scream, shocked, skull, stop
- `assets/sea/fx/` (7): ball_fly, ball_impact, blast_end, bubble, spike, splash, vortex
- `assets/sea/maps/` (17): abismo, atlantis, caverna, cross_atlantis_lagoa, cross_caverna_ruinas, cross_fumarolas_gruta, cross_gruta_abismo, cross_lagoa_fumarolas, cross_naufragio_caverna, cross_recife_naufragio, cross_ruinas_atlantis, fumarolas, gruta, lagoa, naufragio, recife_pato, ruinas
- `assets/sea/tiles/` (3): floor_reveal, tf_A5_atlantisA, tf_A5_atlantisB
- `assets/skins-v2/dogge/floresta/` (13): cast, charge, dash, flash, hurt, idle, ko, strong, walk1, walk2, walk3, walk4, walk5
- `assets/skins-v2/dogge/gelo/` (13): cast, charge, dash, flash, hurt, idle, ko, strong, walk1, walk2, walk3, walk4, walk5
- `assets/skins-v2/dogge/ouro/` (13): cast, charge, dash, flash, hurt, idle, ko, strong, walk1, walk2, walk3, walk4, walk5
- `assets/skins-v2/dogge/sombra/` (13): cast, charge, dash, flash, hurt, idle, ko, strong, walk1, walk2, walk3, walk4, walk5
- `assets/skins-v2/gadigago/floresta/` (13): cast, charge, dash, flash, hurt, idle, ko, strong, walk1, walk2, walk3, walk4, walk5
- `assets/skins-v2/gadigago/gelo/` (13): cast, charge, dash, flash, hurt, idle, ko, strong, walk1, walk2, walk3, walk4, walk5
- `assets/skins-v2/gadigago/ouro/` (13): cast, charge, dash, flash, hurt, idle, ko, strong, walk1, walk2, walk3, walk4, walk5
- `assets/skins-v2/gadigago/sombra/` (13): cast, charge, dash, flash, hurt, idle, ko, strong, walk1, walk2, walk3, walk4, walk5
- `assets/sprites-v2/cara_tranquilo/` (4): walk1, walk3, walk4, walk5
- `assets/sprites-v2/dogge/` (4): walk1, walk3, walk4, walk5
- `assets/sprites-v2/dogking/` (4): walk1, walk3, walk4, walk5
- `assets/sprites-v2/gadigago/` (4): walk1, walk3, walk4, walk5
- `assets/sprites-v2/mystic/` (1): strong
- `assets/sprites-v2/ninja/` (5): strong, walk1, walk3, walk4, walk5
- `assets/sprites-v2/orc/` (1): strong
- `assets/sprites-v2/poseidon/` (5): strong, walk1, walk2, walk3, walk4
- `assets/sprites-v2/sahur/` (4): walk1, walk3, walk4, walk5
- `assets/sprites-v2/sahur_evil/` (4): walk1, walk3, walk4, walk5
- `assets/sprites-v2/sahur_god/` (4): walk1, walk3, walk4, walk5
- `assets/sprites-v2/soldier/` (5): strong, walk1, walk3, walk4, walk5
- `assets/sprites-v2/tank/` (4): walk1, walk3, walk4, walk5
- `assets/sprites-v2/troll_face/` (4): walk1, walk3, walk4, walk5
- `assets/textures/` (23): rock1, rock2, rock3, strip_grass_0, strip_grass_1, strip_grass_2, strip_path_0, strip_path_1, strip_path_2, strip_snow_0, strip_snow_1, strip_snow_2, strip_stone_0, strip_stone_1, strip_stone_2, strip_water_0, strip_water_1, strip_water_2, tree_blue, tree_green, tree_pink, tree_snow, tree_snow2
- `assets/ui/hud/` (9): bar_blue, bar_red, coin, dpad_down, dpad_left, dpad_right, dpad_up, gem, pause

## Conferir (105)

- `assets/icons/` (94): ab_sup_torcida, amulet_gold, amulet_green, amulet_pink, amulet_red, ar_chain, ar_ember, ar_frost, ar_guardian, ar_hound, ar_lucky, ar_obsidian, ar_padded, ar_pirate, ar_rags, ar_royal, ar_scout, ar_shadow, ar_shell, arrow, arrow_down, backpack, bat, bg_hiker, bg_merchant, bg_pouch, bg_satchel, bulb, cape_blue, cape_brown, cape_gold, cape_green, cape_red, cape_violet, card, chest_open, chip, clock, crate, cross, dice_pair, disk, dog, gamepad, hat_fur, hat_gold, hat_hood, hat_iron, hat_knight, hat_leaf, hat_leather, hat_wizard, hourglass, ingot, it_ash_tonic, it_banana_bunch, it_banquet, it_bone_snack, it_chocolate_milk, it_cocoa_pot, it_dark_chocolate, it_deep_breath_tea, it_fire_pepper, it_focus_tea, it_frost_flake, it_golden_mushroom, it_herb_leaf, it_iron_pumpkin, it_lantern_oil, it_royal_honey, it_sea_salad, it_soup, it_strawberry_basket, it_stuffed_bread, it_twin_cherries, it_w_shuriken, joystick, moai, pickaxe, potion_moon, potion_night, ring_blue, ring_gold, ring_green, roulette, seven, shadowstar, slime, wave, weather_ash, weather_fog, weather_rain, weather_storm, zzz
- `assets/items/` (11): bread, chocolate, drumstick, honey, milk, pot_y_m, pumpkin, strawberry, w_axe, w_club, w_cutlass
