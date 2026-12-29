SMODS.Joker{ -- Lincoln Ship (61)
    key = "lincoln_ship",
    name = "Lincoln Ship",
    artist_credits = {"amy", "huycorn"},
    atlas = "20k_miles_under_the_sea",
    saga_group = "20k_miles_under_the_sea",
    saga_difficulty = function() return 4 end,
    pools = {[SAGA_GROUP_POOL["20k"]] = true, [SAGA_GROUP_POOL.story_starter] = true},
    pos = { x = 0, y = 0 },
    config = {extra = {mult = 8}},
    attributes = {"mult", "passive"},
    rarity = 1,
    cost = 5,
    blueprint_compat = true,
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
        if context.joker_main or context.forcetrigger then
            return {
                mult_mod = card.ability.extra.mult,
                message = localize{type = 'variable', key = 'a_mult', vars = {card.ability.extra.mult}}
            }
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
            Sagatro.progress_storyline("finding_the_submarine", "add", self.saga_group)
            G.GAME.submarine_hint_to_progress = Sagatro.storyline_check(self.saga_group) or nil
        end
    end,
    in_pool = function(self, args)
        if G.GAME.story_mode then
            return (Sagatro.storyline_check("none") and args.source == "buf") or Sagatro.storyline_check(self.saga_group)
        end
        return true
    end,
    loc_vars = function(self, info_queue, card)
        info_queue[#info_queue+1] = G.P_CENTERS["j_splash"]
        if Sagatro.storyline_check(self.saga_group) and not next(SMODS.find_card("j_sgt_submarine", true)) then
            info_queue[#info_queue+1] = {generate_ui = saga_tooltip, set = "Saga Tooltip", key = "lincoln_ship"}
        end
        if Sagatro.storyline_check("none") or (G.STAGE == G.STAGES.MAIN_MENU and Sagatro.config.DisableOtherJokers and not card.displaying_save) then
            info_queue[#info_queue+1] = {generate_ui = saga_tooltip, set = "Saga Tooltip", key = "storyline_start",
            specific_vars = {localize('ph_20k'), self.saga_difficulty(), colours = {G.C.SAGA_DIFFICULTY[self.saga_difficulty()]}}, title = localize("saga_storyline_start")}
            info_queue[#info_queue+1] = {generate_ui = saga_tooltip, set = "Saga Tooltip", key = "20k_miles_under_the_sea_mech", title = localize("saga_mechanic")}
        end
        return {vars = {card.ability.extra.mult, localize{type = 'name_text', set = "Joker", key = "j_splash", nodes = {}}}}
    end,
    set_badges = function(self, card, badges)
        badges[#badges+1] = create_badge(localize('ph_20k'), G.C.SGT_SAGADITION, G.C.WHITE, 1 )
    end,
    joker_display_def = function(JokerDisplay)
        return {
            text = {
                { text = "+" },
                { ref_table = "card.ability.extra", ref_value = "mult", retrigger_type = "mult" }
            },
            text_config = { colour = G.C.MULT },
            scoring_function = function(playing_card, scoring_hand, joker_card)
                return true
            end
        }
    end,
}

SMODS.Joker{ -- Sub Engineer (62)
    key = "sub_engineer",
    name = "Sub Engineer",
    artist_credits = {"huycorn"},
    atlas = "20k_miles_under_the_sea",
    saga_group = "20k_miles_under_the_sea",
    pools = {[SAGA_GROUP_POOL["20k"]] = true},
    pos = { x = 1, y = 0 },
    config = {amount = 1},
    attributes = {"booster_pack_slot"},
    rarity = 2,
    cost = 5,
    blueprint_compat = false,
    demicoloncompat = false,
    eternal_compat = true,
    perishable_compat = true,
    add_to_deck = function(self, card, from_debuff)
        SMODS.change_booster_limit(card.ability.amount)
        Sagatro.progress_storyline("the_sub_engineer", "finish", "20k_miles_under_the_sea")
    end,
    remove_from_deck = function(self, card, from_debuff)
        SMODS.change_booster_limit(-card.ability.amount)
    end,
    in_pool = function(self, args)
        if G.GAME.story_mode then
            return not not next(SMODS.find_card("j_sgt_submarine", true))
        end
        return true
    end,
    loc_vars = function(self, info_queue, card)
        if G.GAME.story_mode or (G.STAGE == G.STAGES.MAIN_MENU and Sagatro.config.DisableOtherJokers) or card.displaying_save then
            info_queue[#info_queue+1] = G.P_CENTERS.p_sgt_supply
        end
        return {vars = {card.ability.amount}}
    end,
    set_badges = function(self, card, badges)
        badges[#badges+1] = create_badge(localize('ph_20k'), G.C.SGT_SAGADITION, G.C.WHITE, 1 )
    end,
}

SMODS.Joker{ -- School Of Fish (63)
    key = "school",
    name = "School Of Fish",
    artist_credits = {"huycorn"},
    atlas = "20k_miles_under_the_sea",
    saga_group = "20k_miles_under_the_sea",
    pools = {[SAGA_GROUP_POOL["20k"]] = true, [SAGA_GROUP_POOL["common_fish"]] = true},
    pos = { x = 6, y = 1 },
    config = {},
    attributes = {"discard"},
    rarity = 1,
    cost = 3,
    blueprint_compat = false,
    demicoloncompat = true,
    eternal_compat = false,
    perishable_compat = true,
    calculate = function(self, card, context)
        if (context.pre_discard and not context.blueprint and not context.retrigger_joker
        and not context.hook) or context.forcetrigger then
            card.ability.triggered = true
            if #G.hand.highlighted == 1 or context.forcetrigger then
                for _, v in ipairs(G.hand.cards) do
                    if not (v.area ~= G.hand or v.highlighted or table.contains(G.hand.highlighted, v)) then
                        G.hand.highlighted[#G.hand.highlighted+1] = v
                        v:highlight(true)
                    end
                end
                play_sound('cardSlide1')
                G.FUNCS.discard_cards_from_highlighted(nil, true)
            end
        end
        if context.hand_drawn and not context.first_hand_drawn
        and not context.blueprint and not context.retrigger_joker and card.ability.triggered then
            card.ability.triggered = nil
            table.remove_duplicate(G.discard.cards, G.discard.cards[#G.discard.cards])
        end
    end,
    in_pool = function(self, args)
        if G.GAME.story_mode then
            return Sagatro.storyline_check(self.saga_group)
        end
        return true
    end,
    set_badges = function(self, card, badges)
        badges[#badges+1] = create_badge(localize('ph_20k'), G.C.SGT_SAGADITION, G.C.WHITE, 1 )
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
                card.joker_display_values.active = G.hand and #G.hand.highlighted == 1
                and localize("jdis_active") or localize("jdis_inactive")
            end,
        }
    end,
}

SMODS.Joker{ -- Coral Kingdom (64)
    key = "coral_kingdom",
    name = "Coral Kingdom",
    artist_credits = {"huycorn"},
    atlas = "20k_miles_under_the_sea",
    saga_group = "20k_miles_under_the_sea",
    pools = {[SAGA_GROUP_POOL["20k"]] = true},
    pos = { x = 3, y = 4 },
    config = {extra = {joker_count = 2, chips = 0, chip_mod = 15}},
    attributes = {"chips", "scaling", "enhancements", "joker", "generation"},
    rarity = 2,
    cost = 7,
    blueprint_compat = true,
    demicoloncompat = true,
    eternal_compat = true,
    perishable_compat = false,
    calculate = function(self, card, context)
        if context.setting_blind and not (context.blueprint_card or card).getting_sliced
        and #G.jokers.cards + G.GAME.joker_buffer < G.jokers.config.card_limit then
            local jokers_to_create = math.min(card.ability.extra.joker_count, G.jokers.config.card_limit - (#G.jokers.cards + G.GAME.joker_buffer))
            G.GAME.joker_buffer = G.GAME.joker_buffer + jokers_to_create
            G.E_MANAGER:add_event(Event({
                func = function()
                    for i = 1, jokers_to_create do
                        assert(SMODS.add_card({
                            set = 'Common Fish',
                            area = G.jokers,
                        }))
                        G.GAME.joker_buffer = 0
                    end
                return true
            end}))
            card_eval_status_text(context.blueprint_card or card, 'extra', nil, nil, nil, {message = localize('k_plus_joker'), colour = G.C.BLUE})
        end
        if context.discard and not context.blueprint then
            if not context.other_card.debuff and SMODS.has_no_rank(context.other_card) then
                SMODS.scale_card(card, {
                    ref_table = card.ability.extra,
                    ref_value = "chips",
                    scalar_value = "chip_mod",
                    scaling_message = {
                        message = localize('k_upgrade_ex'),
                        colour = G.C.CHIPS,
                        card = card,
                    }
                })
                return nil, true
            end
        end
        if context.joker_main and to_big(card.ability.extra.chips) > to_big(0) then
            return {
                chip_mod = card.ability.extra.chips,
                message = localize{type = 'variable', key = 'a_chips', vars = {card.ability.extra.chips}}
            }
        end
        if context.forcetrigger then
            local jokers_to_create = math.min(card.ability.extra.joker_count, G.jokers.config.card_limit - (#G.jokers.cards + G.GAME.joker_buffer))
            G.GAME.joker_buffer = G.GAME.joker_buffer + jokers_to_create
            G.E_MANAGER:add_event(Event({
                func = function()
                    for i = 1, jokers_to_create do
                        local card = SMODS.create_card{
                            set = 'Common Fish',
                            area = G.jokers,
                            rarity = 0,
                        }
                        card:add_to_deck()
                        G.jokers:emplace(card)
                        card:start_materialize()
                        G.GAME.joker_buffer = 0
                    end
                return true
            end}))
            SMODS.scale_card(card, {
                ref_table = card.ability.extra,
                ref_value = "chips",
                scalar_value = "chip_mod",
                no_message = true
            })
            return {
                chip_mod = card.ability.extra.chips,
                message = localize{type = 'variable', key = 'a_chips', vars = {card.ability.extra.chips}}
            }
        end
    end,
    in_pool = function(self, args)
        if G.GAME.story_mode then
            return Sagatro.storyline_check(self.saga_group)
        end
        return true
    end,
    loc_vars = function(self, info_queue, card)
        return {vars = {card.ability.extra.joker_count, card.ability.extra.chips, card.ability.extra.chip_mod}}
    end,
    set_badges = function(self, card, badges)
        badges[#badges+1] = create_badge(localize('ph_20k'), G.C.SGT_SAGADITION, G.C.WHITE, 1 )
    end,
    joker_display_def = function(JokerDisplay)
        return {
            text = {
                { text = "+" },
                { ref_table = "card.ability.extra", ref_value = "chips", retrigger_type = "mult" }
            },
            text_config = { colour = G.C.CHIPS },
        }
    end,
}

SMODS.Joker{ -- Ugly Blobfish (65)
    key = "ugly_blobfish",
    name = "Ugly Blobfish",
    artist_credits = {"huycorn"},
    atlas = "20k_miles_under_the_sea",
    saga_group = "20k_miles_under_the_sea",
    pools = {[SAGA_GROUP_POOL["20k"]] = true},
    pos = { x = 6, y = 2 },
    config = {extra = {xmult = 5}},
    attributes = {"xmult", "face"},
    rarity = 3,
    cost = 10,
    blueprint_compat = true,
    demicoloncompat = true,
    eternal_compat = false,
    perishable_compat = true,
    calculate = function(self, card, context)
        if context.joker_main then
            for _, v in ipairs(context.scoring_hand) do
                if v:is_face() then
                    return {
                        message = localize{type='variable', key='a_xmult', vars={card.ability.extra.xmult}},
                        Xmult_mod = card.ability.extra.xmult
                    }
                end
            end
        end
        if context.forcetrigger then
            return {
                message = localize{type='variable', key='a_xmult', vars={card.ability.extra.xmult}},
                Xmult_mod = card.ability.extra.xmult
            }
        end
    end,
    in_pool = function(self, args)
        return not G.GAME.story_mode
    end,
    loc_vars = function(self, info_queue, card)
        return {vars = {card.ability.extra.xmult}}
    end,
    set_badges = function(self, card, badges)
        badges[#badges+1] = create_badge(localize('ph_20k'), G.C.SGT_SAGADITION, G.C.WHITE, 1 )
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
                local triggered = false
                local text, _, scoring_hand = JokerDisplay.evaluate_hand()
                if text ~= 'Unknown' then
                    for _, scoring_card in pairs(scoring_hand) do
                        if scoring_card:is_face() then
                            triggered = true
                        end
                    end
                end
                card.joker_display_values.xmult = triggered and card.ability.extra.xmult or 1
            end,
        }
    end,
}

SMODS.Joker{ -- Turtle Egg (66)
    key = "turtle_egg",
    name = "Turtle Egg",
    artist_credits = {"amy", "huycorn"},
    atlas = "20k_miles_under_the_sea",
    saga_group = "20k_miles_under_the_sea",
    pools = {[SAGA_GROUP_POOL["20k"]] = true, [SAGA_GROUP_POOL["common_fish"]] = true},
    pos = { x = 1, y = 2 },
    config = {extra = {sell_value_mod = 3, odds = 15, sell_odds = 30}},
    attributes = {"chance", "sell_value", "scaling", "economy"},
    rarity = 1,
    cost = 4,
    blueprint_compat = false,
    demicoloncompat = true,
    eternal_compat = false,
    perishable_compat = true,
    calculate = function(self, card, context)
        if context.end_of_round and not context.game_over and context.main_eval and not context.blueprint and not context.retrigger_joker then
            if SMODS.pseudorandom_probability(card, "turtle_egg_hatched", 1, card.ability.extra.odds, "turtle_egg_hatch") and not G.GAME.turtle_egg_hatched then
                G.E_MANAGER:add_event(Event({
                    trigger = "immediate",
                    func = function()
                        local bturtle = SMODS.add_card({
                            set = "Joker",
                            skip_materialize = true,
                            key = "j_sgt_baby_turtle",
                            edition = card.edition and card.edition.key or nil,
                            stickers = card.ability.sgt_mirrored and {"sgt_mirrored"} or nil,
                            force_stickers = card.ability.sgt_mirrored and true or nil,
                        })
                        if card.ability.pumpkin_edition then
                            bturtle.ability.pumpkin_edition = true
                        end
                        G.GAME.turtle_egg_hatched = true
                        return true
                    end
                }))
                Sagatro.self_destruct(card)
                return {
                    message = localize('k_hatched_ex'),
                    colour = G.C.FILTER,
                    no_retrigger = true
                }
            else
                SMODS.scale_card(card, {
                    ref_table = card.ability,
                    ref_value = "extra_value",
                    scalar_table = card.ability.extra,
                    scalar_value = "sell_value_mod",
                    scaling_message = {
                        message = localize('k_val_up'),
                        colour = G.C.MONEY
                    }
                })
                card:set_cost()
                return nil, true
            end
        end
        if (context.selling_self and not context.blueprint and not context.retrigger_joker) or context.forcetrigger then
            if (SMODS.pseudorandom_probability(card, "sold_turtle_egg_hatched", 1, card.ability.extra.sell_odds, "turtle_egg_sell_hatch")
            and not G.GAME.turtle_egg_hatched) or context.forcetrigger then
                card_eval_status_text(card, 'extra', nil, nil, nil, {message = localize('k_hatched_ex'), instant = true})
                G.E_MANAGER:add_event(Event({
                    trigger = "immediate",
                    func = function()
                        local bturtle = SMODS.add_card({
                            set = "Joker",
                            skip_materialize = true,
                            key = "j_sgt_baby_turtle",
                            edition = card.edition and card.edition.key or nil,
                            stickers = card.ability.sgt_mirrored and {"sgt_mirrored"} or nil,
                            force_stickers = card.ability.sgt_mirrored and true or nil,
                        })
                        if card.ability.pumpkin_edition then
                            bturtle.ability.pumpkin_edition = true
                        end
                        G.GAME.turtle_egg_hatched = true
                        return true
                    end
                }))
            else
                card_eval_status_text(card, 'extra', nil, nil, nil, {message = localize('k_nope_ex'), instant = true})
            end
        end
    end,
    loc_vars = function(self, info_queue, card)
        info_queue[#info_queue+1] = G.P_CENTERS["j_sgt_baby_turtle"]
        local n, d = SMODS.get_probability_vars(card, 1, card.ability.extra.odds, "turtle_egg_hatch")
        return {vars = {card.ability.extra.sell_value_mod, localize{type = 'name_text', set = "Joker", key = "j_sgt_baby_turtle", nodes = {}},
        n, d, SMODS.get_probability_vars(card, 1, card.ability.extra.sell_odds, "turtle_egg_sell_hatch")}}
    end,
    set_badges = function(self, card, badges)
        badges[#badges+1] = create_badge(localize('ph_20k'), G.C.SGT_SAGADITION, G.C.WHITE, 1 )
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
                { text = "$", colour = G.C.GOLD },
                { ref_table = "card", ref_value = "sell_cost", colour = G.C.GOLD },
                { text = ")" },
            },
            reminder_text_config = { scale = 0.35 },
            calc_function = function(card)
                card.joker_display_values.odds = localize { type = 'variable', key = "jdis_odds", vars = { SMODS.get_probability_vars(card, 1, card.ability.extra.odds, "turtle_egg") } }
            end,
        }
    end
}

SMODS.Joker{ -- Baby Turtle (67)
    key = "baby_turtle",
    name = "Baby Turtle",
    artist_credits = {"amy", "huycorn"},
    atlas = "20k_miles_under_the_sea",
    saga_group = "20k_miles_under_the_sea",
    pools = {[SAGA_GROUP_POOL["20k"]] = true},
    pos = { x = 2, y = 2 },
    config = {extra = {xmult = 2}},
    attributes = {"xmult", "rank", "three", "seven", "nine"},
    rarity = 1,
    cost = 5,
    blueprint_compat = true,
    demicoloncompat = true,
    eternal_compat = false,
    perishable_compat = true,
    calculate = function(self, card, context)
        if context.individual and context.cardarea == G.play then
            local first_found = nil
            for i = 1, #context.scoring_hand do
                if context.scoring_hand[i]:get_id() == 3
                or context.scoring_hand[i]:get_id() == 7
                or context.scoring_hand[i]:get_id() == 9 then
                    first_found = context.scoring_hand[i]
                    break
                end
            end
            if context.other_card == first_found then
                return {
                    x_mult = card.ability.extra.xmult,
                    colour = G.C.RED,
                    card = card
                }
            end
        end
        if context.forcetrigger then
            return {
                message = localize{type='variable', key='a_xmult', vars={card.ability.extra.xmult}},
                Xmult_mod = card.ability.extra.xmult
            }
        end
        if context.selling_self and not context.blueprint and not context.retrigger_joker and not context.forcetrigger then
            G.GAME.pool_flags.mature_turtle = true
        end
    end,
    in_pool = function(self, args)
        return false
    end,
    loc_vars = function(self, info_queue, card)
        return {vars = {card.ability.extra.xmult, localize{type = 'name_text', set = "Joker", key = "j_sgt_green_turtle", nodes = {}}}}
    end,
    set_badges = function(self, card, badges)
        badges[#badges+1] = create_badge(localize('ph_20k'), G.C.SGT_SAGADITION, G.C.WHITE, 1 )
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
                { text = "(3, 7, 9)" },
            },
            calc_function = function(card)
                local text, _, scoring_hand = JokerDisplay.evaluate_hand()
                local target_cards = {}
                if text ~= 'Unknown' then
                    for _, scoring_card in pairs(scoring_hand) do
                        if scoring_card:get_id() == 3
                        or scoring_card:get_id() == 7
                        or scoring_card:get_id() == 9 then
                            table.insert(target_cards, scoring_card)
                        end
                    end
                end
                local first_found = JokerDisplay.calculate_leftmost_card(target_cards)
                card.joker_display_values.xmult = first_found and
                    (card.ability.extra.xmult ^ JokerDisplay.calculate_card_triggers(first_found, scoring_hand)) or 1
            end
        }
    end,
}

SMODS.Joker{ -- Submarine (68)
    key = "submarine",
    name = "Submarine",
    artist_credits = {"huycorn"},
    atlas = "submarine",
    saga_group = "20k_miles_under_the_sea",
    pools = {[SAGA_GROUP_POOL["20k"]] = true},
    pos = { x = 0, y = 0 },
    extra_pos = { x = 0, y = 9 },
    config = {
        immutable = {
            depth_level = 1, old_depth_level = 1, armor_level = 1,
            states = {
                fuel_left = 6.5,
                max_fuel = 10.0,
                hunger_left = 6.5,
                max_hunger = 10.0,
            }
        },
        extra = {
            joker_slot = 2, consumable_slot = 2, hand_size = 2,
            joker_slot_story_mode = 0,
            consumable_slot_story_mode = 1,
            hand_size_story_mode = 0,
        }
    },
    attributes = {"joker_slot", "consumable_slot", "hand_size"},
    rarity = "sgt_obscure",
    cost = 14,
    blueprint_compat = false,
    demicoloncompat = false,
    eternal_compat = true,
    perishable_compat = false,
    set_ability = function(self, card, initial, delay_sprites)
        card.ability.anim_dt = 0
        card.ability.anim_pos = { x = 0, y = 0 }
        card.ability.anim_transition_path = 0
        card.ability.in_transition = false
    end,
    calculate = function(self, card, context)
        if Sagatro.storyline_check(self and self.saga_group or "20k_miles_under_the_sea") then
            if not (context.blueprint or context.retrigger_joker) then
                if context.ante_change and context.ante_end then
                    Sagatro.resolve_fuel(-1)
                elseif context.reroll_shop then
                    Sagatro.resolve_fuel(-0.2)
                elseif context.open_booster or (context.buying_card and context.card.ability.set == "Voucher") then
                    Sagatro.resolve_fuel(-0.1)
                end
                if context.after then
                    G.E_MANAGER:add_event(Event({func = function()
                        Sagatro.resolve_hunger(-0.1*#context.full_hand)
                    return true end }))
                elseif context.discard or (context.buying_card and context.card.ability.set ~= "Voucher") then
                    Sagatro.resolve_hunger(-0.05)
                end
                if context.retrigger_joker_check
                and card.ability.immutable.states.nourished then
                    local leftmost_fish = nil
                    for _, v in ipairs(G.jokers.cards) do
                        if v.ability.immutable
                        and v.ability.immutable.weight_level then
                            leftmost_fish = v
                            break
                        end
                    end
                    if context.other_card == leftmost_fish then
                        return {
                            message = localize("k_again_ex"),
                            repetitions = 1,
                            card = card,
                        }
                    end
                end
            end
        end
    end,
    add_to_deck = function(self, card, from_debuff)
        if not G.GAME.story_mode then
            G.jokers:change_size(card.ability.extra.joker_slot)
            G.consumeables:change_size(card.ability.extra.consumable_slot)
            G.hand:change_size(card.ability.extra.hand_size)
        end
        if Sagatro.storyline_check(self.saga_group) and not from_debuff then
            G.GAME.supply_rate = 4
            G.GAME.fish_vars = true
            G.GAME.pending_fish_var_tooltip_removal = 2
            G.GAME.submarine_hint_to_progress = true
            SMODS.debuff_card(card, "prevent_debuff", "j_sgt_submarine")
            G.jokers:change_size(card.ability.extra.joker_slot_story_mode)
            G.consumeables:change_size(card.ability.extra.consumable_slot_story_mode)
            G.hand:change_size(card.ability.extra.hand_size_story_mode)
            Sagatro.progress_storyline("finding_the_submarine", "finish", self.saga_group)
            G.E_MANAGER:add_event(Event({trigger = "after", delay = 0.06*G.SETTINGS.GAMESPEED, func = function()
                ease_background_colour_blind(G.STATE)
            return true end }))
        end
    end,
    remove_from_deck = function(self, card, from_debuff)
        if not G.GAME.story_mode then
            G.jokers:change_size(-card.ability.extra.joker_slot)
            G.consumeables:change_size(-card.ability.extra.consumable_slot)
            G.hand:change_size(-card.ability.extra.hand_size)
        end
        if Sagatro.storyline_check(self.saga_group) and not from_debuff then
            G.jokers:change_size(-card.ability.extra.joker_slot_story_mode)
            G.consumeables:change_size(-card.ability.extra.consumable_slot_story_mode)
            G.hand:change_size(-card.ability.extra.hand_size_story_mode)
            G.E_MANAGER:add_event(Event({trigger = "after", delay = 0.06*G.SETTINGS.GAMESPEED, func = function()
                ease_background_colour_blind(G.STATE)
            return true end }))
        end
    end,
    load = function(self, card, card_table, other_card)
        card.loaded = true
    end,
    update = function(self, card, dt)
        if card.loaded then
            card.loaded = nil
            ease_background_colour_blind(G.STATE)
        end
        if card.ability and self.discovered then
            card.ability.anim_dt = card.ability.anim_dt + dt/G.SPEEDFACTOR
            card.ability.anim_transition_path = card.ability.immutable.old_depth_level - card.ability.immutable.depth_level
            if card.ability.anim_dt > 0.125 then
                card.ability.anim_dt = card.ability.anim_dt - 0.125
                if card.ability.anim_pos.x == 11 and card.ability.anim_transition_path ~= 0 and not card.ability.in_transition then
                    if card.ability.anim_transition_path > 0 then
                        card.ability.anim_pos.x = 6
                    elseif card.ability.anim_transition_path < 0 then
                        card.ability.anim_pos.x = 0
                    end
                    card.ability.in_transition = true
                elseif (card.ability.anim_pos.x == 5 and card.ability.anim_transition_path < 0 and card.ability.in_transition)
                or card.ability.anim_pos.x == 11 then
                    card.ability.anim_pos.x = 0
                    card.ability.in_transition = false
                    card.ability.transition_finished = true
                    card.ability.immutable.old_depth_level = card.ability.immutable.depth_level
                    card.ability.anim_transition_path = card.ability.immutable.old_depth_level - card.ability.immutable.depth_level
                else
                    card.ability.anim_pos.x = card.ability.anim_pos.x + 1
                end
                local pending_up = 0
                if card.ability.anim_transition_path ~= 0 then
                    if card.ability.anim_transition_path > 0 and not card.ability.in_transition then
                        pending_up = 1
                    end
                else
                    if G.STATE ~= G.STATES.SMODS_BOOSTER_OPENED and card.ability.transition_finished then
                        G.P_CENTERS.j_sgt_seawater.pos.x = card.ability.immutable.depth_level - 1
                        for _, seawater in ipairs(SMODS.find_card("j_sgt_seawater", true)) do
                            seawater.children.center:set_sprite_pos(G.P_CENTERS.j_sgt_seawater.pos)
                        end
                        card.ability.transition_finished = nil
                        ease_background_colour_blind(G.STATE)
                    end
                end
                card.ability.anim_pos.y = (math.min(card.ability.immutable.old_depth_level, card.ability.immutable.depth_level) - 1 + pending_up)
                + (card.ability.in_transition and 5 or 0)
                card.children.center:set_sprite_pos(card.ability.anim_pos)
            end
            if card.children.movement_buttons then
                card.children.movement_buttons:recalculate()
            end
        end
    end,
    in_pool = function(self, args)
        return not G.GAME.story_mode
    end,
    loc_vars = function(self, info_queue, card)
        card = card or SMODS.Center.create_fake_card(self)
        if not (card.ability.sgt_imminent_doom or card.fake_card) then
            local states = {"low_fuel", "high_fuel", "starvation", "nourished"}
            for i = 1, #states do
                if card.ability.immutable.states[states[i]] then
                    info_queue[#info_queue+1] = {set = "Other", key = "sgt_"..states[i]}
                end
            end
        end
        if G.GAME.submarine_movement_cooldown then
            info_queue[#info_queue+1] = {set = "Other", key = "sgt_movement_cooldown"}
        end
        if G.GAME.ante_reduction_tooltip then
            info_queue[#info_queue+1] = {set = "Other", key = "ante_reduction_tooltip", specific_vars = {G.GAME.sgt_lenient_score and 8 or 4}}
        end
        if G.GAME.submarine_hint_to_progress then
            info_queue[#info_queue+1] = {generate_ui = saga_tooltip, set = "Saga Tooltip", key = "submarine"}
        end
        local ret = {}
        if G.GAME.story_mode or (G.STAGE == G.STAGES.MAIN_MENU and Sagatro.config.DisableOtherJokers) or card.displaying_save then
            ret.key = self.key.."_storymode"
            ret.vars = {
                card.ability.immutable.states.fuel_left,
                card.ability.immutable.states.max_fuel,
                card.ability.immutable.states.hunger_left,
                card.ability.immutable.states.max_hunger,
                card.ability.immutable.depth_level,
                card.ability.immutable.armor_level,
                card.ability.extra.joker_slot_story_mode,
                card.ability.extra.consumable_slot_story_mode,
                card.ability.extra.hand_size_story_mode,
                colours = {
                    card.ability.immutable.states.low_fuel and G.C.RED
                    or card.ability.immutable.states.high_fuel and G.C.GREEN
                    or G.C.FILTER,
                    card.ability.immutable.states.starvation and G.C.RED
                    or card.ability.immutable.states.nourished and G.C.GREEN
                    or G.C.FILTER,
                    G.C.SUBMARINE_DEPTH[Sagatro.get_submarine_depth_colour()],
                }
            }
        else
            ret.vars = {card.ability.extra.joker_slot, card.ability.extra.consumable_slot, card.ability.extra.hand_size}
        end
        return ret
    end,
    set_badges = function(self, card, badges)
        badges[#badges+1] = create_badge(localize('ph_20k'), G.C.SGT_SAGADITION, G.C.WHITE, 1 )
    end,
    joker_display_def = function(JokerDisplay)
        return {
            text = {
                { ref_table = "card.joker_display_values", ref_value = "fuel_left", colour = G.C.FILTER },
                { ref_table = "card.joker_display_values", ref_value = "slash" },
                { ref_table = "card.joker_display_values", ref_value = "max_fuel" },
                { ref_table = "card.joker_display_values", ref_value = "comma" },
                { ref_table = "card.joker_display_values", ref_value = "hunger_left", colour = G.C.FILTER },
                { ref_table = "card.joker_display_values", ref_value = "slash" },
                { ref_table = "card.joker_display_values", ref_value = "max_hunger" },
            },
            text_config = { colour = G.C.UI.TEXT_INACTIVE },
            calc_function = function(card)
                card.joker_display_values.fuel_left = G.GAME.story_mode and card.ability.immutable.states.fuel_left or ""
                card.joker_display_values.max_fuel = G.GAME.story_mode and card.ability.immutable.states.max_fuel or ""
                card.joker_display_values.hunger_left = G.GAME.story_mode and card.ability.immutable.states.hunger_left or ""
                card.joker_display_values.max_hunger = G.GAME.story_mode and card.ability.immutable.states.max_hunger or ""
                card.joker_display_values.slash = G.GAME.story_mode and "/" or ""
                card.joker_display_values.comma = G.GAME.story_mode and ", " or ""
            end,
            style_function = function(card, text, reminder_text, extra)
                if text and text.children[1] then
                    text.children[1].config.colour = card.ability.immutable.states.low_fuel and G.C.RED
                    or card.ability.immutable.states.high_fuel and G.C.GREEN or G.C.FILTER
                end
                if text and text.children[5] then
                    text.children[5].config.colour = card.ability.immutable.states.starvation and G.C.RED
                    or card.ability.immutable.states.nourished and G.C.GREEN or G.C.FILTER
                end
                return false
            end,
            retrigger_joker_function = function(card, retrigger_joker)
                local leftmost_fish = nil
                for _, v in ipairs(G.jokers.cards) do
                    if v.ability.immutable
                    and v.ability.immutable.weight_level then
                        leftmost_fish = v
                        break
                    end
                end
                return card == leftmost_fish and retrigger_joker.ability.immutable.states.nourished and 1 or 0
            end,
        }
    end,
}

SMODS.Joker{ -- Seawater (69)
    key = "seawater",
    name = "Seawater",
    artist_credits = {"huycorn"},
    atlas = "seawater",
    saga_group = "20k_miles_under_the_sea",
    pools = {[SAGA_GROUP_POOL["20k"]] = true},
    pos = { x = 0, y = 0 },
    config = {immutable = {depth_level = 1}},
    attributes = {"passive"},
    rarity = 1,
    cost = 3,
    blueprint_compat = false,
    demicoloncompat = false,
    eternal_compat = false,
    perishable_compat = true,
    calculate = function(self, card, context)
        if context.modify_scoring_hand and not context.blueprint and not context.retrigger_joker and not context.forcetrigger then
            return {
                add_to_hand = true,
                no_retrigger = true
            }
        end
    end,
    in_pool = function(self, args)
        if G.GAME.story_mode then
            return Sagatro.storyline_check(self.saga_group)
        end
        return true
    end,
    set_badges = function(self, card, badges)
        badges[#badges+1] = create_badge(localize('ph_20k'), G.C.SGT_SAGADITION, G.C.WHITE, 1 )
    end,
}

SMODS.Joker{ -- Clownfish (70)
    key = "clownfish",
    name = "Clownfish",
    artist_credits = {"huycorn"},
    atlas = "20k_miles_under_the_sea",
    saga_group = "20k_miles_under_the_sea",
    pools = {[SAGA_GROUP_POOL["20k"]] = true, [SAGA_GROUP_POOL["common_fish"]] = true},
    pos = { x = 5, y = 0 },
    config = {immutable = {depth_level = 1, weight_level = 1, depth_range = {1, 1}}, extra = {mult = 4}},
    attributes = {"mult", "suit", "hearts"},
    rarity = 1,
    cost = 3,
    blueprint_compat = true,
    demicoloncompat = true,
    eternal_compat = false,
    perishable_compat = true,
    calculate = function(self, card, context)
        if context.individual and context.cardarea == G.hand and not context.end_of_round and not context.forcetrigger then
            if context.other_card:is_suit("Hearts", true) then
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
                card = card,
            }
        end
    end,
    in_pool = function(self, args)
        if G.GAME.story_mode then
            local submarine = SMODS.find_card("j_sgt_submarine", true)[1]
            if submarine then
                local i_start, i_end = self.config.immutable.depth_range[1], self.config.immutable.depth_range[2]
                for i = i_start, i_end do
                    if i == submarine.ability.immutable.depth_level then
                        return true
                    end
                end
            end
            return false
        end
        return true
    end,
    loc_vars = function(self, info_queue, card)
        if G.GAME.fish_vars and Sagatro.config.ViewFishProperties then
            info_queue[#info_queue+1] = {set = "Other", key = "sgt_fish_vars"}
        end
        return {vars = {card.ability.extra.mult},
        fish_vars = {
            card.ability.immutable.depth_level,
            self.rarity,
            card.ability.immutable.weight_level,
            card.ability.immutable.depth_range[1],
            card.ability.immutable.depth_range[2],
        }}
    end,
    set_badges = function(self, card, badges)
        badges[#badges+1] = create_badge(localize('ph_20k'), G.C.SGT_SAGADITION, G.C.WHITE, 1 )
    end,
    joker_display_def = function(JokerDisplay)
        return {
            text = {
                { text = "+" },
                { ref_table = "card.joker_display_values", ref_value = "mult", retrigger_type = "mult" }
            },
            text_config = { colour = G.C.MULT },
            calc_function = function(card)
                local count = 0
                local mult = card.ability.extra.mult
                local playing_hand = next(G.play.cards)
                for _, playing_card in ipairs(G.hand.cards) do
                    if playing_hand or not playing_card.highlighted then
                        if playing_card.facing and not (playing_card.facing == 'back') and not playing_card.debuff and playing_card:is_suit("Hearts") then
                            count = count + JokerDisplay.calculate_card_triggers(playing_card, nil, true)
                        end
                    end
                end
                card.joker_display_values.mult = mult*count
            end,
        }
    end,
}

SMODS.Joker{ -- Blue Tang (71)
    key = "blue_tang",
    name = "Blue Tang",
    artist_credits = {"huycorn"},
    atlas = "20k_miles_under_the_sea",
    saga_group = "20k_miles_under_the_sea",
    pools = {[SAGA_GROUP_POOL["20k"]] = true, [SAGA_GROUP_POOL["common_fish"]] = true},
    pos = { x = 6, y = 0 },
    config = {immutable = {depth_level = 1, weight_level = 1, depth_range = {1, 1}}, extra = {chips = 25}},
    attributes = {"chips", "suit", "spades"},
    rarity = 1,
    cost = 3,
    blueprint_compat = true,
    demicoloncompat = true,
    eternal_compat = false,
    perishable_compat = true,
    calculate = function(self, card, context)
        if context.individual and context.cardarea == G.hand and not context.end_of_round and not context.forcetrigger then
            if context.other_card:is_suit("Spades", true) then
                if context.other_card.debuff then
                    return {
                        message = localize('k_debuffed'),
                        colour = G.C.RED,
                        card = card,
                    }
                else
                    return {
                        h_chips = card.ability.extra.chips,
                        card = card,
                    }
                end
            end
        end
        if context.forcetrigger then
            return {
                chips = card.ability.extra.chips,
                card = card,
            }
        end
    end,
    in_pool = function(self, args)
        if G.GAME.story_mode then
            local submarine = SMODS.find_card("j_sgt_submarine", true)[1]
            if submarine then
                local i_start, i_end = self.config.immutable.depth_range[1], self.config.immutable.depth_range[2]
                for i = i_start, i_end do
                    if i == submarine.ability.immutable.depth_level then
                        return true
                    end
                end
            end
            return false
        end
        return true
    end,
    loc_vars = function(self, info_queue, card)
        if G.GAME.fish_vars and Sagatro.config.ViewFishProperties then
            info_queue[#info_queue+1] = {set = "Other", key = "sgt_fish_vars"}
        end
        return {vars = {card.ability.extra.chips},
        fish_vars = {
            card.ability.immutable.depth_level,
            self.rarity,
            card.ability.immutable.weight_level,
            card.ability.immutable.depth_range[1],
            card.ability.immutable.depth_range[2],
        }}
    end,
    set_badges = function(self, card, badges)
        badges[#badges+1] = create_badge(localize('ph_20k'), G.C.SGT_SAGADITION, G.C.WHITE, 1 )
    end,
    joker_display_def = function(JokerDisplay)
        return {
            text = {
                { text = "+" },
                { ref_table = "card.joker_display_values", ref_value = "chips", retrigger_type = "mult" }
            },
            text_config = { colour = G.C.CHIPS },
            calc_function = function(card)
                local count = 0
                local chips = card.ability.extra.chips
                local playing_hand = next(G.play.cards)
                for _, playing_card in ipairs(G.hand.cards) do
                    if playing_hand or not playing_card.highlighted then
                        if playing_card.facing and not (playing_card.facing == 'back') and not playing_card.debuff and playing_card:is_suit("Spades") then
                            count = count + JokerDisplay.calculate_card_triggers(playing_card, nil, true)
                        end
                    end
                end
                card.joker_display_values.chips = chips*count
            end,
        }
    end,
}

SMODS.Joker{ -- Pufferfish (72)
    key = "pufferfish",
    name = "Pufferfish",
    artist_credits = {"huycorn"},
    atlas = "20k_miles_under_the_sea",
    saga_group = "20k_miles_under_the_sea",
    pools = {[SAGA_GROUP_POOL["20k"]] = true},
    pos = { x = 0, y = 1 },
    config = {immutable = {depth_level = 1, weight_level = 1, depth_range = {1, 1}}, extra = {xmult = 3}},
    attributes = {"xmult", "debuff"},
    rarity = 2,
    cost = 5,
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
    end,
    in_pool = function(self, args)
        if G.GAME.story_mode then
            local submarine = SMODS.find_card("j_sgt_submarine", true)[1]
            if submarine then
                local i_start, i_end = self.config.immutable.depth_range[1], self.config.immutable.depth_range[2]
                for i = i_start, i_end do
                    if i == submarine.ability.immutable.depth_level then
                        return true
                    end
                end
            end
            return false
        end
        return true
    end,
    loc_vars = function(self, info_queue, card)
        info_queue[#info_queue+1] = G.P_CENTERS.j_sgt_dolphin
        if G.GAME.fish_vars and Sagatro.config.ViewFishProperties then
            info_queue[#info_queue+1] = {set = "Other", key = "sgt_fish_vars"}
        end
        local ret = {vars = {card.ability.extra.xmult},
        fish_vars = {
            card.ability.immutable.depth_level,
            self.rarity,
            card.ability.immutable.weight_level,
            card.ability.immutable.depth_range[1],
            card.ability.immutable.depth_range[2],
        }}
        if Ortalab then
            ret.main_end = {}
            localize{type = "other", key = "sgt_only_joker_area", nodes = ret.main_end, vars = {}}
            ret.main_end = ret.main_end[1]
        end
        return ret
    end,
    set_badges = function(self, card, badges)
        badges[#badges+1] = create_badge(localize('ph_20k'), G.C.SGT_SAGADITION, G.C.WHITE, 1 )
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
        }
    end,
}

SMODS.Joker{ -- White Jellyfish (73)
    key = "white_jellyfish",
    name = "White Jellyfish",
    artist_credits = {"huycorn"},
    atlas = "20k_miles_under_the_sea",
    saga_group = "20k_miles_under_the_sea",
    pools = {[SAGA_GROUP_POOL["20k"]] = true},
    pos = { x = 1, y = 1 },
    config = {immutable = {depth_level = 1, weight_level = 1, depth_range = {1, 1}}, extra = {every = 2, xmult = 2.25, odds = 4}},
    attributes = {"xmult", "hands", "chance"},
    no_pool_flag = "white_jellyfish_pop",
    rarity = 2,
    cost = 6,
    blueprint_compat = true,
    demicoloncompat = true,
    eternal_compat = false,
    perishable_compat = true,
    set_ability = function(self, card, initial, delay_sprites)
        card.ability.wj_remaining = card.ability.extra.every
    end,
    calculate = function(self, card, context)
        if context.joker_main or context.forcetrigger then
            card.ability.wj_remaining = (card.ability.extra.every-1-(G.GAME.hands_played - card.ability.hands_played_at_create))%(card.ability.extra.every+1)
            if context.blueprint then
                if card.ability.wj_remaining == card.ability.extra.every then
                    return {
                        message = localize{type='variable',key='a_xmult',vars={card.ability.extra.xmult}},
                        Xmult_mod = card.ability.extra.xmult
                    }
                end
            else
                if card.ability.wj_remaining == 0 then
                    local eval = function(_card) return (_card.ability.wj_remaining == 0) end
                    juice_card_until(card, eval, true)
                elseif card.ability.wj_remaining == card.ability.extra.every then
                    return {
                        message = localize{type='variable',key='a_xmult',vars={card.ability.extra.xmult}},
                        Xmult_mod = card.ability.extra.xmult
                    }
                end
            end
        end
        if (context.after and not context.blueprint and not context.retrigger_joker
        and card.ability.wj_remaining == card.ability.extra.every) or context.forcetrigger then
            if SMODS.pseudorandom_probability(card, "white_jellyfish_pop", 1, card.ability.extra.odds, "white_jellyfish") or context.forcetrigger then
                Sagatro.self_destruct(card, {no_destruction_context = true})
                G.GAME.pool_flags.white_jellyfish_pop = true
                return {
                    message = localize('k_pop_ex'),
                    colour = G.C.RED,
                    no_retrigger = true
                }
            else
                return {
                    message = localize('k_safe_ex'),
                    colour = G.C.FILTER,
                    no_retrigger = true
                }
            end
        end
    end,
    in_pool = function(self, args)
        if G.GAME.story_mode then
            local submarine = SMODS.find_card("j_sgt_submarine", true)[1]
            if submarine then
                local i_start, i_end = self.config.immutable.depth_range[1], self.config.immutable.depth_range[2]
                for i = i_start, i_end do
                    if i == submarine.ability.immutable.depth_level then
                        return true
                    end
                end
            end
            return false
        end
        return true
    end,
    loc_vars = function(self, info_queue, card)
        local n, d = SMODS.get_probability_vars(card, 1, card.ability.extra.odds, "white_jellyfish")
        if G.GAME.fish_vars and Sagatro.config.ViewFishProperties then
            info_queue[#info_queue+1] = {set = "Other", key = "sgt_fish_vars"}
        end
        return {vars = {card.ability.extra.xmult, card.ability.extra.every+1, n, d,
        localize{type = 'variable', key = (card.ability.wj_remaining == 0 and 'loyalty_active' or 'loyalty_inactive'), vars = {card.ability.wj_remaining or card.ability.extra.every}}},
        fish_vars = {
            card.ability.immutable.depth_level,
            self.rarity,
            card.ability.immutable.weight_level,
            card.ability.immutable.depth_range[1],
            card.ability.immutable.depth_range[2],
        }}
    end,
    set_badges = function(self, card, badges)
        badges[#badges+1] = create_badge(localize('ph_20k'), G.C.SGT_SAGADITION, G.C.WHITE, 1 )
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
                        { ref_table = "card.joker_display_values", ref_value = "x_mult", retrigger_type = "exp" }
                    }
                }
            },
            reminder_text = {
                { text = "(" },
                { ref_table = "card.joker_display_values", ref_value = "loyalty_text" },
                { text = ")" },
            },
            calc_function = function(card)
                local wj_remaining = card.ability.wj_remaining + (next(G.play.cards) and 1 or 0)
                card.joker_display_values.loyalty_text = localize { type = 'variable', key = (wj_remaining % (card.ability.extra.every + 1) == 0 and 'loyalty_active' or 'loyalty_inactive'), vars = { wj_remaining } }
                card.joker_display_values.x_mult = (wj_remaining % (card.ability.extra.every + 1) == 0 and card.ability.extra.xmult or 1)
                card.joker_display_values.odds = localize { type = 'variable', key = "jdis_odds", vars = { SMODS.get_probability_vars(card, 1, card.ability.extra.odds, "white_jellyfish") } }
            end
        }
    end,
}

SMODS.Joker{ -- Red Jellyfish (74)
    key = "red_jellyfish",
    name = "Red Jellyfish",
    artist_credits = {"huycorn"},
    atlas = "20k_miles_under_the_sea",
    saga_group = "20k_miles_under_the_sea",
    pools = {[SAGA_GROUP_POOL["20k"]] = true},
    pos = { x = 2, y = 1 },
    config = {immutable = {depth_level = 1, weight_level = 1, depth_range = {1, 2}}, extra = {every = 2, xmult = 4, odds = 32}},
    attributes = {"xmult", "hands", "chance"},
    yes_pool_flag = "white_jellyfish_pop",
    no_pool_flag = "red_jellyfish_pop",
    rarity = 3,
    cost = 10,
    blueprint_compat = true,
    demicoloncompat = true,
    eternal_compat = false,
    perishable_compat = true,
    set_ability = function(self, card, initial, delay_sprites)
        card.ability.rj_remaining = card.ability.extra.every
    end,
    calculate = function(self, card, context)
        if context.joker_main or context.forcetrigger then
            card.ability.rj_remaining = (card.ability.extra.every-1-(G.GAME.hands_played - card.ability.hands_played_at_create))%(card.ability.extra.every+1)
            if context.blueprint then
                if card.ability.rj_remaining == card.ability.extra.every then
                    return {
                        message = localize{type='variable',key='a_xmult',vars={card.ability.extra.xmult}},
                        Xmult_mod = card.ability.extra.xmult
                    }
                end
            else
                if card.ability.rj_remaining == 0 then
                    local eval = function(_card) return (_card.ability.rj_remaining == 0) end
                    juice_card_until(card, eval, true)
                elseif card.ability.rj_remaining == card.ability.extra.every then
                    return {
                        message = localize{type='variable',key='a_xmult',vars={card.ability.extra.xmult}},
                        Xmult_mod = card.ability.extra.xmult
                    }
                end
            end
        end
        if (context.after and not context.blueprint and not context.retrigger_joker
        and card.ability.rj_remaining == card.ability.extra.every) or context.forcetrigger then
            if SMODS.pseudorandom_probability(card, "red_jellyfish_pop", 1, card.ability.extra.odds, "red_jellyfish") or context.forcetrigger then
                Sagatro.self_destruct(card, {no_destruction_context = true})
                G.GAME.pool_flags.red_jellyfish_pop = true
                return {
                    message = localize('k_pop_ex'),
                    colour = G.C.RED,
                    no_retrigger = true
                }
            else
                return {
                    message = localize('k_safe_ex'),
                    colour = G.C.FILTER,
                    no_retrigger = true
                }
            end
        end
    end,
    in_pool = function(self, args)
        if G.GAME.story_mode then
            local submarine = SMODS.find_card("j_sgt_submarine", true)[1]
            if submarine then
                local i_start, i_end = self.config.immutable.depth_range[1], self.config.immutable.depth_range[2]
                for i = i_start, i_end do
                    if i == submarine.ability.immutable.depth_level then
                        return true
                    end
                end
            end
            return false
        end
        return true
    end,
    loc_vars = function(self, info_queue, card)
        local n, d = SMODS.get_probability_vars(card, 1, card.ability.extra.odds, "red_jellyfish")
        if G.GAME.fish_vars and Sagatro.config.ViewFishProperties then
            info_queue[#info_queue+1] = {set = "Other", key = "sgt_fish_vars"}
        end
        return {vars = {card.ability.extra.xmult, card.ability.extra.every+1, n, d,
        localize{type = 'variable', key = (card.ability.rj_remaining == 0 and 'loyalty_active' or 'loyalty_inactive'), vars = {card.ability.rj_remaining or card.ability.extra.every}}},
        fish_vars = {
            card.ability.immutable.depth_level,
            self.rarity,
            card.ability.immutable.weight_level,
            card.ability.immutable.depth_range[1],
            card.ability.immutable.depth_range[2],
        }}
    end,
    set_badges = function(self, card, badges)
        badges[#badges+1] = create_badge(localize('ph_20k'), G.C.SGT_SAGADITION, G.C.WHITE, 1 )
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
                        { ref_table = "card.joker_display_values", ref_value = "x_mult", retrigger_type = "exp" }
                    }
                }
            },
            reminder_text = {
                { text = "(" },
                { ref_table = "card.joker_display_values", ref_value = "loyalty_text" },
                { text = ")" },
            },
            calc_function = function(card)
                local rj_remaining = card.ability.rj_remaining + (next(G.play.cards) and 1 or 0)
                card.joker_display_values.loyalty_text = localize { type = 'variable', key = (rj_remaining % (card.ability.extra.every + 1) == 0 and 'loyalty_active' or 'loyalty_inactive'), vars = { rj_remaining } }
                card.joker_display_values.x_mult = (rj_remaining % (card.ability.extra.every + 1) == 0 and card.ability.extra.xmult or 1)
                card.joker_display_values.odds = localize { type = 'variable', key = "jdis_odds", vars = { SMODS.get_probability_vars(card, 1, card.ability.extra.odds, "red_jellyfish") } }
            end
        }
    end,
}

SMODS.Joker{ -- Queen Jellyfish (75)
    key = "queen_jellyfish",
    name = "Queen Jellyfish",
    artist_credits = {"huycorn"},
    atlas = "20k_miles_under_the_sea",
    saga_group = "20k_miles_under_the_sea",
    pools = {[SAGA_GROUP_POOL["20k"]] = true},
    pos = { x = 3, y = 1 },
    config = {immutable = {depth_level = 1, weight_level = 1, depth_range = {1, 3}}, extra = {every = 2, e_mult = 1.25, odds = 256}},
    attributes = {"emult", "hands", "chance"},
    yes_pool_flag = "red_jellyfish_pop",
    rarity = "sgt_obscure",
    cost = 15,
    blueprint_compat = true,
    demicoloncompat = true,
    eternal_compat = false,
    perishable_compat = true,
    set_ability = function(self, card, initial, delay_sprites)
        card.ability.qj_remaining = card.ability.extra.every
    end,
    calculate = function(self, card, context)
        if context.joker_main or context.forcetrigger then
            card.ability.qj_remaining = (card.ability.extra.every-1-(G.GAME.hands_played - card.ability.hands_played_at_create))%(card.ability.extra.every+1)
            if context.blueprint then
                if card.ability.qj_remaining == card.ability.extra.every then
                    return {
                        sgt_e_mult = card.ability.extra.e_mult
                    }
                end
            else
                if card.ability.qj_remaining == 0 then
                    local eval = function(_card) return (_card.ability.qj_remaining == 0) end
                    juice_card_until(card, eval, true)
                elseif card.ability.qj_remaining == card.ability.extra.every then
                    return {
                        sgt_e_mult = card.ability.extra.e_mult
                    }
                end
            end
        end
        if (context.after and not context.blueprint and not context.retrigger_joker
        and card.ability.qj_remaining == card.ability.extra.every) or context.forcetrigger then
            if SMODS.pseudorandom_probability(card, "queen_jellyfish_pop", 1, card.ability.extra.odds, "queen_jellyfish") or context.forcetrigger then
                Sagatro.self_destruct(card, {no_destruction_context = true})
                return {
                    message = localize('k_pop_ex'),
                    colour = G.C.RED,
                    no_retrigger = true
                }
            else
                return {
                    message = localize('k_safe_ex'),
                    colour = G.C.FILTER,
                    no_retrigger = true
                }
            end
        end
    end,
    in_pool = function(self, args)
        if G.GAME.story_mode then
            local submarine = SMODS.find_card("j_sgt_submarine", true)[1]
            if submarine then
                local i_start, i_end = self.config.immutable.depth_range[1], self.config.immutable.depth_range[2]
                for i = i_start, i_end do
                    if i == submarine.ability.immutable.depth_level then
                        return true
                    end
                end
            end
            return false
        end
        return true
    end,
    loc_vars = function(self, info_queue, card)
        local n, d = SMODS.get_probability_vars(card, 1, card.ability.extra.odds, "queen_jellyfish")
        if G.GAME.fish_vars and Sagatro.config.ViewFishProperties then
            info_queue[#info_queue+1] = {set = "Other", key = "sgt_fish_vars"}
        end
        return {vars = {card.ability.extra.e_mult, card.ability.extra.every+1, n, d,
        localize{type = 'variable', key = (card.ability.qj_remaining == 0 and 'loyalty_active' or 'loyalty_inactive'), vars = {card.ability.qj_remaining or card.ability.extra.every}}},
        fish_vars = {
            card.ability.immutable.depth_level,
            self.rarity,
            card.ability.immutable.weight_level,
            card.ability.immutable.depth_range[1],
            card.ability.immutable.depth_range[2],
        }}
    end,
    set_badges = function(self, card, badges)
        badges[#badges+1] = create_badge(localize('ph_20k'), G.C.SGT_SAGADITION, G.C.WHITE, 1 )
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
                        { text = "^" },
                        { ref_table = "card.joker_display_values", ref_value = "e_mult", retrigger_type = "exp" }
                    },
                    border_colour = G.C.DARK_EDITION
                }
            },
            reminder_text = {
                { text = "(" },
                { ref_table = "card.joker_display_values", ref_value = "loyalty_text" },
                { text = ")" },
            },
            calc_function = function(card)
                local qj_remaining = card.ability.qj_remaining + (next(G.play.cards) and 1 or 0)
                card.joker_display_values.loyalty_text = localize { type = 'variable', key = (qj_remaining % (card.ability.extra.every + 1) == 0 and 'loyalty_active' or 'loyalty_inactive'), vars = { qj_remaining } }
                card.joker_display_values.e_mult = (qj_remaining % (card.ability.extra.every + 1) == 0 and card.ability.extra.e_mult or 1)
                local n, d = SMODS.get_probability_vars(card, 1, card.ability.extra.odds)
                card.joker_display_values.odds = localize { type = 'variable', key = "jdis_odds", vars = { SMODS.get_probability_vars(card, 1, card.ability.extra.odds, "queen_jellyfish") } }
            end
        }
    end,
}

SMODS.Joker{ -- Mandarin Fish (76)
    key = "mandarin_fish",
    name = "Mandarin Fish",
    artist_credits = {"kazumi"},
    atlas = "20k_miles_under_the_sea",
    saga_group = "20k_miles_under_the_sea",
    pools = {[SAGA_GROUP_POOL["20k"]] = true},
    pos = { x = 4, y = 1 },
    config = {immutable = {depth_level = 1, weight_level = 1, depth_range = {1, 1}}, extra = {money = 75}},
    attributes = {"economy"},
    no_pool_flag = "mandarin_fish_extinct",
    rarity = 3,
    cost = 7,
    blueprint_compat = false,
    demicoloncompat = false,
    eternal_compat = false,
    perishable_compat = false,
    add_to_deck = function(self, card, from_debuff)
        delay(0.06*G.SETTINGS.GAMESPEED)
        ease_dollars(card.ability.extra.money, true)
        delay(0.06*G.SETTINGS.GAMESPEED)
        local extinct_text = function()
            card_eval_status_text(card, 'extra', nil, 1, nil, {message = localize('k_extinct_ex'), sound = "tarot1", volume = 1, instant = true})
            G.GAME.pool_flags.mandarin_fish_extinct = true
        end
        Sagatro.self_destruct(card, {no_sound = true}, extinct_text)
    end,
    in_pool = function(self, args)
        if G.GAME.story_mode then
            local submarine = SMODS.find_card("j_sgt_submarine", true)[1]
            if submarine then
                local i_start, i_end = self.config.immutable.depth_range[1], self.config.immutable.depth_range[2]
                for i = i_start, i_end do
                    if i == submarine.ability.immutable.depth_level then
                        return true
                    end
                end
            end
            return false
        end
        return true
    end,
    loc_vars = function(self, info_queue, card)
        if G.GAME.fish_vars and Sagatro.config.ViewFishProperties then
            info_queue[#info_queue+1] = {set = "Other", key = "sgt_fish_vars"}
        end
        return {vars = {card.ability.extra.money},
        fish_vars = {
            card.ability.immutable.depth_level,
            self.rarity,
            card.ability.immutable.weight_level,
            card.ability.immutable.depth_range[1],
            card.ability.immutable.depth_range[2],
        }}
    end,
    set_badges = function(self, card, badges)
        badges[#badges+1] = create_badge(localize('ph_20k'), G.C.SGT_SAGADITION, G.C.WHITE, 1 )
    end,
    joker_display_def = function(JokerDisplay)
        return {
            text = {
                { text = localize("k_self_destruct"), colour = G.C.RED },
            },
        }
    end,
}

SMODS.Joker{ -- Sugpo Prawn (77)
    key = "prawn",
    name = "Sugpo Prawn",
    artist_credits = {"amy"},
    atlas = "20k_miles_under_the_sea",
    saga_group = "20k_miles_under_the_sea",
    pools = {[SAGA_GROUP_POOL["20k"]] = true, [SAGA_GROUP_POOL["common_fish"]] = true},
    pos = { x = 0, y = 2 },
    config = {immutable = {depth_level = 1, weight_level = 1, depth_range = {1, 1}}, extra = {money = 1}},
    attributes = {"economy", "suit", "diamonds"},
    rarity = 1,
    cost = 5,
    blueprint_compat = true,
    demicoloncompat = true,
    eternal_compat = false,
    perishable_compat = true,
    calculate = function(self, card, context)
        if (context.end_of_round and context.individual and context.cardarea == G.hand) and not context.forcetrigger then
            if context.other_card:is_suit("Diamonds") then
                return {
                    dollars = card.ability.extra.money,
                    card = card
                }
            end
        end
        if context.forcetrigger then
            ease_dollars(card.ability.extra.money)
            G.GAME.dollar_buffer = (G.GAME.dollar_buffer or 0) + card.ability.extra.money
            if not (Talisman and Talisman.config_file.disable_anims) then G.E_MANAGER:add_event(Event({func = (function() G.GAME.dollar_buffer = 0; return true end)})) else G.GAME.dollar_buffer = 0 end
        end
    end,
    in_pool = function(self, args)
        if G.GAME.story_mode then
            local submarine = SMODS.find_card("j_sgt_submarine", true)[1]
            if submarine then
                local i_start, i_end = self.config.immutable.depth_range[1], self.config.immutable.depth_range[2]
                for i = i_start, i_end do
                    if i == submarine.ability.immutable.depth_level then
                        return true
                    end
                end
            end
            return false
        end
        return true
    end,
    loc_vars = function(self, info_queue, card)
        if G.GAME.fish_vars and Sagatro.config.ViewFishProperties then
            info_queue[#info_queue+1] = {set = "Other", key = "sgt_fish_vars"}
        end
        return {vars = {card.ability.extra.money},
        fish_vars = {
            card.ability.immutable.depth_level,
            self.rarity,
            card.ability.immutable.weight_level,
            card.ability.immutable.depth_range[1],
            card.ability.immutable.depth_range[2],
        }}
    end,
    set_badges = function(self, card, badges)
        badges[#badges+1] = create_badge(localize('ph_20k'), G.C.SGT_SAGADITION, G.C.WHITE, 1 )
    end,
    joker_display_def = function(JokerDisplay)
        return {
            text = {
                { text = "+$" },
                { ref_table = "card.joker_display_values", ref_value = "dollars", retrigger_type = "mult" }
            },
            text_config = { colour = G.C.GOLD },
            reminder_text = {
                { ref_table = "card.joker_display_values", ref_value = "localized_text" },
            },
            calc_function = function(card)
                local count = 0
                local dollars = card.ability.extra.money
                local playing_hand = next(G.play.cards)
                for _, playing_card in ipairs(G.hand.cards) do
                    if playing_hand or not playing_card.highlighted then
                        if playing_card.facing and not (playing_card.facing == 'back') and not playing_card.debuff and playing_card:is_suit("Diamonds") then
                            count = count + JokerDisplay.calculate_card_triggers(playing_card, nil, true)
                        end
                    end
                end
                card.joker_display_values.dollars = dollars*count
                card.joker_display_values.localized_text = "(" .. localize("k_round") .. ")"
            end,
        }
    end,
}

SMODS.Joker{ -- Starfish (78)
    key = "starfish",
    name = "Starfish",
    artist_credits = {"huycorn"},
    atlas = "20k_miles_under_the_sea",
    saga_group = "20k_miles_under_the_sea",
    pools = {[SAGA_GROUP_POOL["20k"]] = true, [SAGA_GROUP_POOL["common_fish"]] = true},
    pos = { x = 4, y = 5 },
    config = {immutable = {depth_level = 1, weight_level = 1, depth_range = {1, 1}}, extra = {chips = 15}},
    attributes = {"chips", "rank", "five", "full_deck"},
    rarity = 1,
    cost = 4,
    blueprint_compat = true,
    demicoloncompat = true,
    eternal_compat = false,
    perishable_compat = true,
    update = function(self, card, dt)
        card.ability.five_tally = 0
        for _, v in ipairs(G.playing_cards or {}) do
            if v:get_id() == 5 then
                card.ability.five_tally = card.ability.five_tally + 1
            end
        end
    end,
    calculate = function(self, card, context)
        if (context.joker_main or context.forcetrigger) and card.ability.five_tally > 0 then
            return {
                chip_mod = card.ability.extra.chips*card.ability.five_tally,
                message = localize{type = 'variable', key = 'a_chips', vars = {card.ability.extra.chips*card.ability.five_tally}}
            }
        end
    end,
    in_pool = function(self, args)
        if G.GAME.story_mode then
            local submarine = SMODS.find_card("j_sgt_submarine", true)[1]
            if submarine then
                local i_start, i_end = self.config.immutable.depth_range[1], self.config.immutable.depth_range[2]
                for i = i_start, i_end do
                    if i == submarine.ability.immutable.depth_level then
                        return true
                    end
                end
            end
            return false
        end
        return true
    end,
    loc_vars = function(self, info_queue, card)
        if G.GAME.fish_vars and Sagatro.config.ViewFishProperties then
            info_queue[#info_queue+1] = {set = "Other", key = "sgt_fish_vars"}
        end
        return {vars = {card.ability.extra.chips*(card.ability.five_tally or 0), card.ability.extra.chips},
        fish_vars = {
            card.ability.immutable.depth_level,
            self.rarity,
            card.ability.immutable.weight_level,
            card.ability.immutable.depth_range[1],
            card.ability.immutable.depth_range[2],
        }}
    end,
    set_badges = function(self, card, badges)
        badges[#badges+1] = create_badge(localize('ph_20k'), G.C.SGT_SAGADITION, G.C.WHITE, 1 )
    end,
    joker_display_def = function(JokerDisplay)
        return {
            text = {
                { text = "+" },
                { ref_table = "card.joker_display_values", ref_value = "chips", retrigger_type = "mult" }
            },
            text_config = { colour = G.C.CHIPS },
            calc_function = function(card)
                card.joker_display_values.chips = card.ability.extra.chips*(card.ability.five_tally or 0)
            end,
        }
    end,
}

SMODS.Joker{ -- Hermit Crab (79)
    key = "hermit_crab",
    name = "Hermit Crab",
    artist_credits = {"huycorn"},
    atlas = "20k_miles_under_the_sea",
    saga_group = "20k_miles_under_the_sea",
    pools = {[SAGA_GROUP_POOL["20k"]] = true, [SAGA_GROUP_POOL["common_fish"]] = true},
    pos = { x = 2, y = 6 },
    config = {immutable = {depth_level = 1, weight_level = 1, depth_range = {1, 1}}, extra = {mult = 16}, type = "Full House"},
    attributes = {"mult", "hand_type"},
    rarity = 1,
    cost = 4,
    blueprint_compat = true,
    demicoloncompat = true,
    eternal_compat = false,
    perishable_compat = true,
    calculate = function(self, card, context)
        if (context.joker_main and next(context.poker_hands[card.ability.type])) or context.forcetrigger then
            return {
                mult_mod = card.ability.extra.mult,
                message = localize{type = 'variable', key = 'a_mult', vars = {card.ability.extra.mult}}
            }
        end
    end,
    in_pool = function(self, args)
        if G.GAME.story_mode then
            local submarine = SMODS.find_card("j_sgt_submarine", true)[1]
            if submarine then
                local i_start, i_end = self.config.immutable.depth_range[1], self.config.immutable.depth_range[2]
                for i = i_start, i_end do
                    if i == submarine.ability.immutable.depth_level then
                        return true
                    end
                end
            end
            return false
        end
        return true
    end,
    loc_vars = function(self, info_queue, card)
        if G.GAME.fish_vars and Sagatro.config.ViewFishProperties then
            info_queue[#info_queue+1] = {set = "Other", key = "sgt_fish_vars"}
        end
        return {vars = {card.ability.extra.mult, localize(card.ability.type, 'poker_hands')},
        fish_vars = {
            card.ability.immutable.depth_level,
            self.rarity,
            card.ability.immutable.weight_level,
            card.ability.immutable.depth_range[1],
            card.ability.immutable.depth_range[2],
        }}
    end,
    set_badges = function(self, card, badges)
        badges[#badges+1] = create_badge(localize('ph_20k'), G.C.SGT_SAGADITION, G.C.WHITE, 1 )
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
                local _, poker_hands, _ = JokerDisplay.evaluate_hand()
                if poker_hands[card.ability.type] and next(poker_hands[card.ability.type]) then
                    mult = card.ability.extra.mult
                end
                card.joker_display_values.mult = mult
                card.joker_display_values.localized_text = localize(card.ability.type, 'poker_hands')
            end
        }
    end,
}

SMODS.Joker{ -- Seahorse (80)
    key = "seahorse",
    name = "Seahorse",
    artist_credits = {"huycorn"},
    atlas = "20k_miles_under_the_sea",
    saga_group = "20k_miles_under_the_sea",
    pools = {[SAGA_GROUP_POOL["20k"]] = true, [SAGA_GROUP_POOL["common_fish"]] = true},
    pos = { x = 6, y = 6 },
    config = {immutable = {depth_level = 1, weight_level = 1, depth_range = {1, 1}}, extra = {odds = 3}},
    attributes = {"rank", "eight", "tarot", "generation", "chance"},
    rarity = 1,
    cost = 5,
    blueprint_compat = true,
    demicoloncompat = true,
    eternal_compat = false,
    perishable_compat = true,
    calculate = function(self, card, context)
        if (context.individual and context.cardarea == G.play) or context.forcetrigger then
            if #G.consumeables.cards + G.GAME.consumeable_buffer < G.consumeables.config.card_limit or context.forcetrigger then
                if ((context.other_card:get_id() == 8) and (SMODS.pseudorandom_probability(card, 'seahorse', 1, card.ability.extra.odds)))
                or context.forcetrigger then
                    if not context.forcetrigger then G.GAME.consumeable_buffer = G.GAME.consumeable_buffer + 1 end
                    return {
                        extra = {focus = card, message = localize{type = 'name_text', set = "Tarot", key = "c_strength", nodes = {}},
                        func = function()
                            G.E_MANAGER:add_event(Event({
                                trigger = 'before',
                                delay = 0.0,
                                func = (function()
                                        assert(SMODS.add_card({
                                            set = "Tarot",
                                            key = "c_strength",
                                        }))
                                        G.GAME.consumeable_buffer = 0
                                    return true
                                end)}))
                        end},
                        colour = G.C.SECONDARY_SET.Tarot,
                        card = card
                    }
                end
            end
        end
    end,
    in_pool = function(self, args)
        if G.GAME.story_mode then
            local submarine = SMODS.find_card("j_sgt_submarine", true)[1]
            if submarine then
                local i_start, i_end = self.config.immutable.depth_range[1], self.config.immutable.depth_range[2]
                for i = i_start, i_end do
                    if i == submarine.ability.immutable.depth_level then
                        return true
                    end
                end
            end
            return false
        end
        return true
    end,
    loc_vars = function(self, info_queue, card)
        info_queue[#info_queue+1] = G.P_CENTERS.c_strength
        if G.GAME.fish_vars and Sagatro.config.ViewFishProperties then
            info_queue[#info_queue+1] = {set = "Other", key = "sgt_fish_vars"}
        end
        local n, d = SMODS.get_probability_vars(card, 1, card.ability.extra.odds, "seahorse")
        return {vars = {n, d, localize{type = 'name_text', set = "Tarot", key = "c_strength", nodes = {}}},
        fish_vars = {
            card.ability.immutable.depth_level,
            self.rarity,
            card.ability.immutable.weight_level,
            card.ability.immutable.depth_range[1],
            card.ability.immutable.depth_range[2],
        }}
    end,
    set_badges = function(self, card, badges)
        badges[#badges+1] = create_badge(localize('ph_20k'), G.C.SGT_SAGADITION, G.C.WHITE, 1 )
    end,
    joker_display_def = function(JokerDisplay)
        return {
            text = {
                { text = "+" },
                { ref_table = "card.joker_display_values", ref_value = "count" },
            },
            text_config = { colour = G.C.SECONDARY_SET.Tarot },
            extra = {
                {
                    { text = "(" },
                    { ref_table = "card.joker_display_values", ref_value = "odds" },
                    { text = ")" },
                }
            },
            extra_config = { colour = G.C.GREEN, scale = 0.3 },
            calc_function = function(card)
                local count = 0
                local text, _, scoring_hand = JokerDisplay.evaluate_hand()
                if text ~= 'Unknown' then
                    for _, scoring_card in pairs(scoring_hand) do
                        if scoring_card:get_id() and scoring_card:get_id() == 8 then
                            count = count +
                                JokerDisplay.calculate_card_triggers(scoring_card, scoring_hand)
                        end
                    end
                end
                local slots_left = math.max(G.consumeables.config.card_limit - #G.consumeables.cards, 0)
                card.joker_display_values.count = math.min(slots_left, count*JokerDisplay.calculate_joker_triggers(card))
                local numerator, denominator = SMODS.get_probability_vars(card, 1, card.ability.extra.odds, "seahorse")
                card.joker_display_values.odds = localize { type = 'variable', key = "jdis_odds", vars = { numerator, denominator } }
            end
        }
    end,
}

SMODS.Joker{ -- John Dory (81)
    key = "john_dory",
    name = "John Dory",
    artist_credits = {"huycorn"},
    atlas = "20k_miles_under_the_sea",
    saga_group = "20k_miles_under_the_sea",
    pools = {[SAGA_GROUP_POOL["20k"]] = true},
    pos = { x = 6, y = 3 },
    config = {immutable = {depth_level = 1, weight_level = 1, depth_range = {1, 1}}, extra = {money = 4}},
    attributes = {"retrigger", "economy", "rank", "jack", "suit", "diamonds"},
    rarity = 3,
    cost = 8,
    blueprint_compat = true,
    demicoloncompat = true,
    eternal_compat = false,
    perishable_compat = true,
    calculate = function(self, card, context)
        if ((context.individual or context.repetition) and context.cardarea == G.play) and not context.forcetrigger then
            if (context.other_card:is_suit("Diamonds") and context.other_card:get_id() == 11) then
                if context.repetition then
                    return {
                        message = localize("k_again_ex"),
                        repetitions = 1,
                        card = card,
                    }
                end
                if context.individual then
                    G.GAME.dollar_buffer = (G.GAME.dollar_buffer or 0) + card.ability.extra.money
                    if not (Talisman and Talisman.config_file.disable_anims) then G.E_MANAGER:add_event(Event({func = (function() G.GAME.dollar_buffer = 0; return true end)})) else G.GAME.dollar_buffer = 0 end
                    return {
                        dollars = card.ability.extra.money,
                        card = context.forcetrigger and card
                    }
                end
            end
        end
        if context.forcetrigger then
            ease_dollars(card.ability.extra.money)
            G.GAME.dollar_buffer = (G.GAME.dollar_buffer or 0) + card.ability.extra.money
            if not (Talisman and Talisman.config_file.disable_anims) then G.E_MANAGER:add_event(Event({func = (function() G.GAME.dollar_buffer = 0; return true end)})) else G.GAME.dollar_buffer = 0 end
        end
    end,
    in_pool = function(self, args)
        if G.GAME.story_mode then
            local submarine = SMODS.find_card("j_sgt_submarine", true)[1]
            if submarine then
                local i_start, i_end = self.config.immutable.depth_range[1], self.config.immutable.depth_range[2]
                for i = i_start, i_end do
                    if i == submarine.ability.immutable.depth_level then
                        return true
                    end
                end
            end
            return false
        end
        return true
    end,
    loc_vars = function(self, info_queue, card)
        if G.GAME.fish_vars and Sagatro.config.ViewFishProperties then
            info_queue[#info_queue+1] = {set = "Other", key = "sgt_fish_vars"}
        end
        return {vars = {card.ability.extra.money, localize("Jack", 'ranks'), localize("Diamonds", 'suits_plural')},
        fish_vars = {
            card.ability.immutable.depth_level,
            self.rarity,
            card.ability.immutable.weight_level,
            card.ability.immutable.depth_range[1],
            card.ability.immutable.depth_range[2],
        }}
    end,
    set_badges = function(self, card, badges)
        badges[#badges+1] = create_badge(localize('ph_20k'), G.C.SGT_SAGADITION, G.C.WHITE, 1 )
    end,
    joker_display_def = function(JokerDisplay)
        return {
            text = {
                { text = "+$", colour = G.C.GOLD },
                { ref_table = "card.joker_display_values", ref_value = "money", retrigger_type = "mult", colour = G.C.GOLD },
            },
            reminder_text = {
                { text = "(" },
                { ref_table = "card.joker_display_values", ref_value = "john_dory_card", colour = G.C.FILTER },
                { text = ")" },
            },
            calc_function = function(card)
                local count = 0
                local text, _, scoring_hand = JokerDisplay.evaluate_hand()
                if text ~= 'Unknown' then
                    for _, scoring_card in pairs(scoring_hand) do
                        if scoring_card:is_suit("Diamonds") and scoring_card:get_id() == 11 then
                            count = count + JokerDisplay.calculate_card_triggers(scoring_card, scoring_hand)
                        end
                    end
                end
                card.joker_display_values.money = card.ability.extra.money * count
                card.joker_display_values.john_dory_card = localize { type = 'variable', key = "jdis_rank_of_suit", vars = { localize("Jack", 'ranks'), localize("Diamonds", 'suits_plural') } }
            end,
            retrigger_function = function(playing_card, scoring_hand, held_in_hand, joker_card)
                if held_in_hand then return 0 end
                return (playing_card:is_suit("Diamonds") and playing_card:get_id() == 11)
                and JokerDisplay.calculate_joker_triggers(joker_card) or 0
            end,
        }
    end,
}

SMODS.Joker{ -- Stonefish (82)
    key = "stonefish",
    name = "Stonefish",
    artist_credits = {"huycorn"},
    atlas = "20k_miles_under_the_sea",
    saga_group = "20k_miles_under_the_sea",
    pools = {[SAGA_GROUP_POOL["20k"]] = true},
    pos = { x = 0, y = 4 },
    config = {immutable = {depth_level = 1, weight_level = 1, depth_range = {1, 2}}},
    attributes = {"modify_card", "enhancements", "face"},
    rarity = 2,
    cost = 6,
    blueprint_compat = false,
    demicoloncompat = true,
    eternal_compat = false,
    perishable_compat = true,
    calculate = function(self, card, context)
        if context.before and not context.blueprint and not context.retrigger_joker then
            local faces = {}
            for _, v in ipairs(context.scoring_hand) do
                if v:is_face() then
                    faces[#faces+1] = v
                    v:set_ability(G.P_CENTERS.m_stone, nil, true)
                    G.E_MANAGER:add_event(Event({
                        func = function()
                            v:juice_up()
                            return true
                        end
                    }))
                end
            end
            if #faces > 0 then
                return {
                    message = localize('k_petrified_ex'),
                    colour = G.C.FILTER,
                    card = card,
                }
            end
        end
        if context.forcetrigger then
            if context.scoring_hand then
                for k, v in ipairs(context.scoring_hand) do
                    if v:is_face() then
                        v:set_ability(G.P_CENTERS.m_stone, nil, true)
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
            elseif G and G.hand and #G.hand.highlighted > 0 then
                for k, v in ipairs(G.hand.highlighted) do
                    if v:is_face() then
                        v:set_ability(G.P_CENTERS.m_stone, nil, true)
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
        end
    end,
    in_pool = function(self, args)
        if G.GAME.story_mode then
            local submarine = SMODS.find_card("j_sgt_submarine", true)[1]
            if submarine then
                local i_start, i_end = self.config.immutable.depth_range[1], self.config.immutable.depth_range[2]
                for i = i_start, i_end do
                    if i == submarine.ability.immutable.depth_level then
                        return true
                    end
                end
            end
            return false
        end
        return true
    end,
    loc_vars = function(self, info_queue, card)
        info_queue[#info_queue+1] = G.P_CENTERS.m_stone
        if G.GAME.fish_vars and Sagatro.config.ViewFishProperties then
            info_queue[#info_queue+1] = {set = "Other", key = "sgt_fish_vars"}
        end
        return {
            fish_vars = {
                card.ability.immutable.depth_level,
                self.rarity,
                card.ability.immutable.weight_level,
                card.ability.immutable.depth_range[1],
                card.ability.immutable.depth_range[2],
            }
        }
    end,
    set_badges = function(self, card, badges)
        badges[#badges+1] = create_badge(localize('ph_20k'), G.C.SGT_SAGADITION, G.C.WHITE, 1 )
    end,
}

SMODS.Joker{ -- Barracuda (83)
    key = "barracuda",
    name = "Barracuda",
    artist_credits = {"huycorn"},
    atlas = "20k_miles_under_the_sea",
    saga_group = "20k_miles_under_the_sea",
    pools = {[SAGA_GROUP_POOL["20k"]] = true},
    pos = { x = 5, y = 1 },
    config = {immutable = {depth_level = 1, weight_level = 2, depth_range = {1, 1}, target_offset = 1, no_fish_effect = true}, extra = {mult = 0, mult_mod = 10}},
    attributes = {"mult", "destroy_card"},
    rarity = 2,
    cost = 6,
    blueprint_compat = true,
    demicoloncompat = true,
    eternal_compat = false,
    perishable_compat = false,
    set_ability = function(self, card, initial, delay_sprites)
        if not G.GAME.story_mode or (G.STAGE == G.STAGES.MAIN_MENU and not Sagatro.config.DisableOtherJokers) then
            card.ability.extra.mult = 10
        end
    end,
    calculate = function(self, card, context)
        if context.setting_blind and not card.getting_sliced and not context.forcetrigger
        and not context.blueprint and not context.retrigger_joker then
            if card.area == G.consumeables then return end
            local pos = Sagatro.get_pos(card)
            local joker = nil
            if pos then joker = G.jokers.cards[pos+card.ability.immutable.target_offset] end
            if joker and not card.getting_sliced
            and not SMODS.is_eternal(joker, card) and not joker.getting_sliced
            and joker.ability.immutable and joker.ability.immutable.weight_level
            and joker.ability.immutable.weight_level < card.ability.immutable.weight_level then
                local eaten_fish = joker
                eaten_fish.getting_sliced = true
                G.GAME.joker_buffer = G.GAME.joker_buffer - 1
                G.E_MANAGER:add_event(Event({func = function()
                    G.GAME.joker_buffer = 0
                    card:juice_up(0.8, 0.8)
                    eaten_fish:start_dissolve({G.C.RED}, true, 1.6)
                    play_sound('sgt_swallow', 0.96+math.random()*0.08, 0.7)
                return true end }))
                SMODS.scale_card(card, {
                    ref_table = card.ability.extra,
                    ref_value = "mult",
                    scalar_value = "mult_mod",
                    scaling_message = {
                        message = localize{type = 'variable', key = 'a_mult', vars = {card.ability.extra.mult+card.ability.extra.mult_mod}},
                        colour = G.C.RED,
                        no_juice = true
                    }
                })
                return nil, true
            end
        end
        if (context.joker_main and to_big(card.ability.extra.mult) > to_big(0)) or context.forcetrigger then
            if context.forcetrigger then
                SMODS.scale_card(card, {
                    ref_table = card.ability.extra,
                    ref_value = "mult",
                    scalar_value = "mult_mod",
                    no_message = true
                })
            end
            return {
                mult_mod = card.ability.extra.mult,
                message = localize{type = 'variable', key = 'a_mult', vars = {card.ability.extra.mult}}
            }
        end
    end,
    in_pool = function(self, args)
        if G.GAME.story_mode then
            local submarine = SMODS.find_card("j_sgt_submarine", true)[1]
            if submarine then
                local i_start, i_end = self.config.immutable.depth_range[1], self.config.immutable.depth_range[2]
                for i = i_start, i_end do
                    if i == submarine.ability.immutable.depth_level then
                        return true
                    end
                end
            end
            return false
        end
        return true
    end,
    loc_vars = function(self, info_queue, card)
        if G.GAME.fish_vars and Sagatro.config.ViewFishProperties then
            info_queue[#info_queue+1] = {set = "Other", key = "sgt_fish_vars"}
        end
        return {vars = {card.ability.extra.mult, card.ability.extra.mult_mod},
        fish_vars = {
            card.ability.immutable.depth_level,
            self.rarity,
            card.ability.immutable.weight_level,
            card.ability.immutable.depth_range[1],
            card.ability.immutable.depth_range[2],
        }}
    end,
    set_badges = function(self, card, badges)
        badges[#badges+1] = create_badge(localize('ph_20k'), G.C.SGT_SAGADITION, G.C.WHITE, 1 )
    end,
    joker_display_def = function(JokerDisplay)
        return {
            text = {
                { text = "+" },
                { ref_table = "card.ability.extra", ref_value = "mult", retrigger_type = "mult" }
            },
            text_config = { colour = G.C.MULT },
        }
    end,
}

SMODS.Joker{ -- Mahi-mahi (84)
    key = "mahimahi",
    name = "Mahi-mahi",
    artist_credits = {"huycorn"},
    atlas = "20k_miles_under_the_sea",
    saga_group = "20k_miles_under_the_sea",
    pools = {[SAGA_GROUP_POOL["20k"]] = true},
    pos = { x = 4, y = 8 },
    config = {immutable = {depth_level = 2, weight_level = 2, depth_range = {1, 2}, target_offset = -1}, extra = {h_mult = 8}},
    attributes = {"mult", "rank"},
    rarity = 2,
    cost = 7,
    blueprint_compat = true,
    demicoloncompat = true,
    eternal_compat = false,
    perishable_compat = true,
    calculate = function(self, card, context)
        if context.before and not context.blueprint and not context.retrigger_joker then
            card.triggered = nil
            local played_ranks, held_in_hand_ranks = {}, {}
            for _, v in ipairs(context.full_hand) do
                if not SMODS.has_no_rank(v) then
                    played_ranks[v.base.value] = (played_ranks[v.base.value] or 0) + 1
                end
            end
            for _, v in ipairs(G.hand.cards) do
                if not SMODS.has_no_rank(v) then
                    held_in_hand_ranks[v.base.value] = (held_in_hand_ranks[v.base.value] or 0) + 1
                end
            end
            for k, _ in pairs(played_ranks) do
                if held_in_hand_ranks[k] then card.triggered = true break end
            end
        end
        if context.individual and context.cardarea == G.hand and not context.end_of_round and card.triggered then
            if context.other_card.debuff then
                return {
                    message = localize('k_debuffed'),
                    colour = G.C.RED,
                    card = card,
                }
            else
                return {
                    h_mult = card.ability.extra.h_mult,
                    card = card,
                }
            end
        end
    end,
    in_pool = function(self, args)
        if G.GAME.story_mode then
            local submarine = SMODS.find_card("j_sgt_submarine", true)[1]
            if submarine then
                local i_start, i_end = self.config.immutable.depth_range[1], self.config.immutable.depth_range[2]
                for i = i_start, i_end do
                    if i == submarine.ability.immutable.depth_level then
                        return true
                    end
                end
            end
            return false
        end
        return true
    end,
    loc_vars = function(self, info_queue, card)
        Sagatro.fish_loc_vars(info_queue, card)
        if G.GAME.fish_vars and Sagatro.config.ViewFishProperties then
            info_queue[#info_queue+1] = {set = "Other", key = "sgt_fish_vars"}
        end
        return {vars = {card.ability.extra.h_mult},
        fish_vars = {
            card.ability.immutable.depth_level,
            self.rarity,
            card.ability.immutable.weight_level,
            card.ability.immutable.depth_range[1],
            card.ability.immutable.depth_range[2],
        }}
    end,
    set_badges = function(self, card, badges)
        badges[#badges+1] = create_badge(localize('ph_20k'), G.C.SGT_SAGADITION, G.C.WHITE, 1 )
    end,
    joker_display_def = function(JokerDisplay)
        return {
            text = {
                { text = "+" },
                { ref_table = "card.joker_display_values", ref_value = "h_mult", retrigger_type = "mult" },
            },
            text_config = { colour = G.C.MULT },
            calc_function = function(card)
                local count = 0
                local triggered = false
                local playing_hand = next(G.play.cards)
                local played_ranks, held_in_hand_ranks = {}, {}
                for _, playing_card in ipairs(G.hand.cards) do
                    if playing_hand or not playing_card.highlighted then
                        if not SMODS.has_no_rank(playing_card) then
                            held_in_hand_ranks[playing_card.base.value] = (held_in_hand_ranks[playing_card.base.value] or 0) + 1
                        end
                        if playing_card.facing and not (playing_card.facing == 'back') and not playing_card.debuff then
                            count = count + JokerDisplay.calculate_card_triggers(playing_card, nil, true)
                        end
                    else
                        played_ranks[playing_card.base.value] = (played_ranks[playing_card.base.value] or 0) + 1
                    end
                end
                if playing_hand then
                    for _, playing_card in ipairs(G.play.cards) do
                        if playing_card.config.card and playing_card.base.value then
                            if not SMODS.has_no_rank(playing_card) then
                                played_ranks[playing_card.base.value] = (played_ranks[playing_card.base.value] or 0) + 1
                            end
                        end
                    end
                end
                for k, _ in pairs(played_ranks) do
                    if held_in_hand_ranks[k] then triggered = true break end
                end
                card.joker_display_values.h_mult = triggered and card.ability.extra.h_mult*count or 0
                card.joker_display_values.is_high_card = false
                if card.ability.immutable.eaten_weight == 3 and card.ability.immutable.eaten_type == 2 then
                    local text, _, _ = JokerDisplay.evaluate_hand()
                    if text == "High Card" then
                        card.joker_display_values.is_high_card = true
                    end
                end
            end,
            retrigger_function = function(playing_card, scoring_hand, held_in_hand, joker_card)
                local first_card = scoring_hand and JokerDisplay.calculate_leftmost_card(scoring_hand)
                return held_in_hand and joker_card.joker_display_values and joker_card.joker_display_values.is_high_card and first_card and playing_card == first_card
                and (joker_card.ability.immutable or {}).eaten_weight == 3 and (joker_card.ability.immutable or {}).eaten_type == 2
                and 2*JokerDisplay.calculate_joker_triggers(joker_card) or 0
            end,
            retrigger_joker_function = function(card, retrigger_joker)
                if card == retrigger_joker and card.ability.immutable and retrigger_joker.ability.immutable then
                    if retrigger_joker.ability.immutable.eaten_weight == 3 and retrigger_joker.ability.immutable.eaten_type == 2 then
                        return 1
                    elseif retrigger_joker.ability.immutable.eaten_weight == 4 and retrigger_joker.ability.immutable.eaten_type == 1 then
                        return 2
                    end
                end
                return 0
            end,
        }
    end,
}

SMODS.Joker{ -- Octopus (85)
    key = "octopus",
    name = "Octopus",
    artist_credits = {"huycorn"},
    atlas = "20k_miles_under_the_sea",
    saga_group = "20k_miles_under_the_sea",
    pools = {[SAGA_GROUP_POOL["20k"]] = true},
    pos = { x = 2, y = 3 },
    config = {immutable = {depth_level = 2, weight_level = 3, depth_range = {1, 2}, target_offset = 1}},
    attributes = {"copying"},
    rarity = 3,
    cost = 10,
    blueprint_compat = true,
    demicoloncompat = true,
    eternal_compat = false,
    perishable_compat = true,
    calculate = function(self, card, context)
        local other_joker = nil
        for i = 1, #G.jokers.cards do
            if G.jokers.cards[i] == card then
                other_joker = G.jokers.cards[i+1]
                if i == #G.jokers.cards and G.consumeables.cards[1] then
                    if G.consumeables.cards[1].ability.set == "Joker" then
                        other_joker = G.consumeables.cards[1]
                    end
                end
            end
        end
        for i = 1, #G.consumeables.cards do
            if G.consumeables.cards[i] == card then
                if G.consumeables.cards[i+1] then
                    if G.consumeables.cards[i+1].ability.set == "Joker" then
                        other_joker = G.consumeables.cards[i+1]
                    end
                end
            end
        end
        local other_joker_ret = SMODS.blueprint_effect(card, other_joker, context)
        if other_joker_ret then
            other_joker_ret.colour = G.C.RED
        end
        return other_joker_ret
    end,
    in_pool = function(self, args)
        if G.GAME.story_mode then
            local submarine = SMODS.find_card("j_sgt_submarine", true)[1]
            if submarine then
                local i_start, i_end = self.config.immutable.depth_range[1], self.config.immutable.depth_range[2]
                for i = i_start, i_end do
                    if i == submarine.ability.immutable.depth_level then
                        return true
                    end
                end
            end
            return false
        end
        return true
    end,
    loc_vars = function(self, info_queue, card)
        Sagatro.fish_loc_vars(info_queue, card)
        if G.GAME.fish_vars and Sagatro.config.ViewFishProperties then
            info_queue[#info_queue+1] = {set = "Other", key = "sgt_fish_vars"}
        end
        if card.area and (card.area == G.jokers or card.area == G.consumeables) then
            local other_joker
            for i = 1, #G.jokers.cards do
                if G.jokers.cards[i] == card then
                    other_joker = G.jokers.cards[i+1]
                    if i == #G.jokers.cards and G.consumeables.cards[1] then
                        if G.consumeables.cards[1].ability.set == "Joker" then
                            other_joker = G.consumeables.cards[1]
                        end
                    end
                end
            end
            for i = 1, #G.consumeables.cards do
            if G.consumeables.cards[i] == card then
                if G.consumeables.cards[i+1] then
                    if G.consumeables.cards[i+1].ability.set == "Joker" then
                        other_joker = G.consumeables.cards[i+1]
                    end
                end
            end
        end
            local compatible = other_joker and other_joker ~= card and other_joker.config.center.blueprint_compat
            local main_end = {
                {
                    n = G.UIT.C,
                    config = { align = "bm", minh = 0.4 },
                    nodes = {
                        {
                            n = G.UIT.C,
                            config = { ref_table = card, align = "m", colour = compatible and mix_colours(G.C.GREEN, G.C.JOKER_GREY, 0.8) or mix_colours(G.C.RED, G.C.JOKER_GREY, 0.8), r = 0.05, padding = 0.06 },
                            nodes = {
                                { n = G.UIT.T, config = { text = ' ' .. localize('k_' .. (compatible and 'compatible' or 'incompatible')) .. ' ', colour = G.C.UI.TEXT_LIGHT, scale = 0.32 * 0.8 } },
                            }
                        }
                    }
                }
            }
            return { main_end = main_end,
                fish_vars = {
                    card.ability.immutable.depth_level,
                    self.rarity,
                    card.ability.immutable.weight_level,
                    card.ability.immutable.depth_range[1],
                    card.ability.immutable.depth_range[2],
                }
            }
        end
        return {
            fish_vars = {
                card.ability.immutable.depth_level,
                self.rarity,
                card.ability.immutable.weight_level,
                card.ability.immutable.depth_range[1],
                card.ability.immutable.depth_range[2],
            }
        }
    end,
    set_badges = function(self, card, badges)
        badges[#badges+1] = create_badge(localize('ph_20k'), G.C.SGT_SAGADITION, G.C.WHITE, 1 )
    end,
    joker_display_def = function(JokerDisplay)
        return {
            reminder_text = {
                { text = "(" },
                { ref_table = "card.joker_display_values", ref_value = "blueprint_compat", colour = G.C.RED },
                { text = ")" }
            },
            calc_function = function(card)
                local copied_joker, copied_debuff = JokerDisplay.calculate_blueprint_copy(card)
                card.joker_display_values.blueprint_compat = localize('k_incompatible')
                JokerDisplay.copy_display(card, copied_joker, copied_debuff)
                card.joker_display_values.is_high_card = false
                if card.ability.immutable.eaten_weight == 3 and card.ability.immutable.eaten_type == 2 then
                    local text, _, _ = JokerDisplay.evaluate_hand()
                    if text == "High Card" then
                        card.joker_display_values.is_high_card = true
                    end
                end
            end,
            get_blueprint_joker = function(card)
                for i = 1, #G.jokers.cards do
                    if G.jokers.cards[i] == card then
                        local other_joker = G.jokers.cards[i+1]
                        if i == #G.jokers.cards and G.consumeables.cards[1] then
                            if G.consumeables.cards[1].ability.set == "Joker" then
                                other_joker = G.consumeables.cards[1]
                            end
                        end
                        return other_joker
                    end
                end
                for i = 1, #G.consumeables.cards do
                    if G.consumeables.cards[i] == card then
                        if G.consumeables.cards[i+1] then
                            if G.consumeables.cards[i+1].ability.set == "Joker" then
                                return G.consumeables.cards[i+1]
                            end
                        end
                    end
                end
                return nil
            end,
            retrigger_function = function(playing_card, scoring_hand, held_in_hand, joker_card)
                local first_card = scoring_hand and JokerDisplay.calculate_leftmost_card(scoring_hand)
                return held_in_hand and joker_card.joker_display_values and joker_card.joker_display_values.is_high_card and first_card and playing_card == first_card
                and (joker_card.ability.immutable or {}).eaten_weight == 3 and (joker_card.ability.immutable or {}).eaten_type == 2
                and 2*JokerDisplay.calculate_joker_triggers(joker_card) or 0
            end,
            retrigger_joker_function = function(card, retrigger_joker)
                if card == retrigger_joker and card.ability.immutable and retrigger_joker.ability.immutable then
                    if retrigger_joker.ability.immutable.eaten_weight == 3 and retrigger_joker.ability.immutable.eaten_type == 2 then
                        return 1
                    elseif retrigger_joker.ability.immutable.eaten_weight == 4 and retrigger_joker.ability.immutable.eaten_type == 1 then
                        return 2
                    end
                end
                return 0
            end,
        }
    end,
}

SMODS.Joker{ -- Squid (86)
    key = "squid",
    name = "Squid",
    artist_credits = {"huycorn"},
    atlas = "20k_miles_under_the_sea",
    saga_group = "20k_miles_under_the_sea",
    pools = {[SAGA_GROUP_POOL["20k"]] = true},
    pos = { x = 3, y = 3 },
    config = {immutable = {depth_level = 2, weight_level = 3, depth_range = {1, 2}, target = "leftmost"}},
    attributes = {"copying"},
    rarity = 3,
    cost = 10,
    blueprint_compat = true,
    demicoloncompat = true,
    eternal_compat = false,
    perishable_compat = true,
    calculate = function(self, card, context)
        local other_joker_ret = SMODS.blueprint_effect(card, G.jokers.cards[1], context)
        if other_joker_ret then
            other_joker_ret.colour = G.C.FILTER
        end
        return other_joker_ret
    end,
    in_pool = function(self, args)
        if G.GAME.story_mode then
            local submarine = SMODS.find_card("j_sgt_submarine", true)[1]
            if submarine then
                local i_start, i_end = self.config.immutable.depth_range[1], self.config.immutable.depth_range[2]
                for i = i_start, i_end do
                    if i == submarine.ability.immutable.depth_level then
                        return true
                    end
                end
            end
            return false
        end
        return true
    end,
    loc_vars = function(self, info_queue, card)
        Sagatro.fish_loc_vars(info_queue, card)
        if G.GAME.fish_vars and Sagatro.config.ViewFishProperties then
            info_queue[#info_queue+1] = {set = "Other", key = "sgt_fish_vars"}
        end
        if card.area and (card.area == G.jokers or card.area == G.consumeables) then
            local compatible = G.jokers.cards[1] and G.jokers.cards[1] ~= card and
                G.jokers.cards[1].config.center.blueprint_compat
            local main_end = {
                {
                    n = G.UIT.C,
                    config = { align = "bm", minh = 0.4 },
                    nodes = {
                        {
                            n = G.UIT.C,
                            config = { ref_table = card, align = "m", colour = compatible and mix_colours(G.C.GREEN, G.C.JOKER_GREY, 0.8) or mix_colours(G.C.RED, G.C.JOKER_GREY, 0.8), r = 0.05, padding = 0.06 },
                            nodes = {
                                { n = G.UIT.T, config = { text = ' ' .. localize('k_' .. (compatible and 'compatible' or 'incompatible')) .. ' ', colour = G.C.UI.TEXT_LIGHT, scale = 0.32 * 0.8 } },
                            }
                        }
                    }
                }
            }
            return { main_end = main_end,
                fish_vars = {
                    card.ability.immutable.depth_level,
                    self.rarity,
                    card.ability.immutable.weight_level,
                    card.ability.immutable.depth_range[1],
                    card.ability.immutable.depth_range[2],
                }
            }
        end
        return {
            fish_vars = {
                card.ability.immutable.depth_level,
                self.rarity,
                card.ability.immutable.weight_level,
                card.ability.immutable.depth_range[1],
                card.ability.immutable.depth_range[2],
            }
        }
    end,
    set_badges = function(self, card, badges)
        badges[#badges+1] = create_badge(localize('ph_20k'), G.C.SGT_SAGADITION, G.C.WHITE, 1 )
    end,
    joker_display_def = function(JokerDisplay)
        return {
            reminder_text = {
                { text = "(" },
                { ref_table = "card.joker_display_values", ref_value = "blueprint_compat", colour = G.C.RED },
                { text = ")" }
            },
            calc_function = function(card)
                local copied_joker, copied_debuff = JokerDisplay.calculate_blueprint_copy(card)
                card.joker_display_values.blueprint_compat = localize('k_incompatible')
                JokerDisplay.copy_display(card, copied_joker, copied_debuff)
                card.joker_display_values.is_high_card = false
                if card.ability.immutable.eaten_weight == 3 and card.ability.immutable.eaten_type == 2 then
                    local text, _, _ = JokerDisplay.evaluate_hand()
                    if text == "High Card" then
                        card.joker_display_values.is_high_card = true
                    end
                end
            end,
            get_blueprint_joker = function(card)
                return G.jokers.cards[1]
            end,
            retrigger_function = function(playing_card, scoring_hand, held_in_hand, joker_card)
                local first_card = scoring_hand and JokerDisplay.calculate_leftmost_card(scoring_hand)
                return held_in_hand and joker_card.joker_display_values and joker_card.joker_display_values.is_high_card and first_card and playing_card == first_card
                and (joker_card.ability.immutable or {}).eaten_weight == 3 and (joker_card.ability.immutable or {}).eaten_type == 2
                and 2*JokerDisplay.calculate_joker_triggers(joker_card) or 0
            end,
            retrigger_joker_function = function(card, retrigger_joker)
                if card == retrigger_joker and card.ability.immutable and retrigger_joker.ability.immutable then
                    if retrigger_joker.ability.immutable.eaten_weight == 3 and retrigger_joker.ability.immutable.eaten_type == 2 then
                        return 1
                    elseif retrigger_joker.ability.immutable.eaten_weight == 4 and retrigger_joker.ability.immutable.eaten_type == 1 then
                        return 2
                    end
                end
                return 0
            end,
        }
    end,
}

SMODS.Joker{ -- Green Turtle (87)
    key = "green_turtle",
    name = "Green Turtle",
    artist_credits = {"huycorn"},
    atlas = "20k_miles_under_the_sea",
    saga_group = "20k_miles_under_the_sea",
    pools = {[SAGA_GROUP_POOL["20k"]] = true},
    pos = { x = 3, y = 2 },
    config = {immutable = {depth_level = 2, weight_level = 3, depth_range = {1, 2}, target = "rightmost"}, extra = {xmult = 1.5}},
    attributes = {"xmult", "rank", "three", "seven", "nine"},
    yes_pool_flag = "mature_turtle",
    rarity = 3,
    cost = 8,
    blueprint_compat = true,
    demicoloncompat = true,
    eternal_compat = false,
    perishable_compat = true,
    calculate = function(self, card, context)
        if context.individual and context.cardarea == G.play then
            if context.other_card:get_id() == 3
            or context.other_card:get_id() == 7
            or context.other_card:get_id() == 9 then
                return {
                    x_mult = card.ability.extra.xmult,
                    colour = G.C.RED,
                    card = card
                }
            end
        end
        if context.forcetrigger then
            return {
                message = localize{type='variable', key='a_xmult', vars={card.ability.extra.xmult}},
                Xmult_mod = card.ability.extra.xmult
            }
        end
    end,
    in_pool = function(self, args)
        if G.GAME.story_mode then
            local submarine = SMODS.find_card("j_sgt_submarine", true)[1]
            if submarine then
                local i_start, i_end = self.config.immutable.depth_range[1], self.config.immutable.depth_range[2]
                for i = i_start, i_end do
                    if i == submarine.ability.immutable.depth_level then
                        return true
                    end
                end
            end
            return false
        end
        return true
    end,
    loc_vars = function(self, info_queue, card)
        Sagatro.fish_loc_vars(info_queue, card)
        if G.GAME.fish_vars and Sagatro.config.ViewFishProperties then
            info_queue[#info_queue+1] = {set = "Other", key = "sgt_fish_vars"}
        end
        return {vars = {card.ability.extra.xmult},
        fish_vars = {
            card.ability.immutable.depth_level,
            self.rarity,
            card.ability.immutable.weight_level,
            card.ability.immutable.depth_range[1],
            card.ability.immutable.depth_range[2],
        }}
    end,
    set_badges = function(self, card, badges)
        badges[#badges+1] = create_badge(localize('ph_20k'), G.C.SGT_SAGADITION, G.C.WHITE, 1 )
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
                { text = "(3, 7, 9)" },
            },
            calc_function = function(card)
                local count = 0
                local text, _, scoring_hand = JokerDisplay.evaluate_hand()
                if text ~= 'Unknown' then
                    for _, scoring_card in pairs(scoring_hand) do
                        if scoring_card:get_id() == 3
                        or scoring_card:get_id() == 7
                        or scoring_card:get_id() == 9 then
                            count = count + JokerDisplay.calculate_card_triggers(scoring_card, scoring_hand)
                        end
                    end
                end
                card.joker_display_values.xmult = card.ability.extra.xmult ^ count
                card.joker_display_values.is_high_card = false
                if card.ability.immutable.eaten_weight == 3 and card.ability.immutable.eaten_type == 2 then
                    local text, _, _ = JokerDisplay.evaluate_hand()
                    if text == "High Card" then
                        card.joker_display_values.is_high_card = true
                    end
                end
            end,
            retrigger_function = function(playing_card, scoring_hand, held_in_hand, joker_card)
                local first_card = scoring_hand and JokerDisplay.calculate_leftmost_card(scoring_hand)
                return held_in_hand and joker_card.joker_display_values and joker_card.joker_display_values.is_high_card and first_card and playing_card == first_card
                and (joker_card.ability.immutable or {}).eaten_weight == 3 and (joker_card.ability.immutable or {}).eaten_type == 2
                and 2*JokerDisplay.calculate_joker_triggers(joker_card) or 0
            end,
            retrigger_joker_function = function(card, retrigger_joker)
                if card == retrigger_joker and card.ability.immutable and retrigger_joker.ability.immutable then
                    if retrigger_joker.ability.immutable.eaten_weight == 3 and retrigger_joker.ability.immutable.eaten_type == 2 then
                        return 1
                    elseif retrigger_joker.ability.immutable.eaten_weight == 4 and retrigger_joker.ability.immutable.eaten_type == 1 then
                        return 2
                    end
                end
                return 0
            end,
        }
    end
}

SMODS.Joker{ -- Sea Urchin (88)
    key = "sea_urchin",
    name = "Sea Urchin",
    artist_credits = {"huycorn"},
    atlas = "20k_miles_under_the_sea",
    saga_group = "20k_miles_under_the_sea",
    pools = {[SAGA_GROUP_POOL["20k"]] = true, [SAGA_GROUP_POOL["common_fish"]] = true},
    pos = { x = 3, y = 5 },
    config = {immutable = {depth_level = 1, weight_level = 1, depth_range = {1, 2}}, extra = {odds = 15}},
    attributes = {"boss_blind", "chance"},
    rarity = 1,
    cost = 3,
    blueprint_compat = false,
    demicoloncompat = false,
    eternal_compat = false,
    perishable_compat = true,
    calculate = function(self, card, context)
        if context.setting_blind and not card.getting_sliced
        and not context.blueprint and not context.retrigger_joker and context.blind.boss then
            if SMODS.pseudorandom_probability(card, 'urchin_bomb', 1, card.ability.extra.odds, "sea_urchin") then
                G.E_MANAGER:add_event(Event({func = function()
                    G.E_MANAGER:add_event(Event({func = function()
                        G.GAME.blind:disable()
                        play_sound('timpani')
                        delay(0.4)
                        return true end }))
                    card_eval_status_text(card, 'extra', nil, nil, nil, {message = localize('ph_boss_disabled')})
                return true end }))
            else
                G.E_MANAGER:add_event(Event({trigger = 'after', delay = 0.06*G.SETTINGS.GAMESPEED, blockable = false, blocking = false, func = function()
                    play_sound('tarot2', 0.76, 0.4);return true end}))
                play_sound('tarot2', 1, 0.4)
                return {
                    message = localize("k_nope_ex")
                }
            end
        end
    end,
    in_pool = function(self, args)
        if G.GAME.story_mode then
            local submarine = SMODS.find_card("j_sgt_submarine", true)[1]
            if submarine then
                local i_start, i_end = self.config.immutable.depth_range[1], self.config.immutable.depth_range[2]
                for i = i_start, i_end do
                    if i == submarine.ability.immutable.depth_level then
                        return true
                    end
                end
            end
            return false
        end
        return true
    end,
    loc_vars = function(self, info_queue, card)
        if G.GAME.fish_vars and Sagatro.config.ViewFishProperties then
            info_queue[#info_queue+1] = {set = "Other", key = "sgt_fish_vars"}
        end
        return {vars = {SMODS.get_probability_vars(card, 1, card.ability.extra.odds, "sea_urchin")},
        fish_vars = {
            card.ability.immutable.depth_level,
            self.rarity,
            card.ability.immutable.weight_level,
            card.ability.immutable.depth_range[1],
            card.ability.immutable.depth_range[2],
        }}
    end,
    set_badges = function(self, card, badges)
        badges[#badges+1] = create_badge(localize('ph_20k'), G.C.SGT_SAGADITION, G.C.WHITE, 1 )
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
                card.joker_display_values.odds = localize { type = 'variable', key = "jdis_odds", vars = { SMODS.get_probability_vars(card, 1, card.ability.extra.odds, "sea_urchin") } }
            end,
        }
    end,
}

SMODS.Joker{ -- Lobster (89)
    key = "lobster",
    name = "Lobster",
    artist_credits = {"huycorn"},
    atlas = "20k_miles_under_the_sea",
    saga_group = "20k_miles_under_the_sea",
    pools = {[SAGA_GROUP_POOL["20k"]] = true},
    pos = { x = 1, y = 8 },
    config = {immutable = {depth_level = 1, weight_level = 1, depth_range = {1, 3}}, extra = {retriggers = 2}},
    attributes = {"retrigger", "suit", "diamonds"},
    rarity = 2,
    cost = 6,
    blueprint_compat = true,
    demicoloncompat = false,
    eternal_compat = false,
    perishable_compat = true,
    calculate = function(self, card, context)
        if context.repetition then
            if context.cardarea == G.play then
                local first_diamond = nil
                for _, v in ipairs(context.scoring_hand) do
                    if v:is_suit("Diamonds") then first_diamond = v break end
                end
                if context.other_card == first_diamond then
                    return {
                        message = localize("k_again_ex"),
                        repetitions = card.ability.extra.retriggers,
                        card = card,
                    }
                end
            end
            if context.cardarea == G.hand and (next(context.card_effects[1]) or #context.card_effects > 1) then
                local first_diamond = nil
                for _, v in ipairs(G.hand.cards) do
                    if v:is_suit("Diamonds") then first_diamond = v break end
                end
                if context.other_card == first_diamond then
                    return {
                        message = localize("k_again_ex"),
                        repetitions = card.ability.extra.retriggers,
                        card = card,
                    }
                end
            end
        end
        if context.end_of_round and context.repetition
        and context.cardarea == G.hand and (next(context.card_effects[1]) or #context.card_effects > 1) then
            local first_diamond = nil
            for _, v in ipairs(G.hand.cards) do
                if v:is_suit("Diamonds") then first_diamond = v break end
            end
            if context.other_card == first_diamond then
                return {
                    message = localize("k_again_ex"),
                    repetitions = card.ability.extra.retriggers,
                    card = card,
                }
            end
        end
    end,
    in_pool = function(self, args)
        if G.GAME.story_mode then
            local submarine = SMODS.find_card("j_sgt_submarine", true)[1]
            if submarine then
                local i_start, i_end = self.config.immutable.depth_range[1], self.config.immutable.depth_range[2]
                for i = i_start, i_end do
                    if i == submarine.ability.immutable.depth_level then
                        return true
                    end
                end
            end
            return false
        end
        return true
    end,
    loc_vars = function(self, info_queue, card)
        if G.GAME.fish_vars and Sagatro.config.ViewFishProperties then
            info_queue[#info_queue+1] = {set = "Other", key = "sgt_fish_vars"}
        end
        return {vars = {card.ability.extra.retriggers},
        fish_vars = {
            card.ability.immutable.depth_level,
            self.rarity,
            card.ability.immutable.weight_level,
            card.ability.immutable.depth_range[1],
            card.ability.immutable.depth_range[2],
        }}
    end,
    set_badges = function(self, card, badges)
        badges[#badges+1] = create_badge(localize('ph_20k'), G.C.SGT_SAGADITION, G.C.WHITE, 1 )
    end,
    joker_display_def = function(JokerDisplay)
        return {
            retrigger_function = function(playing_card, scoring_hand, held_in_hand, joker_card)
                local first_diamond = nil
                for _, v in ipairs(scoring_hand or {}) do
                    if v:is_suit("Diamonds") then first_diamond = v break end
                end
                return playing_card == first_diamond and joker_card.ability.extra.retriggers*JokerDisplay.calculate_joker_triggers(joker_card) or 0
            end,
        }
    end,
}

SMODS.Joker{ -- Penguin (90)
    key = "penguin",
    name = "Penguin",
    artist_credits = {"huycorn"},
    atlas = "20k_miles_under_the_sea",
    saga_group = "20k_miles_under_the_sea",
    pools = {[SAGA_GROUP_POOL["20k"]] = true, [SAGA_GROUP_POOL["common_fish"]] = true},
    pos = { x = 5, y = 4 },
    config = {immutable = {depth_level = 1, weight_level = 2, depth_range = {1, 3}, target = "rightmost"}, extra = {times = 2}},
    attributes = {"retrigger", "hands", "discards"},
    rarity = 1,
    cost = 5,
    blueprint_compat = true,
    demicoloncompat = false,
    eternal_compat = false,
    perishable_compat = true,
    calculate = function(self, card, context)
        if context.first_hand_drawn then
            if not context.blueprint then
                local eval = function() return G.GAME.current_round.hands_played == 0 and G.GAME.current_round.discards_used == 0 and not G.RESET_JIGGLES end
                juice_card_until(card, eval, true)
            end
        end
        if context.repetition and context.cardarea == G.play then
            if G.GAME.current_round.hands_played == 0 and G.GAME.current_round.discards_used == 0 then
                return {
                    message = localize('k_again_ex'),
                    repetitions = card.ability.extra.times,
                    card = card,
                }
            end
        end
    end,
    in_pool = function(self, args)
        if G.GAME.story_mode then
            local submarine = SMODS.find_card("j_sgt_submarine", true)[1]
            if submarine then
                local i_start, i_end = self.config.immutable.depth_range[1], self.config.immutable.depth_range[2]
                for i = i_start, i_end do
                    if i == submarine.ability.immutable.depth_level then
                        return true
                    end
                end
            end
            return false
        end
        return true
    end,
    loc_vars = function(self, info_queue, card)
        Sagatro.fish_loc_vars(info_queue, card)
        if G.GAME.fish_vars and Sagatro.config.ViewFishProperties then
            info_queue[#info_queue+1] = {set = "Other", key = "sgt_fish_vars"}
        end
        return {
            fish_vars = {
                card.ability.immutable.depth_level,
                self.rarity,
                card.ability.immutable.weight_level,
                card.ability.immutable.depth_range[1],
                card.ability.immutable.depth_range[2],
            }
        }
    end,
    set_badges = function(self, card, badges)
        badges[#badges+1] = create_badge(localize('ph_20k'), G.C.SGT_SAGADITION, G.C.WHITE, 1 )
    end,
    joker_display_def = function(JokerDisplay)
        return {
            calc_function = function(card)
                card.joker_display_values.is_high_card = false
                if card.ability.immutable.eaten_weight == 3 and card.ability.immutable.eaten_type == 2 then
                    local text, _, _ = JokerDisplay.evaluate_hand()
                    if text == "High Card" then
                        card.joker_display_values.is_high_card = true
                    end
                end
            end,
            retrigger_function = function(playing_card, scoring_hand, held_in_hand, joker_card)
                local count = 0
                if not held_in_hand then
                    count = not G.GAME.first_hand_played and G.GAME.current_round.discards_used == 0
                    and joker_card.ability.extra.times or 0
                end
                local first_card = scoring_hand and JokerDisplay.calculate_leftmost_card(scoring_hand)
                count = held_in_hand and joker_card.joker_display_values and joker_card.joker_display_values.is_high_card and first_card and playing_card == first_card
                and (joker_card.ability.immutable or {}).eaten_weight == 3 and (joker_card.ability.immutable or {}).eaten_type == 2
                and 2*JokerDisplay.calculate_joker_triggers(joker_card) or count
                return count
            end,
            retrigger_joker_function = function(card, retrigger_joker)
                if card == retrigger_joker and card.ability.immutable and retrigger_joker.ability.immutable then
                    if retrigger_joker.ability.immutable.eaten_weight == 3 and retrigger_joker.ability.immutable.eaten_type == 2 then
                        return 1
                    elseif retrigger_joker.ability.immutable.eaten_weight == 4 and retrigger_joker.ability.immutable.eaten_type == 1 then
                        return 2
                    end
                end
                return 0
            end,
        }
    end,
}

SMODS.Joker{ -- Dolphin (91)
    key = "dolphin",
    name = "Dolphin",
    artist_credits = {"huycorn"},
    atlas = "20k_miles_under_the_sea",
    saga_group = "20k_miles_under_the_sea",
    pools = {[SAGA_GROUP_POOL["20k"]] = true},
    pos = { x = 0, y = 3 },
    config = {immutable = {depth_level = 3, weight_level = 3, depth_range = {1, 3}, target_offset = 1}, extra = {xmult = 1, xmult_mod = 0.2}},
    attributes = {"xmult", "enhancements", "scaling"},
    rarity = 2,
    cost = 6,
    enhancement_gate = "m_lucky",
    blueprint_compat = true,
    demicoloncompat = true,
    eternal_compat = false,
    perishable_compat = false,
    calculate = function(self, card, context)
        if context.individual and context.cardarea == G.play and not context.blueprint then
            if context.other_card.lucky_trigger then
                SMODS.scale_card(card, {
                    ref_table = card.ability.extra,
                    ref_value = "xmult",
                    scalar_value = "xmult_mod",
                    scaling_message = {
                        message = localize('k_upgrade_ex'),
                        colour = G.C.MULT
                    }
                })
                return nil, true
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
    end,
    in_pool = function(self, args)
        if G.GAME.story_mode then
            local submarine = SMODS.find_card("j_sgt_submarine", true)[1]
            if submarine then
                local i_start, i_end = self.config.immutable.depth_range[1], self.config.immutable.depth_range[2]
                for i = i_start, i_end do
                    if i == submarine.ability.immutable.depth_level then
                        return true
                    end
                end
            end
            return false
        end
        return true
    end,
    loc_vars = function(self, info_queue, card)
        Sagatro.fish_loc_vars(info_queue, card)
        if G.GAME.fish_vars and Sagatro.config.ViewFishProperties then
            info_queue[#info_queue+1] = {set = "Other", key = "sgt_fish_vars"}
        end
        return {vars = {card.ability.extra.xmult, card.ability.extra.xmult_mod},
        fish_vars = {
            card.ability.immutable.depth_level,
            self.rarity,
            card.ability.immutable.weight_level,
            card.ability.immutable.depth_range[1],
            card.ability.immutable.depth_range[2],
        }}
    end,
    set_badges = function(self, card, badges)
        badges[#badges+1] = create_badge(localize('ph_20k'), G.C.SGT_SAGADITION, G.C.WHITE, 1 )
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
            calc_function = function(card)
                card.joker_display_values.is_high_card = false
                if card.ability.immutable.eaten_weight == 3 and card.ability.immutable.eaten_type == 2 then
                    local text, _, _ = JokerDisplay.evaluate_hand()
                    if text == "High Card" then
                        card.joker_display_values.is_high_card = true
                    end
                end
            end,
            retrigger_function = function(playing_card, scoring_hand, held_in_hand, joker_card)
                local first_card = scoring_hand and JokerDisplay.calculate_leftmost_card(scoring_hand)
                return held_in_hand and joker_card.joker_display_values and joker_card.joker_display_values.is_high_card and first_card and playing_card == first_card
                and (joker_card.ability.immutable or {}).eaten_weight == 3 and (joker_card.ability.immutable or {}).eaten_type == 2
                and 2*JokerDisplay.calculate_joker_triggers(joker_card) or 0
            end,
            retrigger_joker_function = function(card, retrigger_joker)
                if card == retrigger_joker and card.ability.immutable and retrigger_joker.ability.immutable then
                    if retrigger_joker.ability.immutable.eaten_weight == 3 and retrigger_joker.ability.immutable.eaten_type == 2 then
                        return 1
                    elseif retrigger_joker.ability.immutable.eaten_weight == 4 and retrigger_joker.ability.immutable.eaten_type == 1 then
                        return 2
                    end
                end
                return 0
            end,
        }
    end,
}

SMODS.Joker{ -- Sunfish (92)
    key = "sunfish",
    name = "Sunfish",
    artist_credits = {"huycorn"},
    atlas = "20k_miles_under_the_sea",
    saga_group = "20k_miles_under_the_sea",
    pools = {[SAGA_GROUP_POOL["20k"]] = true, [SAGA_GROUP_POOL["common_fish"]] = true},
    pos = { x = 4, y = 3 },
    config = {immutable = {depth_level = 1, weight_level = 4, depth_range = {1, 3}, target_offset = 1}, extra = {}},
    attributes = {"suit", "hearts", "diamonds", "passive"},
    rarity = 1,
    cost = 4,
    blueprint_compat = false,
    demicoloncompat = false,
    eternal_compat = false,
    perishable_compat = true,
    add_to_deck = function(self, card, from_debuff)
        if not from_debuff then
            check_for_unlock{type = "wet_solar_eclipse", other_half = not not next(SMODS.find_card("j_sgt_moonfish"))}
        end
    end,
    in_pool = function(self, args)
        if G.GAME.story_mode then
            local submarine = SMODS.find_card("j_sgt_submarine", true)[1]
            if submarine then
                local i_start, i_end = self.config.immutable.depth_range[1], self.config.immutable.depth_range[2]
                for i = i_start, i_end do
                    if i == submarine.ability.immutable.depth_level then
                        return true
                    end
                end
            end
            return false
        end
        return true
    end,
    loc_vars = function(self, info_queue, card)
        Sagatro.fish_loc_vars(info_queue, card)
        if G.GAME.fish_vars and Sagatro.config.ViewFishProperties then
            info_queue[#info_queue+1] = {set = "Other", key = "sgt_fish_vars"}
        end
        return {
            fish_vars = {
                card.ability.immutable.depth_level,
                self.rarity,
                card.ability.immutable.weight_level,
                card.ability.immutable.depth_range[1],
                card.ability.immutable.depth_range[2],
            }
        }
    end,
    set_badges = function(self, card, badges)
        badges[#badges+1] = create_badge(localize('ph_20k'), G.C.SGT_SAGADITION, G.C.WHITE, 1 )
    end,
    joker_display_def = function(JokerDisplay)
        return {
            calc_function = function(card)
                card.joker_display_values.is_high_card = false
                if card.ability.immutable.eaten_weight == 3 and card.ability.immutable.eaten_type == 2 then
                    local text, _, _ = JokerDisplay.evaluate_hand()
                    if text == "High Card" then
                        card.joker_display_values.is_high_card = true
                    end
                end
            end,
            retrigger_function = function(playing_card, scoring_hand, held_in_hand, joker_card)
                local first_card = scoring_hand and JokerDisplay.calculate_leftmost_card(scoring_hand)
                return held_in_hand and joker_card.joker_display_values and joker_card.joker_display_values.is_high_card and first_card and playing_card == first_card
                and (joker_card.ability.immutable or {}).eaten_weight == 3 and (joker_card.ability.immutable or {}).eaten_type == 2
                and 2*JokerDisplay.calculate_joker_triggers(joker_card) or 0
            end,
            retrigger_joker_function = function(card, retrigger_joker)
                if card == retrigger_joker and card.ability.immutable and retrigger_joker.ability.immutable then
                    if retrigger_joker.ability.immutable.eaten_weight == 3 and retrigger_joker.ability.immutable.eaten_type == 2 then
                        return 1
                    elseif retrigger_joker.ability.immutable.eaten_weight == 4 and retrigger_joker.ability.immutable.eaten_type == 1 then
                        return 2
                    end
                end
                return 0
            end,
        }
    end,
}

SMODS.Joker{ -- Moonfish (93)
    key = "moonfish",
    name = "Moonfish",
    artist_credits = {"huycorn"},
    atlas = "20k_miles_under_the_sea",
    saga_group = "20k_miles_under_the_sea",
    pools = {[SAGA_GROUP_POOL["20k"]] = true, [SAGA_GROUP_POOL["common_fish"]] = true},
    pos = { x = 5, y = 3 },
    config = {immutable = {depth_level = 1, weight_level = 3, depth_range = {1, 3}, target_offset = -1}, extra = {}},
    attributes = {"suit", "spades", "clubs", "passive"},
    rarity = 1,
    cost = 4,
    blueprint_compat = false,
    demicoloncompat = false,
    eternal_compat = false,
    perishable_compat = true,
    add_to_deck = function(self, card, from_debuff)
        if not from_debuff then
            check_for_unlock{type = "wet_solar_eclipse", other_half = not not next(SMODS.find_card("j_sgt_sunfish"))}
        end
    end,
    in_pool = function(self, args)
        if G.GAME.story_mode then
            local submarine = SMODS.find_card("j_sgt_submarine", true)[1]
            if submarine then
                local i_start, i_end = self.config.immutable.depth_range[1], self.config.immutable.depth_range[2]
                for i = i_start, i_end do
                    if i == submarine.ability.immutable.depth_level then
                        return true
                    end
                end
            end
            return false
        end
        return true
    end,
    loc_vars = function(self, info_queue, card)
        Sagatro.fish_loc_vars(info_queue, card)
        if G.GAME.fish_vars and Sagatro.config.ViewFishProperties then
            info_queue[#info_queue+1] = {set = "Other", key = "sgt_fish_vars"}
        end
        return {
            fish_vars = {
                card.ability.immutable.depth_level,
                self.rarity,
                card.ability.immutable.weight_level,
                card.ability.immutable.depth_range[1],
                card.ability.immutable.depth_range[2],
            }
        }
    end,
    set_badges = function(self, card, badges)
        badges[#badges+1] = create_badge(localize('ph_20k'), G.C.SGT_SAGADITION, G.C.WHITE, 1 )
    end,
    joker_display_def = function(JokerDisplay)
        return {
            calc_function = function(card)
                card.joker_display_values.is_high_card = false
                if card.ability.immutable.eaten_weight == 3 and card.ability.immutable.eaten_type == 2 then
                    local text, _, _ = JokerDisplay.evaluate_hand()
                    if text == "High Card" then
                        card.joker_display_values.is_high_card = true
                    end
                end
            end,
            retrigger_function = function(playing_card, scoring_hand, held_in_hand, joker_card)
                local first_card = scoring_hand and JokerDisplay.calculate_leftmost_card(scoring_hand)
                return held_in_hand and joker_card.joker_display_values and joker_card.joker_display_values.is_high_card and first_card and playing_card == first_card
                and (joker_card.ability.immutable or {}).eaten_weight == 3 and (joker_card.ability.immutable or {}).eaten_type == 2
                and 2*JokerDisplay.calculate_joker_triggers(joker_card) or 0
            end,
            retrigger_joker_function = function(card, retrigger_joker)
                if card == retrigger_joker and card.ability.immutable and retrigger_joker.ability.immutable then
                    if retrigger_joker.ability.immutable.eaten_weight == 3 and retrigger_joker.ability.immutable.eaten_type == 2 then
                        return 1
                    elseif retrigger_joker.ability.immutable.eaten_weight == 4 and retrigger_joker.ability.immutable.eaten_type == 1 then
                        return 2
                    end
                end
                return 0
            end,
        }
    end
}

SMODS.Joker{ -- Swordfish (94)
    key = "swordfish",
    name = "Swordfish",
    artist_credits = {"huycorn"},
    atlas = "20k_miles_under_the_sea",
    saga_group = "20k_miles_under_the_sea",
    pools = {[SAGA_GROUP_POOL["20k"]] = true},
    pos = { x = 4, y = 4 },
    config = {immutable = {depth_level = 1, weight_level = 3, depth_range = {1, 3}, target_range = "leftward", eternal_block = true}, extra = {chips = 0, chip_mod = 24, chip_mod_mod = 3}},
    attributes = {"hand_type", "chips", "scaling"},
    rarity = 2,
    cost = 6,
    blueprint_compat = true,
    demicoloncompat = true,
    eternal_compat = false,
    perishable_compat = false,
    calculate = function(self, card, context)
        if context.before and not context.blueprint and next(context.poker_hands['Straight']) then
            SMODS.scale_card(card, {
                ref_table = card.ability.extra,
                ref_value = "chips",
                scalar_value = "chip_mod",
                scaling_message = {
                    message = localize('k_upgrade_ex'),
                    colour = G.C.CHIPS,
                }
            })
            return nil, true
        end
        if (context.joker_main and to_big(card.ability.extra.chips) > to_big(0)) or context.forcetrigger then
            if context.forcetrigger then
                SMODS.scale_card(card, {
                    ref_table = card.ability.extra,
                    ref_value = "chip_mod",
                    scalar_value = "chip_mod_mod",
                    no_message = true
                })
                SMODS.scale_card(card, {
                    ref_table = card.ability.extra,
                    ref_value = "chips",
                    scalar_value = "chip_mod",
                    no_message = true
                })
            end
            return {
                chip_mod = card.ability.extra.chips,
                message = localize{type = 'variable', key = 'a_chips', vars = {card.ability.extra.chips}}
            }
        end
        if context.end_of_round and not context.game_over and context.main_eval and not context.blueprint then
            SMODS.scale_card(card, {
                ref_table = card.ability.extra,
                ref_value = "chip_mod",
                scalar_value = "chip_mod_mod",
                scaling_message = {
                    message = localize('k_upgrade_ex'),
                    colour = G.C.CHIPS,
                }
            })
            return nil, true
        end
    end,
    in_pool = function(self, args)
        if G.GAME.story_mode then
            local submarine = SMODS.find_card("j_sgt_submarine", true)[1]
            if submarine then
                local i_start, i_end = self.config.immutable.depth_range[1], self.config.immutable.depth_range[2]
                for i = i_start, i_end do
                    if i == submarine.ability.immutable.depth_level then
                        return true
                    end
                end
            end
            return false
        end
        return true
    end,
    loc_vars = function(self, info_queue, card)
        Sagatro.fish_loc_vars(info_queue, card)
        if G.GAME.fish_vars and Sagatro.config.ViewFishProperties then
            info_queue[#info_queue+1] = {set = "Other", key = "sgt_fish_vars"}
        end
        return {vars = {card.ability.extra.chips, card.ability.extra.chip_mod, card.ability.extra.chip_mod_mod},
        fish_vars = {
            card.ability.immutable.depth_level,
            self.rarity,
            card.ability.immutable.weight_level,
            card.ability.immutable.depth_range[1],
            card.ability.immutable.depth_range[2],
        }}
    end,
    set_badges = function(self, card, badges)
        badges[#badges+1] = create_badge(localize('ph_20k'), G.C.SGT_SAGADITION, G.C.WHITE, 1 )
    end,
    joker_display_def = function(JokerDisplay)
        return {
            text = {
                { text = "+" },
                { ref_table = "card.ability.extra", ref_value = "chips", retrigger_type = "mult" }
            },
            text_config = { colour = G.C.CHIPS },
            calc_function = function(card)
                card.joker_display_values.is_high_card = false
                if card.ability.immutable.eaten_weight == 3 and card.ability.immutable.eaten_type == 2 then
                    local text, _, _ = JokerDisplay.evaluate_hand()
                    if text == "High Card" then
                        card.joker_display_values.is_high_card = true
                    end
                end
            end,
            retrigger_function = function(playing_card, scoring_hand, held_in_hand, joker_card)
                local first_card = scoring_hand and JokerDisplay.calculate_leftmost_card(scoring_hand)
                return held_in_hand and joker_card.joker_display_values and joker_card.joker_display_values.is_high_card and first_card and playing_card == first_card
                and (joker_card.ability.immutable or {}).eaten_weight == 3 and (joker_card.ability.immutable or {}).eaten_type == 2
                and 2*JokerDisplay.calculate_joker_triggers(joker_card) or 0
            end,
            retrigger_joker_function = function(card, retrigger_joker)
                if card == retrigger_joker and card.ability.immutable and retrigger_joker.ability.immutable then
                    if retrigger_joker.ability.immutable.eaten_weight == 3 and retrigger_joker.ability.immutable.eaten_type == 2 then
                        return 1
                    elseif retrigger_joker.ability.immutable.eaten_weight == 4 and retrigger_joker.ability.immutable.eaten_type == 1 then
                        return 2
                    end
                end
                return 0
            end,
        }
    end,
}

SMODS.Joker{ -- Ray (95)
    key = "ray",
    name = "Ray",
    artist_credits = {"huycorn"},
    atlas = "20k_miles_under_the_sea",
    saga_group = "20k_miles_under_the_sea",
    pools = {[SAGA_GROUP_POOL["20k"]] = true},
    pos = { x = 0, y = 5 },
    config = {immutable = {depth_level = 2, weight_level = 3, depth_range = {1, 3}, target_offset = -1}, extra = {mult = 0, base_mult = 11}},
    attributes = {"mult", "reset", "scaling", "rank"},
    rarity = 2,
    cost = 7,
    blueprint_compat = true,
    demicoloncompat = true,
    eternal_compat = false,
    perishable_compat = false,
    calculate = function(self, card, context)
        if context.before and not context.blueprint then
            local temp_Mult, temp_ID = 0, 0
            for _, v in ipairs(context.scoring_hand) do
                if v:is_face() then
                    if card.ability.extra.mult > 0 then
                        SMODS.reset_card(card, {
                            ref_table = card.ability.extra,
                            ref_value = 'mult',
                            reset_value = 0
                        })
                        return nil, true
                    end
                elseif temp_ID <= v.base.id and not SMODS.has_no_rank(v) then
                    temp_Mult = v.base.nominal
                    temp_ID = v.base.id
                end
            end
            SMODS.scale_card(card, {
                ref_table = card.ability.extra,
                ref_value = "mult",
                scalar_value = "base_mult",
                operation = function(ref_table, ref_value, initial, scaling)
                    ref_table[ref_value] = initial + math.max(scaling - temp_Mult, 0)
                end,
                no_message = true
            })
            return nil, true
        end
        if (context.joker_main and to_big(card.ability.extra.mult) > to_big(0)) or context.forcetrigger then
            if context.forcetrigger then
                SMODS.scale_card(card, {
                    ref_table = card.ability.extra,
                    ref_value = "mult",
                    scalar_value = "base_mult",
                    operation = function(ref_table, ref_value, initial, scaling)
                        ref_table[ref_value] = initial + scaling - 2
                    end,
                    no_message = true
                })
            end
            return {
                mult_mod = card.ability.extra.mult,
                message = localize{type = 'variable', key = 'a_mult', vars = {card.ability.extra.mult}}
            }
        end
    end,
    in_pool = function(self, args)
        if G.GAME.story_mode then
            local submarine = SMODS.find_card("j_sgt_submarine", true)[1]
            if submarine then
                local i_start, i_end = self.config.immutable.depth_range[1], self.config.immutable.depth_range[2]
                for i = i_start, i_end do
                    if i == submarine.ability.immutable.depth_level then
                        return true
                    end
                end
            end
            return false
        end
        return true
    end,
    loc_vars = function(self, info_queue, card)
        Sagatro.fish_loc_vars(info_queue, card)
        if G.GAME.fish_vars and Sagatro.config.ViewFishProperties then
            info_queue[#info_queue+1] = {set = "Other", key = "sgt_fish_vars"}
        end
        return {vars = {card.ability.extra.mult, card.ability.extra.base_mult},
        fish_vars = {
            card.ability.immutable.depth_level,
            self.rarity,
            card.ability.immutable.weight_level,
            card.ability.immutable.depth_range[1],
            card.ability.immutable.depth_range[2],
        }}
    end,
    set_badges = function(self, card, badges)
        badges[#badges+1] = create_badge(localize('ph_20k'), G.C.SGT_SAGADITION, G.C.WHITE, 1 )
    end,
    joker_display_def = function(JokerDisplay)
        return {
            text = {
                { text = "+" },
                { ref_table = "card.ability.extra", ref_value = "mult", retrigger_type = "mult" }
            },
            text_config = { colour = G.C.MULT },
            calc_function = function(card)
                card.joker_display_values.is_high_card = false
                if card.ability.immutable.eaten_weight == 3 and card.ability.immutable.eaten_type == 2 then
                    local text, _, _ = JokerDisplay.evaluate_hand()
                    if text == "High Card" then
                        card.joker_display_values.is_high_card = true
                    end
                end
            end,
            retrigger_function = function(playing_card, scoring_hand, held_in_hand, joker_card)
                local first_card = scoring_hand and JokerDisplay.calculate_leftmost_card(scoring_hand)
                return held_in_hand and joker_card.joker_display_values and joker_card.joker_display_values.is_high_card and first_card and playing_card == first_card
                and (joker_card.ability.immutable or {}).eaten_weight == 3 and (joker_card.ability.immutable or {}).eaten_type == 2
                and 2*JokerDisplay.calculate_joker_triggers(joker_card) or 0
            end,
            retrigger_joker_function = function(card, retrigger_joker)
                if card == retrigger_joker and card.ability.immutable and retrigger_joker.ability.immutable then
                    if retrigger_joker.ability.immutable.eaten_weight == 3 and retrigger_joker.ability.immutable.eaten_type == 2 then
                        return 1
                    elseif retrigger_joker.ability.immutable.eaten_weight == 4 and retrigger_joker.ability.immutable.eaten_type == 1 then
                        return 2
                    end
                end
                return 0
            end,
        }
    end,
}

SMODS.Joker{ -- Orca (96)
    key = "orca",
    name = "Orca",
    artist_credits = {"huycorn"},
    atlas = "20k_miles_under_the_sea",
    saga_group = "20k_miles_under_the_sea",
    pools = {[SAGA_GROUP_POOL["20k"]] = true},
    pos = { x = 1, y = 5 },
    config = {immutable = {depth_level = 3, weight_level = 4, depth_range = {1, 3}, target_offset = -1}, extra = {xmult = 1, found_add = 0.3, unfound_sub = 0.15, target_rank = "Ace", target_id = 14}},
    attributes = {"xmult", "scaling", "rank"},
    rarity = 3,
    cost = 9,
    blueprint_compat = true,
    demicoloncompat = true,
    eternal_compat = false,
    perishable_compat = false,
    set_ability = function(self, card, initial, delay_sprites)
        local valid_cards = {}
        for _, v in ipairs(G.playing_cards or {}) do
            if not SMODS.has_no_rank(v) then
                valid_cards[#valid_cards+1] = v
            end
        end
        if valid_cards[1] and not G.SETTINGS.paused then
            local target = pseudorandom_element(valid_cards, pseudoseed('orca'))
            card.ability.extra.target_rank = target.base.value
            card.ability.extra.target_id = target.base.id
        end
    end,
    calculate = function(self, card, context)
        if context.before and not context.blueprint then
            local found = false
            for _, v in ipairs(context.full_hand) do
                if v:get_id() == card.ability.extra.target_id then
                    found = true
                end
            end
            if found then
                SMODS.scale_card(card, {
                    ref_table = card.ability.extra,
                    ref_value = "xmult",
                    scalar_value = "found_add",
                    scaling_message = {
                        message = localize("k_happy_ex"),
                        colour = G.C.FILTER,
                        card = card
                    }
                })
                return nil, true
            else
                local prev_mult = card.ability.extra.xmult
                if prev_mult ~= 1 then
                    SMODS.scale_card(card, {
                        ref_table = card.ability.extra,
                        ref_value = "xmult",
                        scalar_value = "unfound_sub",
                        operation = function(ref_table, ref_value, initial, scaling)
                            ref_table[ref_value] = math.max(initial - scaling, 1)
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
        if (context.joker_main and to_big(card.ability.extra.xmult) > to_big(1)) or context.forcetrigger then
            if context.forcetrigger then
                SMODS.scale_card(card, {
                    ref_table = card.ability.extra,
                    ref_value = "xmult",
                    scalar_value = "found_add",
                    no_message = true
                })
            end
            return {
                message = localize{type = 'variable', key = 'a_xmult', vars = {card.ability.extra.xmult}},
                Xmult_mod = card.ability.extra.xmult
            }
        end
        if context.after and not context.blueprint and not context.retrigger_joker then
            local valid_cards = {}
            for _, v in ipairs(G.playing_cards or {}) do
                if not SMODS.has_no_rank(v) then
                    valid_cards[#valid_cards+1] = v
                end
            end
            if valid_cards[1] then
                local target = pseudorandom_element(valid_cards, pseudoseed('orca'))
                card.ability.extra.target_rank = target.base.value
                card.ability.extra.target_id = target.base.id
                return {
                    message = localize(card.ability.extra.target_rank, "ranks")
                }
            end
        end
    end,
    in_pool = function(self, args)
        if G.GAME.story_mode then
            local submarine = SMODS.find_card("j_sgt_submarine", true)[1]
            if submarine then
                local i_start, i_end = self.config.immutable.depth_range[1], self.config.immutable.depth_range[2]
                for i = i_start, i_end do
                    if i == submarine.ability.immutable.depth_level then
                        return true
                    end
                end
            end
            return false
        end
        return true
    end,
    loc_vars = function(self, info_queue, card)
        Sagatro.fish_loc_vars(info_queue, card)
        if G.GAME.fish_vars and Sagatro.config.ViewFishProperties then
            info_queue[#info_queue+1] = {set = "Other", key = "sgt_fish_vars"}
        end
        return {vars = {card.ability.extra.xmult, card.ability.extra.found_add, card.ability.extra.unfound_sub, localize(card.ability.extra.target_rank, "ranks")},
        fish_vars = {
            card.ability.immutable.depth_level,
            self.rarity,
            card.ability.immutable.weight_level,
            card.ability.immutable.depth_range[1],
            card.ability.immutable.depth_range[2],
        }}
    end,
    set_badges = function(self, card, badges)
        badges[#badges+1] = create_badge(localize('ph_20k'), G.C.SGT_SAGADITION, G.C.WHITE, 1 )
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
                { ref_table = "card.joker_display_values", ref_value = "localized_text", colour = G.C.ORANGE },
                { text = ")" },
            },
            calc_function = function(card)
                card.joker_display_values.localized_text = localize(card.ability.extra.target_rank, "ranks")
                card.joker_display_values.is_high_card = false
                if card.ability.immutable.eaten_weight == 3 and card.ability.immutable.eaten_type == 2 then
                    local text, _, _ = JokerDisplay.evaluate_hand()
                    if text == "High Card" then
                        card.joker_display_values.is_high_card = true
                    end
                end
            end,
            retrigger_function = function(playing_card, scoring_hand, held_in_hand, joker_card)
                local first_card = scoring_hand and JokerDisplay.calculate_leftmost_card(scoring_hand)
                return held_in_hand and joker_card.joker_display_values and joker_card.joker_display_values.is_high_card and first_card and playing_card == first_card
                and (joker_card.ability.immutable or {}).eaten_weight == 3 and (joker_card.ability.immutable or {}).eaten_type == 2
                and 2*JokerDisplay.calculate_joker_triggers(joker_card) or 0
            end,
            retrigger_joker_function = function(card, retrigger_joker)
                if card == retrigger_joker and card.ability.immutable and retrigger_joker.ability.immutable then
                    if retrigger_joker.ability.immutable.eaten_weight == 3 and retrigger_joker.ability.immutable.eaten_type == 2 then
                        return 1
                    elseif retrigger_joker.ability.immutable.eaten_weight == 4 and retrigger_joker.ability.immutable.eaten_type == 1 then
                        return 2
                    end
                end
                return 0
            end,
        }
    end,
}

SMODS.Joker{ -- Shark (97)
    key = "shark",
    name = "Shark",
    artist_credits = {"huycorn"},
    atlas = "20k_miles_under_the_sea",
    saga_group = "20k_miles_under_the_sea",
    pools = {[SAGA_GROUP_POOL["20k"]] = true},
    pos = { x = 5, y = 5 },
    config = {immutable = {depth_level = 1, weight_level = 4, depth_range = {1, 3}, target_range = {-2, -1}, no_fish_effect = true}, extra = {chips = 0, eat_add = 25, eor_sub = 25}},
    attributes = {"chips", "scaling", "destroy_card"},
    rarity = 2,
    cost = 6,
    blueprint_compat = true,
    demicoloncompat = true,
    eternal_compat = false,
    perishable_compat = false,
    set_ability = function(self, card, initial, delay_sprites)
        if not G.GAME.story_mode or (G.STAGE == G.STAGES.MAIN_MENU and not Sagatro.config.DisableOtherJokers) then
            card.ability.extra.chips = 125
        end
    end,
    calculate = function(self, card, context)
        if context.setting_blind and not card.getting_sliced and not context.blueprint and not context.retrigger_joker then
            if card.area == G.consumeables or G.jokers.cards[1] == card then return end
            local pos = Sagatro.get_pos(card)
            local eaten_fish = {}
            local total_addition = 0
            for i = pos-2, pos-1 do
                local joker = G.jokers.cards[i]
                if joker and not card.getting_sliced
                and not SMODS.is_eternal(joker, card) and not joker.getting_sliced
                and joker.ability.immutable and joker.ability.immutable.weight_level
                and joker.ability.immutable.weight_level < card.ability.immutable.weight_level then
                    eaten_fish[#eaten_fish+1] = joker
                    total_addition = total_addition + joker.ability.immutable.weight_level
                end
            end
            G.GAME.joker_buffer = G.GAME.joker_buffer - #eaten_fish
            for _, fish in ipairs(eaten_fish) do
                fish.getting_sliced = true
            end
            if #eaten_fish > 0 then
                G.E_MANAGER:add_event(Event({func = function()
                    G.GAME.joker_buffer = 0
                    card:juice_up(0.8, 0.8)
                    for _, fish in ipairs(eaten_fish) do
                        fish:start_dissolve({G.C.RED}, true, 1.6)
                    end
                    play_sound('sgt_swallow', 0.96+math.random()*0.08, 0.7)
                return true end }))
                SMODS.scale_card(card, {
                    ref_table = card.ability.extra,
                    ref_value = "chips",
                    scalar_value = "eat_add",
                    operation = function(ref_table, ref_value, initial, scaling)
                        ref_table[ref_value] = initial + scaling*total_addition
                    end,
                    scaling_message = {
                        message = localize{type = 'variable', key = 'a_chips', vars = {card.ability.extra.chips + card.ability.extra.eat_add*total_addition}},
                        colour = G.C.BLUE,
                        no_juice = true
                    }
                })
                return nil, true
            end
        end
        if (context.joker_main and to_big(card.ability.extra.chips) > to_big(0)) or context.forcetrigger then
            if context.forcetrigger then
                SMODS.scale_card(card, {
                    ref_table = card.ability.extra,
                    ref_value = "chips",
                    scalar_value = "eat_add",
                    no_message = true
                })
            end
            return {
                chip_mod = card.ability.extra.chips,
                message = localize{type = 'variable', key = 'a_chips', vars = {card.ability.extra.chips}}
            }
        end
        if context.end_of_round and not context.game_over and context.main_eval and not context.blueprint and not context.retrigger_joker then
            SMODS.scale_card(card, {
                ref_table = card.ability.extra,
                ref_value = "chips",
                scalar_value = "eor_sub",
                operation = function(ref_table, ref_value, initial, scaling)
                    ref_table[ref_value] = math.max(initial - scaling, 0)
                end,
                scaling_message = {
                    message = localize{type = 'variable', key = 'a_chips_minus', vars = {card.ability.extra.eor_sub}},
                    colour = G.C.BLUE,
                }
            })
            return nil, true
        end
    end,
    in_pool = function(self, args)
        if G.GAME.story_mode then
            local submarine = SMODS.find_card("j_sgt_submarine", true)[1]
            if submarine then
                local i_start, i_end = self.config.immutable.depth_range[1], self.config.immutable.depth_range[2]
                for i = i_start, i_end do
                    if i == submarine.ability.immutable.depth_level then
                        return true
                    end
                end
            end
            return false
        end
        return true
    end,
    loc_vars = function(self, info_queue, card)
        if G.GAME.fish_vars and Sagatro.config.ViewFishProperties then
            info_queue[#info_queue+1] = {set = "Other", key = "sgt_fish_vars"}
        end
        return {vars = {card.ability.extra.chips, card.ability.extra.eat_add, card.ability.extra.eor_sub},
        fish_vars = {
            card.ability.immutable.depth_level,
            self.rarity,
            card.ability.immutable.weight_level,
            card.ability.immutable.depth_range[1],
            card.ability.immutable.depth_range[2],
        }}
    end,
    set_badges = function(self, card, badges)
        badges[#badges+1] = create_badge(localize('ph_20k'), G.C.SGT_SAGADITION, G.C.WHITE, 1 )
    end,
    joker_display_def = function(JokerDisplay)
        return {
            text = {
                { text = "+" },
                { ref_table = "card.ability.extra", ref_value = "chips", retrigger_type = "mult" }
            },
            text_config = { colour = G.C.CHIPS },
        }
    end,
}

SMODS.Joker{ -- Seal (98)
    key = "seal",
    name = "Seal",
    artist_credits = {"huycorn"},
    atlas = "20k_miles_under_the_sea",
    saga_group = "20k_miles_under_the_sea",
    pools = {[SAGA_GROUP_POOL["20k"]] = true},
    pos = { x = 6, y = 4 },
    config = {immutable = {depth_level = 1, weight_level = 3, depth_range = {1, 4}, target_offset = -1}, type = "Flush"},
    attributes = {"hand_type", "destroy_card"},
    rarity = 2,
    cost = 6,
    blueprint_compat = false,
    demicoloncompat = false,
    eternal_compat = false,
    perishable_compat = true,
    calculate = function(self, card, context)
        if context.poker_hands and next(context.poker_hands[card.ability.type]) then
            if context.destroy_card and context.cardarea == G.play then
                if context.destroy_card == context.scoring_hand[1]
                or context.destroy_card == context.scoring_hand[#context.scoring_hand] then
                    return {remove = true}
                end
            end
        end
    end,
    in_pool = function(self, args)
        if G.GAME.story_mode then
            local submarine = SMODS.find_card("j_sgt_submarine", true)[1]
            if submarine then
                local i_start, i_end = self.config.immutable.depth_range[1], self.config.immutable.depth_range[2]
                for i = i_start, i_end do
                    if i == submarine.ability.immutable.depth_level then
                        return true
                    end
                end
            end
            return false
        end
        return true
    end,
    loc_vars = function(self, info_queue, card)
        Sagatro.fish_loc_vars(info_queue, card)
        if G.GAME.fish_vars and Sagatro.config.ViewFishProperties then
            info_queue[#info_queue+1] = {set = "Other", key = "sgt_fish_vars"}
        end
        return {vars = {localize(card.ability.type, 'poker_hands')},
        fish_vars = {
            card.ability.immutable.depth_level,
            self.rarity,
            card.ability.immutable.weight_level,
            card.ability.immutable.depth_range[1],
            card.ability.immutable.depth_range[2],
        }}
    end,
    set_badges = function(self, card, badges)
        badges[#badges+1] = create_badge(localize('ph_20k'), G.C.SGT_SAGADITION, G.C.WHITE, 1 )
    end,
    joker_display_def = function(JokerDisplay)
        return {
            reminder_text = {
                { text = "(" },
                { ref_table = "card.joker_display_values", ref_value = "localized_text", colour = G.C.ORANGE },
                { text = ")" },
            },
            calc_function = function(card)
                card.joker_display_values.localized_text = localize(card.ability.type, 'poker_hands')
                card.joker_display_values.is_high_card = false
                if card.ability.immutable.eaten_weight == 3 and card.ability.immutable.eaten_type == 2 then
                    local text, _, _ = JokerDisplay.evaluate_hand()
                    if text == "High Card" then
                        card.joker_display_values.is_high_card = true
                    end
                end
            end,
            retrigger_function = function(playing_card, scoring_hand, held_in_hand, joker_card)
                local first_card = scoring_hand and JokerDisplay.calculate_leftmost_card(scoring_hand)
                return held_in_hand and joker_card.joker_display_values and joker_card.joker_display_values.is_high_card and first_card and playing_card == first_card
                and (joker_card.ability.immutable or {}).eaten_weight == 3 and (joker_card.ability.immutable or {}).eaten_type == 2
                and 2*JokerDisplay.calculate_joker_triggers(joker_card) or 0
            end,
            retrigger_joker_function = function(card, retrigger_joker)
                if card == retrigger_joker and card.ability.immutable and retrigger_joker.ability.immutable then
                    if retrigger_joker.ability.immutable.eaten_weight == 3 and retrigger_joker.ability.immutable.eaten_type == 2 then
                        return 1
                    elseif retrigger_joker.ability.immutable.eaten_weight == 4 and retrigger_joker.ability.immutable.eaten_type == 1 then
                        return 2
                    end
                end
                return 0
            end,
        }
    end,
}

SMODS.Joker{ -- Narwhal (99)
    key = "narwhal",
    name = "Narwhal",
    artist_credits = {"huycorn"},
    atlas = "20k_miles_under_the_sea",
    saga_group = "20k_miles_under_the_sea",
    pools = {[SAGA_GROUP_POOL["20k"]] = true},
    pos = { x = 5, y = 6 },
    config = {immutable = {depth_level = 4, weight_level = 4, depth_range = {1, 4}}, extra = {xmult = 1, xmult_mod = 0.2}},
    attributes = {"xmult", "scaling", "destroy_card"},
    rarity = 3,
    cost = 9,
    blueprint_compat = true,
    demicoloncompat = true,
    eternal_compat = false,
    perishable_compat = true,
    calculate = function(self, card, context)
        if context.setting_blind and not card.getting_sliced and not context.blueprint and not context.retrigger_joker then
            if card.area == G.consumeables or G.jokers.cards[1] == card then return end
            local pos = Sagatro.get_pos(card)
            local impaled_jokers = {}
            local total_sell_cost = 0
            for i = pos-1, 1, -1 do
                local joker = G.jokers.cards[i]
                if joker and not card.getting_sliced and not joker.getting_sliced then
                    if not SMODS.is_eternal(joker, card) then
                        impaled_jokers[#impaled_jokers+1] = joker
                        total_sell_cost = total_sell_cost + joker.sell_cost
                    else break end
                end
            end
            G.GAME.joker_buffer = G.GAME.joker_buffer - #impaled_jokers
            for _, impaled_joker in ipairs(impaled_jokers) do
                impaled_joker.getting_sliced = true
            end
            if #impaled_jokers > 0 then
                G.E_MANAGER:add_event(Event({func = function()
                    G.GAME.joker_buffer = 0
                    card:juice_up(0.8, 0.8)
                    for _, impaled_joker in ipairs(impaled_jokers) do
                        impaled_joker:start_dissolve({G.C.RED}, true, 1.6)
                    end
                    play_sound('sgt_narwhal_impale', 0.96+math.random()*0.08, 0.7)
                return true end }))
                SMODS.scale_card(card, {
                    ref_table = card.ability.extra,
                    ref_value = "xmult",
                    scalar_value = "xmult_mod",
                    operation = function(ref_table, ref_value, initial, scaling)
                        ref_table[ref_value] = initial + scaling*total_sell_cost
                    end,
                    scaling_message = {
                        message = localize{type = 'variable', key = 'a_xmult', vars = {card.ability.extra.xmult + card.ability.extra.xmult_mod*total_sell_cost}},
                        colour = G.C.RED,
                        no_juice = true
                    }
                })
                return nil, true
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
    end,
    in_pool = function(self, args)
        if G.GAME.story_mode then
            local submarine = SMODS.find_card("j_sgt_submarine", true)[1]
            if submarine then
                local i_start, i_end = self.config.immutable.depth_range[1], self.config.immutable.depth_range[2]
                for i = i_start, i_end do
                    if i == submarine.ability.immutable.depth_level then
                        return true
                    end
                end
            end
            return false
        end
        return true
    end,
    loc_vars = function(self, info_queue, card)
        if G.GAME.fish_vars and Sagatro.config.ViewFishProperties then
            info_queue[#info_queue+1] = {set = "Other", key = "sgt_fish_vars"}
        end
        return {vars = {card.ability.extra.xmult},
        fish_vars = {
            card.ability.immutable.depth_level,
            self.rarity,
            card.ability.immutable.weight_level,
            card.ability.immutable.depth_range[1],
            card.ability.immutable.depth_range[2],
        }}
    end,
    set_badges = function(self, card, badges)
        badges[#badges+1] = create_badge(localize('ph_20k'), G.C.SGT_SAGADITION, G.C.WHITE, 1 )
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
        }
    end,
}

SMODS.Joker{ -- Sea Angel (100)
    key = "sea_angel",
    name = "Sea Angel",
    artist_credits = {"huycorn"},
    atlas = "20k_miles_under_the_sea",
    saga_group = "20k_miles_under_the_sea",
    pools = {[SAGA_GROUP_POOL["20k"]] = true},
    pos = { x = 1, y = 4 },
    config = {type = "Three of a Kind", immutable = {depth_level = 5, weight_level = 1, depth_range = {1, 5}}, extra = {e_mult = 1.23}},
    attributes = {"emult", "hand_type"},
    rarity = "sgt_obscure",
    cost = 12,
    blueprint_compat = true,
    demicoloncompat = true,
    eternal_compat = false,
    perishable_compat = true,
    calculate = function(self, card, context)
        if (context.joker_main and next(context.poker_hands[card.ability.type])) or context.forcetrigger then
            return {
                sgt_e_mult = card.ability.extra.e_mult
            }
        end
    end,
    in_pool = function(self, args)
        if G.GAME.story_mode then
            local submarine = SMODS.find_card("j_sgt_submarine", true)[1]
            if submarine then
                local i_start, i_end = self.config.immutable.depth_range[1], self.config.immutable.depth_range[2]
                for i = i_start, i_end do
                    if i == submarine.ability.immutable.depth_level then
                        return true
                    end
                end
            end
            return false
        end
        return true
    end,
    loc_vars = function(self, info_queue, card)
        if G.GAME.fish_vars and Sagatro.config.ViewFishProperties then
            info_queue[#info_queue+1] = {set = "Other", key = "sgt_fish_vars"}
        end
        return {vars = {card.ability.extra.e_mult, localize(card.ability.type, 'poker_hands')},
        fish_vars = {
            card.ability.immutable.depth_level,
            self.rarity,
            card.ability.immutable.weight_level,
            card.ability.immutable.depth_range[1],
            card.ability.immutable.depth_range[2],
        }}
    end,
    set_badges = function(self, card, badges)
        badges[#badges+1] = create_badge(localize('ph_20k'), G.C.SGT_SAGADITION, G.C.WHITE, 1 )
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
                card.joker_display_values.is_3oak = false
                local _, poker_hands, _ = JokerDisplay.evaluate_hand()
                if poker_hands[card.ability.type] and next(poker_hands[card.ability.type]) then
                    card.joker_display_values.is_3oak = true
                end
                card.joker_display_values.e_mult = card.joker_display_values.is_3oak and card.ability.extra.e_mult or 1
            end,
        }
    end,
}

SMODS.Joker{ -- King Crab (101)
    key = "king_crab",
    name = "King Crab",
    artist_credits = {"huycorn"},
    atlas = "20k_miles_under_the_sea",
    saga_group = "20k_miles_under_the_sea",
    pools = {[SAGA_GROUP_POOL["20k"]] = true},
    pos = { x = 3, y = 6 },
    config = {immutable = {depth_level = 2, weight_level = 2, depth_range = {2, 3}, target_range = {-1, 1}}, fixed_type = "Two Pair"},
    attributes = {"modify_card", "hand_type", "rank", "king"},
    rarity = 2,
    cost = 6,
    blueprint_compat = false,
    demicoloncompat = true,
    eternal_compat = false,
    perishable_compat = true,
    calculate = function(self, card, context)
        if (context.before and not context.blueprint and not context.retrigger_joker
        and context.scoring_name == card.ability.fixed_type) or context.forcetrigger then
            local _card = context.scoring_hand[1]
            if not SMODS.has_no_rank(_card) and _card:get_id() ~= 13 then
                G.E_MANAGER:add_event(Event({
                    func = function()
                        _card:juice_up()
                        assert(SMODS.change_base(_card, nil, "King"))
                        return true
                    end
                }))
            end
            return {
                message = localize("King", "ranks"),
                colour = G.C.RED,
                no_retrigger = true
            }
        end
    end,
    in_pool = function(self, args)
        if G.GAME.story_mode then
            local submarine = SMODS.find_card("j_sgt_submarine", true)[1]
            if submarine then
                local i_start, i_end = self.config.immutable.depth_range[1], self.config.immutable.depth_range[2]
                for i = i_start, i_end do
                    if i == submarine.ability.immutable.depth_level then
                        return true
                    end
                end
            end
            return false
        end
        return true
    end,
    loc_vars = function(self, info_queue, card)
        Sagatro.fish_loc_vars(info_queue, card)
        if G.GAME.fish_vars and Sagatro.config.ViewFishProperties then
            info_queue[#info_queue+1] = {set = "Other", key = "sgt_fish_vars"}
        end
        return {vars = {localize(card.ability.fixed_type, 'poker_hands')},
        fish_vars = {
            card.ability.immutable.depth_level,
            self.rarity,
            card.ability.immutable.weight_level,
            card.ability.immutable.depth_range[1],
            card.ability.immutable.depth_range[2],
        }}
    end,
    set_badges = function(self, card, badges)
        badges[#badges+1] = create_badge(localize('ph_20k'), G.C.SGT_SAGADITION, G.C.WHITE, 1 )
    end,
    joker_display_def = function(JokerDisplay)
        return {
            reminder_text = {
                { text = "(" },
                { ref_table = "card.joker_display_values", ref_value = "localized_text", colour = G.C.ORANGE },
                { text = ")" },
            },
            calc_function = function(card)
                card.joker_display_values.localized_text = localize(card.ability.fixed_type, 'poker_hands')
                card.joker_display_values.is_high_card = false
                if card.ability.immutable.eaten_weight == 3 and card.ability.immutable.eaten_type == 2 then
                    local text, _, _ = JokerDisplay.evaluate_hand()
                    if text == "High Card" then
                        card.joker_display_values.is_high_card = true
                    end
                end
            end,
            retrigger_function = function(playing_card, scoring_hand, held_in_hand, joker_card)
                local first_card = scoring_hand and JokerDisplay.calculate_leftmost_card(scoring_hand)
                return held_in_hand and joker_card.joker_display_values and joker_card.joker_display_values.is_high_card and first_card and playing_card == first_card
                and (joker_card.ability.immutable or {}).eaten_weight == 3 and (joker_card.ability.immutable or {}).eaten_type == 2
                and 2*JokerDisplay.calculate_joker_triggers(joker_card) or 0
            end,
            retrigger_joker_function = function(card, retrigger_joker)
                if card == retrigger_joker and card.ability.immutable and retrigger_joker.ability.immutable then
                    if retrigger_joker.ability.immutable.eaten_weight == 3 and retrigger_joker.ability.immutable.eaten_type == 2 then
                        return 1
                    elseif retrigger_joker.ability.immutable.eaten_weight == 4 and retrigger_joker.ability.immutable.eaten_type == 1 then
                        return 2
                    end
                end
                return 0
            end,
        }
    end,
}

SMODS.Joker{ -- Coelacanthiformes (102)
    key = "coelacanthiformes",
    name = "Coelacanthiformes",
    artist_credits = {"huycorn"},
    atlas = "20k_miles_under_the_sea",
    saga_group = "20k_miles_under_the_sea",
    pools = {[SAGA_GROUP_POOL["20k"]] = true},
    pos = { x = 1, y = 3 },
    config = {immutable = {depth_level = 3, weight_level = 3, depth_range = {2, 3}, target_offset = -1}, extra = {}},
    attributes = {"destroy_card", "rank", "four", "tarot", "generation"},
    rarity = 3,
    cost = 7,
    blueprint_compat = false,
    demicoloncompat = true,
    eternal_compat = false,
    perishable_compat = false,
    calculate = function(self, card, context)
        if (context.discard and not context.blueprint) or context.forcetrigger then
            if ((G.GAME.current_round.discards_used <= 0 and #context.full_hand == 1 and context.other_card:get_id() == 4)
            and #G.consumeables.cards + G.GAME.consumeable_buffer < G.consumeables.config.card_limit) or context.forcetrigger then
                if not context.forcetrigger then G.GAME.consumeable_buffer = G.GAME.consumeable_buffer + 1 end
                return {
                    extra = {focus = card, message = localize('k_prevented_ex'), instant = true, func = function()
                        G.E_MANAGER:add_event(Event({
                            trigger = 'before',
                            delay = 0.0,
                            func = (function()
                                assert(SMODS.add_card({
                                    set = "Tarot",
                                    key = "c_death",
                                }))
                                G.GAME.consumeable_buffer = 0
                            return true
                        end)}))
                    end},
                    colour = G.C.SECONDARY_SET.Tarot,
                    remove = not context.forcetrigger,
                    card = card,
                }
            end
        end
    end,
    in_pool = function(self, args)
        if G.GAME.story_mode then
            local submarine = SMODS.find_card("j_sgt_submarine", true)[1]
            if submarine then
                local i_start, i_end = self.config.immutable.depth_range[1], self.config.immutable.depth_range[2]
                for i = i_start, i_end do
                    if i == submarine.ability.immutable.depth_level then
                        return true
                    end
                end
            end
            return false
        end
        return true
    end,
    loc_vars = function(self, info_queue, card)
        info_queue[#info_queue+1] = G.P_CENTERS.c_death
        Sagatro.fish_loc_vars(info_queue, card)
        if G.GAME.fish_vars and Sagatro.config.ViewFishProperties then
            info_queue[#info_queue+1] = {set = "Other", key = "sgt_fish_vars"}
        end
        return {vars = {localize{type = 'name_text', set = "Tarot", key = "c_death", nodes = {}}},
        fish_vars = {
            card.ability.immutable.depth_level,
            self.rarity,
            card.ability.immutable.weight_level,
            card.ability.immutable.depth_range[1],
            card.ability.immutable.depth_range[2],
        }}
    end,
    set_badges = function(self, card, badges)
        badges[#badges+1] = create_badge(localize('ph_20k'), G.C.SGT_SAGADITION, G.C.WHITE, 1 )
    end,
    joker_display_def = function(JokerDisplay)
        return {
            text = {
                { ref_table = "card.joker_display_values", ref_value = "death_count", colour = G.C.GOLD, retrigger_type = "mult" },
            },
            calc_function = function(card)
                local is_discarding_one_card = #G.hand.highlighted == 1
                local is_four = G.hand.highlighted[1] and G.hand.highlighted[1]:get_id() == 4
                card.joker_display_values.active = G.GAME and G.GAME.current_round.discards_used == 0
                and G.GAME.current_round.discards_left > 0
                card.joker_display_values.death_count = card.joker_display_values.active
                and is_discarding_one_card and ("+" .. (is_four and 1 or 0)) or "-"
                card.joker_display_values.is_high_card = false
                if card.ability.immutable.eaten_weight == 3 and card.ability.immutable.eaten_type == 2 then
                    local text, _, _ = JokerDisplay.evaluate_hand()
                    if text == "High Card" then
                        card.joker_display_values.is_high_card = true
                    end
                end
            end,
            style_function = function(card, text, reminder_text, extra)
                if text and text.children[1] then
                    text.children[1].config.colour = card.joker_display_values.active and #G.hand.highlighted == 1
                    and G.C.SECONDARY_SET.Tarot or G.C.UI.TEXT_INACTIVE
                end
                return false
            end,
            retrigger_function = function(playing_card, scoring_hand, held_in_hand, joker_card)
                local first_card = scoring_hand and JokerDisplay.calculate_leftmost_card(scoring_hand)
                return held_in_hand and joker_card.joker_display_values and joker_card.joker_display_values.is_high_card and first_card and playing_card == first_card
                and (joker_card.ability.immutable or {}).eaten_weight == 3 and (joker_card.ability.immutable or {}).eaten_type == 2
                and 2*JokerDisplay.calculate_joker_triggers(joker_card) or 0
            end,
            retrigger_joker_function = function(card, retrigger_joker)
                if card == retrigger_joker and card.ability.immutable and retrigger_joker.ability.immutable then
                    if retrigger_joker.ability.immutable.eaten_weight == 3 and retrigger_joker.ability.immutable.eaten_type == 2 then
                        return 1
                    elseif retrigger_joker.ability.immutable.eaten_weight == 4 and retrigger_joker.ability.immutable.eaten_type == 1 then
                        return 2
                    end
                end
                return 0
            end,
        }
    end
}

SMODS.Joker{ -- Nautilus (103)
    key = "nautilus",
    name = "Nautilus",
    artist_credits = {"huycorn"},
    atlas = "20k_miles_under_the_sea",
    saga_group = "20k_miles_under_the_sea",
    pools = {[SAGA_GROUP_POOL["20k"]] = true},
    pos = { x = 0, y = 6 },
    config = {immutable = {depth_level = 3, weight_level = 1, depth_range = {2, 3}}, extra = {rank_ids = {14, 2, 3, 5, 8, 13}, count = 0}},
    attributes = {"retrigger", "rank", "ace", "two", "three", "five", "eight", "king"},
    rarity = "sgt_obscure",
    cost = 14,
    blueprint_compat = true,
    demicoloncompat = false,
    eternal_compat = false,
    perishable_compat = true,
    calculate = function(self, card, context)
        if context.before and not context.blueprint and not context.retrigger_joker then
            card.ability.extra.count = 0
            for _, v in ipairs(context.scoring_hand) do
                if table.contains(card.ability.extra.rank_ids, v:get_id()) then
                    card.ability.extra.count = card.ability.extra.count + 1
                end
            end
        end
        if context.repetition and context.cardarea == G.play and card.ability.extra.count > 0 then
            return {
                message = localize('k_again_ex'),
                repetitions = card.ability.extra.count,
                card = card,
            }
        end
    end,
    in_pool = function(self, args)
        if G.GAME.story_mode then
            local submarine = SMODS.find_card("j_sgt_submarine", true)[1]
            if submarine then
                local i_start, i_end = self.config.immutable.depth_range[1], self.config.immutable.depth_range[2]
                for i = i_start, i_end do
                    if i == submarine.ability.immutable.depth_level then
                        return true
                    end
                end
            end
            return false
        end
        return true
    end,
    loc_vars = function(self, info_queue, card)
        if G.GAME.fish_vars and Sagatro.config.ViewFishProperties then
            info_queue[#info_queue+1] = {set = "Other", key = "sgt_fish_vars"}
        end
        return {
            fish_vars = {
                card.ability.immutable.depth_level,
                self.rarity,
                card.ability.immutable.weight_level,
                card.ability.immutable.depth_range[1],
                card.ability.immutable.depth_range[2],
            }
        }
    end,
    set_badges = function(self, card, badges)
        badges[#badges+1] = create_badge(localize('ph_20k'), G.C.SGT_SAGADITION, G.C.WHITE, 1 )
    end,
    joker_display_def = function(JokerDisplay)
        return {
            text = {
                { text = "x" },
                { ref_table = "card.joker_display_values", ref_value = "retriggers", retrigger_type = "mult" },
            },
            reminder_text = {
                { text = "(" },
                { ref_table = "card.joker_display_values", ref_value = "localized_text_ace" },
                { text = ", 2, 3, 5, 8, " },
                { ref_table = "card.joker_display_values", ref_value = "localized_text_king" },
                { text = ")" },
            },
            calc_function = function(card)
                local playing_hand = next(G.play.cards) or next(G.hand.highlighted)
                local count = 0
                local text, _, scoring_hand = JokerDisplay.evaluate_hand()
                if text ~= 'Unknown' then
                    for _, scoring_card in pairs(scoring_hand) do
                        if table.contains(card.ability.extra.rank_ids, scoring_card:get_id()) then
                            count = count + 1
                        end
                    end
                end
                card.joker_display_values.retriggers = count
                card.joker_display_values.localized_text_ace = localize("Ace", "ranks")
                card.joker_display_values.localized_text_king = localize("King", "ranks")
            end,
            retrigger_function = function(playing_card, scoring_hand, held_in_hand, joker_card)
                if held_in_hand then return 0 end
                return table.contains(joker_card.ability.extra.rank_ids, playing_card:get_id())
                and joker_card.joker_display_values.retriggers * JokerDisplay.calculate_joker_triggers(joker_card) or 0
            end,
        }
    end,
}

SMODS.Joker{ -- Lantern Fish (104)
    key = "lantern_fish",
    name = "Lantern Fish",
    artist_credits = {"huycorn"},
    atlas = "20k_miles_under_the_sea",
    saga_group = "20k_miles_under_the_sea",
    pools = {[SAGA_GROUP_POOL["20k"]] = true},
    pos = { x = 6, y = 5 },
    config = {immutable = {depth_level = 4, weight_level = 1, depth_range = {2, 4}}, extra = {rarity_mod = 3}},
    attributes = {"modify_weight"},
    rarity = 2,
    cost = 7,
    blueprint_compat = false,
    demicoloncompat = false,
    eternal_compat = false,
    perishable_compat = true,
    add_to_deck = function(self, card, from_debuff)
        G.GAME.rare_mod = G.GAME.rare_mod * card.ability.extra.rarity_mod
        G.GAME.sgt_obscure_mod = G.GAME.sgt_obscure_mod * card.ability.extra.rarity_mod
    end,
    remove_from_deck = function(self, card, from_debuff)
        G.GAME.rare_mod = G.GAME.rare_mod / card.ability.extra.rarity_mod
        G.GAME.sgt_obscure_mod = G.GAME.sgt_obscure_mod / card.ability.extra.rarity_mod
    end,
    in_pool = function(self, args)
        if G.GAME.story_mode then
            local submarine = SMODS.find_card("j_sgt_submarine", true)[1]
            if submarine then
                local i_start, i_end = self.config.immutable.depth_range[1], self.config.immutable.depth_range[2]
                for i = i_start, i_end do
                    if i == submarine.ability.immutable.depth_level then
                        return true
                    end
                end
            end
            return false
        end
        return true
    end,
    loc_vars = function(self, info_queue, card)
        if G.GAME.fish_vars and Sagatro.config.ViewFishProperties then
            info_queue[#info_queue+1] = {set = "Other", key = "sgt_fish_vars"}
        end
        return {vars = {card.ability.extra.rarity_mod},
        fish_vars = {
            card.ability.immutable.depth_level,
            self.rarity,
            card.ability.immutable.weight_level,
            card.ability.immutable.depth_range[1],
            card.ability.immutable.depth_range[2],
        }}
    end,
    set_badges = function(self, card, badges)
        badges[#badges+1] = create_badge(localize('ph_20k'), G.C.SGT_SAGADITION, G.C.WHITE, 1 )
    end,
}

SMODS.Joker{ -- Stomiidae (105)
    key = "stomiidae",
    name = "Stomiidae",
    artist_credits = {"huycorn"},
    atlas = "20k_miles_under_the_sea",
    saga_group = "20k_miles_under_the_sea",
    pools = {[SAGA_GROUP_POOL["20k"]] = true},
    pos = { x = 1, y = 6 },
    config = {immutable = {depth_level = 4, weight_level = 1, depth_range = {2, 4}}, extra = {xmult = 1, spade_add = 0.5, eor_sub = 1}},
    attributes = {"xmult", "scaling", "suit", "spades", "modify_card", "destroy_card"},
    rarity = "sgt_obscure",
    cost = 14,
    blueprint_compat = true,
    demicoloncompat = true,
    eternal_compat = false,
    perishable_compat = true,
    calculate = function(self, card, context)
        if context.before and not context.blueprint then
            local count = 0
            for _, v in ipairs(context.scoring_hand) do
                if v:is_suit("Spades", true) then
                    count = count + 1
                    G.E_MANAGER:add_event(Event({
                        func = function()
                            v:juice_up()
                            return true
                        end
                    }))
                end
            end
            if count > 0 then
                SMODS.scale_card(card, {
                    ref_table = card.ability.extra,
                    ref_value = "xmult",
                    scalar_value = "spade_add",
                    operation = function(ref_table, ref_value, initial, scaling)
                        ref_table[ref_value] = initial + scaling*count
                    end,
                    scaling_message = {
                        message = localize('k_upgrade_ex'),
                        colour = G.C.RED,
                        card = card,
                    }
                })
                return nil, true
            end
        end
        if context.individual and context.cardarea == G.play and not context.blueprint then
            if not context.other_card.debuff then
                local temp = context.other_card
                if not SMODS.has_no_rank(temp) and temp:get_id() ~= 2 and temp:is_suit("Spades") then
                    G.E_MANAGER:add_event(Event({
                        func = function()
                            assert(SMODS.modify_rank(temp, -1))
                            return true
                        end
                    }))
                end
            end
        end
        if context.destroy_card and context.cardarea == G.play and not context.blueprint and not context.retrigger_joker then
            if not context.destroy_card.debuff then
                local temp = context.destroy_card
                if not SMODS.has_no_rank(temp) and temp:get_id() == 2 and temp:is_suit("Spades") then
                    return {remove = true}
                end
            end
        end
        if (context.joker_main and to_big(card.ability.extra.xmult) > to_big(1)) or context.forcetrigger then
            if context.forcetrigger then
                SMODS.scale_card(card, {
                    ref_table = card.ability.extra,
                    ref_value = "xmult",
                    scalar_value = "spade_add",
                    no_message = true
                })
            end
            return {
                message = localize{type='variable', key='a_xmult', vars={card.ability.extra.xmult}},
                Xmult_mod = card.ability.extra.xmult
            }
        end
        if context.end_of_round and not context.game_over and context.main_eval and not context.blueprint and not context.retrigger_joker then
            local hungry = to_big(card.ability.extra.xmult - card.ability.extra.eor_sub) < to_big(1)
            SMODS.scale_card(card, {
                ref_table = card.ability.extra,
                ref_value = "xmult",
                scalar_value = "eor_sub",
                operation = function(ref_table, ref_value, initial, scaling)
                    ref_table[ref_value] = math.max(initial - scaling, 1)
                end,
                scaling_message = {
                    message = hungry and localize("k_hungry_ex") or localize("k_digest_ex"),
                    colour = G.C.RED,
                    card = card,
                }
            })
            return nil, true
        end
    end,
    in_pool = function(self, args)
        if G.GAME.story_mode then
            local submarine = SMODS.find_card("j_sgt_submarine", true)[1]
            if submarine then
                local i_start, i_end = self.config.immutable.depth_range[1], self.config.immutable.depth_range[2]
                for i = i_start, i_end do
                    if i == submarine.ability.immutable.depth_level then
                        return true
                    end
                end
            end
            return false
        end
        return true
    end,
    loc_vars = function(self, info_queue, card)
        if G.GAME.fish_vars and Sagatro.config.ViewFishProperties then
            info_queue[#info_queue+1] = {set = "Other", key = "sgt_fish_vars"}
        end
        return {vars = {card.ability.extra.xmult, card.ability.extra.spade_add, card.ability.extra.eor_sub},
        fish_vars = {
            card.ability.immutable.depth_level,
            self.rarity,
            card.ability.immutable.weight_level,
            card.ability.immutable.depth_range[1],
            card.ability.immutable.depth_range[2],
        }}
    end,
    set_badges = function(self, card, badges)
        badges[#badges+1] = create_badge(localize('ph_20k'), G.C.SGT_SAGADITION, G.C.WHITE, 1 )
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
                { ref_table = "card.joker_display_values", ref_value = "stomiidae_suit", colour = lighten(loc_colour("spades"), 0.35) },
                { text = ")" },
            },
            calc_function = function(card)
                card.joker_display_values.stomiidae_suit = localize("Spades", 'suits_singular')
            end
        }
    end,
}

SMODS.Joker{ -- Electric Eel (106)
    key = "electric_eel",
    name = "Electric Eel",
    artist_credits = {"huycorn"},
    atlas = "20k_miles_under_the_sea",
    saga_group = "20k_miles_under_the_sea",
    pools = {[SAGA_GROUP_POOL["20k"]] = true},
    pos = { x = 4, y = 2 },
    config = {immutable = {depth_level = 4, weight_level = 3, depth_range = {3, 4}, target_offset = -1}, extra = {}},
    attributes = {"retrigger", "enhancements"},
    rarity = 2,
    cost = 6,
    blueprint_compat = true,
    demicoloncompat = false,
    eternal_compat = false,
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
    end,
    in_pool = function(self, args)
        if G.GAME.story_mode then
            local submarine = SMODS.find_card("j_sgt_submarine", true)[1]
            if submarine then
                local i_start, i_end = self.config.immutable.depth_range[1], self.config.immutable.depth_range[2]
                for i = i_start, i_end do
                    if i == submarine.ability.immutable.depth_level then
                        return true
                    end
                end
            end
            return false
        end
        return true
    end,
    loc_vars = function(self, info_queue, card)
        Sagatro.enh_group_info_queue(info_queue, Sagatro.metallic_enhancement_list)
        Sagatro.fish_loc_vars(info_queue, card)
        if G.GAME.fish_vars and Sagatro.config.ViewFishProperties then
            info_queue[#info_queue+1] = {set = "Other", key = "sgt_fish_vars"}
        end
        return {
            fish_vars = {
                card.ability.immutable.depth_level,
                self.rarity,
                card.ability.immutable.weight_level,
                card.ability.immutable.depth_range[1],
                card.ability.immutable.depth_range[2],
            }
        }
    end,
    set_badges = function(self, card, badges)
        badges[#badges+1] = create_badge(localize('ph_20k'), G.C.SGT_SAGADITION, G.C.WHITE, 1 )
    end,
    joker_display_def = function(JokerDisplay)
        return {
            calc_function = function(card)
                card.joker_display_values.is_high_card = false
                if card.ability.immutable.eaten_weight == 3 and card.ability.immutable.eaten_type == 2 then
                    local text, _, _ = JokerDisplay.evaluate_hand()
                    if text == "High Card" then
                        card.joker_display_values.is_high_card = true
                    end
                end
            end,
            retrigger_function = function(playing_card, scoring_hand, held_in_hand, joker_card)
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
                    local first_card = scoring_hand and JokerDisplay.calculate_leftmost_card(scoring_hand)
                    count = count + (joker_card.joker_display_values.is_high_card and first_card and playing_card == first_card
                    and (joker_card.ability.immutable or {}).eaten_weight == 3 and (joker_card.ability.immutable or {}).eaten_type == 2
                    and 2*JokerDisplay.calculate_joker_triggers(joker_card) or 0)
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
            retrigger_joker_function = function(card, retrigger_joker)
                if card == retrigger_joker and card.ability.immutable and retrigger_joker.ability.immutable then
                    if retrigger_joker.ability.immutable.eaten_weight == 3 and retrigger_joker.ability.immutable.eaten_type == 2 then
                        return 1
                    elseif retrigger_joker.ability.immutable.eaten_weight == 4 and retrigger_joker.ability.immutable.eaten_type == 1 then
                        return 2
                    end
                end
                return 0
            end,
        }
    end,
}

SMODS.Joker{ -- Big Red Jelly (107)
    key = "big_red_jelly",
    name = "Big Red Jelly",
    artist_credits = {"huycorn"},
    atlas = "20k_miles_under_the_sea",
    saga_group = "20k_miles_under_the_sea",
    pools = {[SAGA_GROUP_POOL["20k"]] = true},
    pos = { x = 4, y = 6 },
    config = {immutable = {depth_level = 4, weight_level = 3, depth_range = {3, 4}, target_offset = 1}, extra = {xmult = 1, xmult_mod = 0.1}},
    attributes = {"xmult", "scaling", "suit", "hearts"},
    rarity = 3,
    cost = 8,
    blueprint_compat = true,
    demicoloncompat = true,
    eternal_compat = false,
    perishable_compat = true,
    calculate = function(self, card, context)
        if context.individual and context.cardarea == G.play and not context.blueprint then
            if context.other_card:is_suit("Hearts") then
                SMODS.scale_card(card, {
                    ref_table = card.ability.extra,
                    ref_value = "xmult",
                    scalar_value = "xmult_mod",
                    scaling_message = {
                        focus = card,
                        message = localize('k_upgrade_ex'),
                        colour = G.C.RED,
                    }
                })
                return nil, true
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
    end,
    in_pool = function(self, args)
        if G.GAME.story_mode then
            local submarine = SMODS.find_card("j_sgt_submarine", true)[1]
            if submarine then
                local i_start, i_end = self.config.immutable.depth_range[1], self.config.immutable.depth_range[2]
                for i = i_start, i_end do
                    if i == submarine.ability.immutable.depth_level then
                        return true
                    end
                end
            end
            return false
        end
        return true
    end,
    loc_vars = function(self, info_queue, card)
        Sagatro.fish_loc_vars(info_queue, card)
        if G.GAME.fish_vars and Sagatro.config.ViewFishProperties then
            info_queue[#info_queue+1] = {set = "Other", key = "sgt_fish_vars"}
        end
        return {vars = {card.ability.extra.xmult, card.ability.extra.xmult_mod},
        fish_vars = {
            card.ability.immutable.depth_level,
            self.rarity,
            card.ability.immutable.weight_level,
            card.ability.immutable.depth_range[1],
            card.ability.immutable.depth_range[2],
        }}
    end,
    set_badges = function(self, card, badges)
        badges[#badges+1] = create_badge(localize('ph_20k'), G.C.SGT_SAGADITION, G.C.WHITE, 1 )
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
            calc_function = function(card)
                card.joker_display_values.is_high_card = false
                if card.ability.immutable.eaten_weight == 3 and card.ability.immutable.eaten_type == 2 then
                    local text, _, _ = JokerDisplay.evaluate_hand()
                    if text == "High Card" then
                        card.joker_display_values.is_high_card = true
                    end
                end
            end,
            retrigger_function = function(playing_card, scoring_hand, held_in_hand, joker_card)
                local first_card = scoring_hand and JokerDisplay.calculate_leftmost_card(scoring_hand)
                return held_in_hand and joker_card.joker_display_values and joker_card.joker_display_values.is_high_card and first_card and playing_card == first_card
                and (joker_card.ability.immutable or {}).eaten_weight == 3 and (joker_card.ability.immutable or {}).eaten_type == 2
                and 2*JokerDisplay.calculate_joker_triggers(joker_card) or 0
            end,
            retrigger_joker_function = function(card, retrigger_joker)
                if card == retrigger_joker and card.ability.immutable and retrigger_joker.ability.immutable then
                    if retrigger_joker.ability.immutable.eaten_weight == 3 and retrigger_joker.ability.immutable.eaten_type == 2 then
                        return 1
                    elseif retrigger_joker.ability.immutable.eaten_weight == 4 and retrigger_joker.ability.immutable.eaten_type == 1 then
                        return 2
                    end
                end
                return 0
            end,
        }
    end,
}

SMODS.Joker{ -- Goblin Shark (108)
    key = "goblin_shark",
    name = "Goblin Shark",
    artist_credits = {"huycorn"},
    atlas = "20k_miles_under_the_sea",
    saga_group = "20k_miles_under_the_sea",
    pools = {[SAGA_GROUP_POOL["20k"]] = true},
    pos = { x = 0, y = 7 },
    config = {immutable = {depth_level = 4, weight_level = 3, depth_range = {3, 4}, target_range = {-2, -1}, no_fish_effect = true}, extra = {dollars = 0, dollar_mod = 5, sub_per_hand = 1}},
    attributes = {"economy", "scaling", "destroy_card"},
    rarity = 3,
    cost = 9,
    blueprint_compat = false,
    demicoloncompat = true,
    eternal_compat = false,
    perishable_compat = true,
    set_ability = function(self, card, initial, delay_sprites)
        if not G.GAME.story_mode or (G.STAGE == G.STAGES.MAIN_MENU and not Sagatro.config.DisableOtherJokers) then
            card.ability.extra.dollars = 15
        end
    end,
    calculate = function(self, card, context)
        if context.setting_blind and not card.getting_sliced and not context.blueprint and not context.retrigger_joker then
            if card.area == G.consumeables or G.jokers.cards[1] == card then return end
            local pos = Sagatro.get_pos(card)
            local eaten_fish = {}
            local total_addition = 0
            for i = pos-2, pos-1 do
                local joker = G.jokers.cards[i]
                if joker and not card.getting_sliced
                and not SMODS.is_eternal(joker, card) and not joker.getting_sliced
                and joker.ability.immutable and joker.ability.immutable.weight_level
                and joker.ability.immutable.weight_level < card.ability.immutable.weight_level then
                    eaten_fish[#eaten_fish+1] = joker
                    total_addition = total_addition + joker.ability.immutable.weight_level
                end
            end
            G.GAME.joker_buffer = G.GAME.joker_buffer - #eaten_fish
            for _, fish in ipairs(eaten_fish) do
                fish.getting_sliced = true
            end
            if #eaten_fish > 0 then
                G.E_MANAGER:add_event(Event({func = function()
                    G.GAME.joker_buffer = 0
                    card:juice_up(0.8, 0.8)
                    for _, fish in ipairs(eaten_fish) do
                        fish:start_dissolve({G.C.RED}, true, 1.6)
                    end
                    play_sound('sgt_swallow', 0.96+math.random()*0.08, 0.7)
                return true end }))
                SMODS.scale_card(card, {
                    ref_table = card.ability.extra,
                    ref_value = "dollars",
                    scalar_value = "dollar_mod",
                    operation = function(ref_table, ref_value, initial, scaling)
                        ref_table[ref_value] = initial + scaling*total_addition
                    end,
                    scaling_message = {
                        message = localize("$")..(card.ability.extra.dollars + card.ability.extra.dollar_mod*total_addition),
                        colour = G.C.GOLD,
                        no_juice = true
                    }
                })
                return nil, true
            end
        end
        if context.forcetrigger then
            SMODS.scale_card(card, {
                ref_table = card.ability.extra,
                ref_value = "dollars",
                scalar_value = "dollar_mod",
                no_message = true
            })
            ease_dollars(card.ability.extra.dollars)
            return nil, true
        end
        if context.after and not context.blueprint and not context.retrigger_joker then
            SMODS.scale_card(card, {
                ref_table = card.ability.extra,
                ref_value = "dollars",
                scalar_value = "sub_per_hand",
                operation = function(ref_table, ref_value, initial, scaling)
                    ref_table[ref_value] = math.max(initial - scaling, 0)
                end,
                scaling_message = {
                    message = "-"..localize("$")..card.ability.extra.sub_per_hand,
                    colour = G.C.GOLD,
                }
            })
            return nil, true
        end
    end,
    calc_dollar_bonus = function(self, card)
        if card.ability.extra.dollars > 0 then
            return card.ability.extra.dollars
        end
    end,
    in_pool = function(self, args)
        if G.GAME.story_mode then
            local submarine = SMODS.find_card("j_sgt_submarine", true)[1]
            if submarine then
                local i_start, i_end = self.config.immutable.depth_range[1], self.config.immutable.depth_range[2]
                for i = i_start, i_end do
                    if i == submarine.ability.immutable.depth_level then
                        return true
                    end
                end
            end
            return false
        end
        return true
    end,
    loc_vars = function(self, info_queue, card)
        if G.GAME.fish_vars and Sagatro.config.ViewFishProperties then
            info_queue[#info_queue+1] = {set = "Other", key = "sgt_fish_vars"}
        end
        return {vars = {card.ability.extra.dollars, card.ability.extra.dollar_mod, card.ability.extra.sub_per_hand},
        fish_vars = {
            card.ability.immutable.depth_level,
            self.rarity,
            card.ability.immutable.weight_level,
            card.ability.immutable.depth_range[1],
            card.ability.immutable.depth_range[2],
        }}
    end,
    set_badges = function(self, card, badges)
        badges[#badges+1] = create_badge(localize('ph_20k'), G.C.SGT_SAGADITION, G.C.WHITE, 1 )
    end,
    joker_display_def = function(JokerDisplay)
        return {
            text = {
                { text = "+$" },
                { ref_table = "card.ability.extra", ref_value = "dollars" },
            },
            text_config = { colour = G.C.GOLD },
            reminder_text = {
                { ref_table = "card.joker_display_values", ref_value = "localized_text" },
            },
            calc_function = function(card)
                card.joker_display_values.localized_text = "(" .. localize("k_round") .. ")"
            end
        }
    end,
}

SMODS.Joker{ -- Colossal Squid (109)
    key = "colossal_squid",
    name = "Colossal Squid",
    artist_credits = {"huycorn"},
    atlas = "20k_miles_under_the_sea",
    saga_group = "20k_miles_under_the_sea",
    pools = {[SAGA_GROUP_POOL["20k"]] = true},
    pos = { x = 1, y = 7 },
    config = {immutable = {depth_level = 4, weight_level = 3, depth_range = {3, 4}, target = "leftmost"}, extra = {target_ids = {10, 11, 12, 13, 14}}},
    attributes = {"retrigger", "rank", "ten", "jack", "queen", "king", "ace"},
    rarity = 3,
    cost = 10,
    blueprint_compat = true,
    demicoloncompat = false,
    eternal_compat = false,
    perishable_compat = true,
    calculate = function(self, card, context)
        if context.repetition and table.contains(card.ability.extra.target_ids, context.other_card:get_id()) then
            if context.cardarea == G.play then
                return {
                    message = localize("k_again_ex"),
                    repetitions = 1,
                    card = card,
                }
            end
            if context.cardarea == G.hand and (next(context.card_effects[1]) or #context.card_effects > 1) then
                return {
                    message = localize("k_again_ex"),
                    repetitions = 1,
                    card = card,
                }
            end
        end
        if context.end_of_round and context.repetition and table.contains(card.ability.extra.target_ids, context.other_card:get_id())
        and context.cardarea == G.hand and (next(context.card_effects[1]) or #context.card_effects > 1) then
            return {
                message = localize("k_again_ex"),
                repetitions = 1,
                card = card,
            }
        end
    end,
    in_pool = function(self, args)
        if G.GAME.story_mode then
            local submarine = SMODS.find_card("j_sgt_submarine", true)[1]
            if submarine then
                local i_start, i_end = self.config.immutable.depth_range[1], self.config.immutable.depth_range[2]
                for i = i_start, i_end do
                    if i == submarine.ability.immutable.depth_level then
                        return true
                    end
                end
            end
            return false
        end
        return true
    end,
    loc_vars = function(self, info_queue, card)
        Sagatro.fish_loc_vars(info_queue, card)
        if G.GAME.fish_vars and Sagatro.config.ViewFishProperties then
            info_queue[#info_queue+1] = {set = "Other", key = "sgt_fish_vars"}
        end
        return {vars = {localize("Jack", "ranks"), localize("Queen", "ranks"), localize("King", "ranks"), localize("Ace", "ranks")},
        fish_vars = {
            card.ability.immutable.depth_level,
            self.rarity,
            card.ability.immutable.weight_level,
            card.ability.immutable.depth_range[1],
            card.ability.immutable.depth_range[2],
        }}
    end,
    set_badges = function(self, card, badges)
        badges[#badges+1] = create_badge(localize('ph_20k'), G.C.SGT_SAGADITION, G.C.WHITE, 1 )
    end,
    joker_display_def = function(JokerDisplay)
        return {
            reminder_text = {
                { text = "(10, " },
                { ref_table = "card.joker_display_values", ref_value = "localized_text_jack" },
                { text = ", " },
                { ref_table = "card.joker_display_values", ref_value = "localized_text_queen" },
                { text = ", " },
                { ref_table = "card.joker_display_values", ref_value = "localized_text_queen" },
                { text = ", " },
                { ref_table = "card.joker_display_values", ref_value = "localized_text_ace" },
                { text = ")" },
            },
            calc_function = function(card)
                card.joker_display_values.localized_text_jack = localize("Jack", "ranks")
                card.joker_display_values.localized_text_queen = localize("Queen", "ranks")
                card.joker_display_values.localized_text_king = localize("King", "ranks")
                card.joker_display_values.localized_text_ace = localize("Ace", "ranks")
                card.joker_display_values.is_high_card = false
                if card.ability.immutable.eaten_weight == 3 and card.ability.immutable.eaten_type == 2 then
                    local text, _, _ = JokerDisplay.evaluate_hand()
                    if text == "High Card" then
                        card.joker_display_values.is_high_card = true
                    end
                end
            end,
            retrigger_function = function(playing_card, scoring_hand, held_in_hand, joker_card)
                local count = 0
                count = table.contains(joker_card.ability.extra.target_ids, playing_card:get_id())
                and JokerDisplay.calculate_joker_triggers(joker_card) or 0
                if held_in_hand then
                    local first_card = scoring_hand and JokerDisplay.calculate_leftmost_card(scoring_hand)
                    count = count + (joker_card.joker_display_values.is_high_card and first_card and playing_card == first_card
                    and (joker_card.ability.immutable or {}).eaten_weight == 3 and (joker_card.ability.immutable or {}).eaten_type == 2
                    and 2*JokerDisplay.calculate_joker_triggers(joker_card) or 0)
                end
                return count
            end,
            retrigger_joker_function = function(card, retrigger_joker)
                if card == retrigger_joker and card.ability.immutable and retrigger_joker.ability.immutable then
                    if retrigger_joker.ability.immutable.eaten_weight == 3 and retrigger_joker.ability.immutable.eaten_type == 2 then
                        return 1
                    elseif retrigger_joker.ability.immutable.eaten_weight == 4 and retrigger_joker.ability.immutable.eaten_type == 1 then
                        return 2
                    end
                end
                return 0
            end,
        }
    end,
}

SMODS.Joker{ -- Sperm Whale (110)
    key = "sperm_whale",
    name = "Sperm Whale",
    artist_credits = {"huycorn"},
    atlas = "20k_miles_under_the_sea",
    saga_group = "20k_miles_under_the_sea",
    pools = {[SAGA_GROUP_POOL["20k"]] = true},
    pos = { x = 2, y = 5 },
    config = {immutable = {depth_level = 4, weight_level = 5, depth_range = {3, 4}, target_range = "leftward", eternal_block = true}, extra = {poker_hand = "High Card", amount = 5}},
    attributes = {"hand_type", "destroy_card"},
    rarity = "sgt_obscure",
    cost = 12,
    blueprint_compat = true,
    demicoloncompat = true,
    eternal_compat = false,
    perishable_compat = false,
    set_ability = function(self, card, initial, delay_sprites)
        card.pending_poker_hand = true
    end,
    update = function(self, card, dt)
        if card.pending_poker_hand and card.area then
            card.pending_poker_hand = nil
            local _poker_hands = {}
            for k, v in pairs(G.GAME.hands) do
                if SMODS.is_poker_hand_visible(k) then _poker_hands[#_poker_hands+1] = k end
            end
            card.ability.extra.poker_hand = pseudorandom_element(_poker_hands, pseudoseed((card.area and card.area.config.type == 'title') and 'false_sperm_whale' or 'sperm_whale'))
        end
    end,
    calculate = function(self, card, context)
        if context.first_hand_drawn then
            if not context.blueprint then
                local eval = function() return G.GAME.current_round.hands_played == 0 and not G.RESET_JIGGLES end
                juice_card_until(card, eval, true)
            end
        end
        if context.before and not context.retrigger_joker
        and G.GAME.current_round.hands_played == 0 and context.scoring_name == card.ability.extra.poker_hand then
            SMODS.smart_level_up_hand(context.blueprint_card or card, card.ability.extra.poker_hand, nil, card.ability.extra.amount)
            if not context.blueprint then
                card.ability.extra.triggered = true
            end
        end
        if context.destroy_card and context.cardarea == G.play and card.ability.extra.triggered then
            return {remove = true}
        end
        if context.after and not context.blueprint and not context.retrigger_joker then
            G.E_MANAGER:add_event(Event({func = function()
                card.ability.extra.triggered = nil
            return true end }))
        end
        if context.end_of_round and not context.game_over and context.main_eval and not context.blueprint and not context.retrigger_joker then
            local _poker_hands = {}
            for k, v in pairs(G.GAME.hands) do
                if SMODS.is_poker_hand_visible(k) then _poker_hands[#_poker_hands+1] = k end
            end
            card.ability.extra.poker_hand = pseudorandom_element(_poker_hands, pseudoseed('sperm_whale'))
            return {
                message = localize(card.ability.extra.poker_hand, "poker_hands"),
                colour = G.C.FILTER,
                card = card,
            }
        end
    end,
    in_pool = function(self, args)
        if G.GAME.story_mode then
            local submarine = SMODS.find_card("j_sgt_submarine", true)[1]
            if submarine then
                local i_start, i_end = self.config.immutable.depth_range[1], self.config.immutable.depth_range[2]
                for i = i_start, i_end do
                    if i == submarine.ability.immutable.depth_level then
                        return true
                    end
                end
            end
            return false
        end
        return true
    end,
    loc_vars = function(self, info_queue, card)
        Sagatro.fish_loc_vars(info_queue, card)
        if G.GAME.fish_vars and Sagatro.config.ViewFishProperties then
            info_queue[#info_queue+1] = {set = "Other", key = "sgt_fish_vars"}
        end
        return {vars = {localize(card.ability.extra.poker_hand, "poker_hands"), card.ability.extra.amount},
        fish_vars = {
            card.ability.immutable.depth_level,
            self.rarity,
            card.ability.immutable.weight_level,
            card.ability.immutable.depth_range[1],
            card.ability.immutable.depth_range[2],
        }}
    end,
    set_badges = function(self, card, badges)
        badges[#badges+1] = create_badge(localize('ph_20k'), G.C.SGT_SAGADITION, G.C.WHITE, 1 )
    end,
    joker_display_def = function(JokerDisplay)
        return {
            reminder_text = {
                { text = "(" },
                { ref_table = "card.joker_display_values", ref_value = "poker_hand", colour = G.C.ORANGE },
                { text = ")" },
            },
            calc_function = function(card)
                card.joker_display_values.poker_hand = localize(card.ability.extra.poker_hand, 'poker_hands')
                card.joker_display_values.is_high_card = false
                if card.ability.immutable.eaten_weight == 3 and card.ability.immutable.eaten_type == 2 then
                    local text, _, _ = JokerDisplay.evaluate_hand()
                    if text == "High Card" then
                        card.joker_display_values.is_high_card = true
                    end
                end
            end,
            retrigger_function = function(playing_card, scoring_hand, held_in_hand, joker_card)
                local first_card = scoring_hand and JokerDisplay.calculate_leftmost_card(scoring_hand)
                return held_in_hand and joker_card.joker_display_values and joker_card.joker_display_values.is_high_card and first_card and playing_card == first_card
                and (joker_card.ability.immutable or {}).eaten_weight == 3 and (joker_card.ability.immutable or {}).eaten_type == 2
                and 2*JokerDisplay.calculate_joker_triggers(joker_card) or 0
            end,
            retrigger_joker_function = function(card, retrigger_joker)
                if card == retrigger_joker and card.ability.immutable and retrigger_joker.ability.immutable then
                    if retrigger_joker.ability.immutable.eaten_weight == 3 and retrigger_joker.ability.immutable.eaten_type == 2 then
                        return 1
                    elseif retrigger_joker.ability.immutable.eaten_weight == 4 and retrigger_joker.ability.immutable.eaten_type == 1 then
                        return 2
                    end
                end
                return 0
            end,
        }
    end,
}

SMODS.Joker{ -- Chimaera (111)
    key = "chimaera",
    name = "Chimaera",
    artist_credits = {"huycorn"},
    atlas = "20k_miles_under_the_sea",
    saga_group = "20k_miles_under_the_sea",
    pools = {[SAGA_GROUP_POOL["20k"]] = true},
    pos = { x = 2, y = 7 },
    config = {immutable = {depth_level = 4, weight_level = 3, depth_range = {3, 5}}, extra = {spectral_count = 0, spectral_mod = 1, spectral_sub = 1}},
    attributes = {"scaling", "destroy_card", "spectral", "generation"},
    rarity = 3,
    cost = 8,
    blueprint_compat = false,
    demicoloncompat = true,
    eternal_compat = false,
    perishable_compat = true,
    calculate = function(self, card, context)
        if context.setting_blind and not card.getting_sliced and not context.blueprint and not context.retrigger_joker then
            if card.area == G.consumeables or G.jokers.cards[#G.jokers.cards] == card then return end
            local pos = Sagatro.get_pos(card)
            local killed_jokers = {}
            for i = pos+1, pos+2 do
                local joker = G.jokers.cards[i]
                if joker and not card.getting_sliced and not joker.getting_sliced then
                    if not SMODS.is_eternal(joker, card) then
                        killed_jokers[#killed_jokers+1] = joker
                    else break end
                end
            end
            G.GAME.joker_buffer = G.GAME.joker_buffer - #killed_jokers
            for _, killed_joker in ipairs(killed_jokers) do
                killed_joker.getting_sliced = true
            end
            if #killed_jokers > 0 then
                G.E_MANAGER:add_event(Event({func = function()
                    G.GAME.joker_buffer = 0
                    card:juice_up(0.8, 0.8)
                    for _, killed_joker in ipairs(killed_jokers) do
                        killed_joker:start_dissolve({G.C.RED}, true, 1.6)
                    end
                    play_sound('sgt_narwhal_impale', 0.96+math.random()*0.08, 0.7)
                return true end }))
                SMODS.scale_card(card, {
                    ref_table = card.ability.extra,
                    ref_value = "spectral_count",
                    scalar_value = "spectral_mod",
                    operation = function(ref_table, ref_value, initial, scaling)
                        ref_table[ref_value] = initial + scaling*#killed_jokers
                    end,
                    scaling_message = {
                        message = localize("k_killed_ex"),
                        G.C.SECONDARY_SET.Spectral,
                        no_juice = true
                    }
                })
                return nil, true
            end
        end
        if (context.end_of_round and not context.game_over and context.main_eval and not context.blueprint and not context.retrigger_joker
        and #G.consumeables.cards + G.GAME.consumeable_buffer < G.consumeables.config.card_limit) or context.forcetrigger then
            local count = 0
            for _ = 1, card.ability.extra.spectral_count do
                if #G.consumeables.cards + G.GAME.consumeable_buffer >= G.consumeables.config.card_limit then break end
                count = count + 1
                G.GAME.consumeable_buffer = G.GAME.consumeable_buffer + 1
            end
            if context.forcetrigger then
                SMODS.scale_card(card, {
                    ref_table = card.ability.extra,
                    ref_value = "spectral_count",
                    scalar_value = "spectral_mod",
                    no_message = true
                })
                return nil, true
            end
            G.E_MANAGER:add_event(Event({
                trigger = 'before',
                delay = 0.0,
                func = function()
                    for _ = 1, count do
                        assert(SMODS.add_card({
                            set = "Spectral",
                            key_append = "chimaera",
                        }))
                    end
                    G.GAME.consumeable_buffer = 0
                    return true
                end
            }))
            SMODS.calculate_effect({message = localize{type='variable', key='sgt_plus_spectrals', vars={count}}, colour = G.C.SECONDARY_SET.Spectral}, card)
            if not context.forcetrigger then
                SMODS.scale_card(card, {
                    ref_table = card.ability.extra,
                    ref_value = "spectral_count",
                    scalar_value = "spectral_sub",
                    operation = function(ref_table, ref_value, initial, scaling)
                        ref_table[ref_value] = math.max(initial - scaling, 0)
                    end,
                    no_message = true
                })
                return nil, true
            end
        end
    end,
    in_pool = function(self, args)
        if G.GAME.story_mode then
            local submarine = SMODS.find_card("j_sgt_submarine", true)[1]
            if submarine then
                local i_start, i_end = self.config.immutable.depth_range[1], self.config.immutable.depth_range[2]
                for i = i_start, i_end do
                    if i == submarine.ability.immutable.depth_level then
                        return true
                    end
                end
            end
            return false
        end
        return true
    end,
    loc_vars = function(self, info_queue, card)
        if G.GAME.fish_vars and Sagatro.config.ViewFishProperties then
            info_queue[#info_queue+1] = {set = "Other", key = "sgt_fish_vars"}
        end
        return {vars = {card.ability.extra.spectral_count, card.ability.extra.spectral_mod, card.ability.extra.spectral_sub},
        fish_vars = {
            card.ability.immutable.depth_level,
            self.rarity,
            card.ability.immutable.weight_level,
            card.ability.immutable.depth_range[1],
            card.ability.immutable.depth_range[2],
        }}
    end,
    set_badges = function(self, card, badges)
        badges[#badges+1] = create_badge(localize('ph_20k'), G.C.SGT_SAGADITION, G.C.WHITE, 1 )
    end,
    joker_display_def = function(JokerDisplay)
        return {
            text = {
                { text = "+" },
                { ref_table = "card.ability.extra", ref_value = "spectral_count" },
            },
            text_config = { colour = G.C.SECONDARY_SET.Spectral },
            reminder_text = {
                { ref_table = "card.joker_display_values", ref_value = "localized_text" },
            },
            calc_function = function(card)
                card.joker_display_values.localized_text = "(" .. localize("k_round") .. ")"
            end
        }
    end,
}

SMODS.Joker{ -- Dombo Octopus (112)
    key = "dumbo_octopus",
    name = "Dombo Octopus",
    artist_credits = {"huycorn"},
    atlas = "20k_miles_under_the_sea",
    saga_group = "20k_miles_under_the_sea",
    pools = {[SAGA_GROUP_POOL["20k"]] = true},
    pos = { x = 3, y = 7 },
    config = {immutable = {depth_level = 5, weight_level = 1, depth_range = {3, 5}}, extra = {retriggers = 8}},
    attributes = {"retrigger", "rank", "eight", "suit", "diamonds"},
    rarity = 3,
    cost = 8,
    blueprint_compat = true,
    demicoloncompat = false,
    eternal_compat = false,
    perishable_compat = true,
    calculate = function(self, card, context)
        if context.repetition and context.cardarea == G.play then
            if context.other_card:get_id() == 8 and context.other_card:is_suit("Diamonds") then
                return {
                    message = localize("k_again_ex"),
                    repetitions = card.ability.extra.retriggers,
                    card = card,
                }
            end
        end
    end,
    in_pool = function(self, args)
        if G.GAME.story_mode then
            local submarine = SMODS.find_card("j_sgt_submarine", true)[1]
            if submarine then
                local i_start, i_end = self.config.immutable.depth_range[1], self.config.immutable.depth_range[2]
                for i = i_start, i_end do
                    if i == submarine.ability.immutable.depth_level then
                        return true
                    end
                end
            end
            return false
        end
        return true
    end,
    loc_vars = function(self, info_queue, card)
        if G.GAME.fish_vars and Sagatro.config.ViewFishProperties then
            info_queue[#info_queue+1] = {set = "Other", key = "sgt_fish_vars"}
        end
        return {vars = {card.ability.extra.retriggers, localize("8", "ranks"), localize("Diamonds", 'suits_plural')},
        fish_vars = {
            card.ability.immutable.depth_level,
            self.rarity,
            card.ability.immutable.weight_level,
            card.ability.immutable.depth_range[1],
            card.ability.immutable.depth_range[2],
        }}
    end,
    set_badges = function(self, card, badges)
        badges[#badges+1] = create_badge(localize('ph_20k'), G.C.SGT_SAGADITION, G.C.WHITE, 1 )
    end,
    joker_display_def = function(JokerDisplay)
        return {
            text = {
                { text = "x" },
                { ref_table = "card.ability.extra", ref_value = "retriggers", retrigger_type = "mult" },
            },
            reminder_text = {
                { text = "(" },
                { ref_table = "card.joker_display_values", ref_value = "dumbo_octopus_card", colour = G.C.FILTER },
                { text = ")" },
            },
            calc_function = function(card)
                card.joker_display_values.dumbo_octopus_card = localize { type = 'variable', key = "jdis_rank_of_suit", vars = { localize("8", "ranks"), localize("Diamonds", 'suits_plural') } }
            end,
            retrigger_function = function(playing_card, scoring_hand, held_in_hand, joker_card)
                if held_in_hand then return 0 end
                return (playing_card:is_suit("Diamonds") and playing_card:get_id() == 8)
                and joker_card.ability.extra.retriggers*JokerDisplay.calculate_joker_triggers(joker_card) or 0
            end,
        }
    end,
}

SMODS.Joker{ -- Atolla Wyvillei (113)
    key = "atolla_wyvillei",
    name = "Atolla Wyvillei",
    artist_credits = {"huycorn"},
    atlas = "20k_miles_under_the_sea",
    saga_group = "20k_miles_under_the_sea",
    pools = {[SAGA_GROUP_POOL["20k"]] = true},
    pos = { x = 4, y = 7 },
    config = {immutable = {depth_level = 5, weight_level = 1, depth_range = {3, 5}}, extra = {rarity_mod = 5, xmult = 20, xmult_sub = 1}},
    attributes = {"modify_weight", "xmult"},
    rarity = 3,
    cost = 10,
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
        if context.after and not context.blueprint and not context.retrigger_joker then
            SMODS.scale_card(card, {
                ref_table = card.ability.extra,
                ref_value = "xmult",
                scalar_value = "xmult_sub",
                operation = function(ref_table, ref_value, initial, scaling)
                    ref_table[ref_value] = math.max(initial - scaling*#context.full_hand, 1)
                end,
                no_message = true
            })
            if card.ability.extra.xmult <= 1 then
                Sagatro.self_destruct(card)
                return {
                    message = localize('k_poof_ex'),
                    colour = G.C.FILTER,
                    no_retrigger = true
                }
            end
            return nil, true
        end
    end,
    add_to_deck = function(self, card, from_debuff)
        G.GAME.rare_mod = G.GAME.rare_mod * card.ability.extra.rarity_mod
        G.GAME.sgt_obscure_mod = G.GAME.sgt_obscure_mod * card.ability.extra.rarity_mod
    end,
    remove_from_deck = function(self, card, from_debuff)
        G.GAME.rare_mod = G.GAME.rare_mod / card.ability.extra.rarity_mod
        G.GAME.sgt_obscure_mod = G.GAME.sgt_obscure_mod / card.ability.extra.rarity_mod
    end,
    in_pool = function(self, args)
        if G.GAME.story_mode then
            local submarine = SMODS.find_card("j_sgt_submarine", true)[1]
            if submarine then
                local i_start, i_end = self.config.immutable.depth_range[1], self.config.immutable.depth_range[2]
                for i = i_start, i_end do
                    if i == submarine.ability.immutable.depth_level then
                        return true
                    end
                end
            end
            return false
        end
        return true
    end,
    loc_vars = function(self, info_queue, card)
        if G.GAME.fish_vars and Sagatro.config.ViewFishProperties then
            info_queue[#info_queue+1] = {set = "Other", key = "sgt_fish_vars"}
        end
        return {vars = {card.ability.extra.rarity_mod, card.ability.extra.xmult, card.ability.extra.xmult_sub},
        fish_vars = {
            card.ability.immutable.depth_level,
            self.rarity,
            card.ability.immutable.weight_level,
            card.ability.immutable.depth_range[1],
            card.ability.immutable.depth_range[2],
        }}
    end,
    set_badges = function(self, card, badges)
        badges[#badges+1] = create_badge(localize('ph_20k'), G.C.SGT_SAGADITION, G.C.WHITE, 1 )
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
        }
    end,
}

SMODS.Joker{ -- Comb Jellyfish (114)
    key = "comb_jellyfish",
    name = "Comb Jellyfish",
    artist_credits = {"huycorn"},
    atlas = "20k_miles_under_the_sea",
    saga_group = "20k_miles_under_the_sea",
    pools = {[SAGA_GROUP_POOL["20k"]] = true},
    pos = { x = 0, y = 8 },
    config = {immutable = {depth_level = 5, weight_level = 1, depth_range = {3, 5}}, extra = {}, suit_ge = 4},
    attributes = {"suit", "spectral", "generation"},
    rarity = 3,
    cost = 8,
    blueprint_compat = false,
    demicoloncompat = true,
    eternal_compat = false,
    perishable_compat = true,
    set_ability = function(self, card, initial, delay_sprites)
        for _, v in pairs(SMODS.Suits) do
            card.ability.extra[v.key] = 0
        end
    end,
    calculate = function(self, card, context)
        if context.before and not context.blueprint and not context.retrigger_joker then
            card.triggered = nil
            -- First loop: record the suits
            for _, v in ipairs(context.scoring_hand) do
                if not SMODS.has_any_suit(v) then
                    card.ability.extra[v.base.suit] = card.ability.extra[v.base.suit] + 1
                end
            end
            -- Second loop: fill in missing suits with wild cards
            for _, v in ipairs(context.scoring_hand) do
                if SMODS.has_any_suit(v) then
                    Sagatro.suit_scan(card.ability.extra, v.base.suit)
                end
            end
            if Sagatro.check_suit_record(card.ability.extra, card.ability.suit_ge) then
                card.triggered = true
            end
        end
        if context.joker_main and not context.blueprint and not context.retrigger_joker then
            if card.triggered and #G.consumeables.cards + G.GAME.consumeable_buffer < G.consumeables.config.card_limit then
                G.GAME.consumeable_buffer = G.GAME.consumeable_buffer + 1
                G.E_MANAGER:add_event(Event({
                    func = function()
                        assert(SMODS.add_card({
                            set = "Spectral",
                            key_append = "comb_jellyfish",
                        }))
                        G.GAME.consumeable_buffer = 0
                        for _, v in pairs(SMODS.Suits) do
                            card.ability.extra[v.key] = 0
                        end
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
    in_pool = function(self, args)
        if G.GAME.story_mode then
            local submarine = SMODS.find_card("j_sgt_submarine", true)[1]
            if submarine then
                local i_start, i_end = self.config.immutable.depth_range[1], self.config.immutable.depth_range[2]
                for i = i_start, i_end do
                    if i == submarine.ability.immutable.depth_level then
                        return true
                    end
                end
            end
            return false
        end
        return true
    end,
    loc_vars = function(self, info_queue, card)
        local _, count = Sagatro.check_suit_record(card.ability.extra, card.ability.suit_ge)
        if G.GAME.fish_vars and Sagatro.config.ViewFishProperties then
            info_queue[#info_queue+1] = {set = "Other", key = "sgt_fish_vars"}
        end
        return {vars = {card.ability.suit_ge, count},
        fish_vars = {
            card.ability.immutable.depth_level,
            self.rarity,
            card.ability.immutable.weight_level,
            card.ability.immutable.depth_range[1],
            card.ability.immutable.depth_range[2],
        }}
    end,
    set_badges = function(self, card, badges)
        badges[#badges+1] = create_badge(localize('ph_20k'), G.C.SGT_SAGADITION, G.C.WHITE, 1 )
    end,
    joker_display_def = function(JokerDisplay)
        return {
            reminder_text = {
                { text = "(" },
                { ref_table = "card.joker_display_values", ref_value = "count" },
                { text = "/" },
                { ref_table = "card.ability", ref_value = "suit_ge" },
                { text = ")" },
            },
            calc_function = function(card)
                local _, count = Sagatro.check_suit_record(card.ability.extra, card.ability.suit_ge)
                card.joker_display_values.count = count
            end,
        }
    end,
}

SMODS.Joker{ -- Blobfish (115)
    key = "blobfish",
    name = "Blobfish",
    artist_credits = {"huycorn"},
    atlas = "20k_miles_under_the_sea",
    saga_group = "20k_miles_under_the_sea",
    pools = {[SAGA_GROUP_POOL["20k"]] = true, [SAGA_GROUP_POOL["common_fish"]] = true},
    pos = { x = 5, y = 2 },
    config = {immutable = {depth_level = 5, weight_level = 2, depth_range = {4, 5}, target_offset = -1}, extra = {mult = 0, mult_mod = 3}},
    attributes = {"mult", "discard", "scaling"},
    rarity = 1,
    cost = 5,
    blueprint_compat = true,
    demicoloncompat = false,
    eternal_compat = false,
    perishable_compat = false,
    calculate = function(self, card, context)
        if context.joker_main and to_big(card.ability.extra.mult) > to_big(0) then
            return {
                mult_mod = card.ability.extra.mult,
                message = localize{type = 'variable', key = 'a_mult', vars = {card.ability.extra.mult}}
            }
        end
        if context.end_of_round and not context.game_over and context.main_eval and not context.blueprint then
            SMODS.scale_card(card, {
                ref_table = card.ability.extra,
                ref_value = "mult",
                scalar_value = "mult_mod",
                operation = function(ref_table, ref_value, initial, scaling)
                    ref_table[ref_value] = initial + scaling*G.GAME.current_round.discards_left
                end,
                scaling_message = {
                    message = localize('k_blob_ex'),
                    colour = G.C.FILTER,
                }
            })
            return nil, true
        end
        if context.forcetrigger then
            SMODS.scale_card(card, {
                ref_table = card.ability.extra,
                ref_value = "mult",
                scalar_value = "mult_mod",
                operation = function(ref_table, ref_value, initial, scaling)
                    ref_table[ref_value] = initial + scaling*G.GAME.current_round.discards_left
                end,
                no_message = true
            })
            return {
                mult_mod = card.ability.extra.mult,
                message = localize{type = 'variable', key = 'a_mult', vars = {card.ability.extra.mult}}
            }
        end
    end,
    in_pool = function(self, args)
        if G.GAME.story_mode then
            local submarine = SMODS.find_card("j_sgt_submarine", true)[1]
            if submarine then
                local i_start, i_end = self.config.immutable.depth_range[1], self.config.immutable.depth_range[2]
                for i = i_start, i_end do
                    if i == submarine.ability.immutable.depth_level then
                        return true
                    end
                end
            end
            return false
        end
        return true
    end,
    loc_vars = function(self, info_queue, card)
        Sagatro.fish_loc_vars(info_queue, card)
        if G.GAME.fish_vars and Sagatro.config.ViewFishProperties then
            info_queue[#info_queue+1] = {set = "Other", key = "sgt_fish_vars"}
        end
        return {vars = {card.ability.extra.mult, card.ability.extra.mult_mod},
        fish_vars = {
            card.ability.immutable.depth_level,
            self.rarity,
            card.ability.immutable.weight_level,
            card.ability.immutable.depth_range[1],
            card.ability.immutable.depth_range[2],
        }}
    end,
    set_badges = function(self, card, badges)
        badges[#badges+1] = create_badge(localize('ph_20k'), G.C.SGT_SAGADITION, G.C.WHITE, 1 )
    end,
    joker_display_def = function(JokerDisplay)
        return {
            text = {
                { text = "+" },
                { ref_table = "card.ability.extra", ref_value = "mult", retrigger_type = "mult" }
            },
            text_config = { colour = G.C.MULT },
            calc_function = function(card)
                card.joker_display_values.is_high_card = false
                if card.ability.immutable.eaten_weight == 3 and card.ability.immutable.eaten_type == 2 then
                    local text, _, _ = JokerDisplay.evaluate_hand()
                    if text == "High Card" then
                        card.joker_display_values.is_high_card = true
                    end
                end
            end,
            retrigger_function = function(playing_card, scoring_hand, held_in_hand, joker_card)
                local first_card = scoring_hand and JokerDisplay.calculate_leftmost_card(scoring_hand)
                return held_in_hand and joker_card.joker_display_values and joker_card.joker_display_values.is_high_card and first_card and playing_card == first_card
                and (joker_card.ability.immutable or {}).eaten_weight == 3 and (joker_card.ability.immutable or {}).eaten_type == 2
                and 2*JokerDisplay.calculate_joker_triggers(joker_card) or 0
            end,
            retrigger_joker_function = function(card, retrigger_joker)
                if card == retrigger_joker and card.ability.immutable and retrigger_joker.ability.immutable then
                    if retrigger_joker.ability.immutable.eaten_weight == 3 and retrigger_joker.ability.immutable.eaten_type == 2 then
                        return 1
                    elseif retrigger_joker.ability.immutable.eaten_weight == 4 and retrigger_joker.ability.immutable.eaten_type == 1 then
                        return 2
                    end
                end
                return 0
            end,
        }
    end,
}

SMODS.Joker{ -- Faceless Cusk (116)
    key = "faceless_cusk",
    name = "Faceless Cusk",
    artist_credits = {"huycorn"},
    atlas = "20k_miles_under_the_sea",
    saga_group = "20k_miles_under_the_sea",
    pools = {[SAGA_GROUP_POOL["20k"]] = true},
    pos = { x = 5, y = 7 },
    config = {immutable = {depth_level = 5, weight_level = 1, depth_range = {4, 5}}, extra = {xmult = 1, xmult_mod = 0.5}},
    attributes = {"xmult", "face", "scaling", "reset"},
    rarity = 3,
    cost = 9,
    blueprint_compat = true,
    demicoloncompat = true,
    eternal_compat = false,
    perishable_compat = true,
    calculate = function(self, card, context)
        if context.before and not context.blueprint then
            for _, v in ipairs(context.full_hand) do
                if v:is_face() then
                    if card.ability.extra.xmult > 1 then
                        SMODS.reset_card(card, {
                            ref_table = card.ability.extra,
                            ref_value = 'xmult',
                            reset_value = 1
                        })
                        return nil, true
                    end
                end
            end
            SMODS.scale_card(card, {
                ref_table = card.ability.extra,
                ref_value = "xmult",
                scalar_value = "xmult_mod",
            })
            return nil, true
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
    end,
    in_pool = function(self, args)
        if G.GAME.story_mode then
            local submarine = SMODS.find_card("j_sgt_submarine", true)[1]
            if submarine then
                local i_start, i_end = self.config.immutable.depth_range[1], self.config.immutable.depth_range[2]
                for i = i_start, i_end do
                    if i == submarine.ability.immutable.depth_level then
                        return true
                    end
                end
            end
            return false
        end
        return true
    end,
    loc_vars = function(self, info_queue, card)
        if G.GAME.fish_vars and Sagatro.config.ViewFishProperties then
            info_queue[#info_queue+1] = {set = "Other", key = "sgt_fish_vars"}
        end
        return {vars = {card.ability.extra.xmult, card.ability.extra.xmult_mod},
        fish_vars = {
            card.ability.immutable.depth_level,
            self.rarity,
            card.ability.immutable.weight_level,
            card.ability.immutable.depth_range[1],
            card.ability.immutable.depth_range[2],
        }}
    end,
    set_badges = function(self, card, badges)
        badges[#badges+1] = create_badge(localize('ph_20k'), G.C.SGT_SAGADITION, G.C.WHITE, 1 )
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
        }
    end,
}

SMODS.Joker{ -- Brittle Star (117)
    key = "brittle_star",
    name = "Brittle Star",
    artist_credits = {"huycorn"},
    atlas = "20k_miles_under_the_sea",
    saga_group = "20k_miles_under_the_sea",
    pools = {[SAGA_GROUP_POOL["20k"]] = true},
    pos = { x = 6, y = 7 },
    config = {immutable = {depth_level = 5, weight_level = 1, depth_range = {4, 5}}, extra = {xmult = 1.75, odds = 4}},
    attributes = {"xmult", "destroy_card", "chance"},
    rarity = 3,
    cost = 9,
    blueprint_compat = true,
    demicoloncompat = true,
    eternal_compat = false,
    perishable_compat = true,
    calculate = function(self, card, context)
        if context.before and not context.blueprint and not context.retrigger_joker then
            card.triggered = nil
            if #context.full_hand >= 5 then
                card.triggered = true
            end
        end
        if context.individual and context.cardarea == G.play and card.triggered then
            return {
                x_mult = card.ability.extra.xmult,
                colour = G.C.RED,
                card = card
            }
        end
        if context.destroy_card and context.cardarea == G.play and card.triggered
        and SMODS.pseudorandom_probability(card, 'brittle_cards', 1, card.ability.extra.odds, "brittle_star") then
            context.destroy_card.ability.shatters_on_destroy = true
            return {remove = true}
        end
    end,
    in_pool = function(self, args)
        if G.GAME.story_mode then
            local submarine = SMODS.find_card("j_sgt_submarine", true)[1]
            if submarine then
                local i_start, i_end = self.config.immutable.depth_range[1], self.config.immutable.depth_range[2]
                for i = i_start, i_end do
                    if i == submarine.ability.immutable.depth_level then
                        return true
                    end
                end
            end
            return false
        end
        return true
    end,
    loc_vars = function(self, info_queue, card)
        if G.GAME.fish_vars and Sagatro.config.ViewFishProperties then
            info_queue[#info_queue+1] = {set = "Other", key = "sgt_fish_vars"}
        end
        local n, d = SMODS.get_probability_vars(card, 1, card.ability.extra.odds, "brittle_star")
        return {vars = {n, d, card.ability.extra.xmult},
        fish_vars = {
            card.ability.immutable.depth_level,
            self.rarity,
            card.ability.immutable.weight_level,
            card.ability.immutable.depth_range[1],
            card.ability.immutable.depth_range[2],
        }}
    end,
    set_badges = function(self, card, badges)
        badges[#badges+1] = create_badge(localize('ph_20k'), G.C.SGT_SAGADITION, G.C.WHITE, 1 )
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
                local count = 0
                local text, _, scoring_hand = JokerDisplay.evaluate_hand()
                if text ~= 'Unknown' and #scoring_hand >= 5 then
                    for _, scoring_card in pairs(scoring_hand) do
                        count = count + JokerDisplay.calculate_card_triggers(scoring_card, scoring_hand)
                    end
                end
                card.joker_display_values.xmult = card.ability.extra.xmult ^ count
            end,
        }
    end,
}

SMODS.Joker{ -- Fangtooth (118)
    key = "fangtooth",
    name = "Fangtooth",
    artist_credits = {"huycorn"},
    atlas = "20k_miles_under_the_sea",
    saga_group = "20k_miles_under_the_sea",
    pools = {[SAGA_GROUP_POOL["20k"]] = true},
    pos = { x = 2, y = 8 },
    config = {immutable = {depth_level = 5, weight_level = 1, depth_range = {4, 5}}, extra = {xmult = 1.5}},
    attributes = {"xmult", "rank", "destroy_card"},
    rarity = 3,
    cost = 9,
    blueprint_compat = true,
    demicoloncompat = true,
    eternal_compat = false,
    perishable_compat = true,
    calculate = function(self, card, context)
        if context.first_hand_drawn then
            if not context.blueprint then
                local eval = function() return G.GAME.current_round.discards_used == 0 and not G.RESET_JIGGLES end
                juice_card_until(card, eval, true)
            end
        end
        if context.discard and not context.blueprint and not context.retrigger_joker and G.GAME.current_round.discards_used <= 0
        and #context.full_hand == 1 and not SMODS.has_no_rank(context.full_hand[1]) then
            card.ability.extra.stored_rank = context.full_hand[1].base.value
            return {remove = true}
        end
        if context.individual and context.cardarea == G.play and card.ability.extra.stored_rank then
            if not SMODS.has_no_rank(context.other_card)
            and context.other_card.base.value == card.ability.extra.stored_rank then
                return {
                    x_mult = card.ability.extra.xmult,
                    colour = G.C.RED,
                    card = card
                }
            end
        end
        if context.forcetrigger then
            return {
                message = localize{type='variable', key='a_xmult', vars={card.ability.extra.xmult}},
                Xmult_mod = card.ability.extra.xmult
            }
        end
    end,
    in_pool = function(self, args)
        if G.GAME.story_mode then
            local submarine = SMODS.find_card("j_sgt_submarine", true)[1]
            if submarine then
                local i_start, i_end = self.config.immutable.depth_range[1], self.config.immutable.depth_range[2]
                for i = i_start, i_end do
                    if i == submarine.ability.immutable.depth_level then
                        return true
                    end
                end
            end
            return false
        end
        return true
    end,
    loc_vars = function(self, info_queue, card)
        local text = card.ability.extra.stored_rank
        and localize(card.ability.extra.stored_rank, "ranks")
        or localize("k_none")
        if G.GAME.fish_vars and Sagatro.config.ViewFishProperties then
            info_queue[#info_queue+1] = {set = "Other", key = "sgt_fish_vars"}
        end
        return {vars = {card.ability.extra.xmult, text},
        fish_vars = {
            card.ability.immutable.depth_level,
            self.rarity,
            card.ability.immutable.weight_level,
            card.ability.immutable.depth_range[1],
            card.ability.immutable.depth_range[2],
        }}
    end,
    set_badges = function(self, card, badges)
        badges[#badges+1] = create_badge(localize('ph_20k'), G.C.SGT_SAGADITION, G.C.WHITE, 1 )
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
                { ref_table = "card.joker_display_values", ref_value = "stored_rank", colour = G.C.FILTER },
                { text = ")" },
            },
            calc_function = function(card)
                local count = 0
                local text, _, scoring_hand = JokerDisplay.evaluate_hand()
                if text ~= 'Unknown' and card.ability.extra.stored_rank then
                    for _, scoring_card in pairs(scoring_hand) do
                        if not SMODS.has_no_rank(scoring_card)
                        and scoring_card.base.value == card.ability.extra.stored_rank then
                            count = count + JokerDisplay.calculate_card_triggers(scoring_card, scoring_hand)
                        end
                    end
                end
                card.joker_display_values.xmult = card.ability.extra.xmult ^ count
                card.joker_display_values.stored_rank = card.ability.extra.stored_rank
                and localize(card.ability.extra.stored_rank, "ranks") or localize("k_none")
            end,
        }
    end,
}

SMODS.Joker{ -- Grenadier (119)
    key = "grenadier",
    name = "Grenadier",
    artist_credits = {"huycorn"},
    atlas = "20k_miles_under_the_sea",
    saga_group = "20k_miles_under_the_sea",
    pools = {[SAGA_GROUP_POOL["20k"]] = true},
    pos = { x = 3, y = 8 },
    config = {immutable = {depth_level = 5, weight_level = 1, depth_range = {4, 5}}},
    attributes = {"modify_card", "seals", "rank"},
    rarity = 3,
    cost = 8,
    blueprint_compat = false,
    demicoloncompat = true,
    eternal_compat = false,
    perishable_compat = true,
    calculate = function(self, card, context)
        if (context.before and not context.blueprint and not context.retrigger_joker) or context.forcetrigger then
            local ranks = {}
            local temp_ID, lowest_card = 15, nil
            for _, v in ipairs(context.scoring_hand) do
                if not SMODS.has_no_rank(v) then
                    ranks[v.base.value] = (ranks[v.base.value] or 0) + 1
                    if temp_ID > v.base.id then
                        temp_ID = v.base.id
                        lowest_card = v
                    end
                end
            end
            if table.size(ranks) > 1 or context.forcetrigger then
                if lowest_card then
                    lowest_card:set_seal(SMODS.poll_seal{type_key = 'grenasl', guaranteed = true}, nil, true)
                end
            end
        end
    end,
    in_pool = function(self, args)
        if G.GAME.story_mode then
            local submarine = SMODS.find_card("j_sgt_submarine", true)[1]
            if submarine then
                local i_start, i_end = self.config.immutable.depth_range[1], self.config.immutable.depth_range[2]
                for i = i_start, i_end do
                    if i == submarine.ability.immutable.depth_level then
                        return true
                    end
                end
            end
            return false
        end
        return true
    end,
    loc_vars = function(self, info_queue, card)
        if G.GAME.fish_vars and Sagatro.config.ViewFishProperties then
            info_queue[#info_queue+1] = {set = "Other", key = "sgt_fish_vars"}
        end
        return {
            fish_vars = {
                card.ability.immutable.depth_level,
                self.rarity,
                card.ability.immutable.weight_level,
                card.ability.immutable.depth_range[1],
                card.ability.immutable.depth_range[2],
            }
        }
    end,
    set_badges = function(self, card, badges)
        badges[#badges+1] = create_badge(localize('ph_20k'), G.C.SGT_SAGADITION, G.C.WHITE, 1 )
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
                local _, _, scoring_hand = JokerDisplay.evaluate_hand()
                local ranks = {}
                for _, scoring_card in pairs(scoring_hand) do
                    ranks[scoring_card.base.value] = (ranks[scoring_card.base.value] or 0) + 1
                end
                card.joker_display_values.active = table.size(ranks) > 1
                and localize("jdis_active") or localize("jdis_inactive")
            end,
        }
    end,
}

SMODS.Joker{ -- Cpt. Nemo (120)
    key = "nemo",
    name = "Cpt. Nemo",
    artist_credits = {"amy"},
    atlas = "nemo",
    saga_group = "20k_miles_under_the_sea",
    pos = { x = 0, y = 0 },
    pools = { [SAGA_GROUP_POOL.legend] = true },
    soul_pos = { x = 1, y = 0 },
    config = {joker_count = 0},
    attributes = {"retrigger"},
    rarity = 4,
    cost = 20,
    blueprint_compat = true,
    demicoloncompat = false,
    eternal_compat = true,
    perishable_compat = true,
    calculate = function(self, card, context)
        if context.repetition then
            if context.cardarea == G.play then
                return {
                    message = localize("k_again_ex"),
                    repetitions = card.ability.joker_count,
                    card = card,
                }
            end
            if context.cardarea == G.hand and (next(context.card_effects[1]) or #context.card_effects > 1) then
                return {
                    message = localize("k_again_ex"),
                    repetitions = card.ability.joker_count,
                    card = card,
                }
            end
        end
        if context.end_of_round and context.repetition
        and context.cardarea == G.hand and (next(context.card_effects[1]) or #context.card_effects > 1) then
            return {
                message = localize("k_again_ex"),
                repetitions = card.ability.joker_count,
                card = card,
            }
        end
    end,
    update = function(self, card, dt)
        if G.STAGE == G.STAGES.RUN then
            card.ability.joker_count = 0
            for _, area in ipairs(SMODS.get_card_areas("jokers")) do
                if area.cards then
                    for _, v in ipairs(area.cards) do
                        if v.config.center.saga_group == "20k_miles_under_the_sea" then
                            card.ability.joker_count = card.ability.joker_count + 1
                        end
                    end
                end
            end
        end
    end,
    add_to_deck = function(self, card, from_debuff)
        if not from_debuff then
            Sagatro.init_storyline(self.saga_group)
        end
    end,
    in_pool = function(self, args)
        if G.GAME.story_mode then
            return Sagatro.storyline_check(self.saga_group)
        end
        return true
    end,
    set_badges = function(self, card, badges)
        badges[#badges+1] = create_badge(localize('ph_20k'), G.C.SGT_SAGADITION, G.C.WHITE, 1 )
    end,
    joker_display_def = function(JokerDisplay)
        return {
            text = {
                { text = "x" },
                { ref_table = "card.ability", ref_value = "joker_count", retrigger_type = "mult" },
            },
            retrigger_function = function(playing_card, scoring_hand, held_in_hand, joker_card)
                return joker_card.ability.joker_count*JokerDisplay.calculate_joker_triggers(joker_card)
            end,
        }
    end,
}