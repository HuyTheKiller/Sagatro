SMODS.Joker{ -- Shepherd Boy (990)
    key = "shepherd_boy",
    name = "Shepherd Boy",
    artist_credits = {"huycorn"},
    atlas = "misc_jokers",
    saga_group = "the_boy_who_cried_wolf",
    pools = { [SAGA_GROUP_POOL.misc] = true },
    pos = { x = 0, y = 0 },
    config = {extra = {mult = 0, mult_mod = 12, odds = 6}},
    attributes = {"mult", "reset", "destroy_card", "chance"},
    rarity = 1,
    cost = 5,
    blueprint_compat = true,
    demicoloncompat = true,
    eternal_compat = true,
    perishable_compat = false,
    calculate = function(self, card, context)
        if context.before and not context.blueprint then
            SMODS.scale_card(card, {
                ref_table = card.ability.extra,
                ref_value = "mult",
                scalar_value = "mult_mod",
                scaling_message = {
                    message = localize("k_amused_ex"),
                    colour = G.C.FILTER,
                    card = card
                }
            })
            return nil, true
        end
        if context.joker_main then
            return {
                mult_mod = card.ability.extra.mult,
                message = localize{type = 'variable', key = 'a_mult', vars = {card.ability.extra.mult}}
            }
        end
        if context.after and not context.blueprint and not context.retrigger_joker
        and SMODS.pseudorandom_probability(card, "real_wolf_incoming", 1, card.ability.extra.odds, "shepherd_boy") then
            G.E_MANAGER:add_event(Event({func = function()
                card.ability.extra.mult = 0
                local destructable_jokers = {}
                for i = 1, #G.jokers.cards do
                    if G.jokers.cards[i] ~= card and not SMODS.is_eternal(G.jokers.cards[i], card) and not G.jokers.cards[i].getting_sliced then destructable_jokers[#destructable_jokers+1] = G.jokers.cards[i] end
                end
                local joker_to_destroy = #destructable_jokers > 0 and pseudorandom_element(destructable_jokers, pseudoseed('wolf_attack')) or nil

                if joker_to_destroy and not card.getting_sliced then
                    joker_to_destroy.getting_sliced = true
                    G.E_MANAGER:add_event(Event({func = function()
                        card:juice_up(0.8, 0.8)
                        joker_to_destroy:start_dissolve({G.C.RED}, nil, 1.6)
                    return true end }))
                end
                card_eval_status_text(card, 'extra', nil, nil, nil, {message = localize('k_wolf_ex'), colour = G.C.RED})
            return true end }))
        end
        if context.forcetrigger then
            SMODS.scale_card(card, {
                ref_table = card.ability.extra,
                ref_value = "mult",
                scalar_value = "mult_mod",
                no_message = true
            })
            G.E_MANAGER:add_event(Event({func = function()
                local destructable_jokers = {}
                for i = 1, #G.jokers.cards do
                    if G.jokers.cards[i] ~= card and not SMODS.is_eternal(G.jokers.cards[i], card) and not G.jokers.cards[i].getting_sliced then destructable_jokers[#destructable_jokers+1] = G.jokers.cards[i] end
                end
                local joker_to_destroy = #destructable_jokers > 0 and pseudorandom_element(destructable_jokers, pseudoseed('wolf_attack')) or nil

                if joker_to_destroy and not card.getting_sliced then
                    joker_to_destroy.getting_sliced = true
                    G.E_MANAGER:add_event(Event({func = function()
                        card:juice_up(0.8, 0.8)
                        joker_to_destroy:start_dissolve({G.C.RED}, nil, 1.6)
                    return true end }))
                end
                card_eval_status_text(card, 'extra', nil, nil, nil, {message = localize('k_wolf_ex'), colour = G.C.RED})
            return true end }))
            return {
                mult_mod = card.ability.extra.mult,
                message = localize{type = 'variable', key = 'a_mult', vars = {card.ability.extra.mult}}
            }
        end
    end,
    in_pool = function(self, args)
        if G.GAME.story_mode and args
        and args.source == "sho" and not G.GAME.won then
            return pseudorandom(self.key.."_story_mode") < 0.2
        end
        return true
    end,
    loc_vars = function(self, info_queue, card)
        return {vars = {card.ability.extra.mult, card.ability.extra.mult_mod, SMODS.get_probability_vars(card, 1, card.ability.extra.odds, "shepherd_boy")}}
    end,
    set_badges = function(self, card, badges)
        badges[#badges+1] = create_badge(localize('ph_misc_story'), G.C.SGT_SAGADITION, G.C.WHITE, 1 )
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
                { ref_table = "card.ability.extra", ref_value = "mult", retrigger_type = "mult" }
            },
            text_config = { colour = G.C.MULT },
            calc_function = function(card)
                card.joker_display_values.odds = localize { type = 'variable', key = "jdis_odds", vars = { SMODS.get_probability_vars(card, 1, card.ability.extra.odds, "shepherd_boy") } }
            end
        }
    end,
}

SMODS.Joker{ -- Puss In Boots (991)
    key = "puss_in_boots",
    name = "Puss In Boots",
    artist_credits = {"huycorn"},
    atlas = "misc_jokers",
    saga_group = "puss_in_boots",
    pools = { [SAGA_GROUP_POOL.misc] = true },
    pos = { x = 1, y = 0 },
    config = {extra = {money = 2, xmult = 2, jack_triggered = false}},
    attributes = {"xmult", "economy", "rank", "jack", "queen", "king"},
    rarity = 2,
    cost = 7,
    blueprint_compat = true,
    demicoloncompat = true,
    eternal_compat = true,
    perishable_compat = true,
    calculate = function(self, card, context)
        if context.individual and context.cardarea == G.play and not context.forcetrigger then
            local temp = context.other_card
            if temp:get_id() == 12 or temp:get_id() == 13 then
                G.GAME.dollar_buffer = (G.GAME.dollar_buffer or 0) + card.ability.extra.money
                if not (Talisman and Talisman.config_file.disable_anims) then G.E_MANAGER:add_event(Event({func = (function() G.GAME.dollar_buffer = 0; return true end)})) else G.GAME.dollar_buffer = 0 end
                return {
                    dollars = card.ability.extra.money
                }
            end
        end
        if context.forcetrigger then
            ease_dollars(card.ability.extra.money)
            G.GAME.dollar_buffer = (G.GAME.dollar_buffer or 0) + card.ability.extra.money
            if not (Talisman and Talisman.config_file.disable_anims) then G.E_MANAGER:add_event(Event({func = (function() G.GAME.dollar_buffer = 0; return true end)})) else G.GAME.dollar_buffer = 0 end
        end
        if context.joker_main or context.forcetrigger then
            for i = 1, #context.scoring_hand do
                local temp = context.scoring_hand[i]
                if temp:get_id() == 11 or context.forcetrigger then
                    return {
                        message = localize{type='variable', key='a_xmult', vars={card.ability.extra.xmult}},
                        Xmult_mod = card.ability.extra.xmult
                    }
                end
            end
        end
    end,
    in_pool = function(self, args)
        if G.GAME.story_mode and args
        and args.source == "sho" and not G.GAME.won then
            return pseudorandom(self.key.."_story_mode") < 0.2
        end
        return true
    end,
    loc_vars = function(self, info_queue, card)
        return {vars = {card.ability.extra.money, card.ability.extra.xmult}}
    end,
    set_badges = function(self, card, badges)
        badges[#badges+1] = create_badge(localize('ph_misc_story'), G.C.SGT_SAGADITION, G.C.WHITE, 1 )
    end,
    joker_display_def = function(JokerDisplay)
        return {
            text = {
                { text = "+$", colour = G.C.GOLD },
                { ref_table = "card.joker_display_values", ref_value = "money", retrigger_type = "mult", colour = G.C.GOLD },
                { text = " " },
                {
                    border_nodes = {
                        { text = "X" },
                        { ref_table = "card.joker_display_values", ref_value = "xmult", retrigger_type = "exp" }
                    }
                }
            },
            calc_function = function(card)
                local count = 0
                local jack_triggered = false
                local text, _, scoring_hand = JokerDisplay.evaluate_hand()
                if text ~= 'Unknown' then
                    for _, scoring_card in pairs(scoring_hand) do
                        if scoring_card:get_id() == 13 or scoring_card:get_id() == 12 then
                            count = count + JokerDisplay.calculate_card_triggers(scoring_card, scoring_hand)
                        elseif scoring_card:get_id() == 11 then
                            jack_triggered = true
                        end
                    end
                end
                card.joker_display_values.money = card.ability.extra.money * count
                card.joker_display_values.xmult = jack_triggered and card.ability.extra.xmult or 1
            end,
        }
    end,
}

SMODS.Joker{ -- Iron John (992)
    key = "iron_john",
    name = "Iron John",
    artist_credits = {"huycorn"},
    atlas = "misc_jokers",
    saga_group = "iron_john",
    pools = { [SAGA_GROUP_POOL.misc] = true },
    pos = { x = 5, y = 0 },
    config = {extra = {xmult = 1, xmult_mod = 1}},
    attributes = {"xmult", "position"},
    rarity = 3,
    cost = 8,
    blueprint_compat = true,
    demicoloncompat = true,
    eternal_compat = true,
    perishable_compat = true,
    calculate = function(self, card, context)
        if G and G.jokers and G.jokers.cards and G.jokers.cards[1] and (G.jokers.cards[#G.jokers.cards] == card or G.consumeables.cards[#G.consumeables.cards] == card) then
            if context.joker_main and to_big(card.ability.extra.xmult) > to_big(1) then
                G.E_MANAGER:add_event(Event({func = function()
                    card.ability.extra.xmult = 1
                    return true end }))
                return {
                    message = localize{type='variable', key='a_xmult', vars={card.ability.extra.xmult}},
                    Xmult_mod = card.ability.extra.xmult
                }
            end
        else
            if context.before and not context.blueprint then
                SMODS.scale_card(card, {
                    ref_table = card.ability.extra,
                    ref_value = "xmult",
                    scalar_value = "xmult_mod",
                    message_key = "a_xmult",
                })
                return nil, true
            end
        end
        if context.forcetrigger then
            SMODS.scale_card(card, {
                ref_table = card.ability.extra,
                ref_value = "xmult",
                scalar_value = "xmult_mod",
                no_message = true
            })
            G.E_MANAGER:add_event(Event({func = function()
                card.ability.extra.xmult = 1
                return true end }))
            return {
                message = localize{type='variable', key='a_xmult', vars={card.ability.extra.xmult}},
                Xmult_mod = card.ability.extra.xmult
            }
        end
    end,
    in_pool = function(self, args)
        if G.GAME.story_mode and args
        and args.source == "sho" and not G.GAME.won then
            return pseudorandom(self.key.."_story_mode") < 0.2
        end
        return true
    end,
    loc_vars = function(self, info_queue, card)
        return {vars = {card.ability.extra.xmult, card.ability.extra.xmult_mod}}
    end,
    set_badges = function(self, card, badges)
        badges[#badges+1] = create_badge(localize('ph_misc_story'), G.C.SGT_SAGADITION, G.C.WHITE, 1 )
    end,
    joker_display_def = function(JokerDisplay)
        return {
            text = {
                {
                    border_nodes = {
                        { text = "X" },
                        { ref_table = "card.ability.extra", ref_value = "xmult", retrigger_type = "exp" }
                    }
                }
            },
            reminder_text = {
                { text = "(" },
                { ref_table = "card.joker_display_values", ref_value = "localized_text" },
                { text = ")" },
            },
            calc_function = function(card)
                card.joker_display_values.localized_text = (G.jokers.cards[#G.jokers.cards] == card or G.consumeables.cards[#G.consumeables.cards] == card)
                and localize("k_release") or localize("k_charge")
            end,
            style_function = function(card, text, reminder_text, extra)
                if reminder_text and reminder_text.children[2] then
                    reminder_text.children[2].config.colour = (G.jokers.cards[#G.jokers.cards] == card or G.consumeables.cards[#G.consumeables.cards] == card)
                    and G.C.GREEN or G.C.ORANGE
                end
                return false
            end,
        }
    end,
}

SMODS.Joker{ -- Hansel's Cheat Dice (993)
    key = "hansels_cheat_dice",
    name = "Hansel's Cheat Dice",
    artist_credits = {"amy"},
    atlas = "misc_jokers",
    saga_group = "gambling_hansel",
    pools = { [SAGA_GROUP_POOL.misc] = true },
    pos = { x = 4, y = 0 },
    config = {immutable = {current_roll = 0}},
    attributes = {"mod_chance", "passive", "modify_ante"},
    rarity = 3,
    cost = 8,
    blueprint_compat = false,
    demicoloncompat = false,
    eternal_compat = true,
    perishable_compat = true,
    calculate = function(self, card, context)
        if context.ending_shop and not context.blueprint and not context.retrigger_joker
        and not card.ability.immutable.debug_guaranteed then
            card.ability.immutable.current_roll = pseudorandom("cheat_dice_roll", 1, 6)
            card_eval_status_text(card, 'extra', nil, nil, nil, {message = localize('k_roll_ex')})
            if card.ability.immutable.current_roll == 1 then
                Sagatro.ease_ante(1)
            end
        end
        if card.ability.immutable.current_roll > 0 and not context.blueprint then
            if context.mod_probability then
                if card.ability.immutable.current_roll == 2 then
                    return { numerator = context.numerator + 2 }
                elseif card.ability.immutable.current_roll == 3 then
                    return { denominator = math.max(Cryptid and 0.001 or 1, context.denominator - 3) }
                elseif card.ability.immutable.current_roll == 4 then
                    return { numerator = context.numerator*4 }
                elseif card.ability.immutable.current_roll == 5 then
                    return { numerator = context.numerator/5 }
                end
            end
            if context.fix_probability then
                if card.ability.immutable.current_roll == 6 then
                    return { numerator = context.denominator }
                end
            end
        end
    end,
    in_pool = function(self, args)
        if Sagatro.storyline_check("one_more_die") then
            return true
        end
        if G.GAME.story_mode and args
        and args.source == "sho" and not G.GAME.won then
            return pseudorandom(self.key.."_story_mode") < 0.2
        end
        return true
    end,
    loc_vars = function(self, info_queue, card)
        if Sagatro.debug then
            for i = 1, 6 do
                info_queue[#info_queue+1] = {generate_ui = saga_tooltip, set = "HanselsDice",
                key = "sgt_roll"..i, default_colour = true}
            end
        else
            info_queue[#info_queue+1] = {generate_ui = saga_tooltip, set = "HanselsDice",
            key = "sgt_roll"..card.ability.immutable.current_roll, default_colour = true}
        end
        return {vars = {card.ability.immutable.current_roll > 0 and card.ability.immutable.current_roll or localize("k_none"),
        colours = {card.ability.immutable.current_roll > 1 and G.C.GREEN or card.ability.immutable.current_roll > 0 and G.C.RED or G.C.UI.TEXT_INACTIVE}}}
    end,
    set_badges = function(self, card, badges)
        badges[#badges+1] = create_badge(localize('ph_misc_story'), G.C.SGT_SAGADITION, G.C.WHITE, 1 )
    end,
    joker_display_def = function(JokerDisplay)
        return {
            text = {
                { ref_table = "card.joker_display_values", ref_value = "localized_text" },
            },
            calc_function = function(card)
                card.joker_display_values.localized_text =
                card.ability.immutable.current_roll == 0 and localize("k_none") or
                card.ability.immutable.current_roll == 1 and localize("ph_plus_ante") or
                card.ability.immutable.current_roll == 2 and localize("ph_numer_plus_2") or
                card.ability.immutable.current_roll == 3 and localize("ph_denom_minus_3") or
                card.ability.immutable.current_roll == 4 and localize("ph_X4_numer") or
                card.ability.immutable.current_roll == 5 and localize("ph_D5_numer") or
                card.ability.immutable.current_roll == 6 and localize("ph_guaranteed")
            end,
            style_function = function(card, text, reminder_text, extra)
                if text and text.children[1] then
                    text.children[1].config.colour =
                    card.ability.immutable.current_roll == 0 and G.C.UI.TEXT_INACTIVE or
                    card.ability.immutable.current_roll == 1 and G.C.RED or
                    G.C.GREEN
                end
                return false
            end,
        }
    end,
}

SMODS.Joker{ -- Sköll And Hati (994)
    key = "skoll_n_hati",
    name = "Sköll And Hati",
    artist_credits = {"huycorn"},
    atlas = "misc_jokers",
    saga_group = "norse_mythology",
    pools = { [SAGA_GROUP_POOL.misc] = true },
    pos = { x = 0, y = 1 },
    config = {immutable = {max_count = 7}, extra = {xmult = 1, xmult_mod = 0.2, xchip = 1, xchip_mod = 0.2}, current_mode = "universal"},
    attributes = {"xmult", "xchips", "destroy_card", "suit", "hearts", "diamonds", "spades", "clubs"},
    rarity = "sgt_obscure",
    cost = 12,
    blueprint_compat = true,
    demicoloncompat = true,
    eternal_compat = true,
    perishable_compat = false,
    set_ability = function(self, card, initial, delay_sprites)
        card.ability.anim_pos = { x = 0, y = 1 }
    end,
    calculate = function(self, card, context)
        if context.first_hand_drawn and not context.blueprint then
            local eval = function()
                local count_table, triggered = {}, true
                for _, v in ipairs(G.playing_cards) do
                    for _, suit in ipairs{"Hearts", "Diamonds", "Spades", "Clubs"} do
                        if v:is_suit(suit, true) and not SMODS.has_any_suit(v) and not SMODS.smeared_check(v, suit) then
                            count_table[suit] = (count_table[suit] or 0) + 1
                        end
                    end
                end
                for _, count in pairs(count_table) do
                    if count > card.ability.immutable.max_count then
                        triggered = false
                        break
                    end
                end
                return triggered and not card.ability.pre_ragnarok and Sagatro.mod_compat.talisman and not G.RESET_JIGGLES
            end
            if eval() then
                juice_card_until(card, eval, true)
                card_eval_status_text(card, 'extra', nil, nil, nil, {message = localize('k_upcoming_ex'), colour = G.C.RED})
            end
        end
        if card.ability.current_mode == "skoll" then
            if context.before and not context.blueprint and not context.retrigger_joker then
                local upgrade = false
                for _, v in ipairs(context.full_hand) do
                    if v:is_suit("Hearts", true) or v:is_suit("Diamonds", true) then
                        upgrade = true
                        SMODS.scale_card(card, {
                            ref_table = card.ability.extra,
                            ref_value = "xmult",
                            scalar_value = "xmult_mod",
                            no_message = true
                        })
                    end
                end
                if upgrade then
                    return {
                        message = localize('k_upgrade_ex'),
                        colour = G.C.RED,
                        card = card,
                    }
                end
            end
            if (context.joker_main and to_big(card.ability.extra.xmult) > to_big(1)) or context.forcetrigger then
                if context.forcetrigger then
                    SMODS.scale_card(card, {
                        ref_table = card.ability.extra,
                        ref_value = "xmult",
                        scalar_value = "xmult_mod",
                        no_message = true
                    })
                end
                return {
                    message = localize{type='variable', key='a_xmult', vars={card.ability.extra.xmult}},
                    Xmult_mod = card.ability.extra.xmult
                }
            end
            if context.destroy_card and (context.cardarea == G.play or context.cardarea == "unscored") and not context.blueprint and not context.retrigger_joker then
                if context.destroy_card:is_suit("Hearts") or context.destroy_card:is_suit("Diamonds") then
                    return {remove = true}
                end
            end
            if context.after and not context.blueprint and not context.retrigger_joker then
                G.E_MANAGER:add_event(Event({func = function()
                    card.ability.current_mode = "hati"
                return true end}))
                return {
                    message = localize('sgt_swap'),
                    colour = G.C.FILTER,
                    no_retrigger = true
                }
            end
        elseif card.ability.current_mode == "hati" then
            if context.before and not context.blueprint and not context.retrigger_joker then
                local upgrade = false
                for _, v in ipairs(G.hand.cards) do
                    if v:is_suit("Spades", true) or v:is_suit("Clubs", true) then
                        upgrade = true
                        SMODS.scale_card(card, {
                            ref_table = card.ability.extra,
                            ref_value = "xchip",
                            scalar_value = "xchip_mod",
                            no_message = true
                        })
                    end
                end
                if upgrade then
                    return {
                        message = localize('k_upgrade_ex'),
                        colour = G.C.BLUE,
                        card = card,
                    }
                end
            end
            if (context.joker_main and to_big(card.ability.extra.xchip) > to_big(1)) or context.forcetrigger then
                if context.forcetrigger then
                    SMODS.scale_card(card, {
                        ref_table = card.ability.extra,
                        ref_value = "xchip",
                        scalar_value = "xchip_mod",
                        no_message = true
                    })
                end
                return {
                    Xchip_mod = card.ability.extra.xchip,
                    message = localize{type='variable', key='a_xchips', vars={card.ability.extra.xchip}}
                }
            end
            if context.destroy_card and context.cardarea == G.hand and not context.blueprint and not context.retrigger_joker then
                if context.destroy_card:is_suit("Spades") or context.destroy_card:is_suit("Clubs") then
                    return {remove = true}
                end
            end
            if context.after and not context.blueprint and not context.retrigger_joker then
                G.E_MANAGER:add_event(Event({func = function()
                    card.ability.current_mode = "skoll"
                return true end}))
                return {
                    message = localize('sgt_swap'),
                    colour = G.C.FILTER,
                    no_retrigger = true
                }
            end
        end
        if context.end_of_round and not context.game_over and context.main_eval and not context.blueprint and not context.retrigger_joker then
            local eval = function()
                local count_table, triggered = {}, true
                for _, v in ipairs(G.playing_cards) do
                    for _, suit in ipairs{"Hearts", "Diamonds", "Spades", "Clubs"} do
                        if v:is_suit(suit, true) and not SMODS.has_any_suit(v) and not SMODS.smeared_check(v, suit) then
                            count_table[suit] = (count_table[suit] or 0) + 1
                        end
                    end
                end
                for _, count in pairs(count_table) do
                    if count > card.ability.immutable.max_count then
                        triggered = false
                        break
                    end
                end
                return triggered and not card.ability.pre_ragnarok and Sagatro.mod_compat.talisman
            end
            if card.ability.pending_pre_ragnarok then
                card.ability.pending_pre_ragnarok = nil
                card.ability.pre_ragnarok = true
                G.E_MANAGER:add_event(Event({
                    trigger = "immediate",
                    func = function()
                        assert(SMODS.add_card({
                            set = "Joker",
                            skip_materialize = true,
                            key = "j_sgt_three_winters",
                        }))
                        return true
                    end
                }))
            end
            if eval() and not card.ability.pending_pre_ragnarok then
                card.ability.pending_pre_ragnarok = true
            end
        end
    end,
    add_to_deck = function(self, card, from_debuff)
        if not from_debuff then
            card.ability.current_mode = "skoll"
        end
    end,
    load = function(self, card, card_table, other_card)
        card.loaded = true
    end,
    update = function(self, card, dt)
        if card.loaded then
            card.loaded = nil
            local eval = function()
                local count_table, triggered = {}, true
                for _, v in ipairs(G.playing_cards) do
                    for _, suit in ipairs{"Hearts", "Diamonds", "Spades", "Clubs"} do
                        if v:is_suit(suit, true) and not SMODS.has_any_suit(v) and not SMODS.smeared_check(v, suit) then
                            count_table[suit] = (count_table[suit] or 0) + 1
                        end
                    end
                end
                for _, count in pairs(count_table) do
                    if count > card.ability.immutable.max_count then
                        triggered = false
                        break
                    end
                end
                return triggered and not card.ability.pre_ragnarok and Sagatro.mod_compat.talisman and not G.RESET_JIGGLES
            end
            if eval() then juice_card_until(card, eval, true) end
        end
        if card.ability and self.discovered then
            if card.ability.current_mode == "skoll" then
                card.ability.anim_pos.x = 0
            elseif card.ability.current_mode == "hati" then
                card.ability.anim_pos.x = 1
            end
            card.children.center:set_sprite_pos(card.ability.anim_pos)
        end
    end,
    loc_vars = function(self, info_queue, card)
        if not card.fake_card and card.ability.current_mode ~= "universal" then
            info_queue[#info_queue+1] = G.P_CENTERS["j_sgt_skoll_n_hati"]
        end
        local ret = {}
        if card.ability.current_mode == "skoll" then
            ret.key = "j_sgt_skoll"
            ret.vars = {card.ability.extra.xmult, card.ability.extra.xmult_mod}
        elseif card.ability.current_mode == "hati" then
            ret.key = "j_sgt_hati"
            ret.vars = {card.ability.extra.xchip, card.ability.extra.xchip_mod}
        elseif card.ability.current_mode == "universal" then
            ret.vars = {card.ability.extra.xmult_mod, card.ability.extra.xchip_mod}
        end
        return ret
    end,
    set_badges = function(self, card, badges)
        badges[#badges+1] = create_badge(localize('ph_norse'), G.C.SGT_SAGADITION, G.C.WHITE, 1 )
    end,
    joker_display_def = function(JokerDisplay)
        return {
            text = {
                {
                    border_nodes = {
                        { text = "X" },
                        { ref_table = "card.joker_display_values", ref_value = "xmult_xchip", retrigger_type = "exp" }
                    },
                }
            },
            calc_function = function(card)
                if card.ability.current_mode == "skoll" then
                    card.joker_display_values.xmult_xchip = card.ability.extra.xmult
                elseif card.ability.current_mode == "hati" then
                    card.joker_display_values.xmult_xchip = card.ability.extra.xchip
                else
                    card.joker_display_values.xmult_xchip = card.ability.extra.xmult -- Fallback, just in case
                end
            end,
            style_function = function(card, text, reminder_text, extra)
                if text and text.children[1] then
                    text.children[1].config.colour = card.ability.current_mode == "skoll"
                    and G.C.RED or card.ability.current_mode == "hati" and G.C.BLUE or G.C.RED
                end
                return false
            end,
        }
    end,
}

SMODS.Joker{ -- Fimbulwinter (995)
    key = "three_winters",
    name = "Fimbulwinter",
    artist_credits = {"huycorn"},
    atlas = "misc_jokers",
    saga_group = "norse_mythology",
    no_collection = not Sagatro.mod_compat.talisman,
    pools = { [SAGA_GROUP_POOL.misc] = true },
    pos = { x = 2, y = 1 },
    config = {three_winters_rounds = 0, extra = {rounds_goal = 3, xblind_amount = 5}},
    attributes = {"blindsize"},
    rarity = 1,
    cost = 1,
    blueprint_compat = false,
    demicoloncompat = false,
    eternal_compat = false,
    perishable_compat = false,
    calculate = function(self, card, context)
        if (context.end_of_round and not context.game_over and context.main_eval and not context.blueprint and not context.retrigger_joker) or context.forcetrigger then
            card.ability.three_winters_rounds = card.ability.three_winters_rounds + 1
            if (card.ability.three_winters_rounds >= card.ability.extra.rounds_goal) or context.forcetrigger then
                G.E_MANAGER:add_event(Event({
                    trigger = "immediate",
                    func = function()
                        local ragnarok = SMODS.add_card({
                            set = "Joker",
                            skip_materialize = true,
                            key = "j_sgt_ragnarok",
                            edition = card.edition and card.edition.key or nil,
                            stickers = card.ability.sgt_mirrored and {"sgt_mirrored"} or nil,
                            force_stickers = card.ability.sgt_mirrored and true or nil,
                        })
                        if card.ability.pumpkin_edition then
                            ragnarok.ability.pumpkin_edition = true
                        end
                        return true
                    end
                }))
                Sagatro.self_destruct(card)
                return {
                    message = localize("k_poof_ex"),
                    colour = G.C.FILTER
                }
            else
                return {
                    message = (card.ability.three_winters_rounds..'/'..card.ability.extra.rounds_goal),
                    colour = G.C.FILTER
                }
            end
        end
    end,
    add_to_deck = function(self, card, from_debuff)
        Sagatro.update_blind_amounts()
    end,
    remove_from_deck = function(self, card, from_debuff)
        Sagatro.update_blind_amounts()
    end,
    in_pool = function(self, args)
        return false
    end,
    loc_vars = function(self, info_queue, card)
        info_queue[#info_queue+1] = G.P_CENTERS["j_sgt_ragnarok"]
        return {vars = {card.ability.extra.xblind_amount, card.ability.three_winters_rounds, card.ability.extra.rounds_goal,
        localize{type = 'name_text', set = "Joker", key = "j_sgt_ragnarok", nodes = {}}}}
    end,
    set_badges = function(self, card, badges)
        badges[#badges+1] = create_badge(localize('ph_norse'), G.C.SGT_SAGADITION, G.C.WHITE, 1 )
    end,
    joker_display_def = function(JokerDisplay)
        return {
            text = {
                {
                    border_nodes = {
                        { text = "X" },
                        { ref_table = "card.ability.extra", ref_value = "xblind_amount" }
                    },
                    border_colour = G.C.FILTER,
                }
            },
            reminder_text = {
                { text = "(" },
                { ref_table = "card.joker_display_values", ref_value = "active" },
                { text = ")" },
            },
            calc_function = function(card)
                card.joker_display_values.active = card.ability.three_winters_rounds .. "/" .. card.ability.extra.rounds_goal
            end,
        }
    end,
}

SMODS.Joker{ -- Adam And Eva's Original Sin (996)
    key = "adam",
    name = "Adam And Eva's Original Sin",
    artist_credits = {"huycorn"},
    atlas = "misc_jokers",
    saga_group = "adams_original_sin",
    pools = { [SAGA_GROUP_POOL.misc] = true },
    pos = { x = 3, y = 1 },
    config = {},
    attributes = {"retrigger", "joker"},
    rarity = 3,
    cost = 7,
    blueprint_compat = true,
    demicoloncompat = false,
    eternal_compat = true,
    perishable_compat = true,
    calculate = function(self, card, context)
        if context.retrigger_joker_check and not context.retrigger_joker then
            if (Ortalab and context.other_card.curse)
            or (not Ortalab and context.other_card.ability and context.other_card.ability.perishable) then
                return {
                    message = localize("k_again_ex"),
                    repetitions = 1,
                    card = card,
                }
            end
        end
    end,
    in_pool = function(self, args)
        if G.GAME.story_mode and args
        and args.source == "sho" and not G.GAME.won then
            return pseudorandom(self.key.."_story_mode") < 0.2
        end
        return true
    end,
    loc_vars = function(self, info_queue, card)
        return {key = Ortalab and "j_sgt_adam_alt" or "j_sgt_adam"}
    end,
    set_badges = function(self, card, badges)
        badges[#badges+1] = create_badge(localize('ph_misc_story'), G.C.SGT_SAGADITION, G.C.WHITE, 1 )
    end,
    joker_display_def = function(JokerDisplay)
        return {
            retrigger_joker_function = function(card, retrigger_joker)
                if not retrigger_joker:can_calculate() then
                    return 0
                end
                return ((Ortalab and card.curse) or (not Ortalab and card.ability.perishable)) and 1 or 0
            end,
        }
    end,
}

SMODS.Joker{ -- Saint Germain (997)
    key = "saint_germain",
    name = "Saint Germain",
    artist_credits = {"amy"},
    atlas = "misc_jokers",
    saga_group = "saint_germain_immortal",
    pools = { [SAGA_GROUP_POOL.misc] = true },
    pos = { x = 4, y = 1 },
    config = {},
    attributes = {"rank", "king", "modify_card", "enhancements"},
    rarity = "sgt_obscure",
    cost = 12,
    blueprint_compat = false,
    demicoloncompat = true,
    eternal_compat = true,
    perishable_compat = true,
    calculate = function(self, card, context)
        if context.before and not context.blueprint and not context.retrigger_joker
        and #context.full_hand == 1 and context.full_hand[1]:get_id() == 13 then
            local chosen_conductive = SMODS.poll_enhancement{key = "saint_conductive", guaranteed = true, options = Sagatro.metallic_enhancement_list}
            for _, v in ipairs(G.hand.cards) do
                v:set_ability(G.P_CENTERS[chosen_conductive], nil, true)
                G.E_MANAGER:add_event(Event({
                    func = function()
                        v:juice_up()
                        return true
                    end
                }))
            end
            return {
                message = localize('k_transmutate_ex'),
                colour = G.C.FILTER,
                card = card,
            }
        end
    end,
    in_pool = function(self, args)
        if G.GAME.story_mode and args
        and args.source == "sho" and not G.GAME.won then
            return pseudorandom(self.key.."_story_mode") < 0.2
        end
        return true
    end,
    loc_vars = function(self, info_queue, card)
        Sagatro.enh_group_info_queue(info_queue, Sagatro.metallic_enhancement_list)
    end,
    set_badges = function(self, card, badges)
        badges[#badges+1] = create_badge(localize('ph_misc_story'), G.C.SGT_SAGADITION, G.C.WHITE, 1 )
    end,
    joker_display_def = function(JokerDisplay)
        return {
            reminder_text = {
                { text = "(" },
                { ref_table = "card.joker_display_values", ref_value = "active" },
                { text = ")" },
            },
            calc_function = function(card)
                local text, _, scoring_hand = JokerDisplay.evaluate_hand()
                card.joker_display_values.active = text ~= 'Unknown' and #scoring_hand == 1 and scoring_hand[1]:get_id() == 13
                and localize("jdis_active") or localize("jdis_inactive")
            end,
        }
    end,
}

SMODS.Joker{ -- Necronomicon (998)
    key = "necronomicon",
    name = "Necronomicon",
    artist_credits = {"huycorn"},
    atlas = "misc_jokers",
    saga_group = "lovecraft",
    pools = { [SAGA_GROUP_POOL.misc] = true },
    pos = { x = 5, y = 1 },
    config = {extra = {intrinsic_weight = 0}},
    attributes = {"hands", "destroy_card", "joker", "generation"},
    rarity = 2,
    cost = 6,
    blueprint_compat = false,
    demicoloncompat = true,
    eternal_compat = true,
    perishable_compat = true,
    calculate = function(self, card, context)
        if context.first_hand_drawn then
            if not context.blueprint then
                local eval = function() return G.GAME.current_round.hands_played == 0 and not G.RESET_JIGGLES end
                juice_card_until(card, eval, true)
            end
        end
        if context.before and not context.blueprint and not context.retrigger_joker
        and G.GAME.current_round.hands_played == 0 and #context.scoring_hand >= 5
        and #G.jokers.cards + G.GAME.joker_buffer < G.jokers.config.card_limit then
            local total_weight = 0
            for _, v in ipairs(context.scoring_hand) do
                total_weight = total_weight + Sagatro.necronomicon_get_weight(v)
            end
            card.ability.extra.intrinsic_weight = total_weight
            card.ability.extra.triggered = true
        end
        if context.destroy_card and context.cardarea == G.play and card.ability.extra.triggered then
            return {remove = true}
        end
        if (context.joker_main and not context.blueprint and not context.retrigger_joker and card.ability.extra.triggered)
        or context.forcetrigger then
            if not context.forcetrigger then G.GAME.joker_buffer = G.GAME.joker_buffer + 1 end
            G.E_MANAGER:add_event(Event({trigger = 'before', delay = 0.0, func = function()
                local rarity = Sagatro.necronomicon_get_rarity(card.ability.extra.intrinsic_weight)
                assert(SMODS.add_card({
                    set = "Joker",
                    rarity = context.forcetrigger and "Common" or rarity,
                    key_append = not context.forcetrigger and "nec"..Sagatro.necronomicon.rarity_weight[rarity] or nil,
                }))
                G.GAME.joker_buffer = 0
            return true end }))
            return {
                message = localize("k_sacrifice_ex"),
                colour = G.C.RED,
            }
        end
        if context.after and not context.blueprint and not context.retrigger_joker then
            G.E_MANAGER:add_event(Event({func = function()
                card.ability.extra.triggered = nil
            return true end }))
        end
    end,
    in_pool = function(self, args)
        if G.GAME.story_mode and args
        and args.source == "sho" and not G.GAME.won then
            return pseudorandom(self.key.."_story_mode") < 0.2
        end
        return true
    end,
    set_badges = function(self, card, badges)
        badges[#badges+1] = create_badge(localize('ph_lovecraft'), G.C.SGT_SAGADITION, G.C.WHITE, 1 )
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
                local text, _, scoring_hand = JokerDisplay.evaluate_hand()
                local count = 0
                if text ~= 'Unknown' then
                    for _, scoring_card in pairs(scoring_hand) do
                        count = count + 1
                    end
                end
                card.joker_display_values.active =
                (G.GAME.current_round.hands_played == 0 and count >= 5 and #G.jokers.cards + G.GAME.joker_buffer < G.jokers.config.card_limit)
                and localize("jdis_active") or localize("jdis_inactive")
            end,
        }
    end,
}

SMODS.Joker{ -- Frog Prince (999)
    key = "frog_prince",
    name = "Frog Prince",
    artist_credits = {"huycorn"},
    atlas = "misc_jokers",
    saga_group = "frog_prince",
    pools = { [SAGA_GROUP_POOL.misc] = true },
    pos = { x = 0, y = 2 },
    config = {},
    attributes = {"passive", "hand_type", "rank", "king", "tarot", "generation"},
    rarity = 2,
    cost = 8,
    blueprint_compat = true,
    demicoloncompat = true,
    eternal_compat = true,
    perishable_compat = true,
    calculate = function(self, card, context)
        if (context.joker_main and next(context.poker_hands["Straight"])
        and #G.consumeables.cards + G.GAME.consumeable_buffer < G.consumeables.config.card_limit)
        or context.forcetrigger then
            local kings = 0
            for i = 1, #context.scoring_hand do
                if context.scoring_hand[i]:get_id() == 13 then kings = kings + 1 end
            end
            if kings >= 1 or context.forcetrigger then
                if not context.forcetrigger then G.GAME.consumeable_buffer = G.GAME.consumeable_buffer + 1 end
                G.E_MANAGER:add_event(Event({trigger = 'before', delay = 0.0, func = (function()
                    assert(SMODS.add_card({
                        set = "Tarot",
                        key_append = "fropr",
                    }))
                    G.GAME.consumeable_buffer = 0
                return true end)}))
                return {
                    message = localize('k_plus_tarot'),
                    colour = G.C.SECONDARY_SET.Tarot,
                    card = card
                }
            end
        end
    end,
    in_pool = function(self, args)
        if G.GAME.story_mode and args
        and args.source == "sho" and not G.GAME.won then
            return pseudorandom(self.key.."_story_mode") < 0.2
        end
        return true
    end,
    loc_vars = function(self, info_queue, card)
        info_queue[#info_queue+1] = G.P_CENTERS["j_shortcut"]
        return {vars = {localize{type = 'name_text', set = "Joker", key = "j_shortcut", nodes = {}}}}
    end,
    set_badges = function(self, card, badges)
        badges[#badges+1] = create_badge(localize('ph_misc_story'), G.C.SGT_SAGADITION, G.C.WHITE, 1 )
    end,
    joker_display_def = function(JokerDisplay)
        return {
            text = {
                { text = "+" },
                { ref_table = "card.joker_display_values", ref_value = "count", retrigger_type = "mult" },
            },
            text_config = { colour = G.C.SECONDARY_SET.Tarot },
            reminder_text = {
                { text = "(" },
                { ref_table = "card.joker_display_values", ref_value = "localized_text_king", colour = G.C.ORANGE },
                { text = "+" },
                { ref_table = "card.joker_display_values", ref_value = "localized_text_straight", colour = G.C.ORANGE },
                { text = ")" },
            },
            calc_function = function(card)
                local king_and_straight = false
                local _, poker_hands, scoring_hand = JokerDisplay.evaluate_hand()
                if poker_hands["Straight"] and next(poker_hands["Straight"]) then
                    for _, scoring_card in pairs(scoring_hand) do
                        if scoring_card:get_id() and scoring_card:get_id() == 13 then
                            king_and_straight = true
                        end
                    end
                end
                card.joker_display_values.count = king_and_straight and 1 or 0
                card.joker_display_values.localized_text_straight = localize('Straight', "poker_hands")
                card.joker_display_values.localized_text_king = localize("King", "ranks")
            end
        }
    end,
}

SMODS.Joker{ -- Little Prince (1000)
    key = "little_prince",
    name = "Little Prince",
    artist_credits = {"huycorn"},
    atlas = "misc_jokers",
    saga_group = "little_prince",
    pools = { [SAGA_GROUP_POOL.misc] = true },
    pos = { x = 4, y = 2 },
    config = {
        streaks = {
            chips = 50,
            mult = 10,
            dollars = 2,
            xmult = 1.5,
            xchip = 1.5,
        },
    },
    attributes = {"seals", "generation", "playing_card"},
    rarity = 2,
    cost = 7,
    blueprint_compat = true,
    demicoloncompat = true,
    eternal_compat = true,
    perishable_compat = true,
    streak_options = function(self)
        local options = {
            {key = "sgt_blue_streak", weight = 5},
            {key = "sgt_red_streak", weight = 5},
            {key = "sgt_gold_streak", weight = 5},
            {key = "sgt_purple_streak", weight = 2},
            {key = "sgt_celurean_streak", weight = 2},
        }
        local loc_vars = {
            sgt_blue_streak_seal = "chips",
            sgt_red_streak_seal = "mult",
            sgt_gold_streak_seal = "dollars",
            sgt_purple_streak_seal = "xmult",
            sgt_celurean_streak_seal = "xchip",
        }
        return options, loc_vars
    end,
    calculate = function(self, card, context)
        if context.first_hand_drawn or context.forcetrigger then
            G.E_MANAGER:add_event(Event({
            func = function()
                local _card = create_playing_card({
                    front = pseudorandom_element(G.P_CARDS, pseudoseed('litpr_fr')),
                    center = G.P_CENTERS.c_base}, G.hand, nil, nil, {G.C.SECONDARY_SET.Enhanced})
                local options = self:streak_options()
                _card:set_seal(SMODS.poll_seal({type_key = 'litprstr', guaranteed = true, options = options}), nil, true)
                G.GAME.blind:debuff_card(_card)
                G.hand:sort()
                if context.blueprint_card then context.blueprint_card:juice_up() else card:juice_up() end
                playing_card_joker_effects({_card})
                save_run()
                return true
            end}))
        end
    end,
    in_pool = function(self, args)
        if G.GAME.story_mode and args
        and args.source == "sho" and not G.GAME.won then
            return pseudorandom(self.key.."_story_mode") < 0.2
        end
        return true
    end,
    loc_vars = function(self, info_queue, card)
        local _, loc_vars = self:streak_options()
        for k, v in pairs(loc_vars) do
            info_queue[#info_queue+1] = {set = "Other", key = k, specific_vars = {self.config.streaks[v]}}
        end
    end,
    set_badges = function(self, card, badges)
        badges[#badges+1] = create_badge(localize('ph_misc_story'), G.C.SGT_SAGADITION, G.C.WHITE, 1 )
    end,
}

SMODS.Joker{ -- Pumpkin Carriage (1001)
    key = "pumpkin_carriage",
    name = "Pumpkin Carriage",
    artist_credits = {"huycorn"},
    atlas = "misc_jokers",
    saga_group = "cinderella",
    pools = { [SAGA_GROUP_POOL.misc] = true },
    pos = { x = 1, y = 2 },
    config = {extra = 12},
    attributes = {"modify_joker"},
    rarity = 1,
    cost = 6,
    blueprint_compat = false,
    demicoloncompat = true,
    eternal_compat = false,
    perishable_compat = true,
    update = function(self, card, dt)
        if G.STAGE == G.STAGES.RUN then
            card.eligible_strength_jokers = EMPTY(card.eligible_strength_jokers)
            for _, v in pairs(SMODS.merge_lists{G.jokers.cards, G.consumeables.cards}) do
                if v.ability.set == 'Joker' and not v.edition then
                    table.insert(card.eligible_strength_jokers, v)
                end
            end
        end
    end,
    calculate = function(self, card, context)
        if (context.before and not context.blueprint and not context.retrigger_joker) or context.forcetrigger then
            if next(card.eligible_strength_jokers) then
                local eligible_card = pseudorandom_element(card.eligible_strength_jokers, pseudoseed('pumpkin_carriage'))
                eligible_card:set_edition(poll_edition("pumcar", nil, nil, true), nil, nil, true)
                eligible_card.ability.pumpkin_edition = true
                return {
                    message = localize("k_glowup_ex"),
                    colour = G.C.FILTER,
                    card = card,
                }
            else
                return {
                    message = localize("k_no_other_jokers"),
                    colour = G.C.FILTER,
                    card = card
                }
            end
        end
        if context.after and not context.blueprint and not context.retrigger_joker then
            if card.ability.extra - 1 <= 0 then
                G.E_MANAGER:add_event(Event({
                    func = function()
                        for _, v in pairs(SMODS.merge_lists{G.jokers.cards, G.consumeables.cards}) do
                            if v.ability.set == 'Joker' and v.ability.pumpkin_edition then
                                v:set_edition(nil, true, true)
                                v.ability.pumpkin_edition = nil
                            end
                        end
                        return true
                    end
                }))
                Sagatro.self_destruct(card)
                return {
                    message = localize('k_poof_ex'),
                    colour = G.C.FILTER,
                    no_retrigger = true
                }
            else
                card.ability.extra = card.ability.extra - 1
                return {
                    message = card.ability.extra..'',
                    colour = G.C.FILTER,
                    no_retrigger = true
                }
            end
        end
        if context.selling_self and not context.blueprint and not context.retrigger_joker then
            for _, v in pairs(SMODS.merge_lists{G.jokers.cards, G.consumeables.cards}) do
                if v.ability.set == 'Joker' and v.ability.pumpkin_edition then
                    v:set_edition(nil, true, true)
                    v.ability.pumpkin_edition = nil
                end
            end
        end
    end,
    in_pool = function(self, args)
        if G.GAME.story_mode and args
        and args.source == "sho" and not G.GAME.won then
            return pseudorandom(self.key.."_story_mode") < 0.2
        end
        return true
    end,
    loc_vars = function(self, info_queue, card)
        return {vars = {card.ability.extra}}
    end,
    set_badges = function(self, card, badges)
        badges[#badges+1] = create_badge(localize('ph_misc_story'), G.C.SGT_SAGADITION, G.C.WHITE, 1 )
    end,
    joker_display_def = function(JokerDisplay)
        return {
            reminder_text = {
                { text = "(" },
                { ref_table = "card.ability", ref_value = "extra" },
                { text = "/" },
                { ref_table = "card.joker_display_values", ref_value = "start_count" },
                { text = ")" },
            },
            calc_function = function(card)
                card.joker_display_values.start_count = card.joker_display_values.start_count or card.ability.extra
            end,
        }
    end,
}

SMODS.Joker{ -- Abducted Cow (1002)
    key = "abducted_cow",
    name = "Abducted Cow",
    artist_credits = {"huycorn", "huythekiller"},
    atlas = "misc_jokers",
    saga_group = "common_story",
    pools = { [SAGA_GROUP_POOL.misc] = true },
    pos = { x = 3, y = 2 },
    config = {extra = {}},
    attributes = {"destroy_card", "enhancements", "generation", "playing_card"},
    rarity = 1,
    cost = 4,
    blueprint_compat = false,
    demicoloncompat = false,
    eternal_compat = true,
    perishable_compat = true,
    calculate = function(self, card, context)
        if context.first_hand_drawn then
            if not context.blueprint then
                local eval = function() return G.GAME.current_round.hands_played == 0 and not G.RESET_JIGGLES end
                juice_card_until(card, eval, true)
            end
        end
        if context.before and not context.blueprint and not context.retrigger_joker
        and G.GAME.current_round.hands_played == 0 and #context.full_hand == 1 then
            local _card = context.full_hand[1]
            if not (SMODS.has_no_rank(_card) or SMODS.has_no_suit(_card) or _card.abducted) then
                _card.abducted = true
                card.ability.extra.held_card = {}
                card.ability.extra.held_card.suit = _card.base.suit
                card.ability.extra.held_card.rank = _card.base.value
                card.ability.extra.triggered = true
            end
        end
        if context.destroy_card and context.cardarea == G.play and card.ability.extra.triggered then
            return {
                message = localize("k_abducted_ex"),
                colour = G.C.FILTER,
                remove = true
            }
        end
        if context.after and not context.blueprint and not context.retrigger_joker then
            G.E_MANAGER:add_event(Event({func = function()
                card.ability.extra.triggered = nil
            return true end }))
        end
        if context.end_of_round and not context.game_over and context.main_eval and not context.blueprint and not context.retrigger_joker
        and card.ability.extra.held_card then
            G.E_MANAGER:add_event(Event({
            trigger = "immediate",
            func = function()
                local _card = create_playing_card({
                    front = pseudorandom_element(G.P_CARDS, pseudoseed('marb_fr')),
                    center = G.P_CENTERS.c_base}, G.play, nil, nil, {G.C.SECONDARY_SET.Enhanced})
                _card:set_ability(SMODS.poll_enhancement{key = "abducted_enhanced", guaranteed = true, no_replace = true})
                assert(SMODS.change_base(_card, card.ability.extra.held_card.suit, card.ability.extra.held_card.rank))
                SMODS.calculate_effect({message = localize('k_release_ex'), colour = G.C.SECONDARY_SET.Enhanced}, card)
                draw_card(G.play,G.deck, 90,'up', nil)
                playing_card_joker_effects({_card})
                card.ability.extra.held_card = nil
                save_run()
                return true
            end}))
        end
    end,
    in_pool = function(self, args)
        if G.GAME.story_mode and args
        and args.source == "sho" and not G.GAME.won then
            return pseudorandom(self.key.."_story_mode") < 0.2
        end
        return true
    end,
    loc_vars = function(self, info_queue, card)
        if Sagatro.storyline_check("none") and G.pack_cards then
            info_queue[#info_queue+1] = {set = "Other", key = "sgt_fallback_joker"}
        end
        local text = card.ability.extra.held_card
        and localize{type = 'variable', key = 'sgt_rank_of_suit',
        vars = {localize(card.ability.extra.held_card.rank, "ranks"),
        localize(card.ability.extra.held_card.suit, "suits_plural")}}
        or localize("k_none")
        return {vars = {text}}
    end,
    set_badges = function(self, card, badges)
        badges[#badges+1] = create_badge(localize('ph_misc_story'), G.C.SGT_SAGADITION, G.C.WHITE, 1 )
    end,
    joker_display_def = function(JokerDisplay)
        return {
            text = {
                { text = "(" },
                { ref_table = "card.joker_display_values", ref_value = "held_card", colour = G.C.FILTER },
                { text = ")" },
            },
            text_config = { colour = G.C.UI.TEXT_INACTIVE },
            reminder_text = {
                { text = "(" },
                { ref_table = "card.joker_display_values", ref_value = "active" },
                { text = ")" },
            },
            calc_function = function(card)
                local text, _, scoring_hand = JokerDisplay.evaluate_hand()
                local count = 0
                if text ~= 'Unknown' then
                    for _, scoring_card in pairs(scoring_hand) do
                        count = count + 1
                    end
                end
                card.joker_display_values.active =
                (G.GAME.current_round.hands_played == 0 and count == 1)
                and localize("jdis_active") or localize("jdis_inactive")
                card.joker_display_values.held_card = card.ability.extra.held_card
                and localize{type = 'variable', key = 'sgt_rank_of_suit',
                vars = {localize(card.ability.extra.held_card.rank, "ranks"),
                localize(card.ability.extra.held_card.suit, "suits_plural")}}
                or localize("k_none")
            end,
        }
    end,
}

SMODS.Joker{ -- Howl's Flying House (1003)
    key = "flying_house",
    name = "Howl's Flying House",
    artist_credits = {"huycorn"},
    atlas = "misc_jokers",
    saga_group = "howls_flying_house",
    pools = { [SAGA_GROUP_POOL.misc] = true },
    pos = { x = 2, y = 2 },
    config = {type = "Full House"},
    attributes = {"hand_type", "modify_card"},
    rarity = 2,
    cost = 8,
    blueprint_compat = false,
    demicoloncompat = true,
    eternal_compat = true,
    perishable_compat = true,
    calculate = function(self, card, context)
        if context.first_hand_drawn then
            if not context.blueprint then
                local eval = function() return G.GAME.current_round.hands_played == 0 and not G.RESET_JIGGLES end
                juice_card_until(card, eval, true)
            end
        end
        if (context.before and not context.blueprint and not context.retrigger_joker and G.GAME.current_round.hands_played == 0
        and context.poker_hands and next(context.poker_hands[card.ability.type])) or context.forcetrigger then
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
            for _, v in ipairs(context.scoring_hand) do
                if ranks[v.base.value] and ranks[v.base.value] ~= max_count then
                    G.E_MANAGER:add_event(Event({
                        func = function()
                            v:juice_up()
                            assert(SMODS.change_base(v, nil, rank))
                            return true
                        end
                    }))
                end
            end
            return {
                message = localize("k_repair_ex"),
            }
        end
    end,
    in_pool = function(self, args)
        if G.GAME.story_mode and args
        and args.source == "sho" and not G.GAME.won then
            return pseudorandom(self.key.."_story_mode") < 0.2
        end
        return true
    end,
    loc_vars = function(self, info_queue, card)
        return {vars = {localize(card.ability.type, 'poker_hands'),
        localize("Pair", 'poker_hands'),
        localize("Three of a Kind", 'poker_hands')}}
    end,
    set_badges = function(self, card, badges)
        badges[#badges+1] = create_badge(localize('ph_misc_story'), G.C.SGT_SAGADITION, G.C.WHITE, 1 )
    end,
    joker_display_def = function(JokerDisplay)
        return {
            reminder_text = {
                { text = "(" },
                { ref_table = "card.joker_display_values", ref_value = "active" },
                { text = ")" },
            },
            calc_function = function(card)
                local active = false
                local _, poker_hands, _ = JokerDisplay.evaluate_hand()
                if poker_hands[card.ability.type] and next(poker_hands[card.ability.type]) then
                    active = true
                end
                card.joker_display_values.active =
                (G.GAME.current_round.hands_played == 0 and active)
                and localize("jdis_active") or localize("jdis_inactive")
            end,
        }
    end,
}

SMODS.Joker{ -- Aladdin (1004)
    key = "aladdin",
    name = "Aladdin",
    artist_credits = {"huycorn"},
    atlas = "misc_jokers",
    saga_group = "aladdin_and_the_magic_lamp",
    pools = { [SAGA_GROUP_POOL.misc] = true },
    pos = { x = 2, y = 0 },
    config = {buffed = false, extra = {tax = 0.25, xmult = 1, xmult_mod = 0.25, chips = 0}},
    attributes = {"xmult", "scaling", "economy"},
    rarity = 3,
    cost = 8,
    blueprint_compat = true,
    demicoloncompat = true,
    eternal_compat = true,
    perishable_compat = false,
    calculate = function(self, card, context)
        if not card.ability.buffed then
            if (context.end_of_round and not context.game_over and context.main_eval
            and not context.blueprint and not context.retrigger_joker) and G.GAME.dollars > to_big(0) then
                ease_dollars(-math.floor(to_number(G.GAME.dollars)*card.ability.extra.tax))
                SMODS.scale_card(card, {
                    ref_table = card.ability.extra,
                    ref_value = "xmult",
                    scalar_value = "xmult_mod",
                    scaling_message = {
                        message = localize("k_steal_ex"),
                        colour = G.C.FILTER,
                        no_retrigger = true
                    }
                })
                return nil, true
            end
            if context.joker_main and to_big(card.ability.extra.xmult) > to_big(1) then
                return {
                    message = localize{type='variable', key='a_xmult', vars={card.ability.extra.xmult}},
                    Xmult_mod = card.ability.extra.xmult
                }
            end
            if context.forcetrigger then
                ease_dollars(-math.floor(to_number(G.GAME.dollars)*card.ability.extra.tax))
                SMODS.scale_card(card, {
                    ref_table = card.ability.extra,
                    ref_value = "xmult",
                    scalar_value = "xmult_mod",
                    no_message = true
                })
                return {
                    message = localize{type='variable', key='a_xmult', vars={card.ability.extra.xmult}},
                    Xmult_mod = card.ability.extra.xmult
                }
            end
        else
            if context.joker_main or context.forcetrigger then
                return {
                    message = localize{type='variable', key='a_xmult', vars={card.ability.extra.xmult}},
                    Xmult_mod = card.ability.extra.xmult,
                    chip_mod = card.ability.extra.chips,
                }
            end
        end
    end,
    in_pool = function(self, args)
        if G.GAME.story_mode and args
        and args.source == "sho" and not G.GAME.won then
            return pseudorandom(self.key.."_story_mode") < 0.2
        end
        return true
    end,
    loc_vars = function(self, info_queue, card)
        local ret = {}
        if card.ability.buffed then
            ret.key = "j_sgt_aladdin_buffed"
            ret.vars = {card.ability.extra.chips, card.ability.extra.xmult}
        else
            ret.key = "j_sgt_aladdin"
            ret.vars = {card.ability.extra.xmult, card.ability.extra.tax*100, card.ability.extra.xmult_mod}
        end
        return ret
    end,
    set_badges = function(self, card, badges)
        badges[#badges+1] = create_badge(localize('ph_misc_story'), G.C.SGT_SAGADITION, G.C.WHITE, 1 )
    end,
    joker_display_def = function(JokerDisplay)
        return {
            text = {
                { ref_table = "card.joker_display_values", ref_value = "plus", colour = G.C.CHIPS },
                { ref_table = "card.joker_display_values", ref_value = "chips", colour = G.C.CHIPS, retrigger_type = "mult" },
                { ref_table = "card.joker_display_values", ref_value = "space" },
                {
                    border_nodes = {
                        { text = "X" },
                        { ref_table = "card.ability.extra", ref_value = "xmult", retrigger_type = "exp" }
                    }
                }
            },
            reminder_text = {
                { ref_table = "card.joker_display_values", ref_value = "open_bracket" },
                { ref_table = "card.joker_display_values", ref_value = "tax", colour = G.C.ORANGE },
                { ref_table = "card.joker_display_values", ref_value = "percent", colour = G.C.ORANGE },
                { ref_table = "card.joker_display_values", ref_value = "close_bracket" },
                { ref_table = "card.joker_display_values", ref_value = "buffed" },
            },
            calc_function = function(card)
                -- My lord, text abomination
                card.joker_display_values.plus = card.ability.buffed and "+" or ""
                card.joker_display_values.chips = card.ability.buffed and card.ability.extra.chips or ""
                card.joker_display_values.space = card.ability.buffed and " " or ""
                card.joker_display_values.open_bracket = card.ability.buffed and " " or "("
                card.joker_display_values.tax = card.ability.buffed and "" or card.ability.extra.tax*100
                card.joker_display_values.percent = card.ability.buffed and "" or "%"
                card.joker_display_values.close_bracket = card.ability.buffed and "" or ")"
                card.joker_display_values.buffed = card.ability.buffed and localize("k_buffed") or ""
            end,
        }
    end,
}

SMODS.Joker{ -- Magic Lamp (1005)
    key = "magic_lamp",
    name = "Magic Lamp",
    artist_credits = {"huycorn"},
    atlas = "misc_jokers",
    saga_group = "aladdin_and_the_magic_lamp",
    no_collection = not Sagatro.mod_compat.talisman,
    pools = { [SAGA_GROUP_POOL.misc] = true },
    pos = { x = 3, y = 0 },
    config = {magic_lamp_rounds = 0, extra = {xmult = 3, rounds_goal = 3}},
    attributes = {"xmult", "joker", "generation"},
    rarity = "sgt_obscure",
    cost = 12,
    blueprint_compat = true,
    demicoloncompat = true,
    eternal_compat = false,
    perishable_compat = true,
    calculate = function(self, card, context)
        if context.joker_main or context.forcetrigger then
            return {
                message = localize{type='variable', key='a_xmult', vars={card.ability.extra.xmult}},
                Xmult_mod = card.ability.extra.xmult
            }
        end
        if (context.end_of_round and not context.game_over and context.main_eval and not context.blueprint and not context.retrigger_joker) or context.forcetrigger then
            card.ability.magic_lamp_rounds = card.ability.magic_lamp_rounds + 1
            if (card.ability.magic_lamp_rounds >= card.ability.extra.rounds_goal) or context.forcetrigger then
                local has_aladdin = false
                for _, v in ipairs(G.jokers.cards) do
                    if (v.config.center_key == "j_sgt_aladdin") or context.forcetrigger then
                        has_aladdin = true
                        G.E_MANAGER:add_event(Event({
                            trigger = "immediate",
                            func = function()
                                local genie = SMODS.add_card({
                                    set = "Joker",
                                    skip_materialize = true,
                                    key = "j_sgt_lamp_genie",
                                    edition = card.edition and card.edition.key or nil,
                                    stickers = card.ability.sgt_mirrored and {"sgt_mirrored"} or nil,
                                    force_stickers = card.ability.sgt_mirrored and true or nil,
                                })
                                if card.ability.pumpkin_edition then
                                    genie.ability.pumpkin_edition = true
                                end
                                return true
                            end
                        }))
                        Sagatro.self_destruct(card)
                        break
                    end
                end
                if not has_aladdin then
                    return {
                        message = localize("k_huh_qm"),
                        colour = G.C.FILTER
                    }
                else
                    return {
                        message = localize("k_poof_ex"),
                        colour = G.C.FILTER
                    }
                end
            else
                return {
                    message = (card.ability.magic_lamp_rounds..'/'..card.ability.extra.rounds_goal),
                    colour = G.C.FILTER
                }
            end
        end
    end,
    in_pool = function(self, args)
        return false
    end,
    loc_vars = function(self, info_queue, card)
        if not card.fake_card then
            info_queue[#info_queue+1] = G.P_CENTERS["j_sgt_aladdin"]
            info_queue[#info_queue+1] = G.P_CENTERS["j_sgt_lamp_genie"]
        end
        return {vars = {card.ability.extra.xmult, card.ability.magic_lamp_rounds, card.ability.extra.rounds_goal,
        localize{type = 'name_text', set = "Joker", key = "j_sgt_aladdin", nodes = {}},
        localize{type = 'name_text', set = "Joker", key = "j_sgt_lamp_genie", nodes = {}}}}
    end,
    set_badges = function(self, card, badges)
        badges[#badges+1] = create_badge(localize('ph_misc_story'), G.C.SGT_SAGADITION, G.C.WHITE, 1 )
    end,
    joker_display_def = function(JokerDisplay)
        return {
            text = {
                {
                    border_nodes = {
                        { text = "X" },
                        { ref_table = "card.ability.extra", ref_value = "xmult", retrigger_type = "exp" }
                    }
                }
            },
            reminder_text = {
                { text = "(" },
                { ref_table = "card.joker_display_values", ref_value = "active" },
                { text = ")" },
            },
            calc_function = function(card)
                card.joker_display_values.active = card.ability.magic_lamp_rounds >= card.ability.extra.rounds_goal and
                localize{type = 'name_text', set = "Joker", key = "j_sgt_aladdin", nodes = {}}
                or (card.ability.magic_lamp_rounds .. "/" .. card.ability.extra.rounds_goal)
            end,
            style_function = function(card, text, reminder_text, extra)
                if reminder_text and reminder_text.children[2] then
                    reminder_text.children[2].config.colour = card.ability.magic_lamp_rounds >= card.ability.extra.rounds_goal
                    and G.C.ORANGE or G.C.UI.TEXT_INACTIVE
                end
                return false
            end,
        }
    end
}

SMODS.Joker{ -- Lamp Genie (1006)
    key = "lamp_genie",
    name = "Lamp Genie",
    artist_credits = {"huycorn"},
    atlas = "esoteric",
    saga_group = "aladdin_and_the_magic_lamp",
    no_collection = not Sagatro.mod_compat.talisman,
    pools = { [SAGA_GROUP_POOL.misc] = true },
    pos = { x = 0, y = 0 },
    soul_pos = { x = 2, y = 0, sgt_extra = { x = 1, y = 0 } },
    config = { extra = {retriggers = 2, e_mult = 3}, collected_wish = 0,
        wishlist = {
            c_sgt_prosperity = false,
            c_sgt_fertility = false,
            c_sgt_love = false,
            c_sgt_peace = false,
            c_sgt_ease = false,
            c_sgt_aestheticism = false,
            c_sgt_freedom = false,
        }
    },
    attributes = {"economy", "joker_slot", "consumable_slot", "hand_size", "retrigger", "boss_blind", "editions", "emult"},
    rarity = "sgt_esoteric",
    cost = 50,
    blueprint_compat = true,
    demicoloncompat = true,
    eternal_compat = true,
    perishable_compat = true,
    set_ability = function(self, card, initial, delay_sprites)
        card.ability.from_wish_card = G.GAME.wish_card_spawns_genie
        if card.ability.from_wish_card then
            card.ability.init = nil
        else
            card.ability.init = not next(SMODS.find_card("j_sgt_lamp_genie", true))
        end
    end,
    calculate = function(self, card, context)
        if context.retrigger_joker_check and not context.retrigger_joker
        and card.ability.wishlist.c_sgt_love and not context.forcetrigger then
            return {
                message = localize("k_again_ex"),
                repetitions = card.ability.extra.retriggers,
                card = card,
            }
        end
        if context.setting_blind and not card.getting_sliced and context.blind.boss and not context.forcetrigger
        and not context.blueprint and not context.retrigger_joker and card.ability.wishlist.c_sgt_peace then
            G.E_MANAGER:add_event(Event({func = function()
                G.E_MANAGER:add_event(Event({func = function()
                    -- Nope, I'm not checking for G.GAME.blind.disabled
                    -- because Chicot never did in the first place
                    -- Enjoy your Lamp Genie + Chicot combo folks
                    G.GAME.blind:disable()
                    play_sound('timpani')
                    delay(0.4)
                    return true end }))
                card_eval_status_text(card, 'extra', nil, nil, nil, {message = localize('ph_boss_disabled')})
            return true end }))
        end
        if context.forcetrigger and G.GAME.blind and G.GAME.blind:get_type() == "Boss" then
            G.GAME.blind:disable()
        end
        if (context.joker_main or context.forcetrigger) and card.ability.wishlist.c_sgt_freedom then
            return {
                sgt_e_mult = card.ability.extra.e_mult,
            }
        end
        -- Aestheticism affects future playing cards as well
        if context.playing_card_added and not card.getting_sliced
        and not context.blueprint and not context.retrigger_joker
        and card.ability.wishlist.c_sgt_aestheticism then
            for _, v in ipairs(context.cards) do
                if not v.edition then
                    v:set_edition(poll_edition("future_aesthetic_edition", nil, nil, true), nil, true)
                end
            end
        end
        if context.skipping_booster and not context.blueprint and not context.retrigger_joker then
            if context.booster.key == "p_sgt_wish_primary" and card.ability.collected_wish == 2 then
                card.ability.skipped_first_pack = true
                if #SMODS.find_card("j_sgt_lamp_genie", true) > 1 then
                    local lamp_genies = SMODS.find_card("j_sgt_lamp_genie", true)
                    for i = 2, #lamp_genies do
                        lamp_genies[i].ability.skipped_first_pack = nil
                    end
                end
            end
        end
    end,
    load = function(self, card, card_table, other_card)
        card.loaded = true
    end,
    update = function(self, card, dt)
        if card.loaded then
            card.loaded = nil
            if not (card.ability.from_wish_card or card.ability.inactive) then
                if card.ability.collected_wish == 0 then
                    card.ability.init = true
                    if #SMODS.find_card("j_sgt_lamp_genie", true) > 1 then
                        local lamp_genies = SMODS.find_card("j_sgt_lamp_genie", true)
                        for i = 2, #lamp_genies do
                            lamp_genies[i].ability.init = nil
                        end
                    end
                elseif card.ability.collected_wish == 2 then
                    card.ability.skipped_first_pack = true
                    if #SMODS.find_card("j_sgt_lamp_genie", true) > 1 then
                        local lamp_genies = SMODS.find_card("j_sgt_lamp_genie", true)
                        for i = 2, #lamp_genies do
                            lamp_genies[i].ability.skipped_first_pack = nil
                        end
                    end
                end
            end
        end
        if not (card.ability.from_wish_card or card.ability.inactive or G.SETTINGS.paused) then
            if G.STATE == G.STATES.BLIND_SELECT and card.ability.init then
                local paused_for_tags = false
                for i = 1, #G.GAME.tags do
                    if G.GAME.tags[i].config.type == "new_blind_choice" then
                        paused_for_tags = true
                        break
                    end
                end
                if not paused_for_tags then
                    card.ability.init = nil
                    G.E_MANAGER:add_event(Event({trigger = 'after', delay = 0.4, func = function()
                        G.CONTROLLER.locks.genie_init = true
                        G.E_MANAGER:add_event(Event({func = function()
                            local key = "p_sgt_wish_primary"
                            local _card = Card(G.play.T.x + G.play.T.w/2 - G.CARD_W*1.27/2,
                            G.play.T.y + G.play.T.h/2-G.CARD_H*1.27/2, G.CARD_W*1.27, G.CARD_H*1.27, G.P_CARDS.empty, G.P_CENTERS[key], {bypass_discovery_center = true, bypass_discovery_ui = true})
                            _card.cost = 0
                            _card.from_tag = true
                            G.FUNCS.use_card({config = {ref_table = _card}})
                            _card:start_materialize()
                            G.CONTROLLER.locks.genie_init = nil
                        return true end }))
                    return true end }))
                end
            end
            if G.STATE == G.STATES.SHOP and card.ability.skipped_first_pack then
                local paused_for_tags = false
                for i = 1, #G.GAME.tags do
                    if G.GAME.tags[i].config.type == "new_blind_choice" then
                        paused_for_tags = true
                        break
                    end
                end
                if not paused_for_tags then
                    card.ability.skipped_first_pack = nil
                    G.E_MANAGER:add_event(Event({trigger = 'after', delay = 0.8, func = function()
                        G.CONTROLLER.locks.genie_second_pack = true
                        G.E_MANAGER:add_event(Event({func = function()
                            local key = "p_sgt_wish_secondary"
                            local _card = Card(G.play.T.x + G.play.T.w/2 - G.CARD_W*1.27/2,
                            G.play.T.y + G.play.T.h/2-G.CARD_H*1.27/2, G.CARD_W*1.27, G.CARD_H*1.27, G.P_CARDS.empty, G.P_CENTERS[key], {bypass_discovery_center = true, bypass_discovery_ui = true})
                            _card.cost = 0
                            _card.from_tag = true
                            booster_obj = _card.config.center
                            G.FUNCS.use_card({config = {ref_table = _card}})
                            _card:start_materialize()
                            G.CONTROLLER.locks.genie_second_pack = nil
                        return true end }))
                    return true end }))
                end
            end
        end
    end,
    loc_vars = function(self, info_queue, card)
        for k, v in pairs(card.ability.wishlist) do
            if v then info_queue[#info_queue+1] = G.P_CENTERS[k] end
        end
        local ret = {}
        if card.ability.init then
            ret.key = "j_sgt_lamp_genie_pending"
            info_queue[#info_queue+1] = G.P_CENTERS.p_sgt_wish_primary
        end
        return ret
    end,
    set_badges = function(self, card, badges)
        badges[#badges+1] = create_badge(localize('ph_misc_story'), G.C.SGT_SAGADITION, G.C.WHITE, 1 )
    end,
    joker_display_def = function(JokerDisplay)
        return {
            text = {
                { ref_table = "card.joker_display_values", ref_value = "pre_space" },
                { ref_table = "card.joker_display_values", ref_value = "times" },
                { ref_table = "card.joker_display_values", ref_value = "retriggers" },
                { ref_table = "card.joker_display_values", ref_value = "space" },
                {
                    border_nodes = {
                        { ref_table = "card.joker_display_values", ref_value = "hat" },
                        { ref_table = "card.joker_display_values", ref_value = "emult", retrigger_type = "exp" }
                    },
                }
            },
            calc_function = function(card)
                card.joker_display_values.pre_space = card.ability.wishlist.c_sgt_love and not card.ability.wishlist.c_sgt_freedom
                and " " or ""
                card.joker_display_values.times = card.ability.wishlist.c_sgt_love
                and "x" or ""
                card.joker_display_values.retriggers = card.ability.wishlist.c_sgt_love
                and card.ability.extra.retriggers or ""
                card.joker_display_values.space = card.ability.wishlist.c_sgt_love and card.ability.wishlist.c_sgt_freedom
                and " " or ""
                card.joker_display_values.hat = card.ability.wishlist.c_sgt_freedom
                and "^" or ""
                card.joker_display_values.emult = card.ability.wishlist.c_sgt_freedom
                and card.ability.extra.e_mult or ""
            end,
            retrigger_joker_function = function(card, retrigger_joker)
                if not retrigger_joker:can_calculate() then
                    return 0
                end
                return retrigger_joker.ability.wishlist.c_sgt_love
                and retrigger_joker.ability.extra.retriggers or 0
            end,
            style_function = function(card, text, reminder_text, extra)
                if text and text.children[5] then
                    text.children[5].config.colour = card.ability.wishlist.c_sgt_freedom
                    and G.C.DARK_EDITION or G.C.CLEAR
                end
                return false
            end,
        }
    end
}

SMODS.Joker{ -- Ragnarök (2000)
    key = "ragnarok",
    name = "Ragnarök",
    artist_credits = {"huycorn"},
    atlas = "esoteric",
    saga_group = "norse_mythology",
    no_collection = not Sagatro.mod_compat.talisman,
    pools = { [SAGA_GROUP_POOL.misc] = true },
    pos = { x = 0, y = 3 },
    soul_pos = { x = 2, y = 3, sgt_extra = { x = 1, y = 3 } },
    config = {extra = {e_mult = 1, e_mult_mod_boss = 0.25, e_mult_mod_showdown = 0.5}},
    attributes = {"emult", "scaling", "boss_blind"},
    rarity = "sgt_esoteric",
    cost = 50,
    blueprint_compat = true,
    demicoloncompat = true,
    eternal_compat = true,
    perishable_compat = false,
    calculate = function(self, card, context)
        if context.end_of_round and not context.game_over and context.main_eval and not context.blueprint and G.GAME.blind.config.blind and G.GAME.blind.config.blind.boss then
            if G.GAME.blind.config.blind.boss.showdown then
                SMODS.scale_card(card, {
                    ref_table = card.ability.extra,
                    ref_value = "e_mult",
                    scalar_value = "e_mult_mod_showdown",
                    scaling_message = {
                        message = localize('k_upgrade_ex'),
                        colour = G.C.FILTER,
                        card = card,
                    }
                })
                return nil, true
            else
                SMODS.scale_card(card, {
                    ref_table = card.ability.extra,
                    ref_value = "e_mult",
                    scalar_value = "e_mult_mod_boss",
                    scaling_message = {
                        message = localize('k_upgrade_ex'),
                        colour = G.C.FILTER,
                        card = card,
                    }
                })
                return nil, true
            end
        end
        if context.joker_main and to_big(card.ability.extra.e_mult) > to_big(1) then
            return {
                sgt_e_mult = card.ability.extra.e_mult
            }
        end
        if context.forcetrigger then
            SMODS.scale_card(card, {
                ref_table = card.ability.extra,
                ref_value = "e_mult",
                scalar_value = "e_mult_mod_showdown",
                no_message = true
            })
            return {
                sgt_e_mult = card.ability.extra.e_mult
            }
        end
    end,
    loc_vars = function(self, info_queue, card)
        return {vars = {card.ability.extra.e_mult, card.ability.extra.e_mult_mod_boss, card.ability.extra.e_mult_mod_showdown}}
    end,
    set_badges = function(self, card, badges)
        badges[#badges+1] = create_badge(localize('ph_norse'), G.C.SGT_SAGADITION, G.C.WHITE, 1 )
    end,
    joker_display_def = function(JokerDisplay)
        return {
            text = {
                {
                    border_nodes = {
                        { text = "^" },
                        { ref_table = "card.ability.extra", ref_value = "e_mult", retrigger_type = "exp" }
                    },
                    border_colour = G.C.DARK_EDITION
                }
            },
        }
    end
}

SMODS.Joker{ -- Yggdrasil (2001)
    key = "yggdrasil",
    name = "Yggdrasil",
    artist_credits = {"huycorn"},
    atlas = "esoteric",
    saga_group = "norse_mythology",
    no_collection = not Sagatro.mod_compat.talisman,
    pools = { [SAGA_GROUP_POOL.norse] = true, [SAGA_GROUP_POOL.misc] = true },
    pos = { x = 3, y = 0 },
    soul_pos = { x = 5, y = 0, sgt_extra = { x = 4, y = 0 } },
    config = {},
    attributes = {"modify_weight"},
    rarity = "sgt_esoteric",
    cost = 50,
    blueprint_compat = false,
    demicoloncompat = false,
    eternal_compat = true,
    perishable_compat = true,
    set_badges = function(self, card, badges)
        badges[#badges+1] = create_badge(localize('ph_norse'), G.C.SGT_SAGADITION, G.C.WHITE, 1 )
    end,
}

SMODS.Joker{ -- Thórr (2002)
    key = "thor",
    name = "Thórr",
    artist_credits = {"huycorn"},
    atlas = "esoteric",
    saga_group = "norse_mythology",
    no_collection = not Sagatro.mod_compat.talisman,
    pools = { [SAGA_GROUP_POOL.norse] = true, [SAGA_GROUP_POOL.ngods] = true, [SAGA_GROUP_POOL.misc] = true },
    pos = { x = 3, y = 1 },
    soul_pos = { x = 5, y = 1, sgt_extra = { x = 4, y = 1 } },
    config = {extra = {e_mult = 1.5}},
    attributes = {"emult", "retrigger", "enhancements"},
    rarity = "sgt_esoteric",
    cost = 50,
    blueprint_compat = true,
    demicoloncompat = true,
    eternal_compat = true,
    perishable_compat = true,
    calculate = function(self, card, context)
        if context.repetition then
            if context.cardarea == G.play then
                for i, v in ipairs(G.play.cards) do
                    if context.other_card == v then
                        local count = 0
                        if Sagatro.metallic_enhancement(G.play.cards[i-1]) then
                            count = count + 1
                        end
                        if Sagatro.metallic_enhancement(G.play.cards[i+1]) then
                            count = count + 1
                        end
                        if count > 0 then
                            return {
                                message = localize("k_again_ex"),
                                repetitions = count,
                                card = card,
                            }
                        end
                    end
                end
            end
            if context.cardarea == G.hand and (next(context.card_effects[1]) or #context.card_effects > 1) then
                for i, v in ipairs(G.hand.cards) do
                    if context.other_card == v then
                        local count = 0
                        if Sagatro.metallic_enhancement(G.hand.cards[i-1]) then
                            count = count + 1
                        end
                        if Sagatro.metallic_enhancement(G.hand.cards[i+1]) then
                            count = count + 1
                        end
                        if count > 0 then
                            return {
                                message = localize("k_again_ex"),
                                repetitions = count,
                                card = card,
                            }
                        end
                    end
                end
            end
        end
        if context.end_of_round and context.repetition
        and context.cardarea == G.hand and (next(context.card_effects[1]) or #context.card_effects > 1) then
            for i, v in ipairs(G.hand.cards) do
                if context.other_card == v then
                    local count = 0
                    if Sagatro.metallic_enhancement(G.hand.cards[i-1]) then
                        count = count + 1
                    end
                    if Sagatro.metallic_enhancement(G.hand.cards[i+1]) then
                        count = count + 1
                    end
                    if count > 0 then
                        return {
                            message = localize("k_again_ex"),
                            repetitions = count,
                            card = card,
                        }
                    end
                end
            end
        end
        if context.individual and context.cardarea == G.hand and not context.end_of_round and not context.forcetrigger then
            if Sagatro.metallic_enhancement(context.other_card) then
                if context.other_card.debuff then
                    return {
                        message = localize('k_debuffed'),
                        colour = G.C.RED,
                        card = card,
                    }
                else
                    return {
                        sgt_e_mult = card.ability.extra.e_mult,
                        card = card,
                    }
                end
            end
        end
        if context.forcetrigger then
            return {
                sgt_e_mult = card.ability.extra.e_mult,
            }
        end
    end,
    loc_vars = function(self, info_queue, card)
        Sagatro.enh_group_info_queue(info_queue, Sagatro.metallic_enhancement_list)
        return {vars = {card.ability.extra.e_mult}}
    end,
    set_badges = function(self, card, badges)
        badges[#badges+1] = create_badge(localize('ph_norse'), G.C.SGT_SAGADITION, G.C.WHITE, 1 )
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
                local emult = card.ability.extra.e_mult
                local playing_hand = next(G.play.cards)
                for _, playing_card in ipairs(G.hand.cards) do
                    if playing_hand or not playing_card.highlighted then
                        if playing_card.facing and not (playing_card.facing == 'back') and not playing_card.debuff and Sagatro.metallic_enhancement(playing_card) then
                            count = count + JokerDisplay.calculate_card_triggers(playing_card, nil, true)
                        end
                    end
                end
                card.joker_display_values.e_mult = emult^count
            end,
            retrigger_function = function(playing_card, scoring_hand, held_in_hand, joker_card)
                if not joker_card:can_calculate() then
                    return 0
                end
                if held_in_hand then
                    local count = 0
                    for i, v in ipairs(G.hand.cards) do
                        if playing_card == v then
                            if Sagatro.metallic_enhancement(G.hand.cards[i-1]) then
                                count = count + 1
                            end
                            if Sagatro.metallic_enhancement(G.hand.cards[i+1]) then
                                count = count + 1
                            end
                        end
                    end
                    return count*JokerDisplay.calculate_joker_triggers(joker_card)
                else
                    local count = 0
                    if scoring_hand then
                        for i, v in ipairs(G.play.cards) do
                            if playing_card == v then
                                if Sagatro.metallic_enhancement(G.play.cards[i-1]) and table.contains(scoring_hand, v) then
                                    count = count + 1
                                end
                                if Sagatro.metallic_enhancement(G.play.cards[i+1]) and table.contains(scoring_hand, v) then
                                    count = count + 1
                                end
                            end
                        end
                    end
                    return count*JokerDisplay.calculate_joker_triggers(joker_card)
                end
            end,
        }
    end,
}

SMODS.Joker{ -- Ódinn (2003)
    key = "odin",
    name = "Ódinn",
    artist_credits = {"huycorn"},
    atlas = "esoteric",
    saga_group = "norse_mythology",
    no_collection = not Sagatro.mod_compat.talisman,
    pools = { [SAGA_GROUP_POOL.norse] = true, [SAGA_GROUP_POOL.ngods] = true, [SAGA_GROUP_POOL.misc] = true },
    pos = { x = 3, y = 2 },
    soul_pos = { x = 5, y = 2, sgt_extra = { x = 4, y = 2 } },
    config = {},
    attributes = {"modify_card", "enhancements"},
    rarity = "sgt_esoteric",
    cost = 50,
    blueprint_compat = false,
    demicoloncompat = true,
    eternal_compat = true,
    perishable_compat = true,
    calculate = function(self, card, context)
        if context.modify_scoring_hand and not context.blueprint and not context.retrigger_joker and not context.forcetrigger then
            return {
                add_to_hand = true,
                no_retrigger = true
            }
        end
        if context.before and not context.blueprint and not context.retrigger_joker then
            for _, v in ipairs(context.full_hand) do
                v:set_ability(G.P_CENTERS.m_sgt_omniscient, nil, true)
                -- Properly sets debuff state first
                SMODS.debuff_card(v, "prevent_debuff", "sgt_protected")
                SMODS.recalc_debuff(v)
                G.E_MANAGER:add_event(Event({
                    func = function()
                        -- Then do the sticker adding animation later :/
                        v:add_sticker("sgt_protected", true)
                        v:juice_up()
                        return true
                    end
                }))
            end
            return {
                message = localize('k_omniscient_ex'),
                colour = G.C.FILTER,
                card = card,
            }
        end
        if context.forcetrigger then
            if context.scoring_hand then
                for _, v in ipairs(context.full_hand) do
                    v:set_ability(G.P_CENTERS.m_sgt_omniscient, nil, true)
                    G.E_MANAGER:add_event(Event({
                        trigger = "after",
                        delay = 0.4,
                        func = function()
                            v:juice_up()
                            return true
                        end,
                    }))
                end
            elseif G and G.hand and #G.hand.highlighted > 0 then
                for _, v in ipairs(G.hand.highlighted) do
                    v:set_ability(G.P_CENTERS.m_sgt_omniscient, nil, true)
                    G.E_MANAGER:add_event(Event({
                        trigger = "after",
                        delay = 0.4,
                        func = function()
                            v:juice_up()
                            return true
                        end,
                    }))
                end
            end
        end
    end,
    loc_vars = function(self, info_queue, card)
        info_queue[#info_queue+1] = G.P_CENTERS.m_sgt_omniscient
    end,
    set_badges = function(self, card, badges)
        badges[#badges+1] = create_badge(localize('ph_norse'), G.C.SGT_SAGADITION, G.C.WHITE, 1 )
    end,
}

SMODS.Joker{ -- Hermódr (2004)
    key = "hermod",
    name = "Hermódr",
    artist_credits = {"huycorn"},
    atlas = "esoteric",
    saga_group = "norse_mythology",
    no_collection = not Sagatro.mod_compat.talisman,
    pools = { [SAGA_GROUP_POOL.norse] = true, [SAGA_GROUP_POOL.ngods] = true, [SAGA_GROUP_POOL.misc] = true },
    pos = { x = 3, y = 3 },
    soul_pos = { x = 5, y = 3, sgt_extra = { x = 4, y = 3 } },
    config = {extra = {amount = 3, amount_mod = 2}, immutable = {max_amount = 25}},
    attributes = {"skip", "tag", "scaling"},
    rarity = "sgt_esoteric",
    cost = 50,
    blueprint_compat = true,
    demicoloncompat = true,
    eternal_compat = true,
    perishable_compat = true,
    update = function(self, card, dt)
        if card.ability.extra.amount > card.ability.immutable.max_amount then
            card.ability.extra.amount = card.ability.immutable.max_amount
        end
    end,
    calculate = function(self, card, context)
        if context.skip_blind or context.forcetrigger then
            local available_tags = get_current_pool('Tag')
            local selected_tags = {}
            for i = 1, card.ability.extra.amount do
                local tag = pseudorandom_element(available_tags, pseudoseed('hermod'))
                local it = 1
                while tag == 'UNAVAILABLE' do
                    tag = pseudorandom_element(available_tags, pseudoseed('hermod_reroll'..it))
                    it = it + 1
                end
                selected_tags[i] = tag
            end
            G.E_MANAGER:add_event(Event({
                func = (function()
                    for _, tag in pairs(selected_tags) do
                        local new_tag = Tag(tag, false, 'Small')
                        if tag == 'tag_orbital' then
                            local _poker_hands = {}
                            for k, v in pairs(G.GAME.hands) do
                                if SMODS.is_poker_hand_visible(k) then _poker_hands[#_poker_hands+1] = k end
                            end
                            if new_tag.ability.orbital_hand == '['..localize('k_poker_hand')..']' then
                                new_tag.ability.orbital_hand = pseudorandom_element(_poker_hands, pseudoseed('orbital'))
                            end
                        end
                        add_tag(new_tag)
                        -- add_tag{key = tag} TODO: use this in next release of SMODS
                    end
                    play_sound('generic1', 0.9 + math.random()*0.1, 0.8)
                    play_sound('holo1', 1.2 + math.random()*0.1, 0.4)
                    save_run()
                    return true
                end)
            }))
            if not context.blueprint and not context.retrigger_joker then
                SMODS.scale_card(card, {
                    ref_table = card.ability.extra,
                    ref_value = "amount",
                    scalar_value = "amount_mod",
                    no_message = true
                })
            end
            return nil, true
        end
    end,
    loc_vars = function(self, info_queue, card)
        return {vars = {card.ability.extra.amount, card.ability.extra.amount_mod}}
    end,
    set_badges = function(self, card, badges)
        badges[#badges+1] = create_badge(localize('ph_norse'), G.C.SGT_SAGADITION, G.C.WHITE, 1 )
    end,
    joker_display_def = function(JokerDisplay)
        return {
            text = {
                { text = "+" },
                { ref_table = "card.ability.extra", ref_value = "amount", retrigger_type = "mult" }
            },
            text_config = { colour = G.C.FILTER },
        }
    end
}

SMODS.Joker{ -- Three-body Dynamics (3000)
    key = "three_body",
    name = "Three-body Dynamics",
    artist_credits = {"huycorn"},
    atlas = "esoteric",
    saga_group = "celestaverse",
    no_collection = not Sagatro.mod_compat.talisman,
    pools = { [SAGA_GROUP_POOL.celestaverse] = true, [SAGA_GROUP_POOL.misc] = true },
    pos = { x = 6, y = 0 },
    soul_pos = { x = 8, y = 0, sgt_extra = { x = 7, y = 0 } },
    config = {extra = {amount = 1}},
    attributes = {"hand_type"},
    rarity = "sgt_esoteric",
    cost = 50,
    blueprint_compat = true,
    demicoloncompat = true,
    eternal_compat = true,
    perishable_compat = false,
    calculate = function(self, card, context)
        if context.before or context.forcetrigger then
            SMODS.calculate_effect({message = localize("k_upgrade_ex"), no_retrigger = true}, card)
            if (G.SETTINGS.FASTFORWARD or 0) == 0 then
                update_hand_text({sound = 'button', volume = 0.7, pitch = 0.8, delay = 0.3}, {handname=localize('k_all_hands'),chips = '...', mult = '...', level=''})
                G.E_MANAGER:add_event(Event({trigger = 'after', delay = 0.2, func = function()
                    play_sound('tarot1')
                    card:juice_up(0.8, 0.5)
                    G.TAROT_INTERRUPT_PULSE = true
                    return true end }))
                update_hand_text({delay = 0}, {mult = '+', StatusText = true})
                G.E_MANAGER:add_event(Event({trigger = 'after', delay = 0.9, func = function()
                    play_sound('tarot1')
                    card:juice_up(0.8, 0.5)
                    return true end }))
                update_hand_text({delay = 0}, {chips = '+', StatusText = true})
                G.E_MANAGER:add_event(Event({trigger = 'after', delay = 0.9, func = function()
                    play_sound('tarot1')
                    card:juice_up(0.8, 0.5)
                    G.TAROT_INTERRUPT_PULSE = nil
                    return true end }))
                update_hand_text({sound = 'button', volume = 0.7, pitch = 0.9, delay = 0}, {level='+'..card.ability.extra.amount})
                delay(1.3)
                for _, v in ipairs(G.handlist) do
                    if SMODS.is_poker_hand_visible(v) then
                        level_up_hand(card, v, true, card.ability.extra.amount)
                    end
                end
                update_hand_text({sound = 'button', volume = 0.7, pitch = 0.8, delay = 0.3}, {handname=localize(context.scoring_name, 'poker_hands'),chips = G.GAME.hands[context.scoring_name].chips, mult = G.GAME.hands[context.scoring_name].mult, level=G.GAME.hands[context.scoring_name].level})
            else
                update_hand_text({sound = 'button', volume = 0.7, pitch = 0.8, delay = 0.3}, {handname=localize('k_all_hands'),chips = '...', mult = '...', level=''})
                G.E_MANAGER:add_event(Event({trigger = 'after', delay = 0.2, func = function()
                    play_sound('tarot1')
                    card:juice_up(0.8, 0.5)
                return true end }))
                update_hand_text({sound = 'button', volume = 0.7, pitch = 0.9, delay = 0.3}, {chips = '+', mult = '+', level='+'..card.ability.extra.amount, StatusText = true})
                delay(1.3)
                for _, v in ipairs(G.handlist) do
                    if SMODS.is_poker_hand_visible(v) then
                        level_up_hand(card, v, true, card.ability.extra.amount)
                    end
                end
                update_hand_text({sound = 'button', volume = 0.7, pitch = 0.8, delay = 0.3}, {handname=localize(context.scoring_name, 'poker_hands'),chips = G.GAME.hands[context.scoring_name].chips, mult = G.GAME.hands[context.scoring_name].mult, level=G.GAME.hands[context.scoring_name].level})
            end
        end
        if (context.setting_blind and not card.getting_sliced
        and not context.blueprint and not context.retrigger_joker) or context.forcetrigger then
            local removed_levels = to_big(0)
            local three_most_played_hands_table = {}
            local three_most_played_hands_list = {}
            for _ = 1, 3 do
                local _hand, _tally = nil, -1
                for _, v in ipairs(G.handlist) do
                    if SMODS.is_poker_hand_visible(v) and G.GAME.hands[v].played > _tally
                    and not table.contains(three_most_played_hands_list, v) then
                        _hand = v
                        _tally = G.GAME.hands[v].played
                    end
                end
                if _hand then
                    three_most_played_hands_table[_hand] = 0
                    table.insert(three_most_played_hands_list, _hand)
                end
            end
            for _, v in pairs(G.handlist) do
                if to_big(G.GAME.hands[v].level) > to_big(1) then
                    local this_removed_levels = G.GAME.hands[v].level - 1
                    removed_levels = removed_levels + this_removed_levels
                    level_up_hand(card, v, true, -to_number(this_removed_levels))
                end
            end
            local safe_removed_levels = math.min(to_number(removed_levels), 1e25)
            for i = 1, safe_removed_levels do
                local chosen_hand = pseudorandom_element(three_most_played_hands_list, pseudoseed("three_body_distribute"..i))
                three_most_played_hands_table[chosen_hand] = three_most_played_hands_table[chosen_hand] + 1
            end
            for hand_type, amount in pairs(three_most_played_hands_table) do
                if amount > 0 then
                    SMODS.calculate_effect({message = localize("k_upgrade_ex"), no_retrigger = true}, card)
                    SMODS.smart_level_up_hand(card, hand_type, nil, amount)
                end
            end
        end
    end,
    loc_vars = function(self, info_queue, card)
        return {vars = {card.ability.extra.amount}}
    end,
    set_badges = function(self, card, badges)
        badges[#badges+1] = create_badge(localize('ph_celestaverse'), G.C.SGT_SAGADITION, G.C.WHITE, 1 )
    end,
}

SMODS.Joker{ -- Shub-Niggurath (4000)
    key = "shub",
    name = "Shub-Niggurath",
    artist_credits = {"huycorn"},
    atlas = "esoteric",
    saga_group = "lovecraft",
    no_collection = not Sagatro.mod_compat.talisman,
    pools = { [SAGA_GROUP_POOL.lcraft] = true, [SAGA_GROUP_POOL.misc] = true },
    pos = { x = 0, y = 2 },
    soul_pos = { x = 2, y = 2, sgt_extra = { x = 1, y = 2 } },
    config = {extra = {e_mult = 1, e_mult_mod = 0.02}},
    attributes = {"emult", "full_deck", "generation", "playing_card"},
    rarity = "sgt_esoteric",
    cost = 50,
    blueprint_compat = true,
    demicoloncompat = true,
    eternal_compat = true,
    perishable_compat = false,
    calculate = function(self, card, context)
        if (context.before and not context.blueprint and not context.retrigger_joker) or context.forcetrigger then
            G.E_MANAGER:add_event(Event({
                func = function()
                    local new_cards = {}
                    for i=1, #context.full_hand do
                        G.playing_card = (G.playing_card and G.playing_card + 1) or 1
                        local new_card = copy_card(context.full_hand[i], nil, nil, G.playing_card)
                        local _rank = pseudorandom_element(SMODS.Ranks, pseudoseed('shub_debaunched'))
                        assert(SMODS.change_base(new_card, nil, _rank.key))
                        table.insert(new_cards, new_card)
                    end
                    for i, new_card in ipairs(new_cards) do
                        new_card:add_to_deck()
                        G.deck.config.card_limit = G.deck.config.card_limit + 1
                        table.insert(G.playing_cards, new_card)
                        G.deck:emplace(new_card)
                        context.full_hand[i]:juice_up()
                        new_card:juice_up()
                    end
                    playing_card_joker_effects(new_cards)
                    G.deck:shuffle('shub_shuffle')
                    return true
                end
            }))
        end
        if context.individual and context.cardarea == G.play and not context.blueprint
        and #G.playing_cards + #context.full_hand > G.GAME.starting_deck_size then
            if not context.other_card.debuff then
                return {
                    -- This is actually delayed - it takes the value before new cards are added by Shub-Niggurath
                    -- I'm adding #context.full_hand to compensate for it
                    sgt_e_mult = card.ability.extra.e_mult
                    + (card.ability.extra.e_mult_mod*(#G.playing_cards + #context.full_hand - G.GAME.starting_deck_size)),
                }
            end
        end
        if context.forcetrigger then
            return { -- not tested
                sgt_e_mult = card.ability.extra.e_mult
                + (card.ability.extra.e_mult_mod*(#G.playing_cards + 2*#context.full_hand - G.GAME.starting_deck_size)),
            }
        end
    end,
    loc_vars = function(self, info_queue, card)
        return {vars = {card.ability.extra.e_mult + (card.ability.extra.e_mult_mod*(G.playing_cards and #G.playing_cards > G.GAME.starting_deck_size and #G.playing_cards - G.GAME.starting_deck_size or 0)),
            card.ability.extra.e_mult_mod, G.GAME.starting_deck_size}}
    end,
    set_badges = function(self, card, badges)
        badges[#badges+1] = create_badge(localize('ph_lovecraft'), G.C.SGT_SAGADITION, G.C.WHITE, 1 )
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
                local emult = card.ability.extra.e_mult + (card.ability.extra.e_mult_mod*(#G.playing_cards - G.GAME.starting_deck_size))
                local text, _, scoring_hand = JokerDisplay.evaluate_hand()
                if text ~= 'Unknown' then
                    for _, scoring_card in pairs(scoring_hand) do
                        count = count + JokerDisplay.calculate_card_triggers(scoring_card, scoring_hand)
                    end
                end
                card.joker_display_values.e_mult = emult^count
            end,
        }
    end,
}

SMODS.Joker{ -- Azathoth (4001)
    key = "azathoth",
    name = "Azathoth",
    artist_credits = {"huycorn"},
    atlas = "esoteric",
    saga_group = "lovecraft",
    no_collection = not Sagatro.mod_compat.talisman,
    pools = { [SAGA_GROUP_POOL.lcraft] = true, [SAGA_GROUP_POOL.misc] = true },
    pos = { x = 0, y = 4 },
    soul_pos = { x = 2, y = 4, sgt_extra = { x = 1, y = 4 } },
    config = {extra = {amount = 1, amount_mod = 2}, immutable = {max_amount = 25}},
    attributes = {"tarot", "generation", "scaling"},
    rarity = "sgt_esoteric",
    cost = 50,
    blueprint_compat = true,
    demicoloncompat = true,
    eternal_compat = true,
    perishable_compat = false,
    update = function(self, card, dt)
        if card.ability.extra.amount > card.ability.immutable.max_amount then
            card.ability.extra.amount = card.ability.immutable.max_amount
        end
    end,
    calculate = function(self, card, context)
        if context.ending_shop or context.forcetrigger then
            G.E_MANAGER:add_event(Event({
                trigger = 'immediate',
                func = (function()
                    for _ = 1, card.ability.extra.amount do
                        assert(SMODS.add_card({
                            set = "Tarot",
                            key = "c_fool",
                            edition = "e_negative",
                        }))
                    end
                return true
            end)}))
            if not context.blueprint and not context.retrigger_joker then
                SMODS.scale_card(card, {
                    ref_table = card.ability.extra,
                    ref_value = "amount",
                    scalar_value = "amount_mod",
                    scaling_message = {
                        message = localize('k_zzz'),
                        colour = G.C.SECONDARY_SET.Tarot,
                        card = card
                    }
                })
                return nil, true
            end
        end
    end,
    loc_vars = function(self, info_queue, card)
        info_queue[#info_queue+1] = {key = 'e_negative_consumable', set = 'Edition', config = {extra = 1}}
        info_queue[#info_queue+1] = G.P_CENTERS.c_fool
        return {vars = {card.ability.extra.amount, card.ability.extra.amount_mod, localize{type = 'name_text', set = "Tarot", key = "c_fool", nodes = {}}}}
    end,
    set_badges = function(self, card, badges)
        badges[#badges+1] = create_badge(localize('ph_lovecraft'), G.C.SGT_SAGADITION, G.C.WHITE, 1 )
    end,
    joker_display_def = function(JokerDisplay)
        return {
            text = {
                { text = "+" },
                { ref_table = "card.ability.extra", ref_value = "amount", retrigger_type = "mult" }
            },
            text_config = { colour = G.C.SECONDARY_SET.Tarot },
            reminder_text = {
                { text = "(" },
                { ref_table = "card.joker_display_values", ref_value = "localized_text", colour = G.C.ORANGE },
                { text = ")" },
            },
            calc_function = function(card)
                card.joker_display_values.localized_text = localize{type = 'name_text', set = "Tarot", key = "c_fool", nodes = {}}
            end,
        }
    end,
}

SMODS.Joker{ -- Darkness (4002)
    key = "darkness",
    name = "Darkness",
    artist_credits = {"huycorn"},
    atlas = "esoteric",
    saga_group = "lovecraft",
    no_collection = not Sagatro.mod_compat.talisman,
    pools = { [SAGA_GROUP_POOL.lcraft] = true, [SAGA_GROUP_POOL.misc] = true },
    pos = { x = 3, y = 4 },
    soul_pos = { x = 5, y = 4, sgt_extra = { x = 4, y = 4 } },
    config = {},
    attributes = {"modify_card"},
    rarity = "sgt_esoteric",
    cost = 50,
    blueprint_compat = false,
    demicoloncompat = false,
    eternal_compat = true,
    perishable_compat = true,
    calculate = function(self, card, context)
        if context.before and not context.blueprint and not context.retrigger_joker and not context.forcetrigger then
            local chosen_card = pseudorandom_element(context.full_hand, pseudoseed("darkness_negative_playing_card"))
            if not chosen_card.edition then
                chosen_card:set_edition("e_negative", true, true)
                chosen_card:juice_up()
                local ed = G.P_CENTERS.e_negative
                play_sound(ed.sound.sound, ed.sound.per, ed.sound.vol)
            end
        end
    end,
    set_badges = function(self, card, badges)
        badges[#badges+1] = create_badge(localize('ph_lovecraft'), G.C.SGT_SAGADITION, G.C.WHITE, 1 )
    end,
}

SMODS.Joker{ -- Magnum Innominandum (4003)
    key = "nameless",
    name = "Magnum Innominandum",
    artist_credits = {"huycorn"},
    atlas = "nameless",
    saga_group = "lovecraft",
    no_collection = not Sagatro.mod_compat.talisman,
    pools = { [SAGA_GROUP_POOL.lcraft] = true, [SAGA_GROUP_POOL.misc] = true },
    pos = { x = 0, y = 0 },
    soul_pos = { x = 0, y = 2, sgt_extra = { x = 0, y = 1 } },
    config = {amount = 1, immutable = {max_amount = 100}},
    rarity = "sgt_esoteric",
    cost = 50,
    blueprint_compat = false,
    demicoloncompat = true,
    eternal_compat = true,
    perishable_compat = true,
    update = function(self, card, dt)
        if card.ability.amount > card.ability.immutable.max_amount then
            card.ability.amount = card.ability.immutable.max_amount
        end
    end,
    calculate = function(self, card, context)
        if (context.end_of_round and not context.game_over and context.main_eval and not context.blueprint) or context.forcetrigger then
            G.E_MANAGER:add_event(Event({
                func = function()
                    if G.jokers then
                        G.jokers:change_size(card.ability.amount)
                    end
                    return true
                end,
            }))
        end
    end,
    add_to_deck = function(self, card, from_debuff)
        if not (from_debuff or next(Sagatro.find_active_card("j_sgt_nameless"))) then
            G.GAME.antimatter_overload = 0.2
        end
    end,
    remove_from_deck = function(self, card, from_debuff)
        if not from_debuff then
            G.GAME.antimatter_overload = next(Sagatro.find_active_card("j_sgt_nameless")) and G.GAME.antimatter_overload or nil
        end
    end,
    loc_vars = function(self, info_queue, card)
        return {vars = {card.ability.amount}}
    end,
    set_badges = function(self, card, badges)
        badges[#badges+1] = create_badge(localize('ph_lovecraft'), G.C.SGT_SAGADITION, G.C.WHITE, 1 )
    end,
}

SMODS.Joker{ -- Mabel (4004)
    key = "mabel",
    name = "Mabel",
    artist_credits = {"amy"},
    atlas = "mabel",
    no_collection = not Sagatro.mod_compat.talisman,
    saga_group = "black_soul",
    pools = { [SAGA_GROUP_POOL.lcraft] = true, [SAGA_GROUP_POOL.misc] = true },
    pos = { x = 0, y = 0 },
    soul_pos = { x = 1, y = 0 },
    config = {amount = 1, immutable = {max_amount = 8}},
    attributes = {"modify_ante"},
    rarity = "sgt_esoteric",
    cost = 50,
    blueprint_compat = false,
    demicoloncompat = true,
    eternal_compat = true,
    perishable_compat = true,
    update = function(self, card, dt)
        if G.STAGE == G.STAGES.RUN then
            card.ability.immutable.max_amount = G.GAME.win_ante or 8
            if card.ability.amount > card.ability.immutable.max_amount then
                card.ability.amount = card.ability.immutable.max_amount
            end
            for i, v in ipairs(G.jokers.cards) do
                if v == card and (card.ability.immutable.position or 0) ~= i then
                    card.ability.immutable.position = i
                    if (card.ability.immutable.switch or false) ~= Sagatro.mabel_stall() then
                        Sagatro.update_blind_amounts(true)
                        card.ability.immutable.switch = Sagatro.mabel_stall()
                    end
                    break
                end
            end
        end
    end,
    calculate = function(self, card, context)
        if (context.ending_shop and not context.blueprint and not context.retrigger_joker) or context.forcetrigger then
            if (G.jokers.cards[1] == card and G.jokers.cards[#G.jokers.cards].config.center_key ~= "j_sgt_mabel") or context.forcetrigger then
                Sagatro.ease_ante(-card.ability.amount)
            elseif G.jokers.cards[#G.jokers.cards] == card and G.jokers.cards[1].config.center_key ~= "j_sgt_mabel" then
                Sagatro.ease_ante(card.ability.amount)
            end
        end
    end,
    loc_vars = function(self, info_queue, card)
        local ret = {vars = {card.ability.amount}}
        ret.vars.colours = {
            G.STAGE == G.STAGES.RUN and G.jokers and G.jokers.cards[1] == card and G.C.GREEN or G.C.FILTER,
            G.STAGE == G.STAGES.RUN and G.jokers and G.jokers.cards[#G.jokers.cards] == card and G.C.GREEN or G.C.FILTER,
        }
        if Ortalab then
            ret.main_end = {}
            localize{type = "other", key = "sgt_only_joker_area", nodes = ret.main_end, vars = {}}
            ret.main_end = ret.main_end[1]
        end
        return ret
    end,
    set_badges = function(self, card, badges)
        badges[#badges+1] = create_badge(localize('ph_black_soul'), G.C.SGT_SAGADITION, G.C.WHITE, 1 )
    end,
    joker_display_def = function(JokerDisplay)
        return {
            text = {
                { ref_table = "card.joker_display_values", ref_value = "sign" },
                { ref_table = "card.joker_display_values", ref_value = "amount" }
            },
            text_config = { colour = G.C.FILTER },
            calc_function = function(card)
                card.joker_display_values.sign = G.jokers.cards[1] == card and "-"
                or G.jokers.cards[#G.jokers.cards] == card and "+" or ""
                card.joker_display_values.amount =
                (G.jokers.cards[1] == card or G.jokers.cards[#G.jokers.cards] == card) and card.ability.amount or 0
            end,
            style_function = function(card, text, reminder_text, extra)
                if text and text.children[2] then
                    text.children[2].config.colour =
                    (G.jokers.cards[1] == card or G.jokers.cards[#G.jokers.cards] == card) and G.C.FILTER or G.C.UI.TEXT_INACTIVE
                end
                return false
            end,
        }
    end,
}