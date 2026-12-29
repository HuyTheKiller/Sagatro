SMODS.Joker{ -- Mirror (31)
    key = "mirror",
    name = "Mirror",
    artist_credits = {"amy"},
    atlas = "alice_in_mirrorworld",
    saga_group = "alice_in_mirrorworld",
    saga_difficulty = function() return 5 end,
    pos = { x = 0, y = 0 },
    pools = { [SAGA_GROUP_POOL.alice_m] = true },
    config = {type = "Pair"},
    attributes = {"modify_card", "suit"},
    rarity = 1,
    cost = 3,
    blueprint_compat = false,
    demicoloncompat = false,
    eternal_compat = true,
    perishable_compat = false,
    set_ability = function(self, card, initial, delay_sprites)
        if Sagatro.storyline_check("pocket_mirror") then
            card.ability.extra_slots_used = -1
        end
    end,
    calculate = function(self, card, context)
        if context.before and context.scoring_name == card.ability.type then
            local ranks = {}
            for _, v in ipairs(context.scoring_hand) do
                if not SMODS.has_no_rank(v) then
                    ranks[v.base.value] = (ranks[v.base.value] or 0) + 1
                end
            end
            local max_count, rank = 0, nil
            for k, v in pairs(ranks) do
                if max_count < v then max_count = v; rank = k end
            end
            local i = 1
            local _card = context.scoring_hand[i]
            while _card and SMODS.has_no_rank(_card)
            and _card.base.value ~= rank do
                i = i + 1
                _card = context.scoring_hand[i]
            end
            local orig_card = _card
            i = i + 1
            _card = context.scoring_hand[i]
            while _card and SMODS.has_no_rank(_card)
            and _card.base.value ~= rank do
                i = i + 1
                _card = context.scoring_hand[i]
            end
            if _card then
                G.E_MANAGER:add_event(Event({
                    func = function()
                        _card:juice_up()
                        assert(SMODS.change_base(_card, orig_card.base.suit, nil))
                        return true
                    end
                }))
                return {
                    message = localize("k_smeared_ex"),
                    colour = G.C.FILTER,
                    no_retrigger = true,
                }
            end
        end
    end,
    add_to_deck = function(self, card, from_debuff)
        if G.GAME.story_mode and not from_debuff then
            Sagatro.init_storyline(self and self.saga_group or "alice_in_mirrorworld", true)
            if Sagatro.storyline_check("alice_in_wonderland") then
                G.GAME.mirror_hint_to_progress = true
                if G.GAME.awaiting_mirror then
                    G.GAME.awaiting_mirror = nil
                    change_shop_size(-1)
                end
            elseif Sagatro.storyline_check("pocket_mirror") then
                G.GAME.show_main_storyline = true
            end
        end
    end,
    in_pool = function(self, args)
        if Sagatro.storyline_check("pocket_mirror") then
            return Sagatro.event_check("facing_egliette")
        end
        return not G.GAME.story_mode
    end,
    loc_vars = function(self, info_queue, card)
        if (Sagatro.storyline_check("alice_in_wonderland") and not Sagatro.storyline_check(self.saga_group))
        or (G.STAGE == G.STAGES.MAIN_MENU and Sagatro.config.DisableOtherJokers and not card.displaying_save) then
            info_queue[#info_queue+1] = {generate_ui = saga_tooltip, set = "Saga Tooltip", key = "interwoven_storyline_start",
            specific_vars = {localize('ph_alice_in_mirr'), self.saga_difficulty(), colours = {G.C.SAGA_DIFFICULTY[self.saga_difficulty()]}}, title = localize("saga_storyline_start")}
            info_queue[#info_queue+1] = {generate_ui = saga_tooltip, set = "Saga Tooltip", key = "alice_in_mirrorworld_mech", title = localize("saga_mechanic")}
        end
        if Sagatro.storyline_check(self.saga_group) and not Sagatro.storyline_check("pocket_mirror") then
            info_queue[#info_queue+1] = G.GAME.inversed_scaling
            and {set = "Other", key = "sgt_mirrorworld_tooltip", specific_vars = {G.GAME.switch_bonus}}
            or {set = "Other", key = "sgt_realworld_tooltip", specific_vars = {G.GAME.switch_bonus}}
        end
        if G.GAME.mirror_switch_cooldown then
            info_queue[#info_queue+1] = {set = "Other", key = "sgt_switch_cooldown"}
        end
        if G.GAME.free_reroll_tooltip then
            info_queue[#info_queue+1] = {set = "Other", key = "free_reroll_tooltip", specific_vars = {Sagatro.ability.switch_bonus}}
        end
        if G.GAME.mirror_hint_to_progress then
            info_queue[#info_queue+1] = {generate_ui = saga_tooltip, set = "Saga Tooltip", key = "mirror"}
        end
        return {vars = {localize(card.ability.type, "poker_hands")}}
    end,
    set_badges = function(self, card, badges)
        badges[#badges+1] = create_badge(localize('ph_alice_in_mirr'), G.C.SGT_SAGADITION, G.C.WHITE, 1 )
    end,
    joker_display_def = function(JokerDisplay)
        return {
            text = {
                { text = "(" },
                { ref_table = "card.joker_display_values", ref_value = "active" },
                { text = ")" },
            },
            text_config = { colour = G.C.UI.TEXT_INACTIVE },
            calc_function = function(card)
                local text, _, _ = JokerDisplay.evaluate_hand()
                local is_pair = text == card.ability.type
                card.joker_display_values.active = is_pair and localize("jdis_active") or localize("jdis_inactive")
            end,
        }
    end,
}

SMODS.Joker{ -- Oyster (32)
    key = "white_pawn",
    name = "Oyster",
    artist_credits = {"huycorn"},
    atlas = "alice_in_mirrorworld",
    saga_group = "alice_in_mirrorworld",
    mirrorworld = true,
    pos = { x = 1, y = 0 },
    pools = { [SAGA_GROUP_POOL.alice_m] = true },
    config = {type = "Straight", extra_type = "Straight Flush"},
    attributes = {"hand_type", "destroy_card", "suit", "spades", "clubs", "hearts", "diamonds"},
    rarity = 1,
    cost = 3,
    blueprint_compat = false,
    demicoloncompat = false,
    eternal_compat = true,
    perishable_compat = true,
    calculate = function(self, card, context)
        if context.before and not context.blueprint and not context.retrigger_joker
        and context.poker_hands and next(context.poker_hands[card.ability.type]) then
            local hearts_diamonds = 0
            local target
            for _, v in ipairs(context.scoring_hand) do
                if v:is_suit("Hearts", true) or v:is_suit("Diamonds", true) then
                    hearts_diamonds = hearts_diamonds + 1
                    v.white_pawn_marked = hearts_diamonds == 1 or nil
                    target = hearts_diamonds == 1 and v or target
                end
            end
            if hearts_diamonds == 1 then
                card.ability.triggered = true
            elseif target then
                target.white_pawn_marked = nil
            end
        end
        if context.destroy_card and card.ability.triggered and context.destroy_card.white_pawn_marked then
            card.ability.triggered = nil
            return {remove = true}
        end
        if context.after and not context.blueprint and not context.retrigger_joker
        and context.scoring_name == card.ability.extra_type then
            local temp_ID, highest_card = 0, nil
            for _, v in ipairs(context.scoring_hand) do
                if v:is_suit("Spades", true) or v:is_suit("Clubs", true) then
                    if not SMODS.has_no_rank(v) then
                        if temp_ID < v.base.id then
                            temp_ID = v.base.id
                            highest_card = v
                        end
                    end
                end
            end
            if highest_card then
                local percent = 1.15 - (1 - 0.999) / (1 - 0.998) * 0.3
                G.E_MANAGER:add_event(Event({
                    trigger = 'after',
                    delay = 0.15,
                    func = function()
                        if card.facing == "front" then
                            card.genuine_flip = true
                            play_sound('card1', percent)
                            card:juice_up(0.3, 0.3)
                            card:flip()
                        end
                        return true
                    end
                }))
                G.E_MANAGER:add_event(Event({
                    func = function()
                        local chess_pieces = {"j_sgt_white_rook", "j_sgt_white_knight", "j_sgt_white_bishop", "j_sgt_white_queen"}
                        local chess_piece = pseudorandom_element(chess_pieces, pseudoseed("white_pawn_promote"))
                        card:set_ability(chess_piece)
                        card:set_cost()
                        SMODS.calculate_effect({message = localize("k_promoted_ex"), colour = G.C.FILTER, instant = true}, card)
                        return true
                    end
                }))
                G.E_MANAGER:add_event(Event({
                    trigger = 'after',
                    delay = 0.15,
                    func = function()
                        if card.genuine_flip then
                            card.genuine_flip = nil
                            card:flip()
                            play_sound('tarot2', percent, 0.6)
                        end
                        return true
                    end
                }))
            end
        end
    end,
    in_pool = function(self, args)
        if Sagatro.storyline_check(self and self.saga_group or "alice_in_mirrorworld") then
            return G.GAME.inversed_scaling
        end
        return not G.GAME.story_mode
    end,
    loc_vars = function(self, info_queue, card)
        return {vars = {localize(card.ability.type, "poker_hands"), localize(card.ability.extra_type, "poker_hands")}}
    end,
    set_badges = function(self, card, badges)
        badges[#badges+1] = create_badge(localize('ph_alice_in_mirr'), G.C.SGT_SAGADITION, G.C.WHITE, 1 )
    end,
    joker_display_def = function(JokerDisplay)
        return {
            text = {
                { text = "(" },
                { ref_table = "card.joker_display_values", ref_value = "active" },
                { text = ")" },
            },
            text_config = { colour = G.C.UI.TEXT_INACTIVE },
            calc_function = function(card)
                local text, poker_hands, scoring_hand = JokerDisplay.evaluate_hand()
                local is_straight_flush = text == card.ability.extra_type
                local straight_active, straight_flush_active
                if poker_hands[card.ability.type] and next(poker_hands[card.ability.type]) then
                    straight_active = true
                    local hearts_diamonds = 0
                    local temp_ID, highest_card = 0, nil
                    for _, scoring_card in pairs(scoring_hand) do
                        if scoring_card:is_suit("Hearts") or scoring_card:is_suit("Diamonds") then
                            hearts_diamonds = hearts_diamonds + 1
                        elseif is_straight_flush and scoring_card:is_suit("Spades", true) or scoring_card:is_suit("Clubs", true) then
                            if not SMODS.has_no_rank(scoring_card) then
                                if temp_ID < scoring_card.base.id then
                                    temp_ID = scoring_card.base.id
                                    highest_card = scoring_card
                                end
                            end
                        end
                    end
                    if hearts_diamonds ~= 1 then
                        straight_active = false
                    end
                    if highest_card then
                        straight_flush_active = true
                    end
                end
                card.joker_display_values.active = card:can_calculate()
                and (straight_active or straight_flush_active)
                and localize("jdis_active") or localize("jdis_inactive")
            end,
        }
    end,
}

SMODS.Joker{ -- Fawn (33)
    key = "white_rook",
    name = "Fawn",
    artist_credits = {"huycorn"},
    atlas = "alice_in_mirrorworld",
    saga_group = "alice_in_mirrorworld",
    mirrorworld = true,
    pos = { x = 4, y = 2 },
    pools = { [SAGA_GROUP_POOL.alice_m] = true },
    config = {extra = {mult = 3}},
    attributes = {"hand_type", "passive", "suit", "spades", "clubs", "hearts", "diamonds"},
    rarity = 2,
    cost = 7,
    blueprint_compat = true,
    demicoloncompat = true,
    eternal_compat = true,
    perishable_compat = true,
    calculate = function(self, card, context)
        if context.joker_main then
            local hearts_diamonds, spades_clubs = 0, 0
            for _, v in ipairs(G.hand.cards) do
                if v:is_suit("Spades", true) or v:is_suit("Clubs", true) then
                    spades_clubs = spades_clubs + 1
                elseif v:is_suit("Hearts", true) or v:is_suit("Diamonds", true) then
                    hearts_diamonds = hearts_diamonds + 1
                end
            end
            if spades_clubs - hearts_diamonds ~= 0 then
                local difference = spades_clubs - hearts_diamonds
                return {
                    mult = card.ability.extra.mult*difference,
                }
            end
        end
        if context.forcetrigger then
            return {
                mult = card.ability.extra.mult,
            }
        end
    end,
    in_pool = function(self, args)
        if Sagatro.storyline_check(self and self.saga_group or "alice_in_mirrorworld") then
            return G.GAME.inversed_scaling
        end
        return not G.GAME.story_mode
    end,
    loc_vars = function(self, info_queue, card)
        if not card.fake_card then
            info_queue[#info_queue+1] = G.P_CENTERS.j_four_fingers
        end
        return {vars = {card.ability.extra.mult}}
    end,
    set_badges = function(self, card, badges)
        badges[#badges+1] = create_badge(localize('ph_alice_in_mirr'), G.C.SGT_SAGADITION, G.C.WHITE, 1 )
    end,
    joker_display_def = function(JokerDisplay)
        return {
            text = {
                { ref_table = "card.joker_display_values", ref_value = "plus" },
                { ref_table = "card.joker_display_values", ref_value = "mult", retrigger_type = "mult" }
            },
            text_config = { colour = G.C.MULT },
            calc_function = function(card)
                local hearts_diamonds, spades_clubs = 0, 0
                local mult = card.ability.extra.mult
                local playing_hand = next(G.play.cards)
                for _, playing_card in ipairs(G.hand.cards) do
                    if playing_hand or not playing_card.highlighted then
                        if playing_card.facing and not (playing_card.facing == 'back') then
                            if playing_card:is_suit("Spades", true) or playing_card:is_suit("Clubs", true) then
                                spades_clubs = spades_clubs + 1
                            elseif playing_card:is_suit("Hearts", true) or playing_card:is_suit("Diamonds", true) then
                                hearts_diamonds = hearts_diamonds + 1
                            end
                        end
                    end
                end
                card.joker_display_values.plus = "+"
                card.joker_display_values.mult = mult*(spades_clubs - hearts_diamonds)
                if not card:can_calculate() then
                    card.joker_display_values.mult = 0
                end
                if card.joker_display_values.mult < 0 then
                    card.joker_display_values.plus = ""
                end
            end,
        }
    end,
}

SMODS.Joker{ -- White Knight (34)
    key = "white_knight",
    name = "White Knight",
    artist_credits = {"huycorn"},
    atlas = "alice_in_mirrorworld",
    saga_group = "alice_in_mirrorworld",
    mirrorworld = true,
    pos = { x = 5, y = 2 },
    pools = { [SAGA_GROUP_POOL.alice_m] = true },
    config = {extra = {mult = 3}},
    attributes = {"passive", "suit", "spades", "clubs", "hearts", "diamonds"},
    rarity = 2,
    cost = 8,
    blueprint_compat = true,
    demicoloncompat = true,
    eternal_compat = true,
    perishable_compat = true,
    calculate = function(self, card, context)
        if context.joker_main then
            local hearts_diamonds, spades_clubs = 0, 0
            for _, v in ipairs(G.hand.cards) do
                if v:is_suit("Spades", true) or v:is_suit("Clubs", true) then
                    spades_clubs = spades_clubs + 1
                elseif v:is_suit("Hearts", true) or v:is_suit("Diamonds", true) then
                    hearts_diamonds = hearts_diamonds + 1
                end
            end
            if spades_clubs - hearts_diamonds ~= 0 then
                local difference = spades_clubs - hearts_diamonds
                return {
                    mult = card.ability.extra.mult*difference,
                }
            end
        end
        if context.forcetrigger then
            return {
                mult = card.ability.extra.mult,
            }
        end
    end,
    in_pool = function(self, args)
        if Sagatro.storyline_check(self and self.saga_group or "alice_in_mirrorworld") then
            return G.GAME.inversed_scaling
        end
        return not G.GAME.story_mode
    end,
    loc_vars = function(self, info_queue, card)
        if not card.fake_card then
            info_queue[#info_queue+1] = G.P_CENTERS.j_shortcut
        end
        return {vars = {card.ability.extra.mult}}
    end,
    set_badges = function(self, card, badges)
        badges[#badges+1] = create_badge(localize('ph_alice_in_mirr'), G.C.SGT_SAGADITION, G.C.WHITE, 1 )
    end,
    joker_display_def = function(JokerDisplay)
        return {
            text = {
                { ref_table = "card.joker_display_values", ref_value = "plus" },
                { ref_table = "card.joker_display_values", ref_value = "mult", retrigger_type = "mult" }
            },
            text_config = { colour = G.C.MULT },
            calc_function = function(card)
                local hearts_diamonds, spades_clubs = 0, 0
                local mult = card.ability.extra.mult
                local playing_hand = next(G.play.cards)
                for _, playing_card in ipairs(G.hand.cards) do
                    if playing_hand or not playing_card.highlighted then
                        if playing_card.facing and not (playing_card.facing == 'back') then
                            if playing_card:is_suit("Spades", true) or playing_card:is_suit("Clubs", true) then
                                spades_clubs = spades_clubs + 1
                            elseif playing_card:is_suit("Hearts", true) or playing_card:is_suit("Diamonds", true) then
                                hearts_diamonds = hearts_diamonds + 1
                            end
                        end
                    end
                end
                card.joker_display_values.plus = "+"
                card.joker_display_values.mult = mult*(spades_clubs - hearts_diamonds)
                if not card:can_calculate() then
                    card.joker_display_values.mult = 0
                end
                if card.joker_display_values.mult < 0 then
                    card.joker_display_values.plus = ""
                end
            end,
        }
    end,
}

SMODS.Joker{ -- Daisy (35)
    key = "white_bishop",
    name = "Daisy",
    artist_credits = {"huycorn"},
    atlas = "alice_in_mirrorworld",
    saga_group = "alice_in_mirrorworld",
    mirrorworld = true,
    pos = { x = 0, y = 3 },
    pools = { [SAGA_GROUP_POOL.alice_m] = true },
    config = {extra = {xmult = 3}},
    attributes = {"xmult", "suit", "spades", "clubs"},
    rarity = 2,
    cost = 7,
    blueprint_compat = true,
    demicoloncompat = true,
    eternal_compat = true,
    perishable_compat = true,
    calculate = function(self, card, context)
        if context.joker_main or context.forcetrigger then
            local spades_clubs = true
            for _, v in ipairs(context.scoring_hand) do
                if not (v:is_suit("Spades", true) or v:is_suit("Clubs", true)) then
                    spades_clubs = false
                end
            end
            if spades_clubs or context.forcetrigger then
                return {
                    x_mult = card.ability.extra.xmult,
                }
            end
        end
    end,
    in_pool = function(self, args)
        if Sagatro.storyline_check(self and self.saga_group or "alice_in_mirrorworld") then
            return G.GAME.inversed_scaling
        end
        return not G.GAME.story_mode
    end,
    loc_vars = function(self, info_queue, card)
        return {vars = {card.ability.extra.xmult}}
    end,
    set_badges = function(self, card, badges)
        badges[#badges+1] = create_badge(localize('ph_alice_in_mirr'), G.C.SGT_SAGADITION, G.C.WHITE, 1 )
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
                local text, _, scoring_hand = JokerDisplay.evaluate_hand()
                local spades_clubs = true
                if text ~= 'Unknown' then
                    for _, scoring_card in pairs(scoring_hand) do
                        if not (scoring_card:is_suit("Spades", true) or scoring_card:is_suit("Clubs", true)) then
                            spades_clubs = false
                        end
                    end
                end
                card.joker_display_values.xmult = spades_clubs and card.ability.extra.xmult or 1
                if not card:can_calculate() then
                    card.joker_display_values.xmult = 1
                end
            end,
        }
    end,
}

SMODS.Joker{ -- White Queen (36)
    key = "white_queen",
    name = "White Queen",
    artist_credits = {"dj"},
    atlas = "alice_in_mirrorworld",
    saga_group = "alice_in_mirrorworld",
    mirrorworld = true,
    pos = { x = 2, y = 0 },
    pools = { [SAGA_GROUP_POOL.alice_m] = true },
    config = {extra = {mult = 10}},
    attributes = {"mult", "rank", "queen", "suit", "spades", "clubs", "hearts", "diamonds"},
    rarity = 2,
    cost = 7,
    blueprint_compat = true,
    demicoloncompat = true,
    eternal_compat = true,
    perishable_compat = true,
    calculate = function(self, card, context)
        if context.individual and context.cardarea == G.hand and not context.end_of_round and not context.forcetrigger then
            if context.other_card:get_id() == 12 then
                if context.other_card.debuff then
                    return {
                        message = localize('k_debuffed'),
                        colour = G.C.RED,
                    }
                else
                    return {
                        h_mult = card.ability.extra.mult,
                    }
                end
            end
        end
        if context.joker_main then
            local hearts_diamonds, spades_clubs = 0, 0
            for _, v in ipairs(G.hand.cards) do
                if v:is_suit("Spades", true) or v:is_suit("Clubs", true) then
                    spades_clubs = spades_clubs + 1
                elseif v:is_suit("Hearts", true) or v:is_suit("Diamonds", true) then
                    hearts_diamonds = hearts_diamonds + 1
                end
            end
            if spades_clubs - hearts_diamonds ~= 0 then
                local difference = spades_clubs - hearts_diamonds
                return {
                    mult = card.ability.extra.mult*difference,
                }
            end
        end
        if context.forcetrigger then
            return {
                mult = card.ability.extra.mult,
            }
        end
    end,
    in_pool = function(self, args)
        if Sagatro.storyline_check(self and self.saga_group or "alice_in_mirrorworld") then
            return G.GAME.inversed_scaling
        end
        return not G.GAME.story_mode
    end,
    loc_vars = function(self, info_queue, card)
        return {vars = {card.ability.extra.mult}}
    end,
    set_badges = function(self, card, badges)
        badges[#badges+1] = create_badge(localize('ph_alice_in_mirr'), G.C.SGT_SAGADITION, G.C.WHITE, 1 )
    end,
    joker_display_def = function(JokerDisplay)
        return {
            text = {
                { ref_table = "card.joker_display_values", ref_value = "plus" },
                { ref_table = "card.joker_display_values", ref_value = "mult", retrigger_type = "mult" }
            },
            text_config = { colour = G.C.MULT },
            calc_function = function(card)
                local count = 0
                local hearts_diamonds, spades_clubs = 0, 0
                local mult = card.ability.extra.mult
                local playing_hand = next(G.play.cards)
                for _, playing_card in ipairs(G.hand.cards) do
                    if playing_hand or not playing_card.highlighted then
                        if playing_card.facing and not (playing_card.facing == 'back') then
                            if playing_card:get_id() == 12 and not playing_card.debuff then
                                count = count + JokerDisplay.calculate_card_triggers(playing_card, nil, true)
                            end
                            if playing_card:is_suit("Spades", true) or playing_card:is_suit("Clubs", true) then
                                spades_clubs = spades_clubs + 1
                            elseif playing_card:is_suit("Hearts", true) or playing_card:is_suit("Diamonds", true) then
                                hearts_diamonds = hearts_diamonds + 1
                            end
                        end
                    end
                end
                card.joker_display_values.plus = "+"
                card.joker_display_values.mult = mult*(count + spades_clubs - hearts_diamonds)
                if not card:can_calculate() then
                    card.joker_display_values.mult = 0
                end
                if card.joker_display_values.mult < 0 then
                    card.joker_display_values.plus = ""
                end
            end,
        }
    end,
}

SMODS.Joker{ -- White King (37)
    key = "white_king",
    name = "White King",
    artist_credits = {"dj"},
    atlas = "alice_in_mirrorworld",
    saga_group = "alice_in_mirrorworld",
    mirrorworld = true,
    pos = { x = 3, y = 0 },
    pools = { [SAGA_GROUP_POOL.alice_m] = true },
    config = {extra = {xmult = 1.2}},
    attributes = {"xmult", "rank", "queen", "suit", "spades", "clubs", "hearts", "diamonds"},
    rarity = 3,
    cost = 10,
    blueprint_compat = true,
    demicoloncompat = true,
    eternal_compat = true,
    perishable_compat = true,
    calculate = function(self, card, context)
        if context.individual and context.cardarea == G.hand and not context.end_of_round and not context.forcetrigger then
            if context.other_card:get_id() == 13 then
                if context.other_card.debuff then
                    return {
                        message = localize('k_debuffed'),
                        colour = G.C.RED,
                    }
                else
                    return {
                        x_mult = card.ability.extra.xmult,
                    }
                end
            end
        end
        if context.joker_main then
            local hearts_diamonds, spades_clubs = 0, 0
            for _, v in ipairs(G.hand.cards) do
                if v:is_suit("Spades", true) or v:is_suit("Clubs", true) then
                    spades_clubs = spades_clubs + 1
                elseif v:is_suit("Hearts", true) or v:is_suit("Diamonds", true) then
                    hearts_diamonds = hearts_diamonds + 1
                end
            end
            if hearts_diamonds == 0 then hearts_diamonds = 1 end
            if spades_clubs / hearts_diamonds ~= 0 then
                local quotient = spades_clubs / hearts_diamonds
                return {
                    x_mult = card.ability.extra.xmult*quotient,
                }
            end
        end
        if context.forcetrigger then
            return {
                x_mult = card.ability.extra.xmult,
            }
        end
    end,
    in_pool = function(self, args)
        if Sagatro.storyline_check(self and self.saga_group or "alice_in_mirrorworld") then
            return G.GAME.inversed_scaling
        end
        return not G.GAME.story_mode
    end,
    loc_vars = function(self, info_queue, card)
        return {vars = {card.ability.extra.xmult}}
    end,
    set_badges = function(self, card, badges)
        badges[#badges+1] = create_badge(localize('ph_alice_in_mirr'), G.C.SGT_SAGADITION, G.C.WHITE, 1 )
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
                local count = 0
                local hearts_diamonds, spades_clubs = 0, 0
                local xmult = card.ability.extra.xmult
                local playing_hand = next(G.play.cards)
                for _, playing_card in ipairs(G.hand.cards) do
                    if playing_hand or not playing_card.highlighted then
                        if playing_card.facing and not (playing_card.facing == 'back') then
                            if playing_card:get_id() == 13 and not playing_card.debuff then
                                count = count + JokerDisplay.calculate_card_triggers(playing_card, nil, true)
                            end
                            if playing_card:is_suit("Spades", true) or playing_card:is_suit("Clubs", true) then
                                spades_clubs = spades_clubs + 1
                            elseif playing_card:is_suit("Hearts", true) or playing_card:is_suit("Diamonds", true) then
                                hearts_diamonds = hearts_diamonds + 1
                            end
                        end
                    end
                end
                if hearts_diamonds == 0 then hearts_diamonds = 1 end
                local result = 1
                if xmult*(spades_clubs / hearts_diamonds) ~= 0 then
                    result = xmult*(spades_clubs / hearts_diamonds)
                end
                card.joker_display_values.xmult = (xmult^count)*result
                if not card:can_calculate() then
                    card.joker_display_values.xmult = 1
                end
            end,
        }
    end,
}

SMODS.Joker{ -- Tiger Lily (38)
    key = "live_flowers",
    name = "Tiger Lily",
    artist_credits = {"huycorn"},
    atlas = "alice_in_mirrorworld",
    saga_group = "alice_in_mirrorworld",
    mirrorworld = true,
    pos = { x = 4, y = 0 },
    pools = { [SAGA_GROUP_POOL.alice_m] = true },
    config = {extra = {mult = 20, mult_sub = 1}},
    attributes = {"mult"},
    rarity = 1,
    cost = 5,
    blueprint_compat = true,
    demicoloncompat = true,
    eternal_compat = false,
    perishable_compat = true,
    calculate = function(self, card, context)
        if context.joker_main or context.forcetrigger then
            return {
                mult = card.ability.extra.mult,
            }
        end
        if context.after and not context.blueprint and not context.retrigger_joker then
            if card.ability.extra.mult - card.ability.extra.mult_sub <= 0 then
                Sagatro.self_destruct(card)
                return {
                    message = localize('k_poof_ex'),
                    colour = G.C.FILTER,
                    no_retrigger = true
                }
            else
                SMODS.scale_card(card, {
                    ref_table = card.ability.extra,
                    ref_value = "mult",
                    scalar_value = "mult_sub",
                    message_key = 'a_mult_minus',
                    colour = G.C.MULT,
                    operation = '-'
                })
                return nil, true
            end
        end
    end,
    in_pool = function(self, args)
        if Sagatro.storyline_check(self and self.saga_group or "alice_in_mirrorworld") then
            return G.GAME.inversed_scaling
        end
        return not G.GAME.story_mode
    end,
    loc_vars = function(self, info_queue, card)
        return {vars = {card.ability.extra.mult, card.ability.extra.mult_sub}}
    end,
    set_badges = function(self, card, badges)
        badges[#badges+1] = create_badge(localize('ph_alice_in_mirr'), G.C.SGT_SAGADITION, G.C.WHITE, 1 )
    end,
    joker_display_def = function(JokerDisplay)
        return {
            text = {
                { text = "+" },
                { ref_table = "card.joker_display_values", ref_value = "mult", retrigger_type = "mult" }
            },
            text_config = { colour = G.C.MULT },
            calc_function = function(card)
                card.joker_display_values.mult = card:can_calculate()
                and card.ability.extra.mult or 0
            end,
        }
    end,
}

SMODS.Joker{ -- Ticket Checker (39)
    key = "ticket_checker",
    name = "Ticket Checker",
    artist_credits = {"amy"},
    atlas = "alice_in_mirrorworld",
    saga_group = "alice_in_mirrorworld",
    mirrorworld = true,
    pos = { x = 5, y = 0 },
    pools = { [SAGA_GROUP_POOL.alice_m] = true },
    config = {extra = {xmult = 3}},
    attributes = {"xmult"},
    rarity = 3,
    cost = 10,
    blueprint_compat = true,
    demicoloncompat = true,
    eternal_compat = true,
    perishable_compat = true,
    calculate = function(self, card, context)
        if (context.joker_main and table.size(G.GAME.used_vouchers) > 0) or context.forcetrigger then
            return {
                xmult = card.ability.extra.xmult,
            }
        end
    end,
    in_pool = function(self, args)
        if Sagatro.storyline_check(self and self.saga_group or "alice_in_mirrorworld") then
            return G.GAME.inversed_scaling
        end
        return not G.GAME.story_mode
    end,
    loc_vars = function(self, info_queue, card)
        return {vars = {card.ability.extra.xmult}}
    end,
    set_badges = function(self, card, badges)
        badges[#badges+1] = create_badge(localize('ph_alice_in_mirr'), G.C.SGT_SAGADITION, G.C.WHITE, 1 )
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
                card.joker_display_values.xmult = card:can_calculate()
                and table.size(G.GAME.used_vouchers) > 0 and card.ability.extra.xmult or 1
            end,
        }
    end,
}

SMODS.Joker{ -- Aged Man (40)
    key = "man_in_white",
    name = "Aged Man",
    artist_credits = {"amy"},
    atlas = "alice_in_mirrorworld",
    saga_group = "alice_in_mirrorworld",
    mirrorworld = true,
    pos = { x = 0, y = 1 },
    pools = { [SAGA_GROUP_POOL.alice_m] = true },
    config = {extra = {mult = 0, mult_mod = 16, mult_sub = 4}},
    attributes = {"mult", "scaling", "hand_type", "xmult"},
    rarity = 2,
    cost = 6,
    blueprint_compat = true,
    demicoloncompat = true,
    eternal_compat = true,
    perishable_compat = false,
    calculate = function(self, card, context)
        if context.before and not context.blueprint then
            local ace_found = false
            for _, v in ipairs(context.scoring_hand) do
                if v:get_id() == 14 then
                    ace_found = true
                    break
                end
            end
            if ace_found and next(context.poker_hands["Straight"]) then
                SMODS.scale_card(card, {
                    ref_table = card.ability.extra,
                    ref_value = "mult",
                    scalar_value = "mult_mod",
                    scaling_message = {
                        message = localize("k_elegant_ex"),
                        colour = G.C.FILTER,
                        card = card
                    }
                })
                return nil, true
            else
                local prev_mult = card.ability.extra.mult
                if prev_mult ~= 0 then
                    SMODS.scale_card(card, {
                        ref_table = card.ability.extra,
                        ref_value = "mult",
                        scalar_value = "mult_sub",
                        operation = function(ref_table, ref_value, initial, scaling)
                            ref_table[ref_value] = math.max(initial - scaling, 0)
                        end,
                        scaling_message = {
                            message = localize("k_upset_ex"),
                            colour = G.C.FILTER,
                            card = card
                        }
                    })
                    return nil, true
                end
            end
        end
        if (context.joker_main and to_big(card.ability.extra.mult) > to_big(0)) or context.forcetrigger then
            if context.forcetrigger then
                SMODS.scale_card(card, {
                    ref_table = card.ability.extra,
                    ref_value = "mult",
                    scalar_value = "mult_add",
                    no_message = true
                })
            end
            return {
                message = localize{type = 'variable', key = 'a_mult', vars = {card.ability.extra.mult}},
                mult_mod = card.ability.extra.mult
            }
        end
        if context.other_joker and context.other_joker.config.center_key == "j_sgt_goat" then
            if Sagatro.get_pos(card) + 1 == Sagatro.get_pos(context.other_joker) then
                return {
                    xmult = 1.5,
                }
            end
        end
    end,
    in_pool = function(self, args)
        if Sagatro.storyline_check(self and self.saga_group or "alice_in_mirrorworld") then
            return G.GAME.inversed_scaling
        end
        return not G.GAME.story_mode
    end,
    loc_vars = function(self, info_queue, card)
        if not card.fake_card then
            info_queue[#info_queue+1] = G.P_CENTERS.j_sgt_goat
        end
        return {vars = {card.ability.extra.mult, card.ability.extra.mult_mod, card.ability.extra.mult_sub}}
    end,
    set_badges = function(self, card, badges)
        badges[#badges+1] = create_badge(localize('ph_alice_in_mirr'), G.C.SGT_SAGADITION, G.C.WHITE, 1 )
    end,
    joker_display_def = function(JokerDisplay)
        return {
            text = {
                { text = "+" },
                { ref_table = "card.joker_display_values", ref_value = "mult", retrigger_type = "mult" }
            },
            text_config = { colour = G.C.MULT },
            calc_function = function(card)
                card.joker_display_values.mult = card:can_calculate()
                and card.ability.extra.mult or 0
            end,
            mod_function = function(card, mod_joker)
                local ret = {}
                if mod_joker:can_calculate() and card.config.center_key == "j_sgt_goat" then
                    if Sagatro.get_pos(mod_joker) + 1 == Sagatro.get_pos(card) then
                        ret.x_mult = 1.5
                    end
                end
                return ret
            end
        }
    end,
}

SMODS.Joker{ -- Goat (41)
    key = "goat",
    name = "Goat",
    artist_credits = {"amy"},
    atlas = "alice_in_mirrorworld",
    saga_group = "alice_in_mirrorworld",
    mirrorworld = true,
    pos = { x = 2, y = 1 },
    pools = { [SAGA_GROUP_POOL.alice_m] = true },
    config = {extra = {mult = 0, mult_mod = 8, mult_sub = 2}},
    attributes = {"mult", "scaling", "hand_type", "xmult"},
    rarity = 1,
    cost = 4,
    blueprint_compat = true,
    demicoloncompat = true,
    eternal_compat = true,
    perishable_compat = false,
    calculate = function(self, card, context)
        if context.before and not context.blueprint then
            local king_found = false
            for _, v in ipairs(context.scoring_hand) do
                if v:get_id() == 13 then
                    king_found = true
                    break
                end
            end
            if king_found and next(context.poker_hands["Straight"]) then
                SMODS.scale_card(card, {
                    ref_table = card.ability.extra,
                    ref_value = "mult",
                    scalar_value = "mult_mod",
                    scaling_message = {
                        message = localize("k_baah_ex"),
                        colour = G.C.FILTER,
                        card = card
                    }
                })
                return nil, true
            else
                local prev_mult = card.ability.extra.mult
                if prev_mult ~= 0 then
                    SMODS.scale_card(card, {
                        ref_table = card.ability.extra,
                        ref_value = "mult",
                        scalar_value = "mult_sub",
                        operation = function(ref_table, ref_value, initial, scaling)
                            ref_table[ref_value] = math.max(initial - scaling, 0)
                        end,
                        scaling_message = {
                            message = localize("k_baah_ex"),
                            colour = G.C.FILTER,
                            card = card
                        }
                    })
                    return nil, true
                end
            end
        end
        if (context.joker_main and to_big(card.ability.extra.mult) > to_big(0)) or context.forcetrigger then
            if context.forcetrigger then
                SMODS.scale_card(card, {
                    ref_table = card.ability.extra,
                    ref_value = "mult",
                    scalar_value = "mult_add",
                    no_message = true
                })
            end
            return {
                message = localize{type = 'variable', key = 'a_mult', vars = {card.ability.extra.mult}},
                mult_mod = card.ability.extra.mult
            }
        end
        if context.other_joker and context.other_joker.config.center_key == "j_sgt_beetle" then
            if Sagatro.get_pos(card) + 1 == Sagatro.get_pos(context.other_joker) then
                return {
                    xmult = 1.5,
                }
            end
        end
    end,
    in_pool = function(self, args)
        if Sagatro.storyline_check(self and self.saga_group or "alice_in_mirrorworld") then
            return G.GAME.inversed_scaling
        end
        return not G.GAME.story_mode
    end,
    loc_vars = function(self, info_queue, card)
        if not card.fake_card then
            info_queue[#info_queue+1] = G.P_CENTERS.j_sgt_beetle
        end
        return {vars = {card.ability.extra.mult, card.ability.extra.mult_mod, card.ability.extra.mult_sub}}
    end,
    set_badges = function(self, card, badges)
        badges[#badges+1] = create_badge(localize('ph_alice_in_mirr'), G.C.SGT_SAGADITION, G.C.WHITE, 1 )
    end,
    joker_display_def = function(JokerDisplay)
        return {
            text = {
                { text = "+" },
                { ref_table = "card.joker_display_values", ref_value = "mult", retrigger_type = "mult" }
            },
            text_config = { colour = G.C.MULT },
            calc_function = function(card)
                card.joker_display_values.mult = card:can_calculate()
                and card.ability.extra.mult or 0
            end,
            mod_function = function(card, mod_joker)
                local ret = {}
                if mod_joker:can_calculate() and card.config.center_key == "j_sgt_beetle" then
                    if Sagatro.get_pos(mod_joker) + 1 == Sagatro.get_pos(card) then
                        ret.x_mult = 1.5
                    end
                end
                return ret
            end
        }
    end,
}

SMODS.Joker{ -- Beetle (42)
    key = "beetle",
    name = "Beetle",
    artist_credits = {"amy"},
    atlas = "alice_in_mirrorworld",
    saga_group = "alice_in_mirrorworld",
    mirrorworld = true,
    pos = { x = 3, y = 1 },
    pools = { [SAGA_GROUP_POOL.alice_m] = true },
    config = {extra = {mult = 0, mult_mod = 4, mult_sub = 1}},
    attributes = {"mult", "scaling", "hand_type"},
    rarity = 1,
    cost = 3,
    blueprint_compat = true,
    demicoloncompat = true,
    eternal_compat = true,
    perishable_compat = false,
    calculate = function(self, card, context)
        if context.before and not context.blueprint then
            local queen_found = false
            for _, v in ipairs(context.scoring_hand) do
                if v:get_id() == 12 then
                    queen_found = true
                    break
                end
            end
            if queen_found and next(context.poker_hands["Straight"]) then
                SMODS.scale_card(card, {
                    ref_table = card.ability.extra,
                    ref_value = "mult",
                    scalar_value = "mult_mod",
                    scaling_message = {
                        message = localize("k_bzzz_ex"),
                        colour = G.C.FILTER,
                        card = card
                    }
                })
                return nil, true
            else
                local prev_mult = card.ability.extra.mult
                if prev_mult ~= 0 then
                    SMODS.scale_card(card, {
                        ref_table = card.ability.extra,
                        ref_value = "mult",
                        scalar_value = "mult_sub",
                        operation = function(ref_table, ref_value, initial, scaling)
                            ref_table[ref_value] = math.max(initial - scaling, 0)
                        end,
                        scaling_message = {
                            message = localize("k_bzzz_ex"),
                            colour = G.C.FILTER,
                            card = card
                        }
                    })
                    return nil, true
                end
            end
        end
        if (context.joker_main and to_big(card.ability.extra.mult) > to_big(0)) or context.forcetrigger then
            if context.forcetrigger then
                SMODS.scale_card(card, {
                    ref_table = card.ability.extra,
                    ref_value = "mult",
                    scalar_value = "mult_add",
                    no_message = true
                })
            end
            return {
                message = localize{type = 'variable', key = 'a_mult', vars = {card.ability.extra.mult}},
                mult_mod = card.ability.extra.mult
            }
        end
    end,
    in_pool = function(self, args)
        if Sagatro.storyline_check(self and self.saga_group or "alice_in_mirrorworld") then
            return G.GAME.inversed_scaling
        end
        return not G.GAME.story_mode
    end,
    loc_vars = function(self, info_queue, card)
        return {vars = {card.ability.extra.mult, card.ability.extra.mult_mod, card.ability.extra.mult_sub}}
    end,
    set_badges = function(self, card, badges)
        badges[#badges+1] = create_badge(localize('ph_alice_in_mirr'), G.C.SGT_SAGADITION, G.C.WHITE, 1 )
    end,
    joker_display_def = function(JokerDisplay)
        return {
            text = {
                { text = "+" },
                { ref_table = "card.joker_display_values", ref_value = "mult", retrigger_type = "mult" }
            },
            text_config = { colour = G.C.MULT },
            calc_function = function(card)
                card.joker_display_values.mult = card:can_calculate()
                and card.ability.extra.mult or 0
            end,
        }
    end,
}

SMODS.Joker{ -- Tweedledum (43)
    key = "tweedledum",
    name = "Tweedledum",
    artist_credits = {"amy"},
    atlas = "alice_in_mirrorworld",
    saga_group = "alice_in_mirrorworld",
    mirrorworld = true,
    pos = { x = 4, y = 1 },
    pools = { [SAGA_GROUP_POOL.alice_m] = true },
    config = {extra = {xmult = 1.2, xchips = 1.2}},
    attributes = {"xchips", "xmult", "rank", "ace", "two", "three", "four", "five", "six", "seven", "eight", "nine", "ten"},
    rarity = 2,
    cost = 6,
    blueprint_compat = true,
    demicoloncompat = true,
    eternal_compat = true,
    perishable_compat = true,
    calculate = function(self, card, context)
        if context.joker_type_destroyed and not card.getting_sliced
        and context.card.config.center_key == "j_sgt_white_king" then
            Sagatro.self_destruct(card)
            return {
                message = localize('k_castled_ex'),
                colour = G.C.FILTER,
                no_retrigger = true,
                no_destroy = true,
            }
        end
        if context.individual and context.cardarea == G.play then
            if (context.other_card:get_id() <= 10 and context.other_card:get_id() >= 0)
            or context.other_card:get_id() == 14 then
                if context.other_card:get_id() % 2 == 0 and context.other_card:get_id() ~= 14 then
                    return {
                        Xchip_mod = card.ability.extra.xchips,
                        message = localize{type='variable', key='a_xchips', vars={card.ability.extra.xchips}}
                    }
                else
                    return {
                        Xmult_mod = card.ability.extra.xmult,
                        message = localize{type='variable', key='a_xmult', vars={card.ability.extra.xmult}}
                    }
                end
            end
        end
        if context.forcetrigger then
            return {
                Xmult_mod = card.ability.extra.xmult,
                Xchip_mod = card.ability.extra.xchips,
            }
        end
    end,
    in_pool = function(self, args)
        if Sagatro.storyline_check(self and self.saga_group or "alice_in_mirrorworld") then
            return G.GAME.inversed_scaling
        end
        return not G.GAME.story_mode
    end,
    loc_vars = function(self, info_queue, card)
        if not card.fake_card then
            info_queue[#info_queue+1] = G.P_CENTERS.j_sgt_white_king
        end
        return {vars = {card.ability.extra.xmult, card.ability.extra.xchips}}
    end,
    set_badges = function(self, card, badges)
        badges[#badges+1] = create_badge(localize('ph_alice_in_mirr'), G.C.SGT_SAGADITION, G.C.WHITE, 1 )
    end,
    joker_display_def = function(JokerDisplay)
        return {
            text = {
                {
                    border_nodes = {
                        { text = "X" },
                        { ref_table = "card.joker_display_values", ref_value = "xmult", retrigger_type = "exp" }
                    },
                },
                { text = " " },
                {
                    border_nodes = {
                        { text = "X" },
                        { ref_table = "card.joker_display_values", ref_value = "xchips", retrigger_type = "exp" }
                    },
                    border_colour = G.C.CHIPS
                },
            },
            calc_function = function(card)
                local text, _, scoring_hand = JokerDisplay.evaluate_hand()
                local xmult_count, xchips_count = 0, 0
                if text ~= 'Unknown' then
                    for _, scoring_card in pairs(scoring_hand) do
                        if (scoring_card:get_id() <= 10 and scoring_card:get_id() >= 0)
                        or scoring_card:get_id() == 14 then
                            if scoring_card:get_id() % 2 == 0 and scoring_card:get_id() ~= 14 then
                                xchips_count = xchips_count + JokerDisplay.calculate_card_triggers(scoring_card, scoring_hand)
                            else
                                xmult_count = xmult_count + JokerDisplay.calculate_card_triggers(scoring_card, scoring_hand)
                            end
                        end
                    end
                end
                card.joker_display_values.xmult = card.ability.extra.xmult^xmult_count
                card.joker_display_values.xchips = card.ability.extra.xchips^xchips_count
                if not card:can_calculate() then
                    card.joker_display_values.xmult = 1
                    card.joker_display_values.xchips = 1
                end
            end,
        }
    end,
}

SMODS.Joker{ -- Tweedledee (44)
    key = "tweedledee",
    name = "Tweedledee",
    artist_credits = {"amy"},
    atlas = "alice_in_mirrorworld",
    saga_group = "alice_in_mirrorworld",
    mirrorworld = true,
    pos = { x = 5, y = 1 },
    pools = { [SAGA_GROUP_POOL.alice_m] = true },
    config = {extra = {xmult = 1.2, xchips = 1.2}},
    attributes = {"xchips", "xmult", "rank", "ace", "two", "three", "four", "five", "six", "seven", "eight", "nine", "ten"},
    rarity = 2,
    cost = 6,
    blueprint_compat = true,
    demicoloncompat = true,
    eternal_compat = true,
    perishable_compat = true,
    calculate = function(self, card, context)
        if context.joker_type_destroyed and not card.getting_sliced
        and context.card.config.center_key == "j_sgt_white_king" then
            Sagatro.self_destruct(card)
            return {
                message = localize('k_castled_ex'),
                colour = G.C.FILTER,
                no_retrigger = true,
                no_destroy = true,
            }
        end
        if context.individual and context.cardarea == G.play then
            if (context.other_card:get_id() <= 10 and context.other_card:get_id() >= 0)
            or context.other_card:get_id() == 14 then
                if context.other_card:get_id() % 2 == 0 and context.other_card:get_id() ~= 14 then
                    return {
                        Xmult_mod = card.ability.extra.xmult,
                        message = localize{type='variable', key='a_xmult', vars={card.ability.extra.xmult}}
                    }
                else
                    return {
                        Xchip_mod = card.ability.extra.xchips,
                        message = localize{type='variable', key='a_xchips', vars={card.ability.extra.xchips}}
                    }
                end
            end
        end
        if context.forcetrigger then
            return {
                Xmult_mod = card.ability.extra.xmult,
                Xchip_mod = card.ability.extra.xchips,
            }
        end
    end,
    in_pool = function(self, args)
        if Sagatro.storyline_check(self and self.saga_group or "alice_in_mirrorworld") then
            return G.GAME.inversed_scaling
        end
        return not G.GAME.story_mode
    end,
    loc_vars = function(self, info_queue, card)
        if not card.fake_card then
            info_queue[#info_queue+1] = G.P_CENTERS.j_sgt_white_king
        end
        return {vars = {card.ability.extra.xmult, card.ability.extra.xchips}}
    end,
    set_badges = function(self, card, badges)
        badges[#badges+1] = create_badge(localize('ph_alice_in_mirr'), G.C.SGT_SAGADITION, G.C.WHITE, 1 )
    end,
    joker_display_def = function(JokerDisplay)
        return {
            text = {
                {
                    border_nodes = {
                        { text = "X" },
                        { ref_table = "card.joker_display_values", ref_value = "xmult", retrigger_type = "exp" }
                    },
                },
                { text = " " },
                {
                    border_nodes = {
                        { text = "X" },
                        { ref_table = "card.joker_display_values", ref_value = "xchips", retrigger_type = "exp" }
                    },
                    border_colour = G.C.CHIPS
                },
            },
            calc_function = function(card)
                local text, _, scoring_hand = JokerDisplay.evaluate_hand()
                local xmult_count, xchips_count = 0, 0
                if text ~= 'Unknown' then
                    for _, scoring_card in pairs(scoring_hand) do
                        if (scoring_card:get_id() <= 10 and scoring_card:get_id() >= 0)
                        or scoring_card:get_id() == 14 then
                            if scoring_card:get_id() % 2 == 0 and scoring_card:get_id() ~= 14 then
                                xmult_count = xmult_count + JokerDisplay.calculate_card_triggers(scoring_card, scoring_hand)
                            else
                                xchips_count = xchips_count + JokerDisplay.calculate_card_triggers(scoring_card, scoring_hand)
                            end
                        end
                    end
                end
                card.joker_display_values.xmult = card.ability.extra.xmult^xmult_count
                card.joker_display_values.xchips = card.ability.extra.xchips^xchips_count
                if not card:can_calculate() then
                    card.joker_display_values.xmult = 1
                    card.joker_display_values.xchips = 1
                end
            end,
        }
    end,
}

SMODS.Joker{ -- Sheep (45)
    key = "sheep",
    name = "Sheep",
    artist_credits = {"huycorn"},
    atlas = "alice_in_mirrorworld",
    saga_group = "alice_in_mirrorworld",
    mirrorworld = true,
    pos = { x = 0, y = 2 },
    pools = { [SAGA_GROUP_POOL.alice_m] = true },
    config = {extra = {xscore = 1.08, xscore_mod = 0.01}},
    attributes = {"xscore", "position"},
    rarity = 2,
    cost = 6,
    blueprint_compat = true,
    demicoloncompat = true,
    eternal_compat = true,
    perishable_compat = true,
    calculate = function(self, card, context)
        if context.after then
            local xscore = card.ability.extra.xscore - card.ability.extra.xscore_mod*(Sagatro.get_pos(card)-1)
            if xscore ~= 1 then
                if G.GAME.inversed_scaling and xscore == card.ability.extra.xscore then
                    check_for_unlock{type = "peehs"}
                end
                return {
                    sgt_x_score = xscore,
                }
            end
        end
        if context.forcetrigger then
            return {
                sgt_x_score = card.ability.extra.xscore,
            }
        end
    end,
    in_pool = function(self, args)
        if Sagatro.storyline_check(self and self.saga_group or "alice_in_mirrorworld") then
            return G.GAME.inversed_scaling
        end
        return not G.GAME.story_mode
    end,
    loc_vars = function(self, info_queue, card)
        return {vars = {card.ability.extra.xscore, card.ability.extra.xscore_mod,
            card.ability.extra.xscore - card.ability.extra.xscore_mod*(Sagatro.get_pos(card)-1)}}
    end,
    set_badges = function(self, card, badges)
        badges[#badges+1] = create_badge(localize('ph_alice_in_mirr'), G.C.SGT_SAGADITION, G.C.WHITE, 1 )
    end,
    joker_display_def = function(JokerDisplay)
        return {
            text = {
                {
                    border_nodes = {
                        { text = "X" },
                        { ref_table = "card.joker_display_values", ref_value = "xscore", retrigger_type = "exp" }
                    },
                    border_colour = G.C.DARK_EDITION
                }
            },
            calc_function = function(card)
                card.joker_display_values.xscore = card.ability.extra.xscore - card.ability.extra.xscore_mod*(Sagatro.get_pos(card)-1)
                if not card:can_calculate() then
                    card.joker_display_values.xscore = 1
                end
            end,
        }
    end,
}

SMODS.Joker{ -- Rocking-Horse-Fly (46)
    key = "rocking_horse_fly",
    name = "Rocking-Horse-Fly",
    artist_credits = {"huycorn"},
    atlas = "alice_in_mirrorworld",
    saga_group = "alice_in_mirrorworld",
    mirrorworld = true,
    pos = { x = 1, y = 2 },
    pools = { [SAGA_GROUP_POOL.alice_m] = true },
    config = {type = "Two Pair"},
    attributes = {"mult", "rank", "hand_type"},
    rarity = 1,
    cost = 5,
    blueprint_compat = true,
    demicoloncompat = true,
    eternal_compat = true,
    perishable_compat = true,
    calculate = function(self, card, context)
        if context.individual and context.cardarea == G.play then
            if next(context.poker_hands[card.ability.type]) then
                local temp_minID, lowest_card = 15, nil
                local temp_maxID, highest_card = 0, nil
                local temp_maxMult, temp_minMult = 0, 15
                for _, v in ipairs(context.scoring_hand) do
                    if not SMODS.has_no_rank(v) then
                        if temp_minID > v.base.id then
                            temp_minMult = v.base.nominal
                            temp_minID = v.base.id
                            lowest_card = v
                        end
                        if temp_maxID < v.base.id then
                            temp_maxMult = v.base.nominal
                            temp_maxID = v.base.id
                            highest_card = v
                        end
                    end
                end
                local finalMult = temp_maxMult - temp_minMult
                if (lowest_card == context.other_card or highest_card == context.other_card)
                and finalMult > 0 then
                    return {
                        mult = finalMult*2,
                    }
                end
            end
        end
        if context.forcetrigger then
            return {
                mult = 36,
            }
        end
    end,
    in_pool = function(self, args)
        if Sagatro.storyline_check(self and self.saga_group or "alice_in_mirrorworld") then
            return G.GAME.inversed_scaling
        end
        return not G.GAME.story_mode
    end,
    loc_vars = function(self, info_queue, card)
        return {vars = {localize(card.ability.type, 'poker_hands')}}
    end,
    set_badges = function(self, card, badges)
        badges[#badges+1] = create_badge(localize('ph_alice_in_mirr'), G.C.SGT_SAGADITION, G.C.WHITE, 1 )
    end,
    joker_display_def = function(JokerDisplay)
        return {
            text = {
                { text = "+" },
                { ref_table = "card.joker_display_values", ref_value = "mult", retrigger_type = "mult" }
            },
            text_config = { colour = G.C.MULT },
            reminder_text = {
                { text = "(" },
                { ref_table = "card.joker_display_values", ref_value = "localized_text", colour = G.C.ORANGE },
                { text = ")" },
            },
            calc_function = function(card)
                local mult = 0
                local _, poker_hands, scoring_hand = JokerDisplay.evaluate_hand()
                if poker_hands[card.ability.type] and next(poker_hands[card.ability.type]) then
                    local temp_minID, lowest_card = 15, nil
                    local temp_maxID, highest_card = 0, nil
                    local temp_maxMult, temp_minMult = 0, 15
                    for _, scoring_card in pairs(scoring_hand) do
                        if not SMODS.has_no_rank(scoring_card) then
                            if temp_minID > scoring_card.base.id then
                                temp_minMult = scoring_card.base.nominal
                                temp_minID = scoring_card.base.id
                                lowest_card = scoring_card
                            end
                            if temp_maxID < scoring_card.base.id then
                                temp_maxMult = scoring_card.base.nominal
                                temp_maxID = scoring_card.base.id
                                highest_card = scoring_card
                            end
                        end
                    end
                    local finalMult = temp_maxMult - temp_minMult
                    if highest_card and not highest_card.debuff and highest_card.facing ~= 'back' then
                        mult = mult + finalMult*2*JokerDisplay.calculate_card_triggers(highest_card, scoring_hand)
                    end
                    if lowest_card and not lowest_card.debuff and lowest_card.facing ~= 'back' then
                        mult = mult + finalMult*2*JokerDisplay.calculate_card_triggers(lowest_card, scoring_hand)
                    end
                end
                card.joker_display_values.mult = mult
                if not card:can_calculate() then
                    card.joker_display_values.mult = 0
                end
                card.joker_display_values.localized_text = localize(card.ability.type, 'poker_hands')
            end
        }
    end,
}

SMODS.Joker{ -- Bread-and-Butter-Fly (47)
    key = "bread_and_butter_fly",
    name = "Bread-and-Butter-Fly",
    artist_credits = {"huycorn"},
    atlas = "alice_in_mirrorworld",
    saga_group = "alice_in_mirrorworld",
    mirrorworld = true,
    pos = { x = 2, y = 2 },
    pools = { [SAGA_GROUP_POOL.alice_m] = true },
    config = {extra = {min_money = 5}},
    attributes = {"economy"},
    rarity = 1,
    cost = 5,
    blueprint_compat = false,
    demicoloncompat = true,
    eternal_compat = true,
    perishable_compat = true,
    calculate = function(self, card, context)
        if (context.end_of_round and not context.game_over and context.main_eval and not context.blueprint and not context.retrigger_joker) or context.forcetrigger then
            if to_big(card.ability.extra.min_money) > G.GAME.dollars + (G.GAME.dollar_buffer or 0) or context.forcetrigger then
                ease_dollars(card.ability.extra.min_money - (to_number(G.GAME.dollars) + (G.GAME.dollar_buffer or 0)))
                card_eval_status_text(card, 'dollars', card.ability.extra.min_money)
            end
        end
    end,
    in_pool = function(self, args)
        if Sagatro.storyline_check(self and self.saga_group or "alice_in_mirrorworld") then
            return G.GAME.inversed_scaling
        end
        return not G.GAME.story_mode
    end,
    loc_vars = function(self, info_queue, card)
        return {vars = {card.ability.extra.min_money}}
    end,
    set_badges = function(self, card, badges)
        badges[#badges+1] = create_badge(localize('ph_alice_in_mirr'), G.C.SGT_SAGADITION, G.C.WHITE, 1 )
    end,
    joker_display_def = function(JokerDisplay)
        return {
            text = {
                { text = "+$", colour = G.C.GOLD },
                { ref_table = "card.joker_display_values", ref_value = "money", colour = G.C.GOLD },
            },
            calc_function = function(card)
                card.joker_display_values.money = math.max(card.ability.extra.min_money - to_number(G.GAME.dollars), 0)
                if not card:can_calculate() then
                    card.joker_display_values.money = 0
                end
            end,
        }
    end,
}

SMODS.Joker{ -- Snap-Dragon-Fly (48)
    key = "snap_dragon_fly",
    name = "Snap-Dragon-Fly",
    artist_credits = {"huycorn"},
    atlas = "alice_in_mirrorworld",
    saga_group = "alice_in_mirrorworld",
    mirrorworld = true,
    pos = { x = 3, y = 2 },
    pools = { [SAGA_GROUP_POOL.alice_m] = true },
    config = {extra = {mult = 12}},
    attributes = {"mult", "rank", "two"},
    rarity = 1,
    cost = 5,
    blueprint_compat = true,
    demicoloncompat = true,
    eternal_compat = true,
    perishable_compat = true,
    calculate = function(self, card, context)
        if context.individual and context.cardarea == G.hand and not context.end_of_round and not context.forcetrigger then
            if context.other_card:get_id() == 2 then
                if context.other_card.debuff then
                    return {
                        message = localize('k_debuffed'),
                        colour = G.C.RED,
                        card = card,
                    }
                else
                    return {
                        h_mult = card.ability.extra.mult,
                        card = card,
                    }
                end
            end
        end
        if context.forcetrigger then
            return {
                mult = card.ability.extra.mult,
            }
        end
    end,
    in_pool = function(self, args)
        if Sagatro.storyline_check(self and self.saga_group or "alice_in_mirrorworld") then
            return G.GAME.inversed_scaling
        end
        return not G.GAME.story_mode
    end,
    loc_vars = function(self, info_queue, card)
        return {vars = {card.ability.extra.mult}}
    end,
    set_badges = function(self, card, badges)
        badges[#badges+1] = create_badge(localize('ph_alice_in_mirr'), G.C.SGT_SAGADITION, G.C.WHITE, 1 )
    end,
    joker_display_def = function(JokerDisplay)
        return {
            text = {
                { text = "+" },
                { ref_table = "card.joker_display_values", ref_value = "mult", retrigger_type = "mult" },
            },
            text_config = { colour = G.C.MULT },
            calc_function = function(card)
                local playing_hand = next(G.play.cards)
                local mult = 0
                for _, playing_card in ipairs(G.hand.cards) do
                    if playing_hand or not playing_card.highlighted then
                        if playing_card.facing and not (playing_card.facing == 'back') and not playing_card.debuff and playing_card:get_id() == 2 then
                            mult = mult + card.ability.extra.mult * JokerDisplay.calculate_card_triggers(playing_card, nil, true)
                        end
                    end
                end
                card.joker_display_values.mult = mult
                if not card:can_calculate() then
                    card.joker_display_values.mult = 0
                end
            end
        }
    end,
}

SMODS.Joker{ -- Humpty Dumpty (49)
    key = "humpty_dumpty",
    name = "Humpty Dumpty",
    artist_credits = {"amy"},
    atlas = "alice_in_mirrorworld",
    saga_group = "alice_in_mirrorworld",
    mirrorworld = true,
    pos = { x = 4, y = 3 },
    pools = { [SAGA_GROUP_POOL.alice_m] = true },
    config = {extra = {value_gain = 3, odds = 6}},
    attributes = {"rank", "sell_value", "scaling", "economy"},
    rarity = 1,
    cost = 5,
    blueprint_compat = false,
    demicoloncompat = true,
    eternal_compat = false,
    perishable_compat = true,
    calculate = function(self, card, context)
        if (context.discard and not context.blueprint and not context.other_card.debuff
        and context.other_card:get_id() == G.GAME.current_round.humdum_card.id) or context.forcetrigger then
            SMODS.scale_card(card, {
                ref_table = card.ability,
                ref_value = "extra_value",
                scalar_table = card.ability.extra,
                scalar_value = "value_gain",
                scaling_message = {
                    message = localize('k_val_up'),
                    colour = G.C.MONEY
                }
            })
            card:set_cost()
            return nil, true
        end
        if context.end_of_round and not context.game_over and context.main_eval and not context.game_over and not context.blueprint and not context.retrigger_joker then
            if SMODS.pseudorandom_probability(card, 'humdum_irreversible', 1, card.ability.extra.odds, "humpty_dumpty") then
                if Sagatro.storyline_check(self and self.saga_group or "alice_in_mirrorworld") then
                    local eligible_jokers = {}
                    for _, v in ipairs(G.jokers.cards) do
                        if v.ability.set == "Joker" and not v.config.center.mirrorworld and v.config.center_key ~= "j_sgt_mirror" then
                            if v.ability.sgt_mirrored then
                                v:remove_sticker("sgt_mirrored")
                            else
                                table.insert(eligible_jokers, v)
                            end
                        end
                    end
                    local target = pseudorandom_element(eligible_jokers, pseudoseed("humpty_magic"))
                    if target then
                        target:add_sticker("sgt_mirrored", true)
                        target:juice_up()
                    end
                end
                Sagatro.self_destruct(card)
                return {
                    message = localize("k_shattered_ex"),
                    no_retrigger = true
                }
            else
                return {
                    message = localize("k_safe_ex"),
                    no_retrigger = true
                }
            end
        end
        if context.selling_self and not context.blueprint and not context.retrigger_joker then
            if Sagatro.storyline_check(self and self.saga_group or "alice_in_mirrorworld") then
                local eligible_jokers = {}
                for _, v in ipairs(G.jokers.cards) do
                    if v.ability.set == "Joker" and not v.config.center.mirrorworld and v.config.center_key ~= "j_sgt_mirror" then
                        if v.ability.sgt_mirrored then
                            v:remove_sticker("sgt_mirrored")
                        else
                            table.insert(eligible_jokers, v)
                        end
                    end
                end
                local target = pseudorandom_element(eligible_jokers, pseudoseed("humpty_magic"))
                if target then
                    target:add_sticker("sgt_mirrored", true)
                    target:juice_up()
                end
            end
        end
    end,
    in_pool = function(self, args)
        if Sagatro.storyline_check(self and self.saga_group or "alice_in_mirrorworld") then
            return G.GAME.inversed_scaling
        end
        return not G.GAME.story_mode
    end,
    loc_vars = function(self, info_queue, card)
        if (Sagatro.storyline_check(self.saga_group) and G.GAME.inversed_scaling)
        or (G.STAGE == G.STAGES.MAIN_MENU and Sagatro.config.DisableOtherJokers) or card.displaying_save then
            info_queue[#info_queue+1] = {key = "sgt_mirrored", set = "Other"}
        end
        return {vars = {card.ability.extra.value_gain, localize(G.GAME.current_round.humdum_card.rank, 'ranks'),
        SMODS.get_probability_vars(card, 1, card.ability.extra.odds, "humpty_dumpty")}}
    end,
    set_badges = function(self, card, badges)
        badges[#badges+1] = create_badge(localize('ph_alice_in_mirr'), G.C.SGT_SAGADITION, G.C.WHITE, 1 )
    end,
    joker_display_def = function(JokerDisplay)
        return {
            text = {
                { text = "$" },
                { ref_table = "card", ref_value = "sell_cost" },
                { text = "+$" },
                { ref_table = "card.joker_display_values", ref_value = "dollars", retrigger_type = "mult" },
            },
            text_config = { colour = G.C.GOLD },
            reminder_text = {
                { text = "(" },
                { ref_table = "card.joker_display_values", ref_value = "humdum_card_rank", colour = G.C.ORANGE },
                { text = ")" }
            },
            reminder_text_config = { scale = 0.35 },
            extra = {
                {
                    { text = "(" },
                    { ref_table = "card.joker_display_values", ref_value = "odds" },
                    { text = ")" },
                }
            },
            extra_config = { colour = G.C.GREEN, scale = 0.3 },
            calc_function = function(card)
                local dollars = 0
                local hand = G.hand.highlighted
                for _, playing_card in pairs(hand) do
                    if playing_card.facing and not (playing_card.facing == 'back') and not playing_card.debuff
                    and playing_card:get_id() and playing_card:get_id() == G.GAME.current_round.humdum_card.id then
                        dollars = dollars + card.ability.extra.value_gain
                    end
                end
                card.joker_display_values.odds = localize { type = 'variable', key = "jdis_odds", vars = { SMODS.get_probability_vars(card, 1, card.ability.extra.odds, "humpty_dumpty") } }
                card.joker_display_values.dollars = G.GAME.current_round.discards_left > 0 and card:can_calculate() and dollars or 0
                card.joker_display_values.humdum_card_rank = localize(G.GAME.current_round.humdum_card.rank, 'ranks')
            end,
        }
    end,
}

SMODS.Joker{ -- Carpenter (50)
    key = "seal_and_carpenter",
    name = "Carpenter",
    artist_credits = {"huycorn"},
    atlas = "alice_in_mirrorworld",
    saga_group = "alice_in_mirrorworld",
    mirrorworld = true,
    pos = { x = 5, y = 3 },
    pools = { [SAGA_GROUP_POOL.alice_m] = true },
    config = {},
    attributes = {"destroy_card"},
    rarity = 1,
    cost = 4,
    blueprint_compat = false,
    demicoloncompat = true,
    eternal_compat = true,
    perishable_compat = true,
    calculate = function(self, card, context)
        if (context.first_hand_drawn and not context.blueprint and not context.retrigger_joker) or context.forcetrigger then
            G.E_MANAGER:add_event(Event({func = function()
                SMODS.destroy_cards(Sagatro.random_select("snc_destroy", G.hand, 1), nil, true)
                if not context.forcetrigger then
                    G.E_MANAGER:add_event(Event({triggger = "after", delay = 0.6, func = function()
                        save_run()
                    return true end}))
                end
            return true end}))
        end
    end,
    in_pool = function(self, args)
        if Sagatro.storyline_check(self and self.saga_group or "alice_in_mirrorworld") then
            return G.GAME.inversed_scaling
        end
        return not G.GAME.story_mode
    end,
    set_badges = function(self, card, badges)
        badges[#badges+1] = create_badge(localize('ph_alice_in_mirr'), G.C.SGT_SAGADITION, G.C.WHITE, 1 )
    end,
}

SMODS.Joker{ -- Lion (51)
    key = "lion",
    name = "Lion",
    artist_credits = {"huycorn"},
    atlas = "alice_in_mirrorworld",
    saga_group = "alice_in_mirrorworld",
    mirrorworld = true,
    pos = { x = 0, y = 4 },
    pools = { [SAGA_GROUP_POOL.alice_m] = true },
    config = {extra = {times = 1, extra_times = 1}},
    attributes = {"retrigger", "suit", "hearts", "diamonds"},
    rarity = 3,
    cost = 9,
    blueprint_compat = true,
    demicoloncompat = false,
    eternal_compat = true,
    perishable_compat = true,
    calculate = function(self, card, context)
        if context.repetition and context.cardarea == G.play then
            local valid_cards, all_cards = 0, 0
            local temp = context.other_card
            for _, v in ipairs(context.scoring_hand) do
                all_cards = all_cards + 1
                if v:is_suit("Hearts", true) or v:is_suit("Diamonds", true) then
                    valid_cards = valid_cards + 1
                end
            end
            return {
                message = localize("k_again_ex"),
                repetitions = card.ability.extra.times + (valid_cards == all_cards and card.ability.extra.extra_times or 0),
                card = card,
            }
        end
    end,
    in_pool = function(self, args)
        if Sagatro.storyline_check(self and self.saga_group or "alice_in_mirrorworld") then
            return G.GAME.inversed_scaling
        end
        return not G.GAME.story_mode
    end,
    loc_vars = function(self, info_queue, card)
        return {vars = {card.ability.extra.times, card.ability.extra.extra_times}}
    end,
    set_badges = function(self, card, badges)
        badges[#badges+1] = create_badge(localize('ph_alice_in_mirr'), G.C.SGT_SAGADITION, G.C.WHITE, 1 )
    end,
    joker_display_def = function(JokerDisplay)
        return {
            text = {
                { text = "x" },
                { ref_table = "card.joker_display_values", ref_value = "retriggers", retrigger_type = "mult" },
            },
            calc_function = function(card)
                local playing_hand = next(G.play.cards) or next(G.hand.highlighted)
                local valid_cards, all_cards = 0, 0
                local text, _, scoring_hand = JokerDisplay.evaluate_hand()
                if text ~= 'Unknown' then
                    for _, scoring_card in pairs(scoring_hand) do
                        all_cards = all_cards + 1
                        if scoring_card:is_suit("Hearts", true) or scoring_card:is_suit("Diamonds", true) then
                            valid_cards = valid_cards + 1
                        end
                    end
                else
                    valid_cards = 1 -- Face down cards force retrigger count to be 1
                end
                local count = playing_hand and valid_cards == all_cards
                and card.ability.extra.times+card.ability.extra.extra_times
                or card.ability.extra.times

                card.joker_display_values.retriggers = count
            end,
            retrigger_function = function(playing_card, scoring_hand, held_in_hand, joker_card)
                if not joker_card:can_calculate() then
                    return 0
                end
                if held_in_hand then return 0 end
                local valid_cards, all_cards = 0, 0
                for _, playing_card in ipairs(scoring_hand or {}) do
                    all_cards = all_cards + 1
                    if playing_card:is_suit("Hearts", true) or playing_card:is_suit("Diamonds", true) then
                        valid_cards = valid_cards + 1
                    end
                end
                if all_cards == 0 then valid_cards = 1 end
                local count = valid_cards == all_cards
                and joker_card.ability.extra.times+joker_card.ability.extra.extra_times
                or joker_card.ability.extra.times
                return count * JokerDisplay.calculate_joker_triggers(joker_card)
            end,
        }
    end,
}

SMODS.Joker{ -- Unicorn (52)
    key = "unicorn",
    name = "Unicorn",
    artist_credits = {"huycorn"},
    atlas = "alice_in_mirrorworld",
    saga_group = "alice_in_mirrorworld",
    mirrorworld = true,
    pos = { x = 1, y = 4 },
    pools = { [SAGA_GROUP_POOL.alice_m] = true },
    config = {extra = {debt_amount = 0, debt_mod = 25 }},
    attributes = {"skip", "passive", "economy"},
    rarity = 3,
    cost = 7,
    blueprint_compat = false,
    demicoloncompat = false,
    eternal_compat = true,
    perishable_compat = true,
    set_ability = function(self, card, initial, delay_sprites)
        card.ability.extra.debt_amount = G.GAME.skips*card.ability.extra.debt_mod
    end,
    calculate = function(self, card, context)
        if context.skip_blind and not context.blueprint and not context.retrigger_joker then
            SMODS.scale_card(card, {
                ref_table = card.ability.extra,
                ref_value = "debt_amount",
                scalar_value = "debt_mod",
                scaling_message = {
                    message = "$"..(card.ability.extra.debt_amount+card.ability.extra.debt_mod),
                    colour = G.C.RED,
                }
            })
            G.GAME.bankrupt_at = G.GAME.bankrupt_at - card.ability.extra.debt_mod
            return nil, true
        end
    end,
    update = function(self, card, dt)
        if G.STAGE == G.STAGES.RUN then
            if card.ability then
                if card.ability.inactive and not card.ability.extra.debt_off then
                    card.ability.extra.debt_off = true
                    G.GAME.bankrupt_at = G.GAME.bankrupt_at + card.ability.extra.debt_amount
                elseif not card.ability.inactive and card.ability.extra.debt_off then
                    card.ability.extra.debt_off = nil
                    G.GAME.bankrupt_at = G.GAME.bankrupt_at - card.ability.extra.debt_amount
                end
            end
        end
    end,
    add_to_deck = function(self, card, from_debuff)
        G.GAME.bankrupt_at = G.GAME.bankrupt_at - card.ability.extra.debt_amount
    end,
    remove_from_deck = function(self, card, from_debuff)
        G.GAME.bankrupt_at = G.GAME.bankrupt_at + card.ability.extra.debt_amount
    end,
    in_pool = function(self, args)
        if Sagatro.storyline_check(self and self.saga_group or "alice_in_mirrorworld") then
            return G.GAME.inversed_scaling
        end
        return not G.GAME.story_mode
    end,
    loc_vars = function(self, info_queue, card)
        return {vars = {card.ability.extra.debt_amount, card.ability.extra.debt_mod}}
    end,
    set_badges = function(self, card, badges)
        badges[#badges+1] = create_badge(localize('ph_alice_in_mirr'), G.C.SGT_SAGADITION, G.C.WHITE, 1 )
    end,
    joker_display_def = function(JokerDisplay)
        return {
            text = {
                { text = "$" },
                { ref_table = "card.ability.extra", ref_value = "debt_amount" },
            },
            text_config = { colour = G.C.RED },
        }
    end,
}

SMODS.Joker{ -- Dinah (53)
    key = "dinah",
    name = "Dinah",
    artist_credits = {"huycorn"},
    atlas = "alice_in_mirrorworld",
    saga_group = "alice_in_mirrorworld",
    mirrorworld = true,
    pos = { x = 1, y = 1 },
    pools = { [SAGA_GROUP_POOL.alice_m] = true },
    config = {extra = {e_mult = 1, e_mult_mod = 0.05}},
    attributes = {"emult", "scaling", "destroy_card"},
    rarity = "sgt_obscure",
    cost = 14,
    blueprint_compat = true,
    demicoloncompat = true,
    eternal_compat = true,
    perishable_compat = true,
    calculate = function(self, card, context)
        if context.before and not context.blueprint then
            local targets = {}
            for _, v in ipairs(context.scoring_hand) do
                if v:get_id() == G.GAME.current_round.dinah_card.id
                and v:is_suit(G.GAME.current_round.dinah_card.suit)
                and not v.dinah_marked then
                    targets[#targets+1] = v
                    v.dinah_marked = true
                end
            end
            if next(targets) then
                SMODS.scale_card(card, {
                    ref_table = card.ability.extra,
                    ref_value = "e_mult",
                    scalar_value = "e_mult_mod",
                    operation = function(ref_table, ref_value, initial, scaling)
                            ref_table[ref_value] = initial + scaling*#targets
                        end,
                    scaling_message = {
                        message = localize("k_happy_ex"),
                        colour = G.C.FILTER,
                        card = card
                    }
                })
                return nil, true
            end
        end
        if (context.joker_main and to_big(card.ability.extra.e_mult) > to_big(1)) or context.forcetrigger then
            if context.forcetrigger then
                SMODS.scale_card(card, {
                    ref_table = card.ability.extra,
                    ref_value = "e_mult",
                    scalar_value = "e_mult_mod",
                    no_message = true
                })
            end
            return {
                sgt_e_mult = card.ability.extra.e_mult,
            }
        end
        if context.destroy_card and context.destroy_card.dinah_marked then
            return {remove = true}
        end
    end,
    in_pool = function(self, args)
        if Sagatro.storyline_check(self and self.saga_group or "alice_in_mirrorworld") then
            return G.GAME.inversed_scaling
        end
        return not G.GAME.story_mode
    end,
    loc_vars = function(self, info_queue, card)
        return {vars = {card.ability.extra.e_mult, card.ability.extra.e_mult_mod,
        localize(G.GAME.current_round.dinah_card.rank, 'ranks'),
        localize(G.GAME.current_round.dinah_card.suit, 'suits_plural'),
        colours = {G.C.SUITS[G.GAME.current_round.dinah_card.suit]}}}
    end,
    set_badges = function(self, card, badges)
        badges[#badges+1] = create_badge(localize('ph_alice_in_mirr'), G.C.SGT_SAGADITION, G.C.WHITE, 1 )
    end,
    joker_display_def = function(JokerDisplay)
        return {
            text = {
                {
                    border_nodes = {
                        { text = "^" },
                        { ref_table = "card.joker_display_values", ref_value = "emult", retrigger_type = "exp" }
                    },
                    border_colour = G.C.DARK_EDITION
                }
            },
            reminder_text = {
            { text = "(" },
            { ref_table = "card.joker_display_values", ref_value = "dinah_card", colour = G.C.FILTER },
            { text = ")" },
        },
            calc_function = function(card)
                card.joker_display_values.dinah_card = localize { type = 'variable', key = "jdis_rank_of_suit", vars = {localize(G.GAME.current_round.dinah_card.rank, 'ranks'), localize(G.GAME.current_round.dinah_card.suit, 'suits_plural') } }
                card.joker_display_values.emult = card:can_calculate()
                and card.ability.extra.e_mult or 1
            end,
        }
    end,
}

SMODS.Joker{ -- Jabberwock (54)
    key = "jabberwock",
    name = "Jabberwock",
    artist_credits = {"huycorn"},
    atlas = "alice_in_mirrorworld",
    saga_group = "alice_in_mirrorworld",
    mirrorworld = true,
    pos = { x = 1, y = 3 },
    pools = { [SAGA_GROUP_POOL.alice_m] = true },
    config = {},
    attributes = {"xmult"},
    rarity = "sgt_obscure",
    cost = 14,
    blueprint_compat = true,
    demicoloncompat = true,
    eternal_compat = true,
    perishable_compat = true,
    calculate = function(self, card, context)
        if context.joker_main then
            local total_chips = 0
            for _, v in ipairs(context.scoring_hand) do
                total_chips = total_chips + v:get_chip_bonus()
                + Sagatro.get_edition_chips(v) + Sagatro.get_seal_chips(v)
            end
            return {
                x_mult = total_chips/((#context.scoring_hand)^2),
            }
        end
        if context.forcetrigger then
            return {
                x_mult = 11, -- equivalent to playing a High Card Ace
            }
        end
    end,
    in_pool = function(self, args)
        if Sagatro.storyline_check(self and self.saga_group or "alice_in_mirrorworld") then
            return G.GAME.inversed_scaling
        end
        return not G.GAME.story_mode
    end,
    loc_vars = function(self, info_queue, card)
        return {vars = {colours = {G.C.SGT_OBSCURE}}}
    end,
    set_badges = function(self, card, badges)
        badges[#badges+1] = create_badge(localize('ph_alice_in_mirr'), G.C.SGT_SAGADITION, G.C.WHITE, 1 )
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
                local text, _, scoring_hand = JokerDisplay.evaluate_hand()
                local total_chips = 0
                card.joker_display_values.xmult = 0
                if text ~= 'Unknown' then
                    for _, scoring_card in pairs(scoring_hand) do
                        total_chips = total_chips + scoring_card:get_chip_bonus()
                        + Sagatro.get_edition_chips(scoring_card)
                        + Sagatro.get_seal_chips(scoring_card)
                    end
                    card.joker_display_values.xmult = total_chips/(#scoring_hand > 0 and (#scoring_hand)^2 or 1)
                end
                if card.joker_display_values.xmult == 0 or not card:can_calculate() then
                    card.joker_display_values.xmult = 1
                end
            end,
        }
    end,
}

SMODS.Joker{ -- Bandersnatch (55)
    key = "bandersnatch",
    name = "Bandersnatch",
    artist_credits = {"huycorn"},
    atlas = "alice_in_mirrorworld",
    saga_group = "alice_in_mirrorworld",
    mirrorworld = true,
    pos = { x = 2, y = 3 },
    pools = { [SAGA_GROUP_POOL.alice_m] = true },
    config = {},
    attributes = {"modify_joker"},
    rarity = "sgt_obscure",
    cost = 16,
    blueprint_compat = false,
    demicoloncompat = true,
    eternal_compat = true,
    perishable_compat = true,
    calculate = function(self, card, context)
        if (context.setting_blind and not card.getting_sliced
        and not context.blueprint and not context.retrigger_joker) or context.forcetrigger then
            local target = card.area and card.area.cards[Sagatro.get_pos(card)+1]
            if target and target.ability.set == "Joker" then
                target:set_edition("e_negative")
                if not target.ability.perishable then
                    target:add_sticker("perishable", true)
                end
                return {
                    message = localize("k_roar_ex"),
                    colour = G.C.FILTER,
                }
            end
        end
    end,
    in_pool = function(self, args)
        if Sagatro.storyline_check(self and self.saga_group or "alice_in_mirrorworld") then
            return G.GAME.inversed_scaling
        end
        return not G.GAME.story_mode
    end,
    loc_vars = function(self, info_queue, card)
        info_queue[#info_queue+1] = {key = 'e_negative', set = 'Edition', config = {extra = 1}}
        return {vars = {colours = {G.C.SGT_OBSCURE}}}
    end,
    set_badges = function(self, card, badges)
        badges[#badges+1] = create_badge(localize('ph_alice_in_mirr'), G.C.SGT_SAGADITION, G.C.WHITE, 1 )
    end,
}

SMODS.Joker{ -- Jubjub Bird (56)
    key = "jubjub_bird",
    name = "Jubjub Bird",
    artist_credits = {"huycorn"},
    atlas = "alice_in_mirrorworld",
    saga_group = "alice_in_mirrorworld",
    mirrorworld = true,
    pos = { x = 3, y = 3 },
    pools = { [SAGA_GROUP_POOL.alice_m] = true },
    config = {value_loss = 3},
    attributes = {"modify_ante", "boss_blind", "sell_value"},
    rarity = "sgt_obscure",
    cost = 12,
    blueprint_compat = false,
    demicoloncompat = false,
    eternal_compat = false,
    perishable_compat = true,
    calculate = function(self, card, context)
        if context.sgt_jjb_reduction and not context.blueprint and not context.retrigger_joker then
            SMODS.scale_card(card, {
                ref_table = card.ability,
                ref_value = "extra_value",
                scalar_value = "value_loss",
                operation = "-",
                scaling_message = {
                    message = localize('k_again_ex'),
                    colour = G.C.FILTER,
                }
            })
            card:set_cost()
            return nil, true
        end
    end,
    in_pool = function(self, args)
        if Sagatro.storyline_check(self and self.saga_group or "alice_in_mirrorworld") then
            return G.GAME.inversed_scaling
        end
        return not G.GAME.story_mode and not G.GAME.won
    end,
    loc_vars = function(self, info_queue, card)
        return {vars = {SMODS.signed_dollars(card.ability.value_loss), colours = {G.C.SGT_OBSCURE}}}
    end,
    set_badges = function(self, card, badges)
        badges[#badges+1] = create_badge(localize('ph_alice_in_mirr'), G.C.SGT_SAGADITION, G.C.WHITE, 1 )
    end,
    joker_display_def = function(JokerDisplay)
        return {
            reminder_text = {
                { text = "(" },
                { ref_table = "card.joker_display_values", ref_value = "sell_cost", colour = G.C.GOLD },
                { text = ")" },
            },
            reminder_text_config = { scale = 0.35 },
            calc_function = function(card)
                card.joker_display_values.sell_cost = SMODS.signed_dollars(card.sell_cost)
            end,
        }
    end,
}

SMODS.Joker{ -- Vorpal Sword (57)
    key = "vorpal_sword",
    name = "Vorpal Sword",
    artist_credits = {"huycorn"},
    atlas = "alice_in_mirrorworld",
    saga_group = "alice_in_mirrorworld",
    mirrorworld = true,
    pos = { x = 4, y = 4 },
    pools = { [SAGA_GROUP_POOL.alice_m] = true },
    config = {extra = {mult = 0, odds = 20, sliced_beasts = {}}},
    attributes = {"mult", "destroy_card", "scaling"},
    rarity = "sgt_obscure",
    cost = 12,
    blueprint_compat = true,
    demicoloncompat = true,
    eternal_compat = false,
    perishable_compat = true,
    calculate = function(self, card, context)
        if context.setting_blind and not card.getting_sliced and not context.blueprint then
            if card.area and card.area.cards[Sagatro.get_pos(card)+1]
            and not SMODS.is_eternal(card.area.cards[Sagatro.get_pos(card)+1], card)
            and not card.area.cards[Sagatro.get_pos(card)+1].getting_sliced then
                local potential_target = card.area.cards[Sagatro.get_pos(card)+1]
                if card.ability.extra.sliced_beasts.bandersnatch_sliced and context.blind.boss
                and potential_target.config.center_key ~= "j_sgt_bandersnatch"
                and potential_target.config.center_key ~= "j_sgt_jubjub_bird"
                and potential_target.config.center_key ~= "j_sgt_jabberwock" then
                    potential_target:set_edition("e_negative")
                    return {
                        message = localize("k_sheathe_ex"),
                        no_retrigger = true,
                    }
                elseif (potential_target.config.center_key == "j_sgt_bandersnatch"
                or potential_target.config.center_key == "j_sgt_jubjub_bird"
                or potential_target.config.center_key == "j_sgt_jabberwock") then
                    card.temp_paused = true
                    card.ability.extra.obscure_bloodshed = true
                    card.ability.extra.sliced_beasts = EMPTY(card.ability.extra.sliced_beasts)
                    card.ability.extra.sliced_beasts[potential_target.config.center_key:sub(7).."_sliced"] = true
                    card.ability.extra.jubjub_odds = 20
                    potential_target.getting_sliced = true
                    G.GAME.joker_buffer = G.GAME.joker_buffer - 1
                    G.E_MANAGER:add_event(Event({func = function()
                        G.GAME.joker_buffer = 0
                        card:juice_up(0.8, 0.8)
                        potential_target:start_dissolve({HEX("57ecab")}, nil, 1.6)
                        play_sound('slice1', 0.96+math.random()*0.08)
                    return true end }))
                    return {
                        message = localize("k_bloodshed_ex"),
                        colour = G.C.RED,
                    }
                elseif not card.ability.extra.obscure_bloodshed then
                    potential_target.getting_sliced = true
                    G.GAME.joker_buffer = G.GAME.joker_buffer - 1
                    G.E_MANAGER:add_event(Event({func = function()
                        G.GAME.joker_buffer = 0
                        card:juice_up(0.8, 0.8)
                        potential_target:start_dissolve({HEX("57ecab")}, nil, 1.6)
                        play_sound('slice1', 0.96+math.random()*0.08)
                    return true end }))
                    SMODS.scale_card(card, {
                        ref_table = card.ability.extra,
                        ref_value = "mult",
                        scalar_table = potential_target,
                        scalar_value = "sell_cost",
                        operation = function(ref_table, ref_value, initial, scaling)
                            ref_table[ref_value] = initial + 8*scaling
                        end,
                        scaling_message = {
                            message = localize{type = 'variable', key = 'a_mult', vars = {card.ability.extra.mult+8*potential_target.sell_cost}},
                            colour = G.C.RED,
                            no_juice = true
                        }
                    })
                    return nil, true
                end
            end
        end
        if context.sgt_jjb_reduction and not context.blueprint and not context.retrigger_joker
        and card.ability.extra.sliced_beasts.jubjub_bird_sliced then
            if SMODS.pseudorandom_probability(card, 'vorpal_jubjub_poof', 1, card.ability.extra.odds, "vorpal") then
                Sagatro.self_destruct(card)
                return {
                    message = localize("k_poof_ex"),
                    colour = G.C.FILTER,
                }
            else
                card.ability.extra.odds = card.ability.extra.odds - 1
                return {
                    message = localize('k_again_ex'),
                    colour = G.C.FILTER,
                }
            end
        end
        if context.joker_main then
            if card.ability.extra.obscure_bloodshed then
                if card.ability.extra.sliced_beasts.jabberwock_sliced then
                    local total_chips = 0
                    for _, v in ipairs(G.hand.cards) do
                        total_chips = total_chips + v:get_chip_bonus()
                        + Sagatro.get_edition_chips(v) + Sagatro.get_seal_chips(v)
                    end
                    local final_xmult = total_chips/((#context.scoring_hand)^2)
                    if final_xmult == 0 then final_xmult = 1 end
                    if final_xmult ~= 1 then
                        return {
                            x_mult = final_xmult,
                        }
                    end
                end
            elseif card.ability.extra.mult > 0 then
                return {
                    mult = card.ability.extra.mult,
                }
            end
        end
    end,
    in_pool = function(self, args)
        if Sagatro.storyline_check(self and self.saga_group or "alice_in_mirrorworld") then
            return G.GAME.inversed_scaling
        end
        return not G.GAME.story_mode
    end,
    loc_vars = function(self, info_queue, card)
        for k, _ in pairs(card.ability.extra.sliced_beasts) do
            local info = {set = "Other", key = k}
            if k == "jubjub_bird_sliced" then
                info.specific_vars = {SMODS.get_probability_vars(card, 1, card.ability.extra.odds, "vorpal")}
            end
            info_queue[#info_queue+1] = info
        end
        return {key = card.ability.extra.obscure_bloodshed and "j_sgt_vorpal_sword_bloodshed" or nil,
        vars = {card.ability.extra.mult, colours = {G.C.SGT_OBSCURE}}}
    end,
    set_badges = function(self, card, badges)
        badges[#badges+1] = create_badge(localize('ph_alice_in_mirr'), G.C.SGT_SAGADITION, G.C.WHITE, 1 )
    end,
    joker_display_def = function(JokerDisplay)
        return {
            extra = {
                {
                    { ref_table = "card.joker_display_values", ref_value = "open_bracket" },
                    { ref_table = "card.joker_display_values", ref_value = "odds" },
                    { ref_table = "card.joker_display_values", ref_value = "close_bracket" },
                }
            },
            extra_config = { colour = G.C.GREEN, scale = 0.3 },
            text = {
                { ref_table = "card.joker_display_values", ref_value = "plus", colour = G.C.MULT },
                { ref_table = "card.joker_display_values", ref_value = "mult", retrigger_type = "mult", colour = G.C.MULT },
                {
                    border_nodes = {
                        { ref_table = "card.joker_display_values", ref_value = "times" },
                        { ref_table = "card.joker_display_values", ref_value = "xmult", retrigger_type = "exp" }
                    },
                }
            },
            calc_function = function(card)
                local jabber, bander, jubjub =
                card.ability.extra.sliced_beasts.jabberwock_sliced and card:can_calculate(),
                card.ability.extra.sliced_beasts.bandersnatch_sliced and card:can_calculate(),
                card.ability.extra.sliced_beasts.jubjub_bird_sliced and card:can_calculate()
                local normal = not (jabber or bander or jubjub) and card:can_calculate()
                card.joker_display_values.open_bracket = jubjub and "(" or ""
                card.joker_display_values.odds = jubjub
                and localize { type = 'variable', key = "jdis_odds", vars = { SMODS.get_probability_vars(card, 1, card.ability.extra.odds, "vorpal") } }
                or ""
                card.joker_display_values.close_bracket = jubjub and ")" or ""
                card.joker_display_values.plus = normal and "+" or ""
                card.joker_display_values.mult = normal and card.ability.extra.mult or ""
                card.joker_display_values.times = jabber and "X" or ""
                local text, _, scoring_hand = JokerDisplay.evaluate_hand()
                local total_chips = 0
                local xmult = 0
                local playing_hand = next(G.play.cards)
                if text ~= 'Unknown' then
                    for _, playing_card in ipairs(G.hand.cards) do
                        if playing_hand or not playing_card.highlighted then
                            total_chips = total_chips + playing_card:get_chip_bonus()
                            + Sagatro.get_edition_chips(playing_card)
                            + Sagatro.get_seal_chips(playing_card)
                        end
                    end
                    xmult = total_chips/(#scoring_hand > 0 and (#scoring_hand)^2 or 1)
                end
                if xmult == 0 then
                    xmult = 1
                end
                card.joker_display_values.xmult = jabber and xmult or ""
            end,
            style_function = function(card, text, reminder_text, extra)
                if text and text.children[3] then
                    text.children[3].config.colour =
                    card.ability.extra.sliced_beasts.jabberwock_sliced and card:can_calculate()
                    and G.C.MULT or G.C.CLEAR
                end
                return false
            end,
        }
    end
}

SMODS.Joker{ -- Red Queen (58)
    key = "true_red_queen",
    name = "Red Queen",
    artist_credits = {"dj"},
    atlas = "alice_in_mirrorworld",
    saga_group = "alice_in_mirrorworld",
    mirrorworld = true,
    pos = { x = 2, y = 4 },
    pools = { [SAGA_GROUP_POOL.alice_m] = true },
    config = {type = "Straight", extra = {e_mult = 1.1}},
    attributes = {"emult", "hand_type", "suit", "hearts", "diamonds"},
    rarity = "sgt_obscure",
    cost = 16,
    blueprint_compat = true,
    demicoloncompat = true,
    eternal_compat = true,
    perishable_compat = true,
    calculate = function(self, card, context)
        if context.poker_hands and next(context.poker_hands[card.ability.type])
        and context.individual and context.cardarea == G.play and not context.forcetrigger then
            if context.other_card:is_suit("Hearts", true)
            or context.other_card:is_suit("Diamonds", true) then
                return {
                    sgt_e_mult = card.ability.extra.e_mult,
                }
            end
        end
        if context.forcetrigger then
            return {
                sgt_e_mult = card.ability.extra.e_mult,
            }
        end
    end,
    in_pool = function(self, args)
        if Sagatro.storyline_check(self and self.saga_group or "alice_in_mirrorworld") then
            return G.GAME.inversed_scaling and not G.GAME.true_red_queen_blind
        end
        return not (G.GAME.story_mode or G.GAME.true_red_queen_blind)
    end,
    loc_vars = function(self, info_queue, card)
        return {vars = {localize(card.ability.type, 'poker_hands'), card.ability.extra.e_mult}}
    end,
    set_badges = function(self, card, badges)
        badges[#badges+1] = create_badge(localize('ph_alice_in_mirr'), G.C.SGT_SAGADITION, G.C.WHITE, 1 )
    end,
    joker_display_def = function(JokerDisplay)
        return {
            text = {
                {
                    border_nodes = {
                        { text = "^" },
                        { ref_table = "card.joker_display_values", ref_value = "e_mult", retrigger_type = "exp" }
                    },
                    border_colour = G.C.DARK_EDITION
                }
            },
            calc_function = function(card)
                local count = 0
                local text, poker_hands, scoring_hand = JokerDisplay.evaluate_hand()
                if text ~= 'Unknown' then
                    if poker_hands[card.ability.type] and next(poker_hands[card.ability.type]) then
                        for _, scoring_card in pairs(scoring_hand) do
                            count = count + JokerDisplay.calculate_card_triggers(scoring_card, scoring_hand)
                        end
                    end
                end
                card.joker_display_values.e_mult = card:can_calculate() and card.ability.extra.e_mult^count or 1
            end,
        }
    end,
}

SMODS.Joker{ -- Red King (59)
    key = "red_king",
    name = "Red King",
    artist_credits = {"dj", "huycorn"},
    atlas = "alice_in_mirrorworld",
    saga_group = "alice_in_mirrorworld",
    mirrorworld = true,
    pos = { x = 3, y = 4 },
    pools = { [SAGA_GROUP_POOL.alice_m] = true },
    config = {extra = {odds = 2}},
    attributes = {"chance", "tarot", "generation"},
    rarity = "sgt_obscure",
    cost = 14,
    blueprint_compat = true,
    demicoloncompat = true,
    eternal_compat = true,
    perishable_compat = true,
    calculate = function(self, card, context)
        if context.ending_shop or context.forcetrigger then
            if context.forcetrigger or SMODS.pseudorandom_probability(card, 'red_king_zzz', 1, card.ability.extra.odds, "red_king") then
                G.E_MANAGER:add_event(Event({
                    trigger = 'immediate',
                    func = (function()
                        assert(SMODS.add_card({
                            set = "Tarot",
                            key = "c_fool",
                            edition = "e_negative",
                        }))
                    return true
                end)}))
                return {
                    message = localize('k_zzz'),
                    colour = G.C.SECONDARY_SET.Tarot,
                }
            end
        end
    end,
    in_pool = function(self, args)
        if Sagatro.storyline_check(self and self.saga_group or "alice_in_mirrorworld") then
            return G.GAME.inversed_scaling and not G.GAME.red_king_blind
        end
        return not (G.GAME.story_mode or G.GAME.red_king_blind)
    end,
    loc_vars = function(self, info_queue, card)
        info_queue[#info_queue+1] = {key = 'e_negative_consumable', set = 'Edition', config = {extra = 1}}
        info_queue[#info_queue+1] = G.P_CENTERS.c_fool
        return {vars = {localize{type = 'name_text', set = "Tarot", key = "c_fool", nodes = {}},
        SMODS.get_probability_vars(card, 1, card.ability.extra.odds, "red_king")}}
    end,
    set_badges = function(self, card, badges)
        badges[#badges+1] = create_badge(localize('ph_alice_in_mirr'), G.C.SGT_SAGADITION, G.C.WHITE, 1 )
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
                card.joker_display_values.odds = localize { type = 'variable', key = "jdis_odds", vars = { SMODS.get_probability_vars(card, 1, card.ability.extra.odds, "red_king") } }
            end,
        }
    end,
}

SMODS.Joker{ -- Ecila (60)
    key = "ecila",
    name = "Ecila",
    artist_credits = {"amy"},
    atlas = "ecila",
    saga_group = "alice_in_mirrorworld",
    mirrorworld = true,
    pos = { x = 0, y = 0 },
    pools = { [SAGA_GROUP_POOL.legend] = true },
    soul_pos = { x = 1, y = 0 },
    config = {extra = {xmult = 3}},
    attributes = {"xmult"},
    rarity = 4,
    cost = 20,
    blueprint_compat = true,
    demicoloncompat = true,
    eternal_compat = true,
    perishable_compat = true,
    calculate = function(self, card, context)
        if context.other_joker and not context.forcetrigger then
            if context.other_joker.config.center.saga_group == "alice_in_mirrorworld" then
                return {
                    xmult = card.ability.extra.xmult,
                }
            end
        end
        if context.forcetrigger then
            return {
                xmult = card.ability.extra.xmult,
            }
        end
    end,
    add_to_deck = function(self, card, from_debuff)
        if Sagatro.storyline_check("alice_in_wonderland") and not from_debuff then
            Sagatro.init_storyline(self.saga_group, true)
        end
    end,
    in_pool = function(self, args)
        if Sagatro.storyline_check(self and self.saga_group or "alice_in_mirrorworld") then
            return G.GAME.inversed_scaling
        end
        return not G.GAME.story_mode
    end,
    loc_vars = function(self, info_queue, card)
        return {vars = {card.ability.extra.xmult}}
    end,
    set_badges = function(self, card, badges)
        badges[#badges+1] = create_badge(localize('ph_alice_in_mirr'), G.C.SGT_SAGADITION, G.C.WHITE, 1 )
    end,
    joker_display_def = function(JokerDisplay)
        return {
            mod_function = function(card, mod_joker)
                return { x_mult = card.config.center.saga_group == "alice_in_mirrorworld" and card:can_calculate() and mod_joker.ability.extra.xmult ^ JokerDisplay.calculate_joker_triggers(mod_joker) or nil }
            end
        }
    end,
}