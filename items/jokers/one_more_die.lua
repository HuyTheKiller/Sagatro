SMODS.Joker{ -- Die (136)
    key = "die",
    name = "Die",
    artist_credits = {"huycorn"},
    atlas = "one_more_die",
    saga_group = "one_more_die",
    saga_difficulty = function()
        return 5
    end,
    pools = { [SAGA_GROUP_POOL.omd] = true, [SAGA_GROUP_POOL.story_starter] = true },
    pos = { x = 0, y = 0 },
    config = {extra = {mult = 12, odds = 6}},
    attributes = {"mult", "chance", "modify_card"},
    rarity = 1,
    cost = 3,
    blueprint_compat = true,
    demicoloncompat = true,
    eternal_compat = true,
    perishable_compat = true,
    calculate = function(self, card, context)
        if context.stay_flipped and context.to_area == G.hand
        and not context.blueprint and not context.retrigger_joker and not context.forcetrigger
        and SMODS.pseudorandom_probability(card, "undefined_draw", 1, card.ability.extra.odds, "die") then
            Sagatro.set_undefined(context.other_card, true)
        end
        if context.sgt_played_cards and not context.blueprint and not context.retrigger_joker and not context.forcetrigger then
            for i = 1, #context.sgt_played_cards do
                if context.sgt_played_cards[i].ability.sgt_undefined then
                    card.ability.extra.triggered = true
                    break
                end
            end
        end
        if (context.joker_main and card.ability.extra.triggered) or context.forcetrigger then
            return {
                mult = card.ability.extra.mult,
            }
        end
        if context.after and not context.blueprint and not context.retrigger_joker then
            G.E_MANAGER:add_event(Event({func = function()
                card.ability.extra.triggered = nil
            return true end }))
        end
    end,
    add_to_deck = function(self, card, from_debuff)
        if not from_debuff then
            if G.GAME.story_mode and not (Sagatro.storyline_check("none") or Sagatro.storyline_check(self.saga_group)) then
                local func = function()
                    card_eval_status_text(card, 'extra', nil, 1, nil, {message = localize('k_not_allowed_ex'), sound = "tarot1", volume = 1, instant = true})
                    ease_dollars(card.cost)
                end
                Sagatro.self_destruct(card, {no_destruction_context = true, no_sound = true}, func)
                return
            end
            Sagatro.init_storyline(self.saga_group)
            Sagatro.progress_storyline("the_dice_machine", "add", self.saga_group)
        end
    end,
    in_pool = function(self, args)
        if G.GAME.story_mode then
            return (Sagatro.storyline_check("none") and args.source == "buf") or Sagatro.storyline_check(self.saga_group)
        end
        return true
    end,
    loc_vars = function(self, info_queue, card)
        info_queue[#info_queue+1] = {set = "Other", key = "sgt_undefined"}
        if Sagatro.storyline_check(self.saga_group) and not next(SMODS.find_card("j_sgt_dice_roller", true)) then
            info_queue[#info_queue+1] = {generate_ui = saga_tooltip, set = "Saga Tooltip", key = "die"}
        end
        if Sagatro.storyline_check("none") or (G.STAGE == G.STAGES.MAIN_MENU and Sagatro.config.DisableOtherJokers and not card.displaying_save) then
            info_queue[#info_queue+1] = {generate_ui = saga_tooltip, set = "Saga Tooltip", key = "storyline_start",
            specific_vars = {localize('ph_omd'), self.saga_difficulty(), colours = {G.C.SAGA_DIFFICULTY[self.saga_difficulty()]}}, title = localize("saga_storyline_start")}
            info_queue[#info_queue+1] = {generate_ui = saga_tooltip, set = "Saga Tooltip", key = "one_more_die_mech", title = localize("saga_mechanic")}
        end
        local n, d = SMODS.get_probability_vars(card, 1, card.ability.extra.odds, "die")
        return {vars = {n, d, card.ability.extra.mult}}
    end,
    set_badges = function(self, card, badges)
        badges[#badges+1] = create_badge(localize('ph_omd'), G.C.SGT_SAGADITION, G.C.WHITE, 1 )
    end,
    joker_display_def = function(JokerDisplay)
        return {
            extra = {
                {
                    { text = "(" },
                    { ref_table = "card.joker_display_values", ref_value = "odds" },
                    { text = ")" },
                }
            },
            extra_config = { colour = G.C.GREEN, scale = 0.3 },
            text = {
                { text = "+" },
                { ref_table = "card.joker_display_values", ref_value = "mult", retrigger_type = "mult" }
            },
            text_config = { colour = G.C.MULT },
            calc_function = function(card)
                card.joker_display_values.mult = 0
                card.joker_display_values.odds = localize { type = 'variable', key = "jdis_odds", vars = { SMODS.get_probability_vars(card, 1, card.ability.extra.odds, "die") } }
                if card.ability.extra.triggered then
                    card.joker_display_values.mult = card.ability.extra.mult
                end
                for _, playing_card in ipairs(G.hand.highlighted) do
                    if playing_card.facing and not (playing_card.facing == 'back')
                    and playing_card.ability.sgt_undefined then
                        card.joker_display_values.mult = card.ability.extra.mult
                        break
                    end
                end
            end,
        }
    end,
}

SMODS.Joker{ -- Dice Machine (137)
    key = "dice_roller",
    name = "Dice Machine",
    artist_credits = {"huycorn"},
    atlas = "dice_roller",
    saga_group = "one_more_die",
    pools = { [SAGA_GROUP_POOL.omd] = true },
    pos = { x = 0, y = 0 },
    config = {shatters_on_destroy = true, immutable = {sanity = 5, max_sanity = 5, smashes = 0}, extra = {undefined_list = {}}},
    attributes = {"modify_card"},
    rarity = 3,
    cost = 7,
    blueprint_compat = false,
    demicoloncompat = false,
    eternal_compat = true,
    perishable_compat = true,
    set_sprites = function(self, card, front)
        if card.ability then
            if card.ability.immutable.smashes >= 10 then
                card:set_sprite_state("broken_static")
            elseif card.ability.immutable.smashes >= 6 then
                card:set_sprite_state("crack2")
            elseif card.ability.immutable.smashes >= 3 then
                card:set_sprite_state("crack1")
            end
        end
    end,
    calculate = function(self, card, context)
        if G.GAME.story_mode and not context.blueprint and not context.retrigger_joker then
            if context.ante_change and context.ante_end then
                for _, v in ipairs(G.playing_cards) do
                    Sagatro.set_undefined(v, true)
                end
            end
            if context.sgt_played_cards then
                card.ability.extra.undefined_list = EMPTY(card.ability.extra.undefined_list)
                for _, v in ipairs(context.sgt_played_cards) do
                    if v.ability.sgt_undefined then
                        table.insert(card.ability.extra.undefined_list, v)
                    end
                end
            end
            if context.stay_flipped and context.from_area == G.play
            and table.contains(card.ability.extra.undefined_list, context.other_card) then
                return {modify = {to_area = G.deck}}
            end
            if not context.first_hand_drawn and context.hand_drawn then
                G.deck:shuffle("dice_roller_shuffle")
            end
            if (context.after or context.setting_blind) and card.ability.immutable.sanity ~= card.ability.immutable.max_sanity then
                G.E_MANAGER:add_event(Event({func = function()
                    card.ability.immutable.sanity = card.ability.immutable.max_sanity
                return true end}))
                return {
                    message = localize("k_reset"),
                }
            end
        else
            if context.pre_discard and not context.blueprint and not context.retrigger_joker then
                for i, v in ipairs(G.hand.highlighted) do
                    G.E_MANAGER:add_event(Event({trigger = "after", delay = 0.1*(i-1), func = function()
                        Sagatro.set_undefined(v)
                        play_sound('timpani')
                        v:juice_up()
                    return true end}))
                end
            end
        end
    end,
    add_to_deck = function(self, card, from_debuff)
        if Sagatro.storyline_check(self.saga_group) and not from_debuff then
            SMODS.debuff_card(card, "prevent_debuff", "j_sgt_dice_roller")
            Sagatro.progress_storyline("the_dice_machine", "finish", self.saga_group)
            G.GAME.used_vouchers.v_sgt_dice_rule = true
            G.E_MANAGER:add_event(Event({
                func = function()
                    Card.apply_to_run(nil, G.P_CENTERS.v_sgt_dice_rule)
                    return true
                end
            }))
            for i = #G.jokers.cards, 1, -1 do
                local _card = G.jokers.cards[i]
                if _card.ability.set == "Joker" and _card.config.center.saga_group ~= "one_more_die" then
                    local func = function()
                        card_eval_status_text(_card, 'extra', nil, 1, nil, {sound = "tarot1", volume = 1, instant = true})
                        ease_dollars(_card.cost)
                    end
                    Sagatro.self_destruct(_card, {no_destruction_context = true, no_sound = true}, func)
                end
            end
            G.GAME.dice_rule = true
            if G.shop and G.shop_jokers then
                for _, v in ipairs(G.shop_jokers.cards) do
                    if v.ability.set == "Joker" and v.config.center.saga_group
                    and v.config.center.saga_group ~= "one_more_die" and v.config.center_key ~= "j_sgt_hansels_cheat_dice" then
                        local rarity = ({"Common", "Uncommon", "Rare", "Legendary"})[v.config.center.rarity] or v.config.center.rarity
                        local _pool, _pool_key = get_current_pool("Joker", rarity, nil, "dicerule")
                        center = pseudorandom_element(_pool, pseudoseed(_pool_key))
                        local it = 1
                        while center == 'UNAVAILABLE' do
                            it = it + 1
                            center = pseudorandom_element(_pool, pseudoseed(_pool_key..'_resample'..it))
                        end
                        v:set_ability(center)
                        v:set_cost()
                        create_shop_card_ui(v)
                    end
                end
            end
            if G.pack_cards then
                for _, v in ipairs(G.pack_cards.cards) do
                    if v.ability.set == "Joker" and v.config.center.saga_group
                    and v.config.center.saga_group ~= "one_more_die" and v.config.center_key ~= "j_sgt_hansels_cheat_dice" then
                        local rarity = ({"Common", "Uncommon", "Rare", "Legendary"})[v.config.center.rarity] or v.config.center.rarity
                        local _pool, _pool_key = get_current_pool("Joker", rarity, nil, "dicerule")
                        center = pseudorandom_element(_pool, pseudoseed(_pool_key))
                        local it = 1
                        while center == 'UNAVAILABLE' do
                            it = it + 1
                            center = pseudorandom_element(_pool, pseudoseed(_pool_key..'_resample'..it))
                        end
                        v:set_ability(center)
                        v:set_cost()
                    end
                end
            end
        end
    end,
    update = function(self, card, dt)
        if card.ability.immutable.sanity > card.ability.immutable.max_sanity then
            card.ability.immutable.sanity = card.ability.immutable.max_sanity
        elseif card.ability.immutable.sanity <= 0 then
            card.ability.immutable.sanity = card.ability.immutable.max_sanity
            if G.GAME.blind.in_blind then
                ease_hands_played(-1, true)
                if G.GAME.current_round.hands_left <= 0 then
                    if G.GAME.chips < G.GAME.blind.chips and not card.game_over then
                        card.game_over = true
                        G.E_MANAGER:add_event(Event({trigger = "after", delay = 0.5*G.SETTINGS.GAMESPEED, func = function()
                            Sagatro.game_over()
                        return true end}))
                    else
                        G.STATE = G.STATES.HAND_PLAYED
                        G.STATE_COMPLETE = true
                        end_round()
                    end
                else
                    card:juice_up()
                end
            end
        end
    end,
    in_pool = function(self, args)
        return not G.GAME.story_mode
    end,
    loc_vars = function(self, info_queue, card)
        info_queue[#info_queue+1] = {set = "Other", key = "sgt_undefined"}
        local ret = {vars = {card.ability.immutable.sanity, card.ability.immutable.max_sanity, colours = {
        card.ability.immutable.sanity > 0 and G.C.SAGA_DIFFICULTY[6-card.ability.immutable.sanity] or G.C.UI.TEXT_INACTIVE}}}
        if G.GAME.story_mode or (G.STAGE == G.STAGES.MAIN_MENU and Sagatro.config.DisableOtherJokers) or card.displaying_save then
            ret.key = self.key.."_storymode"
            if not card.added_to_deck then
                info_queue[#info_queue+1] = G.P_CENTERS.v_sgt_dice_rule
            end
            if G.STAGE == G.STAGES.RUN and (G.GAME.blind or {}).in_blind or G.STAGE == G.STAGES.MAIN_MENU then
                info_queue[#info_queue+1] = {set = "Other", key = "sgt_sanity_meter", specific_vars = {
                    SMODS.get_probability_vars(card, 1, 6, "detrimental_roll")
                }}
                info_queue[#info_queue+1] = G.P_CENTERS.e_sgt_detrimental
            else
                info_queue[#info_queue+1] = {generate_ui = saga_tooltip, set = "Saga Tooltip", key = "dice_machine", specific_vars = {G.GAME.smash_dollars, G.GAME.smash_xblindsize, colours = {darken(G.C.GREEN, 0.15)}}}
                ret.main_end = {}
                localize{type = "other", key = "sgt_hover_reminder", nodes = ret.main_end, vars = {}}
                ret.main_end = ret.main_end[1]
            end
        end
        return ret
    end,
    set_badges = function(self, card, badges)
        badges[#badges+1] = create_badge(localize('ph_omd'), G.C.SGT_SAGADITION, G.C.WHITE, 1 )
    end,
    joker_display_def = function(JokerDisplay)
        return {
            text = {
                { ref_table = "card.joker_display_values", ref_value = "sanity" },
                { ref_table = "card.joker_display_values", ref_value = "slash" },
                { ref_table = "card.joker_display_values", ref_value = "max_sanity" },
            },
            text_config = { colour = G.C.UI.TEXT_INACTIVE },
            calc_function = function(card)
                card.joker_display_values.sanity = Sagatro.storyline_check("one_more_die") and card.ability.immutable.sanity or ""
                card.joker_display_values.slash = Sagatro.storyline_check("one_more_die") and "/" or ""
                card.joker_display_values.max_sanity = Sagatro.storyline_check("one_more_die") and card.ability.immutable.max_sanity or ""
            end,
            style_function = function(card, text, reminder_text, extra)
                if text and text.children[1] then
                    text.children[1].config.colour = card.ability.immutable.sanity > 0
                    and G.C.SAGA_DIFFICULTY[6-card.ability.immutable.sanity] or G.C.UI.TEXT_INACTIVE
                end
                return false
            end,
        }
    end,
}

Sagatro.Pip{ -- Normal Ace (138)
    key = "normal_ace",
    name = "Normal Ace",
    artist_credits = {"huycorn"},
    atlas = "die_bodies_n_pips",
    saga_group = "one_more_die",
    pools = { [SAGA_GROUP_POOL.omd] = true },
    pos = { x = 1, y = 0 },
    config = {extra = {chips = 50, undefined_req = 1, undefined_count = 0}},
    attributes = {"chips"},
    rarity = 1,
    cost = 1,
    blueprint_compat = false,
    demicoloncompat = false,
    eternal_compat = false,
    perishable_compat = false,
    pip_index = 1,
    pip_family = "default",
    pip_calculate = function(self, card, context)
        local card_ability = card.ability[self.key]
        if context.sgt_played_cards and not context.blueprint and not context.retrigger_joker and not context.forcetrigger then
            for i = 1, #context.sgt_played_cards do
                if context.sgt_played_cards[i].ability.sgt_undefined then
                    card_ability.extra.undefined_count = card_ability.extra.undefined_count + 1
                end
            end
        end
        if (context.joker_main and card_ability.extra.undefined_count >= card_ability.extra.undefined_req) or context.forcetrigger then
            return {
                chip_mod = card_ability.extra.chips,
                message = localize{type = 'variable', key = 'a_chips', vars = {card_ability.extra.chips}},
            }
        end
        if context.after and not context.blueprint and not context.retrigger_joker then
            G.E_MANAGER:add_event(Event({func = function()
                card_ability.extra.undefined_count = 0
            return true end }))
        end
    end,
    in_pool = function(self, args)
        return false
    end,
    loc_vars = function(self, info_queue, card)
        local ret = Sagatro.pip_loc_vars(info_queue, card, {extra = {"chips", "undefined_req"}})
        info_queue[#info_queue+1] = {set = "Other", key = "sgt_undefined"}
        return ret
    end,
    joker_display_def = function(JokerDisplay)
        return {
            text = {
                { text = "+" },
                { ref_table = "card.joker_display_values", ref_value = "chips", retrigger_type = "mult" }
            },
            text_config = { colour = G.C.CHIPS },
            calc_function = function(card)
                card.joker_display_values.chips = 0
                if card.ability.set ~= "sgt_Die" then return end
                local card_ability = card.ability.j_sgt_normal_ace
                local count = 0
                for _, playing_card in ipairs(G.hand.highlighted) do
                    if playing_card.facing and not (playing_card.facing == 'back')
                    and playing_card.ability.sgt_undefined then
                        count = count + 1
                    end
                end
                if (card_ability.extra.undefined_count >= card_ability.extra.undefined_req)
                or count >= card_ability.extra.undefined_req then
                    card.joker_display_values.chips = card_ability.extra.chips
                end
            end,
        }
    end,
}

Sagatro.Pip{ -- Normal Deuce (139)
    key = "normal_deuce",
    name = "Normal Deuce",
    artist_credits = {"huycorn"},
    atlas = "die_bodies_n_pips",
    saga_group = "one_more_die",
    pools = { [SAGA_GROUP_POOL.omd] = true },
    pos = { x = 2, y = 0 },
    config = {extra = {chips = 65, undefined_req = 2, undefined_count = 0}},
    attributes = {"chips"},
    rarity = 1,
    cost = 1,
    blueprint_compat = false,
    demicoloncompat = false,
    eternal_compat = false,
    perishable_compat = false,
    pip_index = 2,
    pip_family = "default",
    pip_calculate = function(self, card, context)
        local card_ability = card.ability[self.key]
        if context.sgt_played_cards and not context.blueprint and not context.retrigger_joker and not context.forcetrigger then
            for i = 1, #context.sgt_played_cards do
                if context.sgt_played_cards[i].ability.sgt_undefined then
                    card_ability.extra.undefined_count = card_ability.extra.undefined_count + 1
                end
            end
        end
        if (context.joker_main and card_ability.extra.undefined_count >= card_ability.extra.undefined_req) or context.forcetrigger then
            return {
                chip_mod = card_ability.extra.chips,
                message = localize{type = 'variable', key = 'a_chips', vars = {card_ability.extra.chips}},
            }
        end
        if context.after and not context.blueprint and not context.retrigger_joker then
            G.E_MANAGER:add_event(Event({func = function()
                card_ability.extra.undefined_count = 0
            return true end }))
        end
    end,
    in_pool = function(self, args)
        return false
    end,
    loc_vars = function(self, info_queue, card)
        local ret = Sagatro.pip_loc_vars(info_queue, card, {extra = {"chips", "undefined_req"}})
        info_queue[#info_queue+1] = {set = "Other", key = "sgt_undefined"}
        return ret
    end,
    joker_display_def = function(JokerDisplay)
        return {
            text = {
                { text = "+" },
                { ref_table = "card.joker_display_values", ref_value = "chips", retrigger_type = "mult" }
            },
            text_config = { colour = G.C.CHIPS },
            calc_function = function(card)
                card.joker_display_values.chips = 0
                if card.ability.set ~= "sgt_Die" then return end
                local card_ability = card.ability.j_sgt_normal_deuce
                local count = 0
                for _, playing_card in ipairs(G.hand.highlighted) do
                    if playing_card.facing and not (playing_card.facing == 'back')
                    and playing_card.ability.sgt_undefined then
                        count = count + 1
                    end
                end
                if (card_ability.extra.undefined_count >= card_ability.extra.undefined_req)
                or count >= card_ability.extra.undefined_req then
                    card.joker_display_values.chips = card_ability.extra.chips
                end
            end,
        }
    end,
}

Sagatro.Pip{ -- Normal Trey (140)
    key = "normal_trey",
    name = "Normal Trey",
    artist_credits = {"huycorn"},
    atlas = "die_bodies_n_pips",
    saga_group = "one_more_die",
    pools = { [SAGA_GROUP_POOL.omd] = true },
    pos = { x = 3, y = 0 },
    config = {extra = {chips = 80, undefined_req = 3, undefined_count = 0}},
    attributes = {"chips"},
    rarity = 1,
    cost = 1,
    blueprint_compat = false,
    demicoloncompat = false,
    eternal_compat = false,
    perishable_compat = false,
    pip_index = 3,
    pip_family = "default",
    pip_calculate = function(self, card, context)
        local card_ability = card.ability[self.key]
        if context.sgt_played_cards and not context.blueprint and not context.retrigger_joker and not context.forcetrigger then
            for i = 1, #context.sgt_played_cards do
                if context.sgt_played_cards[i].ability.sgt_undefined then
                    card_ability.extra.undefined_count = card_ability.extra.undefined_count + 1
                end
            end
        end
        if (context.joker_main and card_ability.extra.undefined_count >= card_ability.extra.undefined_req) or context.forcetrigger then
            return {
                chip_mod = card_ability.extra.chips,
                message = localize{type = 'variable', key = 'a_chips', vars = {card_ability.extra.chips}},
            }
        end
        if context.after and not context.blueprint and not context.retrigger_joker then
            G.E_MANAGER:add_event(Event({func = function()
                card_ability.extra.undefined_count = 0
            return true end }))
        end
    end,
    in_pool = function(self, args)
        return false
    end,
    loc_vars = function(self, info_queue, card)
        local ret = Sagatro.pip_loc_vars(info_queue, card, {extra = {"chips", "undefined_req"}})
        info_queue[#info_queue+1] = {set = "Other", key = "sgt_undefined"}
        return ret
    end,
    joker_display_def = function(JokerDisplay)
        return {
            text = {
                { text = "+" },
                { ref_table = "card.joker_display_values", ref_value = "chips", retrigger_type = "mult" }
            },
            text_config = { colour = G.C.CHIPS },
            calc_function = function(card)
                card.joker_display_values.chips = 0
                if card.ability.set ~= "sgt_Die" then return end
                local card_ability = card.ability.j_sgt_normal_trey
                local count = 0
                for _, playing_card in ipairs(G.hand.highlighted) do
                    if playing_card.facing and not (playing_card.facing == 'back')
                    and playing_card.ability.sgt_undefined then
                        count = count + 1
                    end
                end
                if (card_ability.extra.undefined_count >= card_ability.extra.undefined_req)
                or count >= card_ability.extra.undefined_req then
                    card.joker_display_values.chips = card_ability.extra.chips
                end
            end,
        }
    end,
}

Sagatro.Pip{ -- Normal Cater (141)
    key = "normal_cater",
    name = "Normal Cater",
    artist_credits = {"huycorn"},
    atlas = "die_bodies_n_pips",
    saga_group = "one_more_die",
    pools = { [SAGA_GROUP_POOL.omd] = true },
    pos = { x = 4, y = 0 },
    config = {extra = {mult = 12, undefined_req = 2, rolled_req = 3, undefined_count = 0, rolled_count = 0}},
    attributes = {"mult"},
    rarity = 1,
    cost = 1,
    blueprint_compat = false,
    demicoloncompat = false,
    eternal_compat = false,
    perishable_compat = false,
    pip_index = 4,
    pip_family = "default",
    pip_calculate = function(self, card, context)
        local card_ability = card.ability[self.key]
        if context.sgt_played_cards and not context.blueprint and not context.retrigger_joker and not context.forcetrigger then
            for i = 1, #context.sgt_played_cards do
                if context.sgt_played_cards[i].ability.sgt_undefined then
                    card_ability.extra.undefined_count = card_ability.extra.undefined_count + 1
                elseif context.sgt_played_cards[i].ability.sgt_undefined_id then
                    card_ability.extra.rolled_count = card_ability.extra.rolled_count + 1
                end
            end
        end
        if (context.joker_main and card_ability.extra.undefined_count >= card_ability.extra.undefined_req
        and card_ability.extra.rolled_count >= card_ability.extra.rolled_req) or context.forcetrigger then
            return {
                mult = card_ability.extra.mult,
            }
        end
        if context.after and not context.blueprint and not context.retrigger_joker then
            G.E_MANAGER:add_event(Event({func = function()
                card_ability.extra.undefined_count = 0
                card_ability.extra.rolled_count = 0
            return true end }))
        end
    end,
    in_pool = function(self, args)
        return false
    end,
    loc_vars = function(self, info_queue, card)
        local ret = Sagatro.pip_loc_vars(info_queue, card, {extra = {"mult", "undefined_req", "rolled_req"}})
        info_queue[#info_queue+1] = {set = "Other", key = "sgt_undefined"}
        return ret
    end,
    joker_display_def = function(JokerDisplay)
        return {
            text = {
                { text = "+" },
                { ref_table = "card.joker_display_values", ref_value = "mult", retrigger_type = "mult" }
            },
            text_config = { colour = G.C.MULT },
            calc_function = function(card)
                card.joker_display_values.mult = 0
                if card.ability.set ~= "sgt_Die" then return end
                local card_ability = card.ability.j_sgt_normal_cater
                local undef_count, rolled_count = 0, 0
                for _, playing_card in ipairs(G.hand.highlighted) do
                    if playing_card.facing and not (playing_card.facing == 'back') then
                        if playing_card.ability.sgt_undefined then
                            undef_count = undef_count + 1
                        elseif playing_card.ability.sgt_undefined_id then
                            rolled_count = rolled_count + 1
                        end
                    end
                end
                if (card_ability.extra.undefined_count >= card_ability.extra.undefined_req
                and card_ability.extra.rolled_count >= card_ability.extra.rolled_req)
                or (undef_count >= card_ability.extra.undefined_req and rolled_count >= card_ability.extra.rolled_req) then
                    card.joker_display_values.mult = card_ability.extra.mult
                end
            end,
        }
    end,
}

Sagatro.Pip{ -- Normal Five (142)
    key = "normal_five",
    name = "Normal Five",
    artist_credits = {"huycorn"},
    atlas = "die_bodies_n_pips",
    saga_group = "one_more_die",
    pools = { [SAGA_GROUP_POOL.omd] = true },
    pos = { x = 5, y = 0 },
    config = {extra = {mult = 10, undefined_req = 1, rolled_req = 4, undefined_count = 0, rolled_count = 0}},
    attributes = {"mult"},
    rarity = 1,
    cost = 1,
    blueprint_compat = false,
    demicoloncompat = false,
    eternal_compat = false,
    perishable_compat = false,
    pip_index = 5,
    pip_family = "default",
    pip_calculate = function(self, card, context)
        local card_ability = card.ability[self.key]
        if context.sgt_played_cards and not context.blueprint and not context.retrigger_joker and not context.forcetrigger then
            for i = 1, #context.sgt_played_cards do
                if context.sgt_played_cards[i].ability.sgt_undefined then
                    card_ability.extra.undefined_count = card_ability.extra.undefined_count + 1
                elseif context.sgt_played_cards[i].ability.sgt_undefined_id then
                    card_ability.extra.rolled_count = card_ability.extra.rolled_count + 1
                end
            end
        end
        if (context.joker_main and card_ability.extra.undefined_count >= card_ability.extra.undefined_req
        and card_ability.extra.rolled_count >= card_ability.extra.rolled_req) or context.forcetrigger then
            return {
                mult = card_ability.extra.mult,
            }
        end
        if context.after and not context.blueprint and not context.retrigger_joker then
            G.E_MANAGER:add_event(Event({func = function()
                card_ability.extra.undefined_count = 0
                card_ability.extra.rolled_count = 0
            return true end }))
        end
    end,
    in_pool = function(self, args)
        return false
    end,
    loc_vars = function(self, info_queue, card)
        local ret = Sagatro.pip_loc_vars(info_queue, card, {extra = {"mult", "undefined_req", "rolled_req"}})
        info_queue[#info_queue+1] = {set = "Other", key = "sgt_undefined"}
        return ret
    end,
    joker_display_def = function(JokerDisplay)
        return {
            text = {
                { text = "+" },
                { ref_table = "card.joker_display_values", ref_value = "mult", retrigger_type = "mult" }
            },
            text_config = { colour = G.C.MULT },
            calc_function = function(card)
                card.joker_display_values.mult = 0
                if card.ability.set ~= "sgt_Die" then return end
                local card_ability = card.ability.j_sgt_normal_five
                local undef_count, rolled_count = 0, 0
                for _, playing_card in ipairs(G.hand.highlighted) do
                    if playing_card.facing and not (playing_card.facing == 'back') then
                        if playing_card.ability.sgt_undefined then
                            undef_count = undef_count + 1
                        elseif playing_card.ability.sgt_undefined_id then
                            rolled_count = rolled_count + 1
                        end
                    end
                end
                if (card_ability.extra.undefined_count >= card_ability.extra.undefined_req
                and card_ability.extra.rolled_count >= card_ability.extra.rolled_req)
                or (undef_count >= card_ability.extra.undefined_req and rolled_count >= card_ability.extra.rolled_req) then
                    card.joker_display_values.mult = card_ability.extra.mult
                end
            end,
        }
    end,
}

Sagatro.Pip{ -- Normal Sice (143)
    key = "normal_sice",
    name = "Normal Sice",
    artist_credits = {"huycorn"},
    atlas = "die_bodies_n_pips",
    saga_group = "one_more_die",
    pools = { [SAGA_GROUP_POOL.omd] = true },
    pos = { x = 6, y = 0 },
    config = {extra = {xmult = 2, rolled_req = 5, rolled_count = 0}},
    attributes = {"xmult"},
    rarity = 1,
    cost = 1,
    blueprint_compat = false,
    demicoloncompat = false,
    eternal_compat = false,
    perishable_compat = false,
    pip_index = 6,
    pip_family = "default",
    pip_calculate = function(self, card, context)
        local card_ability = card.ability[self.key]
        if context.sgt_played_cards and not context.blueprint and not context.retrigger_joker and not context.forcetrigger then
            for i = 1, #context.sgt_played_cards do
                if context.sgt_played_cards[i].ability.sgt_undefined then
                elseif context.sgt_played_cards[i].ability.sgt_undefined_id then
                    card_ability.extra.rolled_count = card_ability.extra.rolled_count + 1
                end
            end
        end
        if (context.joker_main and card_ability.extra.rolled_count >= card_ability.extra.rolled_req) or context.forcetrigger then
            return {
                xmult = card_ability.extra.xmult,
            }
        end
        if context.after and not context.blueprint and not context.retrigger_joker then
            G.E_MANAGER:add_event(Event({func = function()
                card_ability.extra.rolled_count = 0
            return true end }))
        end
    end,
    in_pool = function(self, args)
        return false
    end,
    loc_vars = function(self, info_queue, card)
        local ret = Sagatro.pip_loc_vars(info_queue, card, {extra = {"xmult", "rolled_req"}})
        return ret
    end,
    joker_display_def = function(JokerDisplay)
        return {
            text = {
                {
                    border_nodes = {
                        { text = "X" },
                        { ref_table = "card.joker_display_values", ref_value = "xmult", retrigger_type = "exp" }
                    }
                }
            },
            calc_function = function(card)
                card.joker_display_values.xmult = 1
                if card.ability.set ~= "sgt_Die" then return end
                local card_ability = card.ability.j_sgt_normal_sice
                local rolled_count = 0
                for _, playing_card in ipairs(G.hand.highlighted) do
                    if playing_card.facing and not (playing_card.facing == 'back') then
                        if playing_card.ability.sgt_undefined then
                        elseif playing_card.ability.sgt_undefined_id then
                            rolled_count = rolled_count + 1
                        end
                    end
                end
                if (card_ability.extra.rolled_count >= card_ability.extra.rolled_req)
                or rolled_count >= card_ability.extra.rolled_req then
                    card.joker_display_values.xmult = card_ability.extra.xmult
                end
            end,
        }
    end,
}

Sagatro.Pip{ -- Whimsical Ace (144)
    key = "whimsical_ace",
    name = "Whimsical Ace",
    artist_credits = {"huycorn"},
    atlas = "die_bodies_n_pips",
    saga_group = "one_more_die",
    pools = { [SAGA_GROUP_POOL.omd] = true },
    pos = { x = 1, y = 1 },
    config = {extra = {mult = 8, base_mult = 8, mult_mod = 4, rr_count = 0, rr_req = 1}},
    attributes = {"mult", "scaling", "reset"},
    rarity = 1,
    cost = 1,
    blueprint_compat = false,
    demicoloncompat = false,
    eternal_compat = false,
    perishable_compat = false,
    pip_index = 1,
    pip_family = "chaotic_mind",
    pip_calculate = function(self, card, context)
        local card_ability = card.ability[self.key]
        if G.GAME.story_mode then
            if context.sgt_undefined_rolls then
                local has_detrimental = false
                for _, v in ipairs(context.rolled_cards) do
                    if v.edition and v.edition.key == "e_sgt_detrimental" then
                        has_detrimental = true
                        break
                    end
                end
                if has_detrimental then
                    SMODS.reset_card(card, {
                        ref_table = card_ability.extra,
                        ref_value = 'mult',
                        reset_value = card_ability.extra.base_mult
                    })
                    return nil, true
                elseif #context.rolled_cards == card_ability.extra.rr_req then
                    SMODS.scale_card(card, {
                        ref_table = card_ability.extra,
                        ref_value = "mult",
                        scalar_value = "mult_mod",
                        no_message = true,
                    })
                    return nil, true
                end
            end
            if context.joker_main then
                return {
                    mult = card_ability.extra.mult,
                }
            end
        else
            if context.sgt_undefined_roll then
                card_ability.extra.rr_count = card_ability.extra.rr_count + 1
                while card_ability.extra.rr_count >= card_ability.extra.rr_req do
                    card_ability.extra.rr_count = card_ability.extra.rr_count - card_ability.extra.rr_req
                    SMODS.scale_card(card, {
                        ref_table = card_ability.extra,
                        ref_value = "mult",
                        scalar_value = "mult_mod",
                        no_message = true,
                    })
                end
                return nil, true
            end
        end
    end,
    loc_vars = function(self, info_queue, card)
        local ret = Sagatro.pip_loc_vars(info_queue, card, {extra = {"mult", "mult_mod", "rr_req", "rr_count"}})
        if G.GAME.story_mode or (G.STAGE == G.STAGES.MAIN_MENU and Sagatro.config.DisableOtherJokers) or card.displaying_save then
            ret.key = self.key.."_storymode"
            info_queue[#info_queue+1] = G.P_CENTERS.e_sgt_detrimental
        else
            info_queue[#info_queue+1] = {set = "Other", key = "sgt_undefined"}
        end
        return ret
    end,
    joker_display_def = function(JokerDisplay)
        return {
            text = {
                { text = "+" },
                { ref_table = "card.joker_display_values", ref_value = "mult", retrigger_type = "mult" }
            },
            text_config = { colour = G.C.MULT },
            calc_function = function(card)
                card.joker_display_values.mult = 0
                if card.ability.set ~= "sgt_Die" then return end
                local card_ability = card.ability.j_sgt_whimsical_ace
                card.joker_display_values.mult = card_ability.extra.mult
            end,
        }
    end,
}

Sagatro.Pip{ -- Addictive Deuce (145)
    key = "addictive_deuce",
    name = "Addictive Deuce",
    artist_credits = {"huycorn"},
    atlas = "die_bodies_n_pips",
    saga_group = "one_more_die",
    pools = { [SAGA_GROUP_POOL.omd] = true },
    pos = { x = 2, y = 1 },
    config = {extra = {mult = 12, base_mult = 12, mult_mod = 6, rr_count = 0, rr_req = 2}},
    attributes = {"mult", "scaling", "reset"},
    rarity = 1,
    cost = 1,
    blueprint_compat = false,
    demicoloncompat = false,
    eternal_compat = false,
    perishable_compat = false,
    pip_index = 2,
    pip_family = "chaotic_mind",
    pip_calculate = function(self, card, context)
        local card_ability = card.ability[self.key]
        if G.GAME.story_mode then
            if context.sgt_undefined_rolls then
                local has_detrimental = false
                for _, v in ipairs(context.rolled_cards) do
                    if v.edition and v.edition.key == "e_sgt_detrimental" then
                        has_detrimental = true
                        break
                    end
                end
                if has_detrimental then
                    SMODS.reset_card(card, {
                        ref_table = card_ability.extra,
                        ref_value = 'mult',
                        reset_value = card_ability.extra.base_mult
                    })
                    return nil, true
                elseif #context.rolled_cards == card_ability.extra.rr_req then
                    SMODS.scale_card(card, {
                        ref_table = card_ability.extra,
                        ref_value = "mult",
                        scalar_value = "mult_mod",
                        no_message = true,
                    })
                    return nil, true
                end
            end
            if context.joker_main then
                return {
                    mult = card_ability.extra.mult,
                }
            end
        else
            if context.sgt_undefined_roll then
                card_ability.extra.rr_count = card_ability.extra.rr_count + 1
                while card_ability.extra.rr_count >= card_ability.extra.rr_req do
                    card_ability.extra.rr_count = card_ability.extra.rr_count - card_ability.extra.rr_req
                    SMODS.scale_card(card, {
                        ref_table = card_ability.extra,
                        ref_value = "mult",
                        scalar_value = "mult_mod",
                        no_message = true,
                    })
                end
                return nil, true
            end
        end
    end,
    loc_vars = function(self, info_queue, card)
        local ret = Sagatro.pip_loc_vars(info_queue, card, {extra = {"mult", "mult_mod", "rr_req", "rr_count"}})
        if G.GAME.story_mode or (G.STAGE == G.STAGES.MAIN_MENU and Sagatro.config.DisableOtherJokers) or card.displaying_save then
            ret.key = self.key.."_storymode"
            info_queue[#info_queue+1] = G.P_CENTERS.e_sgt_detrimental
        else
            info_queue[#info_queue+1] = {set = "Other", key = "sgt_undefined"}
        end
        return ret
    end,
    joker_display_def = function(JokerDisplay)
        return {
            text = {
                { text = "+" },
                { ref_table = "card.joker_display_values", ref_value = "mult", retrigger_type = "mult" }
            },
            text_config = { colour = G.C.MULT },
            calc_function = function(card)
                card.joker_display_values.mult = 0
                if card.ability.set ~= "sgt_Die" then return end
                local card_ability = card.ability.j_sgt_addictive_deuce
                card.joker_display_values.mult = card_ability.extra.mult
            end,
        }
    end,
}

Sagatro.Pip{ -- Manic Trey (146)
    key = "manic_trey",
    name = "Manic Trey",
    artist_credits = {"huycorn"},
    atlas = "die_bodies_n_pips",
    saga_group = "one_more_die",
    pools = { [SAGA_GROUP_POOL.omd] = true },
    pos = { x = 3, y = 1 },
    config = {extra = {mult = 16, base_mult = 16, mult_mod = 8, rr_count = 0, rr_req = 3}},
    attributes = {"mult", "scaling", "reset"},
    rarity = 1,
    cost = 1,
    blueprint_compat = false,
    demicoloncompat = false,
    eternal_compat = false,
    perishable_compat = false,
    pip_index = 3,
    pip_family = "chaotic_mind",
    pip_calculate = function(self, card, context)
        local card_ability = card.ability[self.key]
        if G.GAME.story_mode then
            if context.sgt_undefined_rolls then
                local has_detrimental = false
                for _, v in ipairs(context.rolled_cards) do
                    if v.edition and v.edition.key == "e_sgt_detrimental" then
                        has_detrimental = true
                        break
                    end
                end
                if has_detrimental then
                    SMODS.reset_card(card, {
                        ref_table = card_ability.extra,
                        ref_value = 'mult',
                        reset_value = card_ability.extra.base_mult
                    })
                    return nil, true
                elseif #context.rolled_cards == card_ability.extra.rr_req then
                    SMODS.scale_card(card, {
                        ref_table = card_ability.extra,
                        ref_value = "mult",
                        scalar_value = "mult_mod",
                        no_message = true,
                    })
                    return nil, true
                end
            end
            if context.joker_main then
                return {
                    mult = card_ability.extra.mult,
                }
            end
        else
            if context.sgt_undefined_roll then
                card_ability.extra.rr_count = card_ability.extra.rr_count + 1
                while card_ability.extra.rr_count >= card_ability.extra.rr_req do
                    card_ability.extra.rr_count = card_ability.extra.rr_count - card_ability.extra.rr_req
                    SMODS.scale_card(card, {
                        ref_table = card_ability.extra,
                        ref_value = "mult",
                        scalar_value = "mult_mod",
                        no_message = true,
                    })
                end
                return nil, true
            end
        end
    end,
    loc_vars = function(self, info_queue, card)
        local ret = Sagatro.pip_loc_vars(info_queue, card, {extra = {"mult", "mult_mod", "rr_req", "rr_count"}})
        if G.GAME.story_mode or (G.STAGE == G.STAGES.MAIN_MENU and Sagatro.config.DisableOtherJokers) or card.displaying_save then
            ret.key = self.key.."_storymode"
            info_queue[#info_queue+1] = G.P_CENTERS.e_sgt_detrimental
        else
            info_queue[#info_queue+1] = {set = "Other", key = "sgt_undefined"}
        end
        return ret
    end,
    joker_display_def = function(JokerDisplay)
        return {
            text = {
                { text = "+" },
                { ref_table = "card.joker_display_values", ref_value = "mult", retrigger_type = "mult" }
            },
            text_config = { colour = G.C.MULT },
            calc_function = function(card)
                card.joker_display_values.mult = 0
                if card.ability.set ~= "sgt_Die" then return end
                local card_ability = card.ability.j_sgt_manic_trey
                card.joker_display_values.mult = card_ability.extra.mult
            end,
        }
    end,
}

Sagatro.Pip{ -- Psychotic Cater (147)
    key = "psychotic_cater",
    name = "Psychotic Cater",
    artist_credits = {"huycorn"},
    atlas = "die_bodies_n_pips",
    saga_group = "one_more_die",
    pools = { [SAGA_GROUP_POOL.omd] = true },
    pos = { x = 4, y = 1 },
    config = {extra = {xmult_mod = 1, max_xmult = 4, undefined_count = 0}},
    attributes = {"xmult"},
    rarity = 2,
    cost = 2,
    blueprint_compat = false,
    demicoloncompat = false,
    eternal_compat = false,
    perishable_compat = false,
    pip_index = 4,
    pip_family = "chaotic_mind",
    pip_calculate = function(self, card, context)
        local card_ability = card.ability[self.key]
        if context.sgt_played_cards and not context.blueprint and not context.retrigger_joker and not context.forcetrigger then
            for i = 1, #context.sgt_played_cards do
                if context.sgt_played_cards[i].ability.sgt_undefined then
                    card_ability.extra.undefined_count = card_ability.extra.undefined_count + 1
                end
            end
        end
        if context.joker_main and card_ability.extra.undefined_count > 1 then
            return {
                xmult = math.min(card_ability.extra.undefined_count*card_ability.extra.xmult_mod, card_ability.extra.max_xmult),
            }
        end
        if context.after and not context.blueprint and not context.retrigger_joker then
            G.E_MANAGER:add_event(Event({func = function()
                card_ability.extra.undefined_count = 0
            return true end }))
        end
    end,
    loc_vars = function(self, info_queue, card)
        local ret = Sagatro.pip_loc_vars(info_queue, card, {extra = {"xmult_mod", "max_xmult"}})
        info_queue[#info_queue+1] = {set = "Other", key = "sgt_undefined"}
        return ret
    end,
    joker_display_def = function(JokerDisplay)
        return {
            text = {
                {
                    border_nodes = {
                        { text = "X" },
                        { ref_table = "card.joker_display_values", ref_value = "xmult", retrigger_type = "exp" }
                    }
                }
            },
            calc_function = function(card)
                card.joker_display_values.xmult = 1
                if card.ability.set ~= "sgt_Die" then return end
                local card_ability = card.ability.j_sgt_psychotic_cater
                local count = 0
                for _, playing_card in ipairs(G.hand.highlighted) do
                    if playing_card.facing and not (playing_card.facing == 'back')
                    and playing_card.ability.sgt_undefined then
                        count = count + 1
                    end
                end
                if (card_ability.extra.undefined_count > 1) or count > 1 then
                    card.joker_display_values.xmult =
                    math.min((next(G.play.cards) and card_ability.extra.undefined_count or count)*card_ability.extra.xmult_mod, card_ability.extra.max_xmult)
                end
            end,
        }
    end,
}

Sagatro.Pip{ -- Nightmarish Five (148)
    key = "nightmarish_five",
    name = "Nightmarish Five",
    artist_credits = {"huycorn"},
    atlas = "die_bodies_n_pips",
    saga_group = "one_more_die",
    pools = { [SAGA_GROUP_POOL.omd] = true },
    pos = { x = 5, y = 1 },
    config = {extra = {xmult_mod = 1, sanity = 1, hand_discard_sum = 5, card_count = 0}},
    attributes = {"xmult"},
    rarity = 2,
    cost = 2,
    blueprint_compat = false,
    demicoloncompat = false,
    eternal_compat = false,
    perishable_compat = false,
    pip_index = 5,
    pip_family = "chaotic_mind",
    pip_calculate = function(self, card, context)
        local card_ability = card.ability[self.key]
        if context.sgt_played_cards and not context.blueprint and not context.retrigger_joker and not context.forcetrigger then
            card_ability.extra.card_count = #context.sgt_played_cards
        end
        if context.joker_main and card_ability.extra.card_count > 1 then
            if G.GAME.story_mode then
                local dice_machine = SMODS.find_card("j_sgt_dice_roller", true)[1]
                if dice_machine and dice_machine.ability.immutable.sanity == card_ability.immutable.sanity then
                    return {
                        xmult = card_ability.extra.card_count*card_ability.extra.xmult_mod,
                    }
                end
            elseif G.GAME.current_round.hands_left + G.GAME.current_round.discards_left == card_ability.extra.hand_discard_sum then
                return {
                    xmult = card_ability.extra.card_count*card_ability.extra.xmult_mod,
                }
            end
        end
        if context.after and not context.blueprint and not context.retrigger_joker then
            G.E_MANAGER:add_event(Event({func = function()
                card_ability.extra.card_count = 0
            return true end }))
        end
    end,
    loc_vars = function(self, info_queue, card)
        local ret = Sagatro.pip_loc_vars(info_queue, card, {extra = {"xmult_mod", "sanity", "hand_discard_sum"}})
        if G.GAME.story_mode or (G.STAGE == G.STAGES.MAIN_MENU and Sagatro.config.DisableOtherJokers) or card.displaying_save then
            ret.key = self.key.."_storymode"
        end
        return ret
    end,
    joker_display_def = function(JokerDisplay)
        return {
            text = {
                {
                    border_nodes = {
                        { text = "X" },
                        { ref_table = "card.joker_display_values", ref_value = "xmult", retrigger_type = "exp" }
                    }
                }
            },
            calc_function = function(card)
                card.joker_display_values.xmult = 1
                if card.ability.set ~= "sgt_Die" then return end
                local card_ability = card.ability.j_sgt_nightmarish_five
                local count = 0
                for _, playing_card in ipairs(G.hand.highlighted) do
                    if playing_card.facing and not (playing_card.facing == 'back') then
                        count = count + 1
                    end
                end
                if (card_ability.extra.card_count > 1) or count > 1 then
                    if G.GAME.story_mode then
                        local dice_machine = SMODS.find_card("j_sgt_dice_roller", true)[1]
                        if dice_machine and dice_machine.ability.immutable.sanity == card_ability.immutable.sanity then
                            card.joker_display_values.xmult =
                            (next(G.play.cards) and card_ability.extra.card_count or count)*card_ability.extra.xmult_mod
                        end
                    elseif G.GAME.current_round.hands_left + G.GAME.current_round.discards_left == card_ability.extra.hand_discard_sum then
                        card.joker_display_values.xmult =
                        (next(G.play.cards) and card_ability.extra.card_count or count)*card_ability.extra.xmult_mod
                    end
                end
            end,
        }
    end,
}

Sagatro.Pip{ -- Chaotic Sice (149)
    key = "chaotic_sice",
    name = "Chaotic Sice",
    artist_credits = {"huycorn"},
    atlas = "die_bodies_n_pips",
    saga_group = "one_more_die",
    pools = { [SAGA_GROUP_POOL.omd] = true },
    pos = { x = 6, y = 1 },
    config = {extra = {dc_xmult_mod = 1.5, mc_xmult_mod = 1.25, detrimental_count = 0, modified_count = 0}},
    attributes = {"xmult", "enhancements", "editions", "seals"},
    rarity = 3,
    cost = 3,
    blueprint_compat = false,
    demicoloncompat = false,
    eternal_compat = false,
    perishable_compat = false,
    pip_index = 6,
    pip_family = "chaotic_mind",
    pip_calculate = function(self, card, context)
        local card_ability = card.ability[self.key]
        if G.GAME.story_mode then
            if context.before and not context.blueprint and not context.retrigger_joker and not context.forcetrigger then
                for _, v in ipairs(context.full_hand) do
                    if v.edition and v.edition.key == "e_sgt_detrimental" then
                        card_ability.extra.detrimental_count = card_ability.extra.detrimental_count + 1
                    end
                end
            end
            if context.joker_main and card_ability.extra.detrimental_count > 0 then
                return {
                    xmult = card_ability.extra.detrimental_count*card_ability.extra.dc_xmult_mod,
                }
            end
            if context.after and not context.blueprint and not context.retrigger_joker then
                G.E_MANAGER:add_event(Event({func = function()
                    card_ability.extra.detrimental_count = 0
                return true end }))
            end
        else
            if context.before and not context.blueprint and not context.retrigger_joker and not context.forcetrigger then
                for _, v in ipairs(context.full_hand) do
                    if next(SMODS.get_enhancements(v)) or v.edition or v.seal then
                        card_ability.extra.modified_count = card_ability.extra.modified_count + 1
                    end
                end
            end
            if context.joker_main and card_ability.extra.modified_count > 0 then
                return {
                    xmult = card_ability.extra.modified_count*card_ability.extra.mc_xmult_mod,
                }
            end
            if context.after and not context.blueprint and not context.retrigger_joker then
                G.E_MANAGER:add_event(Event({func = function()
                    card_ability.extra.modified_count = 0
                return true end }))
            end
        end
    end,
    loc_vars = function(self, info_queue, card)
        local ret = Sagatro.pip_loc_vars(info_queue, card, {extra = {"dc_xmult_mod", "mc_xmult_mod"}})
        if G.GAME.story_mode or (G.STAGE == G.STAGES.MAIN_MENU and Sagatro.config.DisableOtherJokers) or card.displaying_save then
            ret.key = self.key.."_storymode"
            info_queue[#info_queue+1] = G.P_CENTERS.e_sgt_detrimental
        end
        return ret
    end,
    joker_display_def = function(JokerDisplay)
        return {
            text = {
                {
                    border_nodes = {
                        { text = "X" },
                        { ref_table = "card.joker_display_values", ref_value = "xmult", retrigger_type = "exp" }
                    }
                }
            },
            calc_function = function(card)
                card.joker_display_values.xmult = 1
                if card.ability.set ~= "sgt_Die" then return end
                local card_ability = card.ability.j_sgt_chaotic_sice
                local count = 0
                for _, playing_card in ipairs(G.hand.highlighted) do
                    if playing_card.facing and not (playing_card.facing == 'back')
                    and (G.GAME.story_mode and playing_card.edition and playing_card.edition.key == "e_sgt_detrimental"
                    or (not G.GAME.story_mode and (next(SMODS.get_enhancements(playing_card))
                    or playing_card.edition or playing_card.seal))) then
                        count = count + 1
                    end
                end
                if ((G.GAME.story_mode and card_ability.extra.detrimental_count or card_ability.extra.modified_count) > 0) or count > 0 then
                    if G.GAME.story_mode then
                        card.joker_display_values.xmult =
                        (next(G.play.cards) and card_ability.extra.detrimental_count or count)*card_ability.extra.dc_xmult_mod
                    else
                        card.joker_display_values.xmult =
                        (next(G.play.cards) and card_ability.extra.modified_count or count)*card_ability.extra.mc_xmult_mod
                    end
                end
            end,
        }
    end,
}

Sagatro.Pip{ -- Resolute Ace (150)
    key = "resolute_ace",
    name = "Resolute Ace",
    artist_credits = {"huycorn"},
    atlas = "die_bodies_n_pips",
    saga_group = "one_more_die",
    pools = { [SAGA_GROUP_POOL.omd] = true },
    pos = { x = 1, y = 2 },
    config = {extra = {chips = 80, score_count = 1}},
    attributes = {"chips"},
    rarity = 1,
    cost = 1,
    blueprint_compat = false,
    demicoloncompat = false,
    eternal_compat = false,
    perishable_compat = false,
    pip_index = 1,
    pip_family = "calm_mind",
    pip_calculate = function(self, card, context)
        local card_ability = card.ability[self.key]
        if context.joker_main and #context.scoring_hand == math.floor(card_ability.extra.score_count) then
            return {
                chip_mod = card_ability.extra.chips,
                message = localize{type = 'variable', key = 'a_chips', vars = {card_ability.extra.chips}},
            }
        end
    end,
    loc_vars = function(self, info_queue, card)
        local ret = Sagatro.pip_loc_vars(info_queue, card, {extra = {"chips"}})
        local card_ability = card.ability[self.key] or card.ability
        table.insert(ret.vars, math.floor(card_ability.extra.score_count))
        return ret
    end,
    joker_display_def = function(JokerDisplay)
        return {
            text = {
                { text = "+" },
                { ref_table = "card.joker_display_values", ref_value = "chips", retrigger_type = "mult" }
            },
            text_config = { colour = G.C.CHIPS },
            calc_function = function(card)
                card.joker_display_values.chips = 0
                if card.ability.set ~= "sgt_Die" then return end
                local card_ability = card.ability.j_sgt_resolute_ace
                local text, _, scoring_hand = JokerDisplay.evaluate_hand()
                if text ~= 'Unknown' and #scoring_hand == math.floor(card_ability.extra.score_count) then
                    card.joker_display_values.chips = card_ability.extra.chips
                end
            end,
        }
    end,
}

Sagatro.Pip{ -- Sober Deuce (151)
    key = "sober_deuce",
    name = "Sober Deuce",
    artist_credits = {"huycorn"},
    atlas = "die_bodies_n_pips",
    saga_group = "one_more_die",
    pools = { [SAGA_GROUP_POOL.omd] = true },
    pos = { x = 2, y = 2 },
    config = {extra = {chips = 65, score_count = 2}},
    attributes = {"chips"},
    rarity = 1,
    cost = 1,
    blueprint_compat = false,
    demicoloncompat = false,
    eternal_compat = false,
    perishable_compat = false,
    pip_index = 2,
    pip_family = "calm_mind",
    pip_calculate = function(self, card, context)
        local card_ability = card.ability[self.key]
        if context.joker_main and #context.scoring_hand == math.floor(card_ability.extra.score_count) then
            return {
                chip_mod = card_ability.extra.chips,
                message = localize{type = 'variable', key = 'a_chips', vars = {card_ability.extra.chips}},
            }
        end
    end,
    loc_vars = function(self, info_queue, card)
        local ret = Sagatro.pip_loc_vars(info_queue, card, {extra = {"chips"}})
        local card_ability = card.ability[self.key] or card.ability
        table.insert(ret.vars, math.floor(card_ability.extra.score_count))
        return ret
    end,
    joker_display_def = function(JokerDisplay)
        return {
            text = {
                { text = "+" },
                { ref_table = "card.joker_display_values", ref_value = "chips", retrigger_type = "mult" }
            },
            text_config = { colour = G.C.CHIPS },
            calc_function = function(card)
                card.joker_display_values.chips = 0
                if card.ability.set ~= "sgt_Die" then return end
                local card_ability = card.ability.j_sgt_sober_deuce
                local text, _, scoring_hand = JokerDisplay.evaluate_hand()
                if text ~= 'Unknown' and #scoring_hand == math.floor(card_ability.extra.score_count) then
                    card.joker_display_values.chips = card_ability.extra.chips
                end
            end,
        }
    end,
}

Sagatro.Pip{ -- Serene Trey (152)
    key = "serene_trey",
    name = "Serene Trey",
    artist_credits = {"huycorn"},
    atlas = "die_bodies_n_pips",
    saga_group = "one_more_die",
    pools = { [SAGA_GROUP_POOL.omd] = true },
    pos = { x = 3, y = 2 },
    config = {extra = {chips = 50, score_count = 3}},
    attributes = {"chips"},
    rarity = 1,
    cost = 1,
    blueprint_compat = false,
    demicoloncompat = false,
    eternal_compat = false,
    perishable_compat = false,
    pip_index = 3,
    pip_family = "calm_mind",
    pip_calculate = function(self, card, context)
        local card_ability = card.ability[self.key]
        if context.joker_main and #context.scoring_hand == math.floor(card_ability.extra.score_count) then
            return {
                chip_mod = card_ability.extra.chips,
                message = localize{type = 'variable', key = 'a_chips', vars = {card_ability.extra.chips}},
            }
        end
    end,
    loc_vars = function(self, info_queue, card)
        local ret = Sagatro.pip_loc_vars(info_queue, card, {extra = {"chips"}})
        local card_ability = card.ability[self.key] or card.ability
        table.insert(ret.vars, math.floor(card_ability.extra.score_count))
        return ret
    end,
    joker_display_def = function(JokerDisplay)
        return {
            text = {
                { text = "+" },
                { ref_table = "card.joker_display_values", ref_value = "chips", retrigger_type = "mult" }
            },
            text_config = { colour = G.C.CHIPS },
            calc_function = function(card)
                card.joker_display_values.chips = 0
                if card.ability.set ~= "sgt_Die" then return end
                local card_ability = card.ability.j_sgt_serene_trey
                local text, _, scoring_hand = JokerDisplay.evaluate_hand()
                if text ~= 'Unknown' and #scoring_hand == math.floor(card_ability.extra.score_count) then
                    card.joker_display_values.chips = card_ability.extra.chips
                end
            end,
        }
    end,
}

Sagatro.Pip{ -- Lucid Cater (153)
    key = "lucid_cater",
    name = "Lucid Cater",
    artist_credits = {"huycorn"},
    atlas = "die_bodies_n_pips",
    saga_group = "one_more_die",
    pools = { [SAGA_GROUP_POOL.omd] = true },
    pos = { x = 4, y = 2 },
    config = {extra = {amount = 4, xchip_mod = 0.1}},
    attributes = {"perma_bonus", "modify_card", "xchips"},
    rarity = 2,
    cost = 2,
    blueprint_compat = false,
    demicoloncompat = false,
    eternal_compat = false,
    perishable_compat = false,
    pip_index = 4,
    pip_family = "calm_mind",
    pip_calculate = function(self, card, context)
        local card_ability = card.ability[self.key]
        if context.end_of_round and context.main_eval and not context.blueprint and not context.retrigger_joker then
            local selected_cards = Sagatro.random_select("lucid_cater", G.hand, card_ability.extra.amount)
            for _, v in ipairs(selected_cards) do
                v.ability.perma_x_chips = v.ability.perma_x_chips + card_ability.extra.xchip_mod
                v:juice_up()
            end
            return {
                message = localize("k_upgrade_ex"),
            }
        end
    end,
    loc_vars = function(self, info_queue, card)
        local ret = Sagatro.pip_loc_vars(info_queue, card, {extra = {"amount", "xchip_mod"}})
        return ret
    end,
}

Sagatro.Pip{ -- Enlightened Five (154)
    key = "enlightened_five",
    name = "Enlightened Five",
    artist_credits = {"huycorn"},
    atlas = "die_bodies_n_pips",
    saga_group = "one_more_die",
    pools = { [SAGA_GROUP_POOL.omd] = true },
    pos = { x = 5, y = 2 },
    config = {extra = {retriggers = 2}},
    attributes = {"retrigger"},
    rarity = 2,
    cost = 2,
    blueprint_compat = false,
    demicoloncompat = false,
    eternal_compat = false,
    perishable_compat = false,
    pip_index = 5,
    pip_family = "calm_mind",
    pip_calculate = function(self, card, context)
        local card_ability = card.ability[self.key]
        if context.repetition and context.cardarea == G.play then
            local temp = context.other_card
            if temp:get_id() == 5 then
                return {
                    repetitions = card_ability.extra.retriggers,
                }
            end
        end
    end,
    loc_vars = function(self, info_queue, card)
        local ret = Sagatro.pip_loc_vars(info_queue, card, {extra = {"retriggers"}})
        return ret
    end,
    joker_display_def = function(JokerDisplay)
        return {
            retrigger_function = function(playing_card, scoring_hand, held_in_hand, joker_card)
                if held_in_hand then return 0 end
                if context.die.ability.set ~= "sgt_Die" then return 0 end
                local card_ability = joker_card.ability.j_sgt_enlightened_five
                return playing_card:get_id() == 5 and card_ability.extra.retriggers*JokerDisplay.calculate_joker_triggers(joker_card) or 0
            end,
        }
    end,
}

Sagatro.Pip{ -- Transcendent Sice (155)
    key = "transcendent_sice",
    name = "Transcendent Sice",
    artist_credits = {"huycorn"},
    atlas = "die_bodies_n_pips",
    saga_group = "one_more_die",
    pools = { [SAGA_GROUP_POOL.omd] = true },
    pos = { x = 6, y = 2 },
    config = {extra = {odds = 2, rank = "6"}},
    attributes = {"generation", "tarot", "chance", "rank", "six"},
    rarity = 3,
    cost = 3,
    blueprint_compat = false,
    demicoloncompat = false,
    eternal_compat = false,
    perishable_compat = false,
    pip_index = 6,
    pip_family = "calm_mind",
    pip_calculate = function(self, card, context)
        local card_ability = card.ability[self.key]
        if context.sgt_undefined_roll and context.new_rank == card_ability.extra.rank then
            if SMODS.pseudorandom_probability(card, "transcendent_sice_tarot", 1, card_ability.extra.odds, "transcendent_sice") then
                if #G.consumeables.cards + G.GAME.consumeable_buffer < G.consumeables.config.card_limit then
                    G.GAME.consumeable_buffer = G.GAME.consumeable_buffer + 1
                    G.E_MANAGER:add_event(Event({
                        func = function()
                            assert(SMODS.add_card({
                                set = "Tarot",
                                key_append = "transcendent_sice",
                            }))
                            G.GAME.consumeable_buffer = 0
                            return true
                        end
                    }))
                    return {
                        message = localize('k_plus_tarot'),
                        colour = G.C.SECONDARY_SET.Tarot,
                        card = card
                    }
                end
            end
        end
    end,
    loc_vars = function(self, info_queue, card)
        local ret = Sagatro.pip_loc_vars(info_queue, card)
        local card_ability = card.ability[self.key] or card.ability
        local n, d = SMODS.get_probability_vars(card, 1, card_ability.extra.odds, "transcendent_sice")
        table.insert(ret.vars, n)
        table.insert(ret.vars, d)
        return ret
    end,
    joker_display_def = function(JokerDisplay)
        return {
            extra = {
                {
                    { text = "(" },
                    { ref_table = "card.joker_display_values", ref_value = "odds" },
                    { text = ")" },
                }
            },
            extra_config = { colour = G.C.GREEN, scale = 0.3 },
            reminder_text = {
                { text = "(" },
                { ref_table = "card.joker_display_values", ref_value = "rank" },
                { text = ")" },
            },
            calc_function = function(card)
                card.joker_display_values.odds = localize { type = 'variable', key = "jdis_odds", vars = { 0, 0 } }
                card.joker_display_values.rank = ""
                if card.ability.set ~= "sgt_Die" then return end
                local card_ability = card.ability.j_sgt_transcendent_sice
                card.joker_display_values.odds = localize { type = 'variable', key = "jdis_odds", vars = { SMODS.get_probability_vars(card, 1, card_ability.extra.odds, "transcendent_sice") } }
                card.joker_display_values.rank = card_ability.extra.rank
            end,
        }
    end,
}

Sagatro.Pip{ -- The Mouth (156)
    key = "the_mouth",
    name = "The Mouth",
    artist_credits = {"huycorn"},
    atlas = "die_bodies_n_pips",
    saga_group = "one_more_die",
    pools = { [SAGA_GROUP_POOL.omd] = true },
    pos = { x = 6, y = 3 },
    config = {extra = {money = 3}},
    attributes = {"economy", "destroy_card"},
    rarity = 2,
    cost = 2,
    blueprint_compat = false,
    demicoloncompat = false,
    eternal_compat = false,
    perishable_compat = false,
    pip_index = 1,
    pip_calculate = function(self, card, context)
        local card_ability = card.ability[self.key]
        if context.first_hand_drawn then
            if not context.blueprint then
                local eval = function() return G.GAME.current_round.hands_played == 0 and not G.RESET_JIGGLES and Sagatro.get_current_pip(card) == self.key end
                juice_card_until(card, eval, true)
            end
        end
        if context.destroy_card and context.cardarea == G.play and not context.blueprint and not context.retrigger_joker then
            if #context.full_hand == 1 and G.GAME.current_round.hands_played == 0 then
                return {remove = true}
            end
        end
        if context.after and not context.blueprint and not context.retrigger_joker then
            if #context.full_hand == 1 and G.GAME.current_round.hands_played == 0 then
                G.GAME.dollar_buffer = (G.GAME.dollar_buffer or 0) + card_ability.extra.money
                if not (Talisman and Talisman.config_file.disable_anims) then G.E_MANAGER:add_event(Event({func = (function() G.GAME.dollar_buffer = 0; return true end)})) else G.GAME.dollar_buffer = 0 end
                return {
                    dollars = card_ability.extra.money
                }
            end
        end
    end,
    loc_vars = function(self, info_queue, card)
        local ret = Sagatro.pip_loc_vars(info_queue, card, {extra = {"money"}})
        ret.vars.colours = { G.C.SKIN }
        return ret
    end,
    joker_display_def = function(JokerDisplay)
        return {
            text = {
                { ref_table = "card.joker_display_values", ref_value = "dollars", colour = G.C.GOLD, retrigger_type = "mult" },
            },
            reminder_text = {
                { text = "(", colour = G.C.UI.TEXT_INACTIVE },
                { ref_table = "card.joker_display_values", ref_value = "active_text" },
                { text = ")", colour = G.C.UI.TEXT_INACTIVE },
            },
            calc_function = function(card)
                card.joker_display_values.dollars = "-"
                card.joker_display_values.active = false
                card.joker_display_values.active_text = localize("jdis_inactive")
                if card.ability.set ~= "sgt_Die" then return end
                local card_ability = card.ability.j_sgt_the_mouth
                local in_blind = G.GAME.blind and G.GAME.blind.in_blind or G.STATE == G.STATES.SELECTING_HAND or
                G.STATE == G.STATES.HAND_PLAYED or G.STATE == G.STATES.DRAW_TO_HAND
                local highlighted = in_blind and G.hand and G.hand.highlighted or {}
                local is_the_mouth_play = #highlighted == 1
                card.joker_display_values.active = in_blind and G.GAME.current_round.hands_played == 0
                card.joker_display_values.is_active = card.joker_display_values.active
                card.joker_display_values.active_text = card.joker_display_values.active
                and localize("jdis_active") or localize("jdis_inactive")
                card.joker_display_values.dollars = card.joker_display_values.active
                and ("+$"..(is_the_mouth_play and JokerDisplay.number_format(card_ability.extra.money) or 0)) or "-"
            end,
            style_function = function(card, text, reminder_text, extra)
                if text and text.children and text.children[1] then
                    text.children[1].config.colour = card.joker_display_values.is_active
                    and G.C.GOLD or G.C.UI.TEXT_INACTIVE
                end
                if reminder_text and reminder_text.children and reminder_text.children[2] then
                    reminder_text.children[2].config.colour = card.joker_display_values.is_active
                    and G.C.GREEN or G.C.UI.TEXT_INACTIVE
                end
                return false
            end,
        }
    end,
}

Sagatro.Pip{ -- The Eyes (157)
    key = "the_eyes",
    name = "The Eyes",
    artist_credits = {"huycorn"},
    atlas = "die_bodies_n_pips",
    saga_group = "one_more_die",
    pools = { [SAGA_GROUP_POOL.omd] = true },
    pos = { x = 5, y = 3 },
    config = {extra = {triggered = false, odds = 6}},
    attributes = {"chance", "modify_card"},
    rarity = 2,
    cost = 2,
    blueprint_compat = false,
    demicoloncompat = false,
    eternal_compat = false,
    perishable_compat = false,
    pip_index = 2,
    pip_calculate = function(self, card, context)
        local card_ability = card.ability[self.key]
        if context.first_hand_drawn then
            if not context.blueprint then
                local eval = function() return G.GAME.current_round.hands_played == 0 and not G.RESET_JIGGLES and Sagatro.get_current_pip(card) == self.key end
                juice_card_until(card, eval, true)
            end
        end
        if context.sgt_mod_undefined_roll and card_ability.extra.triggered then
            return {
                sgt_undefined_roll = {
                    rank = card_ability.extra.target_rank,
                    suit = card_ability.extra.target_suit,
                }
            }
        end
        if context.before and not context.blueprint and not context.retrigger_joker and #context.full_hand == 1
        and not (SMODS.has_no_rank(context.full_hand[1]) or SMODS.has_no_suit(context.full_hand[1]))
        and G.GAME.current_round.hands_played == 0 then
            if SMODS.pseudorandom_probability(card, "the_eyes_transform", 1, card_ability.extra.odds) then
                card_ability.extra.triggered = true
                card_ability.extra.target_rank = context.full_hand[1].base.value
                card_ability.extra.target_suit = context.full_hand[1].base.suit
                local undefined_cards = {}
                for _, v in ipairs(G.playing_cards) do
                    if v.ability.sgt_undefined then
                        table.insert(undefined_cards, v)
                    end
                end
                table.sort(undefined_cards, function (a, b) return a.T.x < b.T.x end)
                Sagatro.mass_resolve_undefined(undefined_cards, nil, true, true, nil, true)
                return {
                    message = localize("k_gaze_ex"),
                }
            end
        end
        if context.after and not context.blueprint and not context.retrigger_joker then
            G.E_MANAGER:add_event(Event({func = function()
                card_ability.extra.triggered = false
                card_ability.extra.target_rank = nil
                card_ability.extra.target_suit = nil
            return true end}))
        end
    end,
    loc_vars = function(self, info_queue, card)
        local ret = Sagatro.pip_loc_vars(info_queue, card)
        info_queue[#info_queue+1] = {set = "Other", key = "sgt_undefined"}
        local card_ability = card.ability[self.key] or card.ability
        local n, d = SMODS.get_probability_vars(card, 1, card_ability.extra.odds, "the_eyes_transform")
        table.insert(ret.vars, n)
        table.insert(ret.vars, d)
        ret.vars.colours = { G.C.SKIN }
        return ret
    end,
    joker_display_def = function(JokerDisplay)
        return {
            extra = {
                {
                    { text = "(" },
                    { ref_table = "card.joker_display_values", ref_value = "odds" },
                    { text = ")" },
                }
            },
            extra_config = { colour = G.C.GREEN, scale = 0.3 },
            calc_function = function(card)
                card.joker_display_values.odds = localize { type = 'variable', key = "jdis_odds", vars = { 0, 0 } }
                if card.ability.set ~= "sgt_Die" then return end
                local card_ability = card.ability.j_sgt_the_eyes
                card.joker_display_values.odds = localize { type = 'variable', key = "jdis_odds", vars = { SMODS.get_probability_vars(card, 1, card_ability.extra.odds, "the_eyes_transform") } }
            end,
        }
    end,
}

Sagatro.Pip{ -- The Nose (158)
    key = "the_nose",
    name = "The Nose",
    artist_credits = {"huycorn"},
    atlas = "die_bodies_n_pips",
    saga_group = "one_more_die",
    pools = { [SAGA_GROUP_POOL.omd] = true },
    pos = { x = 4, y = 3 },
    config = {extra = {}},
    attributes = {"mod_chance"},
    rarity = 2,
    cost = 2,
    blueprint_compat = false,
    demicoloncompat = false,
    eternal_compat = false,
    perishable_compat = false,
    pip_index = 1,
    pip_calculate = function(self, card, context)
        local card_ability = card.ability[self.key]
        if G.GAME.story_mode then
            if context.mod_probability and not context.blueprint and context.identifier == "detrimental_roll" then
                return {denominator = context.denominator*2}
            end
        else
        end
    end,
    loc_vars = function(self, info_queue, card)
        local ret = Sagatro.pip_loc_vars(info_queue, card)
        if G.GAME.story_mode or (G.STAGE == G.STAGES.MAIN_MENU and Sagatro.config.DisableOtherJokers) or card.displaying_save then
            ret.key = self.key.."_storymode"
        end
        info_queue[#info_queue+1] = G.P_CENTERS.e_sgt_detrimental
        ret.vars.colours = { G.C.SKIN }
        return ret
    end,
}

Sagatro.Pip{ -- The Lips (159)
    key = "the_lips",
    name = "The Lips",
    artist_credits = {"huycorn"},
    atlas = "die_bodies_n_pips",
    saga_group = "one_more_die",
    pools = { [SAGA_GROUP_POOL.omd] = true },
    pos = { x = 3, y = 3 },
    config = {extra = {xmult = 1, xmult_mod = 0.5}},
    attributes = {"xmult", "scaling", "tarot"},
    rarity = 2,
    cost = 2,
    blueprint_compat = false,
    demicoloncompat = false,
    eternal_compat = false,
    perishable_compat = false,
    pip_index = 2,
    pip_calculate = function(self, card, context)
        local card_ability = card.ability[self.key]
        if context.using_consumeable and context.consumeable.config.center_key == "c_lovers" and not context.blueprint then
            SMODS.scale_card(card, {
                ref_table = card_ability.extra,
                ref_value = "xmult",
                scalar_value = "xmult_mod",
            })
            return nil, true
        end
        if context.joker_main and card_ability.extra.xmult > 1 then
            return {
                xmult = card_ability.extra.xmult,
            }
        end
    end,
    loc_vars = function(self, info_queue, card)
        local ret = Sagatro.pip_loc_vars(info_queue, card, {extra = {"xmult", "xmult_mod"}})
        table.insert(ret.vars, localize{type = 'name_text', set = "Tarot", key = "c_lovers", nodes = {}})
        info_queue[#info_queue+1] = G.P_CENTERS.c_lovers
        ret.vars.colours = { G.C.SKIN }
        return ret
    end,
    joker_display_def = function(JokerDisplay)
        return {
            text = {
                {
                    border_nodes = {
                        { text = "X" },
                        { ref_table = "card.joker_display_values", ref_value = "xmult", retrigger_type = "exp" }
                    }
                }
            },
            reminder_text = {
                { text = "(" },
                { ref_table = "card.joker_display_values", ref_value = "localized_text", colour = G.C.ORANGE },
                { text = ")" },
            },
            calc_function = function(card)
                card.joker_display_values.xmult = 1
                card.joker_display_values.localized_text = localize { type = 'name_text', set = "Tarot", key = "c_lovers", nodes = {} }
                if card.ability.set ~= "sgt_Die" then return end
                local card_ability = card.ability.j_sgt_the_lips
                card.joker_display_values.xmult = card_ability.extra.xmult
            end
        }
    end,
}

Sagatro.Pip{ -- The Teeth (160)
    key = "the_teeth",
    name = "The Teeth",
    artist_credits = {"huycorn"},
    atlas = "die_bodies_n_pips",
    saga_group = "one_more_die",
    pools = { [SAGA_GROUP_POOL.omd] = true },
    pos = { x = 2, y = 3 },
    config = {extra = {odds = 6}},
    attributes = {"rank", "modify_card", "chance"},
    rarity = 3,
    cost = 3,
    blueprint_compat = false,
    demicoloncompat = false,
    eternal_compat = false,
    perishable_compat = false,
    pip_index = 6,
    pip_calculate = function(self, card, context)
        local card_ability = card.ability[self.key]
        if context.sgt_mod_undefined_rolls and SMODS.pseudorandom_probability(card, "the_teeth", 1, card_ability.extra.odds) then
            return {
                message = localize("k_hit_ex"),
                sgt_undefined_roll = {
                    rank = pseudorandom_element(SMODS.Ranks, pseudoseed("the_teeth_random_rank")).key,
                }
            }
        end
    end,
    loc_vars = function(self, info_queue, card)
        local ret = Sagatro.pip_loc_vars(info_queue, card)
        local card_ability = card.ability[self.key] or card.ability
        local n, d = SMODS.get_probability_vars(card, 1, card_ability.extra.odds, "the_teeth")
        table.insert(ret.vars, n)
        table.insert(ret.vars, d)
        ret.vars.colours = { G.C.SKIN }
        return ret
    end,
    joker_display_def = function(JokerDisplay)
        return {
            extra = {
                {
                    { text = "(" },
                    { ref_table = "card.joker_display_values", ref_value = "odds" },
                    { text = ")" },
                }
            },
            extra_config = { colour = G.C.GREEN, scale = 0.3 },
            calc_function = function(card)
                card.joker_display_values.odds = localize { type = 'variable', key = "jdis_odds", vars = { 0, 0 } }
                if card.ability.set ~= "sgt_Die" then return end
                local card_ability = card.ability.j_sgt_the_teeth
                local numerator, denominator = SMODS.get_probability_vars(card, 1, card_ability.extra.odds, "the_teeth")
                card.joker_display_values.odds = localize { type = 'variable', key = "jdis_odds", vars = { numerator, denominator } }
            end
        }
    end,
}

Sagatro.Pip{ -- The Tongue (161)
    key = "the_tongue",
    name = "The Tongue",
    artist_credits = {"huycorn"},
    atlas = "die_bodies_n_pips",
    saga_group = "one_more_die",
    pools = { [SAGA_GROUP_POOL.omd] = true },
    pos = { x = 1, y = 3 },
    config = {extra = {odds = 6}},
    attributes = {"suit", "modify_card", "chance"},
    rarity = 2,
    cost = 2,
    blueprint_compat = false,
    demicoloncompat = false,
    eternal_compat = false,
    perishable_compat = false,
    pip_index = 1,
    pip_calculate = function(self, card, context)
        local card_ability = card.ability[self.key]
        if context.sgt_mod_undefined_rolls and SMODS.pseudorandom_probability(card, "the_tongue", 1, card_ability.extra.odds) then
            return {
                message = localize("k_hit_ex"),
                sgt_undefined_roll = {
                    suit = pseudorandom_element(SMODS.Suits, pseudoseed("the_tongue_random_suit")).key,
                }
            }
        end
    end,
    loc_vars = function(self, info_queue, card)
        local ret = Sagatro.pip_loc_vars(info_queue, card)
        local card_ability = card.ability[self.key] or card.ability
        local n, d = SMODS.get_probability_vars(card, 1, card_ability.extra.odds, "the_tongue")
        table.insert(ret.vars, n)
        table.insert(ret.vars, d)
        ret.vars.colours = { G.C.SKIN }
        return ret
    end,
    joker_display_def = function(JokerDisplay)
        return {
            extra = {
                {
                    { text = "(" },
                    { ref_table = "card.joker_display_values", ref_value = "odds" },
                    { text = ")" },
                }
            },
            extra_config = { colour = G.C.GREEN, scale = 0.3 },
            calc_function = function(card)
                card.joker_display_values.odds = localize { type = 'variable', key = "jdis_odds", vars = { 0, 0 } }
                if card.ability.set ~= "sgt_Die" then return end
                local card_ability = card.ability.j_sgt_the_tongue
                local numerator, denominator = SMODS.get_probability_vars(card, 1, card_ability.extra.odds, "the_tongue")
                card.joker_display_values.odds = localize { type = 'variable', key = "jdis_odds", vars = { numerator, denominator } }
            end
        }
    end,
}

Sagatro.Pip{ -- The Ears (162)
    key = "the_ears",
    name = "The Ears",
    artist_credits = {"huycorn"},
    atlas = "die_bodies_n_pips",
    saga_group = "one_more_die",
    pools = { [SAGA_GROUP_POOL.omd] = true },
    pos = { x = 0, y = 3 },
    config = {extra = {retriggers = 2}},
    attributes = {"retrigger", "face"},
    rarity = 2,
    cost = 2,
    blueprint_compat = false,
    demicoloncompat = false,
    eternal_compat = false,
    perishable_compat = false,
    pip_index = 2,
    pip_calculate = function(self, card, context)
        local card_ability = card.ability[self.key]
        if context.repetition and context.cardarea == G.play then
            local face_count = 0
            local temp = context.other_card
            for _, v in ipairs(context.scoring_hand) do
                if v:is_face() then
                    face_count = face_count + 1
                end
            end
            if temp:is_face() and face_count >= 2 then
                return {
                    repetitions = card_ability.extra.retriggers,
                }
            end
        end
    end,
    loc_vars = function(self, info_queue, card)
        local ret = Sagatro.pip_loc_vars(info_queue, card, {extra = {"retriggers"}})
        ret.vars.colours = { G.C.SKIN }
        return ret
    end,
    joker_display_def = function(JokerDisplay)
        return {
            text = {
                { text = "x" },
                { ref_table = "card.joker_display_values", ref_value = "retriggers", retrigger_type = "mult" },
            },
            reminder_text = {
                { text = "(" },
                { ref_table = "card.joker_display_values", ref_value = "localized_text", colour = G.C.ORANGE },
                { text = ")" },
            },
            calc_function = function(card)
                card.joker_display_values.retriggers = 0
                card.joker_display_values.localized_text = localize("k_face_cards")
                if card.ability.set ~= "sgt_Die" then return end
                local card_ability = card.ability.j_sgt_the_ears
                local face_count = 0
                local text, _, scoring_hand = JokerDisplay.evaluate_hand()
                if text ~= 'Unknown' then
                    for _, scoring_card in pairs(scoring_hand) do
                        if scoring_card:is_face() then
                            face_count = face_count + 1
                        end
                    end
                end

                card.joker_display_values.retriggers = face_count >= 2 and card_ability.extra.retriggers or 0
            end
        }
    end,
}

Sagatro.Pip{ -- Up Arrow (163)
    key = "up_arrow",
    name = "Up Arrow",
    artist_credits = {"huycorn"},
    atlas = "die_bodies_n_pips",
    saga_group = "one_more_die",
    pools = { [SAGA_GROUP_POOL.omd] = true },
    pos = { x = 2, y = 5 },
    config = {extra = {ranks = {"Ace", "King", "Queen", "Jack"}}},
    attributes = {"rank", "ace", "king", "queen", "jack"},
    rarity = 2,
    cost = 2,
    blueprint_compat = false,
    demicoloncompat = false,
    eternal_compat = false,
    perishable_compat = false,
    pip_index = 1,
    pip_calculate = function(self, card, context)
        local card_ability = card.ability[self.key]
        if context.sgt_mod_undefined_roll then
            return {
                sgt_undefined_roll = {
                    ranks = card_ability.extra.ranks,
                }
            }
        end
    end,
    loc_vars = function(self, info_queue, card)
        local ret = Sagatro.pip_loc_vars(info_queue, card)
        ret.vars.colours = { G.C.L_BLACK }
        return ret
    end,
}

Sagatro.Pip{ -- Middle Point (164)
    key = "middle_point",
    name = "Middle Point",
    artist_credits = {"huycorn"},
    atlas = "die_bodies_n_pips",
    saga_group = "one_more_die",
    pools = { [SAGA_GROUP_POOL.omd] = true },
    pos = { x = 3, y = 5 },
    config = {extra = {ranks = {"10", "9", "8", "7", "6"}}},
    attributes = {"rank", "ten", "nine", "eight", "seven", "six"},
    rarity = 2,
    cost = 2,
    blueprint_compat = false,
    demicoloncompat = false,
    eternal_compat = false,
    perishable_compat = false,
    pip_index = 1,
    pip_calculate = function(self, card, context)
        local card_ability = card.ability[self.key]
        if context.sgt_mod_undefined_roll then
            return {
                sgt_undefined_roll = {
                    ranks = card_ability.extra.ranks,
                }
            }
        end
    end,
    loc_vars = function(self, info_queue, card)
        local ret = Sagatro.pip_loc_vars(info_queue, card)
        ret.vars.colours = { G.C.L_BLACK }
        return ret
    end,
}

Sagatro.Pip{ -- Down Arrow (165)
    key = "down_arrow",
    name = "Down Arrow",
    artist_credits = {"huycorn"},
    atlas = "die_bodies_n_pips",
    saga_group = "one_more_die",
    pools = { [SAGA_GROUP_POOL.omd] = true },
    pos = { x = 4, y = 5 },
    config = {extra = {ranks = {"5", "4", "3", "2"}}},
    attributes = {"rank", "five", "four", "three", "two"},
    rarity = 2,
    cost = 2,
    blueprint_compat = false,
    demicoloncompat = false,
    eternal_compat = false,
    perishable_compat = false,
    pip_index = 1,
    pip_calculate = function(self, card, context)
        local card_ability = card.ability[self.key]
        if context.sgt_mod_undefined_roll then
            return {
                sgt_undefined_roll = {
                    ranks = card_ability.extra.ranks,
                }
            }
        end
    end,
    loc_vars = function(self, info_queue, card)
        local ret = Sagatro.pip_loc_vars(info_queue, card)
        ret.vars.colours = { G.C.L_BLACK }
        return ret
    end,
}

Sagatro.Pip{ -- Normal Seven? (166)
    key = "normal_seven",
    name = "Normal Seven?",
    artist_credits = {"huycorn"},
    atlas = "die_bodies_n_pips",
    saga_group = "one_more_die",
    pools = { [SAGA_GROUP_POOL.omd] = true },
    pos = { x = 5, y = 5 },
    config = {extra = {rank = "7"}},
    attributes = {"rank", "seven", "modify_card"},
    rarity = 2,
    cost = 2,
    blueprint_compat = false,
    demicoloncompat = false,
    eternal_compat = false,
    perishable_compat = false,
    pip_index = 6,
    pip_calculate = function(self, card, context)
        local card_ability = card.ability[self.key]
        if context.before and not context.blueprint and not context.retrigger_joker then
            if #G.hand.cards > 0 then
                for _, v in ipairs(context.full_hand) do
                    if v:get_id() == 7 then
                        local selected_card = Sagatro.random_select("normal_seven_select", G.hand, 1)[1]
                        assert(SMODS.change_base(selected_card, nil, card_ability.extra.rank, true))
                        G.E_MANAGER:add_event(Event({func = function()
                            selected_card:set_sprites(nil, selected_card.config.card)
                            selected_card:juice_up()
                        return true end}))
                        return {
                            message = localize(card_ability.extra.rank, "ranks"),
                        }
                    end
                end
            end
        end
    end,
    loc_vars = function(self, info_queue, card)
        local ret = Sagatro.pip_loc_vars(info_queue, card)
        ret.vars.colours = { G.C.L_BLACK }
        return ret
    end,
}

Sagatro.Pip{ -- Normal Eight? (167)
    key = "normal_eight",
    name = "Normal Eight?",
    artist_credits = {"huycorn"},
    atlas = "die_bodies_n_pips",
    saga_group = "one_more_die",
    pools = { [SAGA_GROUP_POOL.omd] = true },
    pos = { x = 6, y = 5 },
    config = {extra = {rank = "8"}},
    attributes = {"rank", "eight", "spectral", "generation", "modify_card"},
    rarity = 3,
    cost = 3,
    blueprint_compat = false,
    demicoloncompat = false,
    eternal_compat = false,
    perishable_compat = false,
    pip_index = 6,
    pip_calculate = function(self, card, context)
        local card_ability = card.ability[self.key]
        if context.sgt_undefined_roll and context.new_rank == card_ability.extra.rank then
            if #G.consumeables.cards + G.GAME.consumeable_buffer < G.consumeables.config.card_limit then
                G.GAME.dice_roller_roll = G.GAME.blind.in_blind
                context.rolled_card.ability.old_edition = context.rolled_card.edition and context.rolled_card.edition.key or nil
                context.rolled_card:set_edition("e_sgt_detrimental", true)
                G.GAME.dice_roller_roll = nil
                G.GAME.consumeable_buffer = G.GAME.consumeable_buffer + 1
                G.E_MANAGER:add_event(Event({
                    func = function()
                        assert(SMODS.add_card({
                            set = "Spectral",
                            key_append = "normal_eight",
                        }))
                        G.GAME.consumeable_buffer = 0
                        return true
                    end
                }))
                return {
                    message = localize{type='variable', key='sgt_plus_spectrals', vars={1}},
                    colour = G.C.SECONDARY_SET.Spectral,
                }
            end
        end
    end,
    loc_vars = function(self, info_queue, card)
        local ret = Sagatro.pip_loc_vars(info_queue, card)
        info_queue[#info_queue+1] = G.P_CENTERS.e_sgt_detrimental
        if G.GAME.story_mode and G.GAME.blind.in_blind then
            ret.key = self.key.."_w_sanity"
        end
        ret.vars.colours = { G.C.L_BLACK }
        return ret
    end,
}

Sagatro.Pip{ -- Do (168)
    key = "do_note",
    name = "Do",
    artist_credits = {"huycorn"},
    atlas = "die_bodies_n_pips",
    saga_group = "one_more_die",
    pools = { [SAGA_GROUP_POOL.omd] = true },
    pos = { x = 1, y = 4 },
    config = {extra = {mult = 12}},
    attributes = {"mult"},
    rarity = 1,
    cost = 1,
    blueprint_compat = false,
    demicoloncompat = false,
    eternal_compat = false,
    perishable_compat = false,
    pip_index = 1,
    pip_family = "melody_notes",
    pip_calculate = function(self, card, context)
        local card_ability = card.ability[self.key]
        if context.joker_main and #context.scoring_hand == 1 then
            return {
                mult = card_ability.extra.mult,
            }
        end
    end,
    loc_vars = function(self, info_queue, card)
        local ret = Sagatro.pip_loc_vars(info_queue, card, {extra = {"mult"}})
        ret.vars.colours = { G.C.SGT_RAINBOW }
        return ret
    end,
    joker_display_def = function(JokerDisplay)
        return {
            text = {
                { text = "+" },
                { ref_table = "card.joker_display_values", ref_value = "mult", retrigger_type = "mult" },
            },
            text_config = { colour = G.C.MULT },
            calc_function = function(card)
                card.joker_display_values.mult = 0
                if card.ability.set ~= "sgt_Die" then return end
                local card_ability = card.ability.j_sgt_do_note
                local text, _, scoring_hand = JokerDisplay.evaluate_hand()
                if text ~= 'Unknown' and #scoring_hand == 1 then
                    card.joker_display_values.mult = card_ability.extra.mult
                end
            end,
        }
    end,
}

Sagatro.Pip{ -- Re (169)
    key = "re_note",
    name = "Re",
    artist_credits = {"huycorn"},
    atlas = "die_bodies_n_pips",
    saga_group = "one_more_die",
    pools = { [SAGA_GROUP_POOL.omd] = true },
    pos = { x = 2, y = 4 },
    config = {extra = {money = 8, undefined_cards = {}}},
    attributes = {"economy"},
    rarity = 1,
    cost = 1,
    blueprint_compat = false,
    demicoloncompat = false,
    eternal_compat = false,
    perishable_compat = false,
    pip_index = 2,
    pip_family = "melody_notes",
    pip_calculate = function(self, card, context)
        local card_ability = card.ability[self.key]
        if context.sgt_played_cards and not context.blueprint and not context.retrigger_joker then
            for _, v in ipairs(context.sgt_played_cards) do
                if v.ability.sgt_undefined then
                    table.insert(card_ability.extra.undefined_cards, v)
                end
            end
        end
        if context.before then
            local scoring_undefined = 0
            for _, v in ipairs(context.scoring_hand) do
                if table.contains(card_ability.extra.undefined_cards, v) then
                    scoring_undefined = scoring_undefined + 1
                end
            end
            if scoring_undefined == 2 then
                card_ability.extra.triggered = true
                G.GAME.dollar_buffer = (G.GAME.dollar_buffer or 0) + card_ability.extra.money
                if not (Talisman and Talisman.config_file.disable_anims) then G.E_MANAGER:add_event(Event({func = (function() G.GAME.dollar_buffer = 0; return true end)})) else G.GAME.dollar_buffer = 0 end
                return {
                    dollars = card_ability.extra.money
                }
            end
        end
        if context.after and not context.blueprint and not context.retrigger_joker then
            G.E_MANAGER:add_event(Event({func = function()
                card_ability.extra.undefined_cards = EMPTY(card_ability.extra.undefined_cards)
                card_ability.extra.triggered = nil
            return true end}))
        end
    end,
    loc_vars = function(self, info_queue, card)
        local ret = Sagatro.pip_loc_vars(info_queue, card, {extra = {"money"}})
        info_queue[#info_queue+1] = {set = "Other", key = "sgt_undefined"}
        ret.vars.colours = { G.C.SGT_RAINBOW }
        return ret
    end,
    joker_display_def = function(JokerDisplay)
        return {
            text = {
                { text = "+$" },
                { ref_table = "card.joker_display_values", ref_value = "money", retrigger_type = "mult" },
            },
            text_config = { colour = G.C.GOLD },
            calc_function = function(card)
                card.joker_display_values.money = 0
                if card.ability.set ~= "sgt_Die" then return end
                local card_ability = card.ability.j_sgt_re_note
                local count = 0
                local text, _, scoring_hand = JokerDisplay.evaluate_hand()
                if text ~= 'Unknown' then
                    for _, scoring_card in pairs(scoring_hand) do
                        if scoring_card.ability.sgt_undefined then
                            count = count + 1
                        end
                    end
                end
                if count == 2 or card_ability.extra.triggered then
                    card.joker_display_values.money = card_ability.extra.money
                end
            end,
        }
    end,
}

Sagatro.Pip{ -- Mi (170)
    key = "mi_note",
    name = "Mi",
    artist_credits = {"huycorn"},
    atlas = "die_bodies_n_pips",
    saga_group = "one_more_die",
    pools = { [SAGA_GROUP_POOL.omd] = true },
    pos = { x = 3, y = 4 },
    config = {extra = {xmult = 1.3}},
    attributes = {"xmult"},
    rarity = 1,
    cost = 1,
    blueprint_compat = false,
    demicoloncompat = false,
    eternal_compat = false,
    perishable_compat = false,
    pip_index = 3,
    pip_family = "melody_notes",
    pip_calculate = function(self, card, context)
        local card_ability = card.ability[self.key]
        if context.individual and context.cardarea == G.play then
            local temp = context.other_card
            if temp:get_id() == 3 then
                return {
                    xmult = card_ability.extra.xmult,
                }
            end
        end
    end,
    loc_vars = function(self, info_queue, card)
        local ret = Sagatro.pip_loc_vars(info_queue, card, {extra = {"xmult"}})
        ret.vars.colours = { G.C.SGT_RAINBOW }
        return ret
    end,
    joker_display_def = function(JokerDisplay)
        return {
            text = {
                {
                    border_nodes = {
                        { text = "X" },
                        { ref_table = "card.joker_display_values", ref_value = "xmult", retrigger_type = "exp" }
                    }
                }
            },
            reminder_text = {
                { text = "(" },
                { text = "3", colour = G.C.ORANGE },
                { text = ")" },
            },
            calc_function = function(card)
                card.joker_display_values.xmult = 1
                if card.ability.set ~= "sgt_Die" then return end
                local card_ability = card.ability.j_sgt_mi_note
                local count = 0
                local text, _, scoring_hand = JokerDisplay.evaluate_hand()
                if text ~= 'Unknown' then
                    for _, scoring_card in pairs(scoring_hand) do
                        if scoring_card:get_id() == 3 then
                            count = count +
                                JokerDisplay.calculate_card_triggers(scoring_card, scoring_hand)
                        end
                    end
                end
                card.joker_display_values.xmult = card_ability.extra.xmult^count
            end,
        }
    end,
}

Sagatro.Pip{ -- Fa (171)
    key = "fa_note",
    name = "Fa",
    artist_credits = {"huycorn"},
    atlas = "die_bodies_n_pips",
    saga_group = "one_more_die",
    pools = { [SAGA_GROUP_POOL.omd] = true },
    pos = { x = 4, y = 4 },
    config = {extra = {xmult = 3}},
    attributes = {"xmult"},
    rarity = 2,
    cost = 2,
    blueprint_compat = false,
    demicoloncompat = false,
    eternal_compat = false,
    perishable_compat = false,
    pip_index = 4,
    pip_family = "melody_notes",
    pip_calculate = function(self, card, context)
        local card_ability = card.ability[self.key]
        if context.joker_main then
            local numbered_count = 0
            for _, v in ipairs(context.scoring_hand) do
                if Sagatro.is_numbered_rank(v:get_id()) then
                    numbered_count = numbered_count + 1
                end
            end
            if numbered_count == 4 then
                return {
                    xmult = card_ability.extra.xmult,
                }
            end
        end
    end,
    loc_vars = function(self, info_queue, card)
        local ret = Sagatro.pip_loc_vars(info_queue, card, {extra = {"xmult"}})
        ret.vars.colours = { G.C.SGT_RAINBOW }
        return ret
    end,
    joker_display_def = function(JokerDisplay)
        return {
            text = {
                {
                    border_nodes = {
                        { text = "X" },
                        { ref_table = "card.joker_display_values", ref_value = "xmult", retrigger_type = "exp" }
                    }
                }
            },
            reminder_text = {
                { text = "(" },
                { ref_table = "card.joker_display_values", ref_value = "localized_text", colour = G.C.ORANGE },
                { text = ")" },
            },
            calc_function = function(card)
                card.joker_display_values.xmult = 1
                card.joker_display_values.localized_text = "4 "..localize("k_numbered_cards")
                if card.ability.set ~= "sgt_Die" then return end
                local card_ability = card.ability.j_sgt_fa_note
                local count = 0
                local text, _, scoring_hand = JokerDisplay.evaluate_hand()
                if text ~= 'Unknown' then
                    for _, scoring_card in pairs(scoring_hand) do
                        if Sagatro.is_numbered_rank(scoring_card:get_id()) then
                            count = count + 1
                        end
                    end
                end
                if count == 4 then
                    card.joker_display_values.xmult = card_ability.extra.xmult
                end
            end,
        }
    end,
}

Sagatro.Pip{ -- Sol (172)
    key = "sol_note",
    name = "Sol",
    artist_credits = {"huycorn"},
    atlas = "die_bodies_n_pips",
    saga_group = "one_more_die",
    pools = { [SAGA_GROUP_POOL.omd] = true },
    pos = { x = 5, y = 4 },
    config = {extra = {xchips = 3}},
    attributes = {"xchips", "face"},
    rarity = 2,
    cost = 2,
    blueprint_compat = false,
    demicoloncompat = false,
    eternal_compat = false,
    perishable_compat = false,
    pip_index = 5,
    pip_family = "melody_notes",
    pip_calculate = function(self, card, context)
        local card_ability = card.ability[self.key]
        if context.joker_main then
            local face_count = 0
            for _, v in ipairs(context.full_hand) do
                if v:is_face() then
                    face_count = face_count + 1
                end
            end
            if face_count == 5 then
                card_ability.extra.triggered = true
                return {
                    Xchip_mod = card_ability.extra.xchips,
                    message = localize{type = 'variable', key = 'a_xchips', vars = {card_ability.extra.xchips}},
                }
            end
        end
        if context.after and not context.blueprint and not context.retrigger_joker then
            G.E_MANAGER:add_event(Event({func = function()
                card_ability.extra.triggered = nil
            return true end}))
        end
    end,
    loc_vars = function(self, info_queue, card)
        local ret = Sagatro.pip_loc_vars(info_queue, card, {extra = {"xchips"}})
        ret.vars.colours = { G.C.SGT_RAINBOW }
        return ret
    end,
    joker_display_def = function(JokerDisplay)
        return {
            text = {
                {
                    border_nodes = {
                        { text = "X" },
                        { ref_table = "card.joker_display_values", ref_value = "xchips", retrigger_type = "exp" }
                    },
                    border_colour = G.C.BLUE
                }
            },
            reminder_text = {
                { text = "(" },
                { ref_table = "card.joker_display_values", ref_value = "localized_text", colour = G.C.ORANGE },
                { text = ")" },
            },
            calc_function = function(card)
                card.joker_display_values.xchips = 1
                card.joker_display_values.localized_text = "5 "..localize("k_face_cards")
                if card.ability.set ~= "sgt_Die" then return end
                local card_ability = card.ability.j_sgt_sol_note
                local count = 0
                for _, playing_card in ipairs(G.hand.highlighted) do
                    if playing_card.facing and not (playing_card.facing == 'back')
                    and playing_card:is_face() then
                        count = count + 1
                    end
                end
                if card_ability.extra.triggered or count == 5 then
                    card.joker_display_values.xchips = card_ability.extra.xchips
                end
            end,
        }
    end,
}

Sagatro.Pip{ -- La (173)
    key = "la_note",
    name = "La",
    artist_credits = {"huycorn"},
    atlas = "die_bodies_n_pips",
    saga_group = "one_more_die",
    pools = { [SAGA_GROUP_POOL.omd] = true },
    pos = { x = 6, y = 4 },
    config = {extra = {odds = 6}},
    attributes = {"spectral", "generation", "rank", "six", "chance"},
    rarity = 2,
    cost = 2,
    blueprint_compat = false,
    demicoloncompat = false,
    eternal_compat = false,
    perishable_compat = false,
    pip_index = 6,
    pip_family = "melody_notes",
    pip_calculate = function(self, card, context)
        local card_ability = card.ability[self.key]
        if context.individual and context.cardarea == G.play then
            if #G.consumeables.cards + G.GAME.consumeable_buffer < G.consumeables.config.card_limit then
                if context.other_card:get_id() == 6 and SMODS.pseudorandom_probability(card, 'la_note', 1, card_ability.extra.odds) then
                    G.GAME.consumeable_buffer = G.GAME.consumeable_buffer + 1
                    return {
                        extra = {focus = card, message = localize{type='variable', key='sgt_plus_spectrals', vars={1}},
                        func = function()
                            G.E_MANAGER:add_event(Event({
                                trigger = 'before',
                                delay = 0.0,
                                func = (function()
                                        assert(SMODS.add_card({
                                            set = "Spectral",
                                            key_append = "la_note",
                                        }))
                                        G.GAME.consumeable_buffer = 0
                                    return true
                                end)}))
                        end},
                        colour = G.C.SECONDARY_SET.Spectral,
                        card = card
                    }
                end
            end
        end
    end,
    loc_vars = function(self, info_queue, card)
        local ret = Sagatro.pip_loc_vars(info_queue, card)
        local card_ability = card.ability[self.key] or card.ability
        local n, d = SMODS.get_probability_vars(card, 1, card_ability.extra.odds, "la_note")
        table.insert(ret.vars, n)
        table.insert(ret.vars, d)
        ret.vars.colours = { G.C.SGT_RAINBOW }
        return ret
    end,
    joker_display_def = function(JokerDisplay)
        return {
            extra = {
                {
                    { text = "(" },
                    { ref_table = "card.joker_display_values", ref_value = "odds" },
                    { text = ")" },
                }
            },
            extra_config = { colour = G.C.GREEN, scale = 0.3 },
            text = {
                { text = "+" },
                { ref_table = "card.joker_display_values", ref_value = "count" },
            },
            text_config = { colour = G.C.SECONDARY_SET.Spectral },
            reminder_text = {
                { text = "(" },
                { text = "6", colour = G.C.ORANGE },
                { text = ")" },
            },
            calc_function = function(card)
                card.joker_display_values.count = 0
                card.joker_display_values.odds = localize { type = 'variable', key = "jdis_odds", vars = { 0, 0 } }
                if card.ability.set ~= "sgt_Die" then return end
                local card_ability = card.ability.j_sgt_la_note
                local text, _, scoring_hand = JokerDisplay.evaluate_hand()
                local count = 0
                if text ~= 'Unknown' then
                    for _, scoring_card in pairs(scoring_hand) do
                        if scoring_card:get_id() == 6 then
                            count = count +
                                JokerDisplay.calculate_card_triggers(scoring_card, scoring_hand)
                        end
                    end
                end
                local slots_left = math.max(G.consumeables.config.card_limit - #G.consumeables.cards, 0)
                card.joker_display_values.count = math.min(slots_left, count*JokerDisplay.calculate_joker_triggers(card))
                local numerator, denominator = SMODS.get_probability_vars(card, 1, card_ability.extra.odds, "la_note")
                card.joker_display_values.odds = localize { type = 'variable', key = "jdis_odds", vars = { numerator, denominator } }
            end,
        }
    end,
}

Sagatro.Pip{ -- Si (174)
    key = "si_note",
    name = "Si",
    artist_credits = {"huycorn"},
    atlas = "die_bodies_n_pips",
    saga_group = "one_more_die",
    pools = { [SAGA_GROUP_POOL.omd] = true },
    pos = { x = 1, y = 5 },
    config = {extra = {xmult_mod = 0.2}},
    attributes = {"xmult", "hand_type"},
    rarity = 3,
    cost = 3,
    blueprint_compat = false,
    demicoloncompat = false,
    eternal_compat = false,
    perishable_compat = false,
    pip_index = 6,
    pip_calculate = function(self, card, context)
        local card_ability = card.ability[self.key]
        if context.joker_main then
            return {
                xmult = 1 + card_ability.extra.xmult_mod*G.GAME.hands[context.scoring_name].played,
            }
        end
    end,
    loc_vars = function(self, info_queue, card)
        local ret = Sagatro.pip_loc_vars(info_queue, card, {extra = {"xmult_mod"}})
        ret.vars.colours = { G.C.SGT_RAINBOW }
        return ret
    end,
    joker_display_def = function(JokerDisplay)
        return {
            text = {
                {
                    border_nodes = {
                        { text = "X" },
                        { ref_table = "card.joker_display_values", ref_value = "xmult", retrigger_type = "exp" }
                    },
                }
            },
            calc_function = function(card)
                card.joker_display_values.xmult = 1
                if card.ability.set ~= "sgt_Die" then return end
                local card_ability = card.ability.j_sgt_si_note
                local text, _, _ = JokerDisplay.evaluate_hand()
                if text ~= 'Unknown' then
                    card.joker_display_values.xmult = 1 + card_ability.extra.xmult_mod*((G.GAME.hands[text] and (G.GAME.hands[text].played + (next(G.play.cards) and 0 or 1)) or 0))
                end
            end,
        }
    end,
}

Sagatro.Pip{ -- Doom Button (175)
    key = "doom_button",
    name = "Doom Button",
    artist_credits = {"huycorn"},
    atlas = "die_bodies_n_pips",
    saga_group = "one_more_die",
    pools = { [SAGA_GROUP_POOL.omd] = true },
    pos = { x = 2, y = 7 },
    config = {extra = {xmult = 100}},
    attributes = {"xmult"},
    rarity = 2,
    cost = 2,
    blueprint_compat = false,
    demicoloncompat = false,
    eternal_compat = false,
    perishable_compat = false,
    pip_index = 1,
    pip_calculate = function(self, card, context)
        local card_ability = card.ability[self.key]
        if context.joker_main then
            return {
                xmult = card_ability.extra.xmult
            }
        end
        if context.after and not context.blueprint and not context.retrigger_joker then
            Sagatro.self_destruct(card)
            return {
                message = localize('k_kaboom_ex'),
                colour = G.C.FILTER,
            }
        end
    end,
    loc_vars = function(self, info_queue, card)
        local ret = Sagatro.pip_loc_vars(info_queue, card, {extra = {"xmult"}})
        ret.vars.colours = { G.C.RED }
        return ret
    end,
    joker_display_def = function(JokerDisplay)
        return {
            text = {
                {
                    border_nodes = {
                        { text = "X" },
                        { ref_table = "card.joker_display_values", ref_value = "xmult", retrigger_type = "exp" }
                    }
                }
            },
            reminder_text = {
                { text = "(" },
                { ref_table = "card.joker_display_values", ref_value = "localized_text", colour = G.C.RED },
                { text = ")" },
            },
            calc_function = function(card)
                card.joker_display_values.xmult = 1
                card.joker_display_values.localized_text = localize("k_self_destruct_ex")
                if card.ability.set ~= "sgt_Die" then return end
                local card_ability = card.ability.j_sgt_doom_button
                card.joker_display_values.xmult = card_ability.extra.xmult
            end,
        }
    end,
}

Sagatro.Pip{ -- 1 Up! (176)
    key = "one_up",
    name = "1 Up!",
    artist_credits = {"huycorn"},
    atlas = "die_bodies_n_pips",
    saga_group = "one_more_die",
    pools = { [SAGA_GROUP_POOL.omd] = true },
    pos = { x = 3, y = 7 },
    config = {extra = {}},
    attributes = {"prevents_death"},
    rarity = 2,
    cost = 2,
    blueprint_compat = false,
    demicoloncompat = false,
    eternal_compat = false,
    perishable_compat = false,
    pip_index = 1,
    pip_calculate = function(self, card, context)
        local card_ability = card.ability[self.key]
        if context.end_of_round and not context.individual
        and not context.repetition and context.game_over then
            Sagatro.arbitrary_pip_apply(Sagatro.get_default_pip(self.pip_index), nil, card, true)
            return {
                message = localize('k_saved_ex'),
                saved = "ph_one_up_saved",
            }
        end
    end,
    loc_vars = function(self, info_queue, card)
        local ret = Sagatro.pip_loc_vars(info_queue, card)
        local default = Sagatro.get_default_pip(self.pip_index)
        table.insert(ret.vars, localize{type = 'name_text', set = "Joker", key = default, nodes = {}})
        info_queue[#info_queue+1] = G.P_CENTERS[default]
        ret.vars.colours = { G.C.FILTER }
        return ret
    end,
}

Sagatro.Pip{ -- The Strawberry (177)
    key = "the_strawberry",
    name = "The Strawberry",
    artist_credits = {"huycorn"},
    atlas = "die_bodies_n_pips",
    saga_group = "one_more_die",
    pools = { [SAGA_GROUP_POOL.omd] = true },
    pos = { x = 1, y = 6 },
    config = {extra = {mult = 15, odds = 6}},
    attributes = {"mult", "chance", "food"},
    rarity = 1,
    cost = 1,
    blueprint_compat = false,
    demicoloncompat = false,
    eternal_compat = false,
    perishable_compat = false,
    pip_index = 1,
    pip_family = "berries",
    pip_calculate = function(self, card, context)
        local card_ability = card.ability[self.key]
        if context.joker_main then
            return {
                mult = card_ability.extra.mult,
            }
        end
        if context.round_eval and not context.blueprint and not context.retrigger_joker then
            if SMODS.pseudorandom_probability(card, "the_strawberry", 1, card_ability.extra.odds) then
                G.E_MANAGER:add_event(Event({func = function()
                    Sagatro.arbitrary_pip_apply(Sagatro.get_default_pip(self.pip_index), nil, card, true)
                return true end}))
                return {
                    message = localize('k_eaten_ex'),
                }
            end
        end
    end,
    loc_vars = function(self, info_queue, card)
        local ret = Sagatro.pip_loc_vars(info_queue, card, {extra = {"mult"}})
        local default = Sagatro.get_default_pip(self.pip_index)
        local card_ability = card.ability[self.key] or card.ability
        local n, d = SMODS.get_probability_vars(card, 1, card_ability.extra.odds, "the_strawberry")
        table.insert(ret.vars, n)
        table.insert(ret.vars, d)
        table.insert(ret.vars, localize{type = 'name_text', set = "Joker", key = default, nodes = {}})
        info_queue[#info_queue+1] = G.P_CENTERS[default]
        ret.vars.colours = { G.C.GREEN }
        return ret
    end,
    joker_display_def = function(JokerDisplay)
        return {
            text = {
                { text = "+" },
                { ref_table = "card.joker_display_values", ref_value = "mult", retrigger_type = "mult" }
            },
            text_config = { colour = G.C.MULT },
            extra = {
                {
                    { text = "(" },
                    { ref_table = "card.joker_display_values", ref_value = "odds" },
                    { text = ")" },
                }
            },
            extra_config = { colour = G.C.GREEN, scale = 0.3 },
            calc_function = function(card)
                card.joker_display_values.mult = 0
                card.joker_display_values.odds = localize { type = 'variable', key = "jdis_odds", vars = { 0, 0 } }
                if card.ability.set ~= "sgt_Die" then return end
                local card_ability = card.ability.j_sgt_the_strawberry
                local numerator, denominator = SMODS.get_probability_vars(card, 1, card_ability.extra.odds, "the_strawberry")
                card.joker_display_values.mult = card_ability.extra.mult
                card.joker_display_values.odds = localize { type = 'variable', key = "jdis_odds", vars = { numerator, denominator } }
            end
        }
    end,
}

Sagatro.Pip{ -- The Blueberry (178)
    key = "the_blueberry",
    name = "The Blueberry",
    artist_credits = {"huycorn"},
    atlas = "die_bodies_n_pips",
    saga_group = "one_more_die",
    pools = { [SAGA_GROUP_POOL.omd] = true },
    pos = { x = 2, y = 6 },
    config = {extra = {chips = 100, odds = 6}},
    attributes = {"chips", "chance", "food"},
    rarity = 1,
    cost = 1,
    blueprint_compat = false,
    demicoloncompat = false,
    eternal_compat = false,
    perishable_compat = false,
    pip_index = 2,
    pip_family = "berries",
    pip_calculate = function(self, card, context)
        local card_ability = card.ability[self.key]
        if context.joker_main then
            return {
                chip_mod = card_ability.extra.chips,
                message = localize{type = 'variable', key = 'a_chips', vars = {card_ability.extra.chips}},
            }
        end
        if context.round_eval and not context.blueprint and not context.retrigger_joker then
            if SMODS.pseudorandom_probability(card, "the_blueberry", 1, card_ability.extra.odds) then
                G.E_MANAGER:add_event(Event({func = function()
                    Sagatro.arbitrary_pip_apply(Sagatro.get_default_pip(self.pip_index), nil, card, true)
                return true end}))
                return {
                    message = localize('k_eaten_ex'),
                }
            end
        end
    end,
    loc_vars = function(self, info_queue, card)
        local ret = Sagatro.pip_loc_vars(info_queue, card, {extra = {"chips"}})
        local default = Sagatro.get_default_pip(self.pip_index)
        local card_ability = card.ability[self.key] or card.ability
        local n, d = SMODS.get_probability_vars(card, 1, card_ability.extra.odds, "the_blueberry")
        table.insert(ret.vars, n)
        table.insert(ret.vars, d)
        table.insert(ret.vars, localize{type = 'name_text', set = "Joker", key = default, nodes = {}})
        info_queue[#info_queue+1] = G.P_CENTERS[default]
        ret.vars.colours = { G.C.GREEN }
        return ret
    end,
    joker_display_def = function(JokerDisplay)
        return {
            text = {
                { text = "+" },
                { ref_table = "card.joker_display_values", ref_value = "chips", retrigger_type = "mult" }
            },
            text_config = { colour = G.C.CHIPS },
            extra = {
                {
                    { text = "(" },
                    { ref_table = "card.joker_display_values", ref_value = "odds" },
                    { text = ")" },
                }
            },
            extra_config = { colour = G.C.GREEN, scale = 0.3 },
            calc_function = function(card)
                card.joker_display_values.chips = 0
                card.joker_display_values.odds = localize { type = 'variable', key = "jdis_odds", vars = { 0, 0 } }
                if card.ability.set ~= "sgt_Die" then return end
                local card_ability = card.ability.j_sgt_the_blueberry
                local numerator, denominator = SMODS.get_probability_vars(card, 1, card_ability.extra.odds, "the_blueberry")
                card.joker_display_values.chips = card_ability.extra.chips
                card.joker_display_values.odds = localize { type = 'variable', key = "jdis_odds", vars = { numerator, denominator } }
            end
        }
    end,
}

Sagatro.Pip{ -- The Cranberry (179)
    key = "the_cranberry",
    name = "The Cranberry",
    artist_credits = {"huycorn"},
    atlas = "die_bodies_n_pips",
    saga_group = "one_more_die",
    pools = { [SAGA_GROUP_POOL.omd] = true },
    pos = { x = 3, y = 6 },
    config = {extra = {xmult = 2, odds = 6}},
    attributes = {"xmult", "chance", "food"},
    rarity = 1,
    cost = 1,
    blueprint_compat = false,
    demicoloncompat = false,
    eternal_compat = false,
    perishable_compat = false,
    pip_index = 3,
    pip_family = "berries",
    pip_calculate = function(self, card, context)
        local card_ability = card.ability[self.key]
        if context.joker_main then
            return {
                xmult = card_ability.extra.xmult
            }
        end
        if context.round_eval and not context.blueprint and not context.retrigger_joker then
            if SMODS.pseudorandom_probability(card, "the_cranberry", 1, card_ability.extra.odds) then
                G.E_MANAGER:add_event(Event({func = function()
                    Sagatro.arbitrary_pip_apply(Sagatro.get_default_pip(self.pip_index), nil, card, true)
                return true end}))
                return {
                    message = localize('k_eaten_ex'),
                }
            end
        end
    end,
    loc_vars = function(self, info_queue, card)
        local ret = Sagatro.pip_loc_vars(info_queue, card, {extra = {"xmult"}})
        local default = Sagatro.get_default_pip(self.pip_index)
        local card_ability = card.ability[self.key] or card.ability
        local n, d = SMODS.get_probability_vars(card, 1, card_ability.extra.odds, "the_cranberry")
        table.insert(ret.vars, n)
        table.insert(ret.vars, d)
        table.insert(ret.vars, localize{type = 'name_text', set = "Joker", key = default, nodes = {}})
        info_queue[#info_queue+1] = G.P_CENTERS[default]
        ret.vars.colours = { G.C.GREEN }
        return ret
    end,
    joker_display_def = function(JokerDisplay)
        return {
            text = {
                {
                    border_nodes = {
                        { text = "X" },
                        { ref_table = "card.joker_display_values", ref_value = "xmult", retrigger_type = "exp" }
                    }
                }
            },
            extra = {
                {
                    { text = "(" },
                    { ref_table = "card.joker_display_values", ref_value = "odds" },
                    { text = ")" },
                }
            },
            extra_config = { colour = G.C.GREEN, scale = 0.3 },
            calc_function = function(card)
                card.joker_display_values.xmult = 1
                card.joker_display_values.odds = localize { type = 'variable', key = "jdis_odds", vars = { 0, 0 } }
                if card.ability.set ~= "sgt_Die" then return end
                local card_ability = card.ability.j_sgt_the_cranberry
                local numerator, denominator = SMODS.get_probability_vars(card, 1, card_ability.extra.odds, "the_cranberry")
                card.joker_display_values.xmult = card_ability.extra.xmult
                card.joker_display_values.odds = localize { type = 'variable', key = "jdis_odds", vars = { numerator, denominator } }
            end
        }
    end,
}

Sagatro.Pip{ -- The Blackberry (180)
    key = "the_blackberry",
    name = "The Blackberry",
    artist_credits = {"huycorn"},
    atlas = "die_bodies_n_pips",
    saga_group = "one_more_die",
    pools = { [SAGA_GROUP_POOL.omd] = true },
    pos = { x = 4, y = 6 },
    config = {extra = {odds = 6}},
    attributes = {"retrigger", "enhancements", "chance", "food"},
    rarity = 1,
    cost = 1,
    blueprint_compat = false,
    demicoloncompat = false,
    eternal_compat = false,
    perishable_compat = false,
    pip_index = 4,
    pip_family = "berries",
    pip_calculate = function(self, card, context)
        local card_ability = card.ability[self.key]
        if context.repetition then
            if context.cardarea == G.hand and (next(context.card_effects[1]) or #context.card_effects > 1) then
                return {
                    repetitions = 1,
                }
            end
        end
        if context.end_of_round and context.repetition
        and context.cardarea == G.hand and (next(context.card_effects[1]) or #context.card_effects > 1) then
            return {
                repetitions = 1,
            }
        end
        if context.round_eval and not context.blueprint and not context.retrigger_joker then
            if SMODS.pseudorandom_probability(card, "the_blackberry", 1, card_ability.extra.odds) then
                G.E_MANAGER:add_event(Event({func = function()
                    Sagatro.arbitrary_pip_apply(Sagatro.get_default_pip(self.pip_index), nil, card, true)
                return true end}))
                return {
                    message = localize('k_eaten_ex'),
                }
            end
        end
    end,
    loc_vars = function(self, info_queue, card)
        local ret = Sagatro.pip_loc_vars(info_queue, card)
        local default = Sagatro.get_default_pip(self.pip_index)
        local card_ability = card.ability[self.key] or card.ability
        local n, d = SMODS.get_probability_vars(card, 1, card_ability.extra.odds, "the_blackberry")
        table.insert(ret.vars, n)
        table.insert(ret.vars, d)
        table.insert(ret.vars, localize{type = 'name_text', set = "Joker", key = default, nodes = {}})
        info_queue[#info_queue+1] = G.P_CENTERS[default]
        ret.vars.colours = { G.C.GREEN }
        return ret
    end,
    joker_display_def = function(JokerDisplay)
        return {
            extra = {
                {
                    { text = "(" },
                    { ref_table = "card.joker_display_values", ref_value = "odds" },
                    { text = ")" },
                }
            },
            extra_config = { colour = G.C.GREEN, scale = 0.3 },
            calc_function = function(card)
                card.joker_display_values.odds = localize { type = 'variable', key = "jdis_odds", vars = { 0, 0 } }
                if card.ability.set ~= "sgt_Die" then return end
                local card_ability = card.ability.j_sgt_the_blackberry
                local numerator, denominator = SMODS.get_probability_vars(card, 1, card_ability.extra.odds, "the_blackberry")
                card.joker_display_values.odds = localize { type = 'variable', key = "jdis_odds", vars = { numerator, denominator } }
            end,
            retrigger_function = function(playing_card, scoring_hand, held_in_hand, joker_card)
                if not held_in_hand then return 0 end
                if context.die.ability.set ~= "sgt_Die" then return 0 end
                return Sagatro.metallic_enhancement(playing_card) and JokerDisplay.calculate_joker_triggers(joker_card) or 0
            end,
        }
    end,
}

Sagatro.Pip{ -- The Gooseberry (181)
    key = "the_gooseberry",
    name = "The Gooseberry",
    artist_credits = {"huycorn"},
    atlas = "die_bodies_n_pips",
    saga_group = "one_more_die",
    pools = { [SAGA_GROUP_POOL.omd] = true },
    pos = { x = 5, y = 6 },
    config = {extra = {money = 2, odds = 6}},
    attributes = {"economy", "chance", "food"},
    rarity = 1,
    cost = 1,
    blueprint_compat = false,
    demicoloncompat = false,
    eternal_compat = false,
    perishable_compat = false,
    pip_index = 5,
    pip_family = "berries",
    pip_calculate = function(self, card, context)
        local card_ability = card.ability[self.key]
        if context.before then
            G.GAME.dollar_buffer = (G.GAME.dollar_buffer or 0) + card_ability.extra.money
            if not (Talisman and Talisman.config_file.disable_anims) then G.E_MANAGER:add_event(Event({func = (function() G.GAME.dollar_buffer = 0; return true end)})) else G.GAME.dollar_buffer = 0 end
            return {
                dollars = card_ability.extra.money
            }
        end
        if context.round_eval and not context.blueprint and not context.retrigger_joker then
            if SMODS.pseudorandom_probability(card, "the_gooseberry", 1, card_ability.extra.odds) then
                G.E_MANAGER:add_event(Event({func = function()
                    Sagatro.arbitrary_pip_apply(Sagatro.get_default_pip(self.pip_index), nil, card, true)
                return true end}))
                return {
                    message = localize('k_eaten_ex'),
                }
            end
        end
    end,
    loc_vars = function(self, info_queue, card)
        local ret = Sagatro.pip_loc_vars(info_queue, card, {extra = {"money"}})
        local default = Sagatro.get_default_pip(self.pip_index)
        local card_ability = card.ability[self.key] or card.ability
        local n, d = SMODS.get_probability_vars(card, 1, card_ability.extra.odds, "the_gooseberry")
        table.insert(ret.vars, n)
        table.insert(ret.vars, d)
        table.insert(ret.vars, localize{type = 'name_text', set = "Joker", key = default, nodes = {}})
        info_queue[#info_queue+1] = G.P_CENTERS[default]
        ret.vars.colours = { G.C.GREEN }
        return ret
    end,
    joker_display_def = function(JokerDisplay)
        return {
            text = {
                { text = "+$" },
                { ref_table = "card.joker_display_values", ref_value = "money", retrigger_type = "mult" },
            },
            text_config = { colour = G.C.GOLD },
            extra = {
                {
                    { text = "(" },
                    { ref_table = "card.joker_display_values", ref_value = "odds" },
                    { text = ")" },
                }
            },
            extra_config = { colour = G.C.GREEN, scale = 0.3 },
            calc_function = function(card)
                card.joker_display_values.money = 0
                card.joker_display_values.odds = localize { type = 'variable', key = "jdis_odds", vars = { 0, 0 } }
                if card.ability.set ~= "sgt_Die" then return end
                local card_ability = card.ability.j_sgt_the_gooseberry
                local numerator, denominator = SMODS.get_probability_vars(card, 1, card_ability.extra.odds, "the_gooseberry")
                card.joker_display_values.money = card_ability.extra.money
                card.joker_display_values.odds = localize { type = 'variable', key = "jdis_odds", vars = { numerator, denominator } }
            end
        }
    end,
}

Sagatro.Pip{ -- The Cloudberry (182)
    key = "the_cloudberry",
    name = "The Cloudberry",
    artist_credits = {"huycorn"},
    atlas = "die_bodies_n_pips",
    saga_group = "one_more_die",
    pools = { [SAGA_GROUP_POOL.omd] = true },
    pos = { x = 6, y = 6 },
    config = {extra = {odds = 6}},
    attributes = {"tarot", "generation", "chance", "food"},
    rarity = 1,
    cost = 1,
    blueprint_compat = false,
    demicoloncompat = false,
    eternal_compat = false,
    perishable_compat = false,
    pip_index = 6,
    pip_family = "berries",
    pip_calculate = function(self, card, context)
        local card_ability = card.ability[self.key]
        if context.setting_blind and not (context.blueprint_card or card).getting_sliced then
            if #G.consumeables.cards + G.GAME.consumeable_buffer < G.consumeables.config.card_limit then
                G.GAME.consumeable_buffer = G.GAME.consumeable_buffer + 1
                G.E_MANAGER:add_event(Event({
                    func = function()
                        assert(SMODS.add_card({
                            set = "Tarot",
                            key_append = "the_cloudberry",
                        }))
                        G.GAME.consumeable_buffer = 0
                        return true
                    end
                }))
                return {
                    message = localize('k_plus_tarot'),
                    colour = G.C.SECONDARY_SET.Tarot,
                    card = card
                }
            end
        end
        if context.round_eval and not context.blueprint and not context.retrigger_joker then
            if SMODS.pseudorandom_probability(card, "the_cloudberry", 1, card_ability.extra.odds) then
                G.E_MANAGER:add_event(Event({func = function()
                    Sagatro.arbitrary_pip_apply(Sagatro.get_default_pip(self.pip_index), nil, card, true)
                return true end}))
                return {
                    message = localize('k_eaten_ex'),
                }
            end
        end
    end,
    loc_vars = function(self, info_queue, card)
        local ret = Sagatro.pip_loc_vars(info_queue, card)
        local default = Sagatro.get_default_pip(self.pip_index)
        local card_ability = card.ability[self.key] or card.ability
        local n, d = SMODS.get_probability_vars(card, 1, card_ability.extra.odds, "the_cloudberry")
        table.insert(ret.vars, n)
        table.insert(ret.vars, d)
        table.insert(ret.vars, localize{type = 'name_text', set = "Joker", key = default, nodes = {}})
        info_queue[#info_queue+1] = G.P_CENTERS[default]
        ret.vars.colours = { G.C.GREEN }
        return ret
    end,
    joker_display_def = function(JokerDisplay)
        return {
            extra = {
                {
                    { text = "(" },
                    { ref_table = "card.joker_display_values", ref_value = "odds" },
                    { text = ")" },
                }
            },
            extra_config = { colour = G.C.GREEN, scale = 0.3 },
            calc_function = function(card)
                card.joker_display_values.odds = localize { type = 'variable', key = "jdis_odds", vars = { 0, 0 } }
                if card.ability.set ~= "sgt_Die" then return end
                local card_ability = card.ability.j_sgt_the_cloudberry
                local numerator, denominator = SMODS.get_probability_vars(card, 1, card_ability.extra.odds, "the_cloudberry")
                card.joker_display_values.odds = localize { type = 'variable', key = "jdis_odds", vars = { numerator, denominator } }
            end
        }
    end,
}

Sagatro.Pip{ -- The Mythicalberry (183)
    key = "the_mythicalberry",
    name = "The Mythicalberry",
    artist_credits = {"huycorn"},
    atlas = "die_bodies_n_pips",
    saga_group = "one_more_die",
    pools = { [SAGA_GROUP_POOL.omd] = true },
    pos = { x = 1, y = 7 },
    config = {extra = {xmult = 1.5}},
    attributes = {"xmult", "food"},
    rarity = 3,
    cost = 3,
    blueprint_compat = false,
    demicoloncompat = false,
    eternal_compat = false,
    perishable_compat = false,
    pip_index = 6,
    pip_calculate = function(self, card, context)
        local card_ability = card.ability[self.key]
        if (context.post_trigger and not context.blueprint and not context.retrigger_joker
        and context.other_card.ability and context.other_card.ability.set == "sgt_Die")
        and G.STATE == G.STATES.HAND_PLAYED and context.other_card ~= card then
            return {
                xmult = card_ability.extra.xmult
            }
        end
    end,
    loc_vars = function(self, info_queue, card)
        local ret = Sagatro.pip_loc_vars(info_queue, card, {extra = {"xmult"}})
        ret.vars.colours = { G.C.GREEN }
        return ret
    end,
}

Sagatro.Pip{ -- The Gun (184)
    key = "the_gun",
    name = "The Gun",
    artist_credits = {"huycorn"},
    atlas = "die_bodies_n_pips",
    saga_group = "one_more_die",
    pools = { [SAGA_GROUP_POOL.omd] = true },
    pos = { x = 4, y = 7 },
    config = {extra = {"pips"}},
    attributes = {},
    rarity = 2,
    cost = 2,
    blueprint_compat = false,
    demicoloncompat = false,
    eternal_compat = false,
    perishable_compat = false,
    pip_index = 1,
    pip_calculate = function(self, card, context)
        local card_ability = card.ability[self.key]
        if context.setting_blind and not card.getting_sliced and not context.blueprint and not context.retrigger_joker then
            local target
            for _, v in ipairs(G.jokers.cards) do
                if v.ability.set == "sgt_Die" then
                    target = v
                    break
                end
            end
            if target and target ~= card then
                G.E_MANAGER:add_event(Event({func = function()
                    if not target.ability.shot_by_the_gun then
                        local gun_holes = {"j_sgt_cracked_gunhole", "j_sgt_bloody_gunhole", "j_sgt_festering_gunhole", "j_sgt_acid_reflux_gunhole"}
                        local chosen = pseudorandom_element(gun_holes, pseudoseed("the_gun_shot"))
                        local message = Sagatro.arbitrary_pip_apply(chosen, nil, target, nil, true)
                        if message and message ~= "Failed: pip is eternal." then
                            target.ability.shot_by_the_gun = true
                            target:juice_up()
                        end
                    else
                        SMODS.destroy_cards(target, {immediate = true})
                    end
                return true end}))
                return {
                    message = localize("k_bang_ex"),
                    sound = "sgt_gun1",
                }
            end
        end
    end,
    loc_vars = function(self, info_queue, card)
        local ret = Sagatro.pip_loc_vars(info_queue, card)
        info_queue[#info_queue+1] = {set = "Other", key = "sgt_gun_holes"}
        info_queue[#info_queue+1] = {set = "Other", key = "sgt_eternal_pip"}
        ret.vars.colours = { G.C.PURPLE }
        return ret
    end,
}

Sagatro.Pip{ -- Cracked Gun Hole (185)
    key = "cracked_gunhole",
    name = "Cracked Gun Hole",
    artist_credits = {"huycorn"},
    atlas = "die_bodies_n_pips",
    saga_group = "one_more_die",
    pools = { [SAGA_GROUP_POOL.omd] = true },
    pos = { x = 7, y = 3 },
    config = {extra = {odds = 6, retriggers = 4}},
    attributes = {"retrigger", "face", "chance", "debuff"},
    rarity = "sgt_unknown",
    cost = 2,
    blueprint_compat = false,
    demicoloncompat = false,
    eternal_compat = false,
    perishable_compat = false,
    pip_index = 1,
    pip_calculate = function(self, card, context)
        local card_ability = card.ability[self.key]
        if context.repetition and context.cardarea == G.play then
            if context.other_card:is_face() then
                return {
                    repetitions = card_ability.extra.retriggers,
                }
            end
        end
        if context.end_of_round and context.main_eval and not context.blueprint and not context.retrigger_joker then
            if SMODS.pseudorandom_probability(card, "cracked_gunhole_debuff", 1, card_ability.extra.odds) then
                SMODS.debuff_card(card, true, "j_sgt_cracked_gunhole", true)
                return {
                    message = localize("k_debuffed"),
                    colour = G.C.RED,
                }
            end
        end
    end,
    loc_vars = function(self, info_queue, card)
        local ret = Sagatro.pip_loc_vars(info_queue, card, {extra = {"retriggers"}})
        local card_ability = card.ability[self.key] or card.ability
        local n, d = SMODS.get_probability_vars(card, 1, card_ability.extra.odds, "cracked_gunhole_debuff")
        table.insert(ret.vars, n)
        table.insert(ret.vars, d)
        ret.vars.colours = { G.C.PURPLE }
        return ret
    end,
    joker_display_def = function(JokerDisplay)
        return {
            extra = {
                {
                    { text = "(" },
                    { ref_table = "card.joker_display_values", ref_value = "odds" },
                    { text = ")" },
                }
            },
            extra_config = { colour = G.C.GREEN, scale = 0.3 },
            calc_function = function(card)
                card.joker_display_values.odds = localize { type = 'variable', key = "jdis_odds", vars = { 0, 0 } }
                if card.ability.set ~= "sgt_Die" then return end
                local card_ability = card.ability.j_sgt_cracked_gunhole
                local numerator, denominator = SMODS.get_probability_vars(card, 1, card_ability.extra.odds, "cracked_gunhole_debuff")
                card.joker_display_values.odds = localize { type = 'variable', key = "jdis_odds", vars = { numerator, denominator } }
            end,
            retrigger_function = function(playing_card, scoring_hand, held_in_hand, joker_card)
                if held_in_hand then return 0 end
                if context.die.ability.set ~= "sgt_Die" then return 0 end
                local card_ability = joker_card.ability.j_sgt_cracked_gunhole
                return playing_card:is_face() and card_ability.extra.retriggers*JokerDisplay.calculate_joker_triggers(joker_card) or 0
            end,
        }
    end,
}

Sagatro.Pip{ -- Bloody Gun Hole (186)
    key = "bloody_gunhole",
    name = "Bloody Gun Hole",
    artist_credits = {"huycorn"},
    atlas = "die_bodies_n_pips",
    saga_group = "one_more_die",
    pools = { [SAGA_GROUP_POOL.omd] = true },
    pos = { x = 7, y = 4 },
    config = {extra = {odds = 6, xmult = 1.5}},
    attributes = {"xmult", "face", "chance", "debuff"},
    rarity = "sgt_unknown",
    cost = 2,
    blueprint_compat = false,
    demicoloncompat = false,
    eternal_compat = false,
    perishable_compat = false,
    pip_index = 1,
    pip_calculate = function(self, card, context)
        local card_ability = card.ability[self.key]
        if context.individual and context.cardarea == G.play then
            if context.other_card:is_face() then
                return {
                    xmult = card_ability.extra.xmult,
                }
            end
        end
        if context.end_of_round and context.main_eval and not context.blueprint and not context.retrigger_joker then
            if SMODS.pseudorandom_probability(card, "bloody_gunhole_debuff", 1, card_ability.extra.odds) then
                SMODS.debuff_card(card, true, "j_sgt_bloody_gunhole", true)
                return {
                    message = localize("k_debuffed"),
                    colour = G.C.RED,
                }
            end
        end
    end,
    loc_vars = function(self, info_queue, card)
        local ret = Sagatro.pip_loc_vars(info_queue, card, {extra = {"xmult"}})
        local card_ability = card.ability[self.key] or card.ability
        local n, d = SMODS.get_probability_vars(card, 1, card_ability.extra.odds, "bloody_gunhole_debuff")
        table.insert(ret.vars, n)
        table.insert(ret.vars, d)
        ret.vars.colours = { G.C.PURPLE }
        return ret
    end,
    joker_display_def = function(JokerDisplay)
        return {
            extra = {
                {
                    { text = "(" },
                    { ref_table = "card.joker_display_values", ref_value = "odds" },
                    { text = ")" },
                }
            },
            extra_config = { colour = G.C.GREEN, scale = 0.3 },
            text = {
                {
                    border_nodes = {
                        { text = "X" },
                        { ref_table = "card.joker_display_values", ref_value = "xmult", retrigger_type = "exp" }
                    }
                }
            },
            calc_function = function(card)
                card.joker_display_values.xmult = 1
                card.joker_display_values.odds = localize { type = 'variable', key = "jdis_odds", vars = { 0, 0 } }
                if card.ability.set ~= "sgt_Die" then return end
                local card_ability = card.ability.j_sgt_bloody_gunhole
                local count = 0
                local text, _, scoring_hand = JokerDisplay.evaluate_hand()
                if text ~= 'Unknown' then
                    for _, scoring_card in pairs(scoring_hand) do
                        if scoring_card:is_face() then
                            count = count +
                                JokerDisplay.calculate_card_triggers(scoring_card, scoring_hand)
                        end
                    end
                end
                card.joker_display_values.xmult = card_ability.extra.xmult^count
                local numerator, denominator = SMODS.get_probability_vars(card, 1, card_ability.extra.odds, "bloody_gunhole_debuff")
                card.joker_display_values.odds = localize { type = 'variable', key = "jdis_odds", vars = { numerator, denominator } }
            end,
        }
    end,
}

Sagatro.Pip{ -- Festering Gun Hole (187)
    key = "festering_gunhole",
    name = "Festering Gun Hole",
    artist_credits = {"huycorn"},
    atlas = "die_bodies_n_pips",
    saga_group = "one_more_die",
    pools = { [SAGA_GROUP_POOL.omd] = true },
    pos = { x = 7, y = 5 },
    config = {extra = {odds = 6, money = 5}},
    attributes = {"economy", "face", "chance", "debuff"},
    rarity = "sgt_unknown",
    cost = 2,
    blueprint_compat = false,
    demicoloncompat = false,
    eternal_compat = false,
    perishable_compat = false,
    pip_index = 1,
    pip_calculate = function(self, card, context)
        local card_ability = card.ability[self.key]
        if context.individual and context.cardarea == G.play then
            if context.other_card:is_face() then
                G.GAME.dollar_buffer = (G.GAME.dollar_buffer or 0) + card_ability.extra.money
                if not (Talisman and Talisman.config_file.disable_anims) then G.E_MANAGER:add_event(Event({func = (function() G.GAME.dollar_buffer = 0; return true end)})) else G.GAME.dollar_buffer = 0 end
                return {
                    dollars = card_ability.extra.money
                }
            end
        end
        if context.end_of_round and context.main_eval and not context.blueprint and not context.retrigger_joker then
            if SMODS.pseudorandom_probability(card, "festering_gunhole_debuff", 1, card_ability.extra.odds) then
                SMODS.debuff_card(card, true, "j_sgt_festering_gunhole", true)
                return {
                    message = localize("k_debuffed"),
                    colour = G.C.RED,
                }
            end
        end
    end,
    loc_vars = function(self, info_queue, card)
        local ret = Sagatro.pip_loc_vars(info_queue, card, {extra = {"money"}})
        local card_ability = card.ability[self.key] or card.ability
        local n, d = SMODS.get_probability_vars(card, 1, card_ability.extra.odds, "festering_gunhole_debuff")
        table.insert(ret.vars, n)
        table.insert(ret.vars, d)
        ret.vars.colours = { G.C.PURPLE }
        return ret
    end,
    joker_display_def = function(JokerDisplay)
        return {
            extra = {
                {
                    { text = "(" },
                    { ref_table = "card.joker_display_values", ref_value = "odds" },
                    { text = ")" },
                }
            },
            extra_config = { colour = G.C.GREEN, scale = 0.3 },
            text = {
                { text = "+$" },
                { ref_table = "card.joker_display_values", ref_value = "money", retrigger_type = "mult" },
            },
            text_config = { colour = G.C.GOLD },
            calc_function = function(card)
                card.joker_display_values.money = 0
                card.joker_display_values.odds = localize { type = 'variable', key = "jdis_odds", vars = { 0, 0 } }
                if card.ability.set ~= "sgt_Die" then return end
                local card_ability = card.ability.j_sgt_festering_gunhole
                local count = 0
                local text, _, scoring_hand = JokerDisplay.evaluate_hand()
                if text ~= 'Unknown' then
                    for _, scoring_card in pairs(scoring_hand) do
                        if scoring_card:is_face() then
                            count = count +
                                JokerDisplay.calculate_card_triggers(scoring_card, scoring_hand)
                        end
                    end
                end
                card.joker_display_values.money = card_ability.extra.money*count
                local numerator, denominator = SMODS.get_probability_vars(card, 1, card_ability.extra.odds, "festering_gunhole_debuff")
                card.joker_display_values.odds = localize { type = 'variable', key = "jdis_odds", vars = { numerator, denominator } }
            end,
        }
    end,
}

Sagatro.Pip{ -- Acid Reflux Gun Hole (188)
    key = "acid_reflux_gunhole",
    name = "Acid Reflux Gun Hole",
    artist_credits = {"huycorn"},
    atlas = "die_bodies_n_pips",
    saga_group = "one_more_die",
    pools = { [SAGA_GROUP_POOL.omd] = true },
    pos = { x = 7, y = 6 },
    config = {extra = {odds = 6}},
    attributes = {"modify_card", "enhancements", "face", "chance", "debuff"},
    rarity = "sgt_unknown",
    cost = 2,
    blueprint_compat = false,
    demicoloncompat = false,
    eternal_compat = false,
    perishable_compat = false,
    pip_index = 1,
    pip_calculate = function(self, card, context)
        local card_ability = card.ability[self.key]
        if context.before and not context.blueprint and not context.retrigger_joker then
            for _, v in ipairs(context.full_hand) do
                if v:is_face() then
                    local _pool, pool_key = get_current_pool("Enhanced", nil, nil, "acid_reflux_gunhole")
                    local chosen_enh = pseudorandom_element(_pool, pseudoseed(pool_key))
                    local it = 1
                    while chosen_enh == "UNAVAILABLE" do
                        chosen_enh = pseudorandom_element(_pool, pseudoseed(pool_key.."_resample"..it))
                        it = it + 1
                    end
                    v:set_ability(chosen_enh, nil, true)
                    G.E_MANAGER:add_event(Event({
                        func = function()
                            v:juice_up()
                            return true
                        end
                    }))
                end
            end
            return {
                message = localize('k_enhanced_ex'),
            }
        end
        if context.end_of_round and context.main_eval and not context.blueprint and not context.retrigger_joker then
            if SMODS.pseudorandom_probability(card, "acid_reflux_gunhole_debuff", 1, card_ability.extra.odds) then
                SMODS.debuff_card(card, true, "j_sgt_acid_reflux_gunhole", true)
                return {
                    message = localize("k_debuffed"),
                    colour = G.C.RED,
                }
            end
        end
    end,
    loc_vars = function(self, info_queue, card)
        local ret = Sagatro.pip_loc_vars(info_queue, card)
        local card_ability = card.ability[self.key] or card.ability
        local n, d = SMODS.get_probability_vars(card, 1, card_ability.extra.odds, "acid_reflux_gunhole_debuff")
        table.insert(ret.vars, n)
        table.insert(ret.vars, d)
        ret.vars.colours = { G.C.PURPLE }
        return ret
    end,
    joker_display_def = function(JokerDisplay)
        return {
            extra = {
                {
                    { text = "(" },
                    { ref_table = "card.joker_display_values", ref_value = "odds" },
                    { text = ")" },
                }
            },
            extra_config = { colour = G.C.GREEN, scale = 0.3 },
            calc_function = function(card)
                card.joker_display_values.odds = localize { type = 'variable', key = "jdis_odds", vars = { 0, 0 } }
                if card.ability.set ~= "sgt_Die" then return end
                local card_ability = card.ability.j_sgt_acid_reflux_gunhole
                local numerator, denominator = SMODS.get_probability_vars(card, 1, card_ability.extra.odds, "acid_reflux_gunhole_debuff")
                card.joker_display_values.odds = localize { type = 'variable', key = "jdis_odds", vars = { numerator, denominator } }
            end,
        }
    end,
}

Sagatro.Pip{ -- Single Star (249)
    key = "single_star",
    name = "Single Star",
    artist_credits = {"huycorn"},
    atlas = "single_star",
    saga_group = "one_more_die",
    pools = { [SAGA_GROUP_POOL.omd] = true },
    pos = { x = 0, y = 0 },
    config = {type = "High Card", extra = {xmult = 1}},
    attributes = {"xmult", "scaling"},
    rarity = "sgt_obscure",
    cost = 4,
    blueprint_compat = false,
    demicoloncompat = false,
    eternal_compat = false,
    perishable_compat = false,
    pip_index = 1,
    pip_family = "cosmic_entity",
    pip_calculate = function(self, card, context)
        local card_ability = card.ability[self.key]
        if context.joker_main then
            card_ability.extra.xmult = to_number(G.GAME.hands[card_ability.type].level)
            if card_ability.extra.xmult > 1 then
                return {
                    xmult = card_ability.extra.xmult,
                }
            end
        end
    end,
    pip_update = function(self, card, dt)
        if G.STAGE == G.STAGES.RUN and not card.displaying_save then
            local card_ability = card.ability[self.key]
            card_ability.extra.xmult = to_number(G.GAME.hands[card_ability.type].level)
        end
    end,
    update = function(self, card, dt)
        Sagatro.Pip.update(self, card, dt)
        if G.STAGE == G.STAGES.RUN and not card.displaying_save then
            card.ability.extra.xmult = to_number(G.GAME.hands[card.ability.type].level)
        end
    end,
    loc_vars = function(self, info_queue, card)
        local ret = Sagatro.pip_loc_vars(info_queue, card)
        local card_ability = card.ability[self.key] or card.ability
        table.insert(ret.vars, math.max(card_ability.extra.xmult, 1))
        table.insert(ret.vars, localize(card_ability.type, "poker_hands"))
        ret.vars.colours = { G.C.BLACK }
        return ret
    end,
    joker_display_def = function(JokerDisplay)
        return {
            text = {
                {
                    border_nodes = {
                        { text = "X" },
                        { ref_table = "card.joker_display_values", ref_value = "xmult", retrigger_type = "exp" }
                    }
                }
            },
            calc_function = function(card)
                card.joker_display_values.xmult = 1
                if card.ability.set ~= "sgt_Die" then return end
                local card_ability = card.ability.j_sgt_single_star
                card.joker_display_values.xmult = to_number(G.GAME.hands[card_ability.type].level)
            end,
        }
    end,
}

Sagatro.Pip{ -- Binary Star (250)
    key = "binary_star",
    name = "Binary Star",
    artist_credits = {"huycorn"},
    atlas = "binary_star",
    saga_group = "one_more_die",
    pools = { [SAGA_GROUP_POOL.omd] = true },
    pos = { x = 0, y = 0 },
    config = {type = "Pair", extra = {xmult = 1}},
    attributes = {"xmult", "scaling"},
    rarity = "sgt_obscure",
    cost = 4,
    blueprint_compat = false,
    demicoloncompat = false,
    eternal_compat = false,
    perishable_compat = false,
    pip_index = 2,
    pip_family = "cosmic_entity",
    pip_calculate = function(self, card, context)
        local card_ability = card.ability[self.key]
        if context.joker_main then
            card_ability.extra.xmult = to_number(G.GAME.hands[card_ability.type].level)
            if card_ability.extra.xmult > 1 then
                return {
                    xmult = card_ability.extra.xmult,
                }
            end
        end
    end,
    pip_update = function(self, card, dt)
        if G.STAGE == G.STAGES.RUN and not card.displaying_save then
            local card_ability = card.ability[self.key]
            card_ability.extra.xmult = to_number(G.GAME.hands[card_ability.type].level)
        end
    end,
    update = function(self, card, dt)
        Sagatro.Pip.update(self, card, dt)
        if G.STAGE == G.STAGES.RUN and not card.displaying_save then
            card.ability.extra.xmult = to_number(G.GAME.hands[card.ability.type].level)
        end
    end,
    loc_vars = function(self, info_queue, card)
        local ret = Sagatro.pip_loc_vars(info_queue, card)
        local card_ability = card.ability[self.key] or card.ability
        table.insert(ret.vars, math.max(card_ability.extra.xmult, 1))
        table.insert(ret.vars, localize(card_ability.type, "poker_hands"))
        ret.vars.colours = { G.C.BLACK }
        return ret
    end,
    joker_display_def = function(JokerDisplay)
        return {
            text = {
                {
                    border_nodes = {
                        { text = "X" },
                        { ref_table = "card.joker_display_values", ref_value = "xmult", retrigger_type = "exp" }
                    }
                }
            },
            calc_function = function(card)
                card.joker_display_values.xmult = 1
                if card.ability.set ~= "sgt_Die" then return end
                local card_ability = card.ability.j_sgt_binary_star
                card.joker_display_values.xmult = to_number(G.GAME.hands[card_ability.type].level)
            end,
        }
    end,
}

Sagatro.Pip{ -- Trinary Star (251)
    key = "trinary_star",
    name = "Trinary Star",
    artist_credits = {"huycorn"},
    atlas = "trinary_star",
    saga_group = "one_more_die",
    pools = { [SAGA_GROUP_POOL.omd] = true },
    pos = { x = 0, y = 0 },
    config = {type = "Three of a Kind", extra = {xmult = 1}},
    attributes = {"xmult", "scaling"},
    rarity = "sgt_obscure",
    cost = 4,
    blueprint_compat = false,
    demicoloncompat = false,
    eternal_compat = false,
    perishable_compat = false,
    pip_index = 3,
    pip_family = "cosmic_entity",
    pip_calculate = function(self, card, context)
        local card_ability = card.ability[self.key]
        if context.joker_main then
            card_ability.extra.xmult = to_number(G.GAME.hands[card_ability.type].level)
            if card_ability.extra.xmult > 1 then
                return {
                    xmult = card_ability.extra.xmult,
                }
            end
        end
    end,
    pip_update = function(self, card, dt)
        if G.STAGE == G.STAGES.RUN and not card.displaying_save then
            local card_ability = card.ability[self.key]
            card_ability.extra.xmult = to_number(G.GAME.hands[card_ability.type].level)
        end
    end,
    update = function(self, card, dt)
        Sagatro.Pip.update(self, card, dt)
        if G.STAGE == G.STAGES.RUN and not card.displaying_save then
            card.ability.extra.xmult = to_number(G.GAME.hands[card.ability.type].level)
        end
    end,
    loc_vars = function(self, info_queue, card)
        local ret = Sagatro.pip_loc_vars(info_queue, card)
        local card_ability = card.ability[self.key] or card.ability
        table.insert(ret.vars, math.max(card_ability.extra.xmult, 1))
        table.insert(ret.vars, localize(card_ability.type, "poker_hands"))
        ret.vars.colours = { G.C.BLACK }
        return ret
    end,
    joker_display_def = function(JokerDisplay)
        return {
            text = {
                {
                    border_nodes = {
                        { text = "X" },
                        { ref_table = "card.joker_display_values", ref_value = "xmult", retrigger_type = "exp" }
                    }
                }
            },
            calc_function = function(card)
                card.joker_display_values.xmult = 1
                if card.ability.set ~= "sgt_Die" then return end
                local card_ability = card.ability.j_sgt_trinary_star
                card.joker_display_values.xmult = to_number(G.GAME.hands[card_ability.type].level)
            end,
        }
    end,
}

Sagatro.Pip{ -- Quadruple Star (252)
    key = "quadruple_star",
    name = "Quadruple Star",
    artist_credits = {"huycorn"},
    atlas = "quadruple_star",
    saga_group = "one_more_die",
    pools = { [SAGA_GROUP_POOL.omd] = true },
    pos = { x = 0, y = 0 },
    config = {type = "Four of a Kind", extra = {xmult = 1}},
    attributes = {"xmult", "scaling"},
    rarity = "sgt_obscure",
    cost = 4,
    blueprint_compat = false,
    demicoloncompat = false,
    eternal_compat = false,
    perishable_compat = false,
    pip_index = 4,
    pip_family = "cosmic_entity",
    pip_calculate = function(self, card, context)
        local card_ability = card.ability[self.key]
        if context.joker_main then
            card_ability.extra.xmult = to_number(G.GAME.hands[card_ability.type].level)
            if card_ability.extra.xmult > 1 then
                return {
                    xmult = card_ability.extra.xmult,
                }
            end
        end
    end,
    pip_update = function(self, card, dt)
        if G.STAGE == G.STAGES.RUN and not card.displaying_save then
            local card_ability = card.ability[self.key]
            card_ability.extra.xmult = to_number(G.GAME.hands[card_ability.type].level)
        end
    end,
    update = function(self, card, dt)
        Sagatro.Pip.update(self, card, dt)
        if G.STAGE == G.STAGES.RUN and not card.displaying_save then
            card.ability.extra.xmult = to_number(G.GAME.hands[card.ability.type].level)
        end
    end,
    loc_vars = function(self, info_queue, card)
        local ret = Sagatro.pip_loc_vars(info_queue, card)
        local card_ability = card.ability[self.key] or card.ability
        table.insert(ret.vars, math.max(card_ability.extra.xmult, 1))
        table.insert(ret.vars, localize(card_ability.type, "poker_hands"))
        ret.vars.colours = { G.C.BLACK }
        return ret
    end,
    joker_display_def = function(JokerDisplay)
        return {
            text = {
                {
                    border_nodes = {
                        { text = "X" },
                        { ref_table = "card.joker_display_values", ref_value = "xmult", retrigger_type = "exp" }
                    }
                }
            },
            calc_function = function(card)
                card.joker_display_values.xmult = 1
                if card.ability.set ~= "sgt_Die" then return end
                local card_ability = card.ability.j_sgt_quadruple_star
                card.joker_display_values.xmult = to_number(G.GAME.hands[card_ability.type].level)
            end,
        }
    end,
}

Sagatro.Pip{ -- Quintuple Star (253)
    key = "quintuple_star",
    name = "Quintuple Star",
    artist_credits = {"huycorn"},
    atlas = "quintuple_star",
    saga_group = "one_more_die",
    pools = { [SAGA_GROUP_POOL.omd] = true },
    pos = { x = 0, y = 0 },
    config = {type = "Flush", extra = {xmult = 1}},
    attributes = {"xmult", "scaling"},
    rarity = "sgt_obscure",
    cost = 4,
    blueprint_compat = false,
    demicoloncompat = false,
    eternal_compat = false,
    perishable_compat = false,
    pip_index = 5,
    pip_family = "cosmic_entity",
    pip_calculate = function(self, card, context)
        local card_ability = card.ability[self.key]
        if context.joker_main then
            card_ability.extra.xmult = to_number(G.GAME.hands[card_ability.type].level)
            if card_ability.extra.xmult > 1 then
                return {
                    xmult = card_ability.extra.xmult,
                }
            end
        end
    end,
    pip_update = function(self, card, dt)
        if G.STAGE == G.STAGES.RUN and not card.displaying_save then
            local card_ability = card.ability[self.key]
            card_ability.extra.xmult = to_number(G.GAME.hands[card_ability.type].level)
        end
    end,
    update = function(self, card, dt)
        Sagatro.Pip.update(self, card, dt)
        if G.STAGE == G.STAGES.RUN and not card.displaying_save then
            card.ability.extra.xmult = to_number(G.GAME.hands[card.ability.type].level)
        end
    end,
    loc_vars = function(self, info_queue, card)
        local ret = Sagatro.pip_loc_vars(info_queue, card)
        local card_ability = card.ability[self.key] or card.ability
        table.insert(ret.vars, math.max(card_ability.extra.xmult, 1))
        table.insert(ret.vars, localize(card_ability.type, "poker_hands"))
        ret.vars.colours = { G.C.BLACK }
        return ret
    end,
    joker_display_def = function(JokerDisplay)
        return {
            text = {
                {
                    border_nodes = {
                        { text = "X" },
                        { ref_table = "card.joker_display_values", ref_value = "xmult", retrigger_type = "exp" }
                    }
                }
            },
            calc_function = function(card)
                card.joker_display_values.xmult = 1
                if card.ability.set ~= "sgt_Die" then return end
                local card_ability = card.ability.j_sgt_quintuple_star
                card.joker_display_values.xmult = to_number(G.GAME.hands[card_ability.type].level)
            end,
        }
    end,
}

Sagatro.Pip{ -- Sextuple Star (254)
    key = "sextuple_star",
    name = "Sextuple Star",
    artist_credits = {"huycorn"},
    atlas = "sextuple_star",
    saga_group = "one_more_die",
    pools = { [SAGA_GROUP_POOL.omd] = true },
    pos = { x = 0, y = 0 },
    config = {extra = {xmult = 0}},
    attributes = {"xmult", "scaling"},
    rarity = "sgt_obscure",
    cost = 4,
    blueprint_compat = false,
    demicoloncompat = false,
    eternal_compat = false,
    perishable_compat = false,
    pip_index = 6,
    pip_family = "cosmic_entity",
    pip_calculate = function(self, card, context)
        local card_ability = card.ability[self.key]
        if context.poker_hand_changed then
            local change = to_number(context.new_level - context.old_level)
            if change > 0 then
                card_ability.extra.xmult = card_ability.extra.xmult + change
            end
        end
        if context.joker_main and card_ability.extra.xmult > 1 then
            return {
                xmult = card_ability.extra.xmult,
            }
        end
    end,
    loc_vars = function(self, info_queue, card)
        local ret = Sagatro.pip_loc_vars(info_queue, card)
        local card_ability = card.ability[self.key] or card.ability
        table.insert(ret.vars, math.max(card_ability.extra.xmult, 1))
        ret.vars.colours = { G.C.BLACK }
        return ret
    end,
    joker_display_def = function(JokerDisplay)
        return {
            text = {
                {
                    border_nodes = {
                        { text = "X" },
                        { ref_table = "card.joker_display_values", ref_value = "xmult", retrigger_type = "exp" }
                    }
                }
            },
            calc_function = function(card)
                card.joker_display_values.xmult = 1
                if card.ability.set ~= "sgt_Die" then return end
                local card_ability = card.ability.j_sgt_sextuple_star
                card.joker_display_values.xmult = math.max(card_ability.extra.xmult, 1)
            end,
        }
    end,
}

Sagatro.Pip{ -- The Infinity (255)
    key = "the_infinity",
    name = "The Infinity",
    artist_credits = {"huycorn"},
    atlas = "die_bodies_n_pips",
    saga_group = "one_more_die",
    pools = { [SAGA_GROUP_POOL.omd] = true },
    pos = { x = 0, y = 1 },
    soul_atlas = "the_infinity",
    soul_pos = { x = 0, y = 0 },
    no_front = true,
    config = {},
    attributes = {"economy"},
    rarity = 4,
    cost = 5,
    blueprint_compat = false,
    demicoloncompat = false,
    eternal_compat = false,
    perishable_compat = false,
    pip_index = 6,
    allow_any_pip_index = true,
    pip_add_to_deck = function(self, card, from_debuff)
        G.GAME.all_free_rolls = true
        Sagatro.global_set_cost()
    end,
    pip_remove_from_deck = function(self, card, from_debuff)
        if G.jokers then
            for _, v in ipairs(G.jokers.cards) do
                if v.ability.set == "sgt_Die" and Sagatro.get_current_pip(v) == self.key then
                    return
                end
            end
        end
        G.GAME.all_free_rolls = nil
        Sagatro.global_set_cost()
    end,
    in_pool = function(self, args)
        local add, options = Sagatro.Pip.in_pool(self, args)
        if Sagatro.storyline_check(self.saga_group) then
            add = true
        end
        return add, options
    end,
    loc_vars = function(self, info_queue, card)
        local ret = Sagatro.pip_loc_vars(info_queue, card)
        return ret
    end,
}