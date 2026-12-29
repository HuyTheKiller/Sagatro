SMODS.Joker{ -- White Rabbit (1)
    key = "white_rabbit",
    name = "White Rabbit",
    artist_credits = {"amy"},
    atlas = "alice_in_wonderland",
    saga_group = "alice_in_wonderland",
    saga_difficulty = function()
        if G.GAME.legacy_wonderland or (G.STAGE == G.STAGES.MAIN_MENU and Sagatro.config.LegacyWonderland) then
            return 3
        end
        return 2
    end,
    pools = { [SAGA_GROUP_POOL.fsd] = true, [SAGA_GROUP_POOL.alice] = true, [SAGA_GROUP_POOL.story_starter] = true },
    pos = { x = 0, y = 0 },
    config = {immutable = {progress = 0, progress_goal = 10, progress_earnings = 3, persistence_progress = 0}, extra = {chips = 0, chip_mod = 6}},
    attributes = {"chips", "scaling", "discard"},
    rarity = 1,
    cost = 4,
    blueprint_compat = true,
    demicoloncompat = true,
    eternal_compat = true,
    perishable_compat = false,
    calculate = function(self, card, context)
        if context.joker_main and to_big(card.ability.extra.chips) > to_big(0) then
            return {
                chip_mod = card.ability.extra.chips*G.GAME.alice_multiplier,
                message = localize{type = 'variable', key = 'a_chips', vars = {card.ability.extra.chips*G.GAME.alice_multiplier}}
            }
        end
        if context.before and G.GAME.current_round.discards_used <= 0 and not context.blueprint then
            if Sagatro.storyline_check(self and self.saga_group or "alice_in_wonderland") and not G.GAME.legacy_wonderland then
                card.ability.immutable.progress = card.ability.immutable.progress + 1
                card.ability.immutable.persistence_progress = card.ability.immutable.persistence_progress + 1
                check_for_unlock{type = "persistence", amount = card.ability.immutable.persistence_progress}
                if card.ability.immutable.progress >= card.ability.immutable.progress_goal then
                    card.ability.immutable.progress = card.ability.immutable.progress - card.ability.immutable.progress_goal
                    G.E_MANAGER:add_event(Event({func = function()
                        Sagatro.progress_chart(card.ability.immutable.progress_earnings)
                    return true end}))
                    SMODS.calculate_effect({message = localize("k_progress_ex"), colour = G.C.SGT_SAGADITION}, card)
                end
            end
            SMODS.scale_card(card, {
                ref_table = card.ability.extra,
                ref_value = "chips",
                scalar_value = "chip_mod",
                scaling_message = {
                    message = localize("k_in_a_hurry_ex"),
                    colour = G.C.FILTER,
                    card = card
                }
            })
            return nil, true
        end
        if context.pre_discard and not context.blueprint and not context.retrigger_joker and not context.forcetrigger and not context.hook then
            if G.GAME.current_round.discards_used <= 0 then
                card.ability.immutable.persistence_progress = 0
                return {
                    message = localize("k_too_late_ex"),
                    colour = G.C.RED,
                    card = card,
                    no_retrigger = true
                }
            end
        end
        if context.forcetrigger then
            if Sagatro.storyline_check(self and self.saga_group or "alice_in_wonderland") and not G.GAME.legacy_wonderland then
                card.ability.immutable.progress = card.ability.immutable.progress + 1
                if card.ability.immutable.progress >= card.ability.immutable.progress_goal then
                    card.ability.immutable.progress = card.ability.immutable.progress - card.ability.immutable.progress_goal
                    G.E_MANAGER:add_event(Event({func = function()
                        Sagatro.progress_chart(card.ability.immutable.progress_earnings)
                    return true end}))
                    SMODS.calculate_effect({message = localize("k_progress_ex"), colour = G.C.SGT_SAGADITION}, card)
                end
            end
            SMODS.scale_card(card, {
                ref_table = card.ability.extra,
                ref_value = "chips",
                scalar_value = "chip_mod",
                no_message = true
            })
            return {
                chip_mod = card.ability.extra.chips*G.GAME.alice_multiplier,
                message = localize{type = 'variable', key = 'a_chips', vars = {card.ability.extra.chips*G.GAME.alice_multiplier}}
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
            if G.GAME.legacy_wonderland then
                if next(SMODS.find_card("j_sgt_dodo_bird", true)) then
                    Sagatro.progress_storyline("white_rabbit_house", "add", self.saga_group)
                end
            else
                G.GAME.wond_hint_to_progress = true
            end
        end
    end,
    remove_from_deck = function(self, card, from_debuff)
        if not from_debuff then
            if G.GAME.legacy_wonderland then
                Sagatro.progress_storyline("white_rabbit_house", "remove", self.saga_group)
            end
        end
    end,
    in_pool = function(self, args)
        if G.GAME.story_mode then
            return (Sagatro.storyline_check("none") and args.source == "buf") or Sagatro.storyline_check(self.saga_group)
        end
        return true
    end,
    loc_vars = function(self, info_queue, card)
        if (G.STAGE == G.STAGES.RUN and not card.fake_card
        and (Sagatro.event_check("cry_into_flood", false) or not G.GAME.legacy_wonderland) and Sagatro.storyline_check(self.saga_group))
        or Sagatro.debug then
            if G.GAME.legacy_wonderland then
                info_queue[#info_queue+1] = {generate_ui = saga_tooltip, set = "Saga Tooltip", key = "white_rabbit"}
                info_queue[#info_queue+1] = {generate_ui = saga_tooltip, set = "Saga Tooltip", key = "fusion_hint", title = localize("saga_fusion_tooltip")}
            else
                info_queue[#info_queue+1] = {generate_ui = saga_tooltip, set = "Saga Tooltip", key = "white_rabbit_new", specific_vars = {card.ability.immutable.progress_earnings, card.ability.immutable.progress, card.ability.immutable.progress_goal}}
            end
        end
        if G.GAME.wond_hint_to_progress then
            info_queue[#info_queue+1] = {generate_ui = saga_tooltip, set = "Saga Tooltip", key = "wond_hint_to_progress"}
        end
        if Sagatro.storyline_check("none") or (G.STAGE == G.STAGES.MAIN_MENU and Sagatro.config.DisableOtherJokers and not card.displaying_save) then
            info_queue[#info_queue+1] = {generate_ui = saga_tooltip, set = "Saga Tooltip", key = "storyline_start",
            specific_vars = {localize('ph_alice_in_wond'), self.saga_difficulty(), colours = {G.C.SAGA_DIFFICULTY[self.saga_difficulty()]}}, title = localize("saga_storyline_start")}
            local mech_key = "alice_in_wonderland_mech"
            if G.GAME.legacy_wonderland or (G.STAGE == G.STAGES.MAIN_MENU and Sagatro.config.LegacyWonderland) then
                mech_key = mech_key.."_legacy"
            end
            info_queue[#info_queue+1] = {generate_ui = saga_tooltip, set = "Saga Tooltip", key = mech_key, title = localize("saga_mechanic")}
        end
        return {vars = {card.ability.extra.chips*G.GAME.alice_multiplier, card.ability.extra.chip_mod*G.GAME.alice_multiplier}}
    end,
    set_badges = function(self, card, badges)
        badges[#badges+1] = create_badge(localize('ph_alice_in_wond'), G.C.SGT_SAGADITION, G.C.WHITE, 1 )
    end,
    joker_display_def = function(JokerDisplay)
        return {
            text = {
                { text = "+" },
                { ref_table = "card.joker_display_values", ref_value = "chips", retrigger_type = "mult" }
            },
            text_config = { colour = G.C.CHIPS },
            calc_function = function(card)
                card.joker_display_values.chips = card.ability.extra.chips*G.GAME.alice_multiplier
            end,
        }
    end,
}

SMODS.Joker{ -- Drink Me! (2)
    key = "drink_me",
    name = "Drink Me!",
    artist_credits = {"amy"},
    atlas = "alice_in_wonderland",
    saga_group = "alice_in_wonderland",
    pools = { [SAGA_GROUP_POOL.fsd] = true, [SAGA_GROUP_POOL.alice] = true },
    pos = { x = 1, y = 0 },
    config = {immutable = {progress = 0, progress_goal = 5, progress_earnings = 3}, extra = 1},
    attributes = {"food", "modify_card", "position"},
    rarity = 1,
    cost = 6,
    blueprint_compat = false,
    demicoloncompat = false,
    eternal_compat = false,
    perishable_compat = true,
    calculate = function(self, card, context)
        if G and G.jokers and G.jokers.cards and G.jokers.cards[1]
        and G.jokers.cards[1] == card and not context.blueprint and not context.retrigger_joker
        and G.jokers.cards[#G.jokers.cards].config.center_key ~= "j_sgt_eat_me" then
            if context.before then
                for _, v in ipairs(context.scoring_hand) do
                    if not SMODS.has_no_rank(v) and v:get_id() ~= 2 then
                        G.E_MANAGER:add_event(Event({
                            func = function()
                                v:juice_up()
                                assert(SMODS.change_base(v, nil, "2"))
                                if Sagatro.storyline_check(self and self.saga_group or "alice_in_wonderland") and not G.GAME.legacy_wonderland then
                                    card.ability.immutable.progress = card.ability.immutable.progress + 1
                                end
                                return true
                            end
                        }))
                    end
                end
                G.E_MANAGER:add_event(Event({func = function()
                    if Sagatro.storyline_check(self and self.saga_group or "alice_in_wonderland") and not G.GAME.legacy_wonderland then
                        if card.ability.immutable.progress >= card.ability.immutable.progress_goal then
                            card.ability.immutable.progress = card.ability.immutable.progress - card.ability.immutable.progress_goal
                            Sagatro.progress_chart(card.ability.immutable.progress_earnings)
                        end
                    end
                return true end}))
                return {
                    message = localize("k_shrunk_ex"),
                    colour = G.C.BLUE,
                    no_retrigger = true
                }
            end
            if context.after then
                if card.ability.extra - 1 <= 0 then
                    Sagatro.self_destruct(card)
                    return {
                        message = localize('k_drank_ex'),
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
        end
    end,
    add_to_deck = function(self, card, from_debuff)
        if not from_debuff then
            card.ability.extra = card.ability.extra*(G.GAME.story_mode and 1 or G.GAME.alice_multiplier)
        end
        card.ability.taken = true
    end,
    in_pool = function(self, args)
        if Sagatro.storyline_check("pocket_mirror") then
            return Sagatro.event_check("facing_egliette")
        end
        if G.GAME.story_mode then
            if G.GAME.legacy_wonderland then
                return not not next(SMODS.find_card("j_sgt_white_rabbit", true))
            end
            return Sagatro.storyline_check(self and self.saga_group or "alice_in_wonderland")
        end
        return true
    end,
    loc_vars = function(self, info_queue, card)
        if not card.fake_card then
            info_queue[#info_queue+1] = G.P_CENTERS["j_sgt_eat_me"]
            if (Sagatro.storyline_check(self and self.saga_group or "alice_in_wonderland") and not G.GAME.legacy_wonderland) or Sagatro.debug then
                info_queue[#info_queue+1] = {generate_ui = saga_tooltip, set = "Saga Tooltip", key = "drink_me_new", specific_vars = {card.ability.immutable.progress_earnings, card.ability.immutable.progress, card.ability.immutable.progress_goal}}
            end
        end
        local ret = {vars = {card.ability.taken and card.ability.extra or card.ability.extra*(G.GAME.story_mode and 1 or G.GAME.alice_multiplier), localize{type = 'name_text', set = "Joker", key = "j_sgt_eat_me", nodes = {}}}}
        ret.vars.colours = {G.STAGE == G.STAGES.RUN and G.jokers and G.jokers.cards[1] == card and G.jokers.cards[#G.jokers.cards].config.center_key ~= "j_sgt_eat_me" and G.C.GREEN or G.C.FILTER}
        if Ortalab then
            ret.main_end = {}
            localize{type = "other", key = "sgt_only_joker_area", nodes = ret.main_end, vars = {}}
            ret.main_end = ret.main_end[1]
        end
        return ret
    end,
    set_badges = function(self, card, badges)
        badges[#badges+1] = create_badge(localize('ph_alice_in_wond'), G.C.SGT_SAGADITION, G.C.WHITE, 1 )
    end,
    joker_display_def = function(JokerDisplay)
        return {
            text = {
                { text = "(" },
                { ref_table = "card.joker_display_values", ref_value = "active" },
                { text = ")" },
            },
            text_config = { colour = G.C.UI.TEXT_INACTIVE },
            reminder_text = {
                { text = "(" },
                { ref_table = "card.ability", ref_value = "extra" },
                { text = "/" },
                { ref_table = "card.joker_display_values", ref_value = "start_count" },
                { text = ")" },
            },
            calc_function = function(card)
                card.joker_display_values.active = (G.jokers.cards[1] == card and G.jokers.cards[#G.jokers.cards].config.center_key ~= "j_sgt_eat_me")
                and localize("jdis_active") or localize("jdis_inactive")
                card.joker_display_values.start_count = card.joker_display_values.start_count or card.ability.extra
            end,
        }
    end,
}

SMODS.Joker{ -- Eat Me! (3)
    key = "eat_me",
    name = "Eat Me!",
    artist_credits = {"amy"},
    atlas = "alice_in_wonderland",
    saga_group = "alice_in_wonderland",
    pools = { [SAGA_GROUP_POOL.fsd] = true, [SAGA_GROUP_POOL.alice] = true },
    pos = { x = 2, y = 0 },
    config = {immutable = {progress = 0, progress_goal = 5, progress_earnings = 3}, extra = 1},
    attributes = {"food", "modify_card", "position"},
    rarity = 1,
    cost = 6,
    blueprint_compat = false,
    demicoloncompat = false,
    eternal_compat = false,
    perishable_compat = true,
    calculate = function(self, card, context)
        if G and G.jokers and G.jokers.cards and G.jokers.cards[1]
        and G.jokers.cards[#G.jokers.cards] == card and not context.blueprint and not context.retrigger_joker
        and (G.jokers.cards[1].config.center_key ~= "j_sgt_drink_me" and G.jokers.cards[1].config.center_key ~= "j_sgt_unlabeled_bottle") then
            if context.before then
                for _, v in ipairs(context.scoring_hand) do
                    if not SMODS.has_no_rank(v) and ((not next(Sagatro.find_active_card("j_sgt_little_bill")) and v:get_id() ~= 14)
                    or (next(Sagatro.find_active_card("j_sgt_little_bill")) and v:get_id() ~= 2)) then
                        G.E_MANAGER:add_event(Event({
                            func = function()
                                v:juice_up()
                                assert(SMODS.change_base(v, nil, next(Sagatro.find_active_card("j_sgt_little_bill")) and "2" or "Ace"))
                                if Sagatro.storyline_check(self and self.saga_group or "alice_in_wonderland") and not G.GAME.legacy_wonderland then
                                    card.ability.immutable.progress = card.ability.immutable.progress + 1
                                end
                                return true
                            end
                        }))
                    end
                end
                G.E_MANAGER:add_event(Event({func = function()
                    if Sagatro.storyline_check(self and self.saga_group or "alice_in_wonderland") and not G.GAME.legacy_wonderland then
                        if card.ability.immutable.progress >= card.ability.immutable.progress_goal then
                            card.ability.immutable.progress = card.ability.immutable.progress - card.ability.immutable.progress_goal
                            Sagatro.progress_chart(card.ability.immutable.progress_earnings)
                        end
                    end
                return true end}))
                return {
                    message = not next(Sagatro.find_active_card("j_sgt_little_bill", true)) and localize("k_enlarged_ex") or localize("k_shrunk_ex"),
                    colour = G.C.BLUE,
                    no_retrigger = true
                }
            end
            if context.after then
                if G.GAME.blind and G.GAME.blind.config.blind.key == "bl_sgt_red_queen" then
                    G.E_MANAGER:add_event(Event({func = function()
                        if to_big(G.GAME.chips) < to_big(G.GAME.blind.chips) then
                            G.GAME.blind:disable("do_not_cut_score")
                        end
                    return true end }))
                end
                if card.ability.extra - 1 <= 0 then
                    Sagatro.self_destruct(card)
                    if Sagatro.storyline_check("pocket_mirror") then
                        Sagatro.progress_storyline("conditional_game_over", "remove", "pocket_mirror")
                    elseif Sagatro.event_check("little_bill") and Sagatro.event_check("huge_dog", nil, true) and G.GAME.legacy_wonderland then
                        Sagatro.progress_storyline("little_bill", "finish", self.saga_group)
                        Sagatro.progress_storyline("huge_dog", "add", self.saga_group)
                    end
                    return {
                        message = localize('k_eaten_ex'),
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
        end
    end,
    add_to_deck = function(self, card, from_debuff)
        if not from_debuff then
            card.ability.extra = card.ability.extra*(G.GAME.story_mode and 1 or G.GAME.alice_multiplier)
        end
        card.ability.taken = true
    end,
    in_pool = function(self, args)
        if Sagatro.storyline_check("pocket_mirror") then
            return Sagatro.event_check("facing_egliette")
        end
        if G.GAME.story_mode then
            if G.GAME.legacy_wonderland then
                return not not (next(SMODS.find_card("j_sgt_white_rabbit", true)) or next(SMODS.find_card("j_sgt_little_bill", true)))
            end
            return Sagatro.storyline_check(self and self.saga_group or "alice_in_wonderland")
        end
        return true
    end,
    loc_vars = function(self, info_queue, card)
        if not card.fake_card then
            info_queue[#info_queue+1] = G.P_CENTERS["j_sgt_drink_me"]
            if (Sagatro.storyline_check(self and self.saga_group or "alice_in_wonderland") and not G.GAME.legacy_wonderland) or Sagatro.debug then
                info_queue[#info_queue+1] = {generate_ui = saga_tooltip, set = "Saga Tooltip", key = "eat_me_new", specific_vars = {card.ability.immutable.progress_earnings, card.ability.immutable.progress, card.ability.immutable.progress_goal}}
            end
        end
        local ret = {vars = {card.ability.taken and card.ability.extra or card.ability.extra*(G.GAME.story_mode and 1 or G.GAME.alice_multiplier), localize{type = 'name_text', set = "Joker", key = "j_sgt_drink_me", nodes = {}}}}
        ret.vars.colours = {G.STAGE == G.STAGES.RUN and G.jokers and G.jokers.cards[#G.jokers.cards] == card and (G.jokers.cards[1].config.center_key ~= "j_sgt_drink_me" and G.jokers.cards[1].config.center_key ~= "j_sgt_unlabeled_bottle") and G.C.GREEN or G.C.FILTER}
        if Ortalab then
            ret.main_end = {}
            localize{type = "other", key = "sgt_only_joker_area", nodes = ret.main_end, vars = {}}
            ret.main_end = ret.main_end[1]
        end
        return ret
    end,
    set_badges = function(self, card, badges)
        badges[#badges+1] = create_badge(localize('ph_alice_in_wond'), G.C.SGT_SAGADITION, G.C.WHITE, 1 )
    end,
    joker_display_def = function(JokerDisplay)
        return {
            text = {
                { text = "(" },
                { ref_table = "card.joker_display_values", ref_value = "active" },
                { text = ")" },
            },
            text_config = { colour = G.C.UI.TEXT_INACTIVE },
            reminder_text = {
                { text = "(" },
                { ref_table = "card.ability", ref_value = "extra" },
                { text = "/" },
                { ref_table = "card.joker_display_values", ref_value = "start_count" },
                { text = ")" },
            },
            calc_function = function(card)
                card.joker_display_values.active = (G.jokers.cards[#G.jokers.cards] == card
                and G.jokers.cards[1].config.center_key ~= "j_sgt_drink_me"
                and G.jokers.cards[1].config.center_key ~= "j_sgt_unlabeled_bottle")
                and localize("jdis_active") or localize("jdis_inactive")
                card.joker_display_values.start_count = card.joker_display_values.start_count or card.ability.extra
            end,
        }
    end,
}

SMODS.Joker{ -- Mouse (4)
    key = "mouse",
    name = "Mouse",
    artist_credits = {"huycorn"},
    atlas = "alice_in_wonderland",
    saga_group = "alice_in_wonderland",
    pools = { [SAGA_GROUP_POOL.fsd] = true, [SAGA_GROUP_POOL.alice] = true },
    pos = { x = 4, y = 0 },
    config = {immutable = {progress = 0, progress_goal = 1, progress_earnings = 8}, extra = {mult = 20, buffer_mult = 0, debuff_position = {}}},
    attributes = {"mult", "passive", "debuff"},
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
        if (context.joker_main or context.forcetrigger) and to_big(card.ability.extra.mult) > to_big(0) then
            return {
                mult_mod = card.ability.extra.mult*G.GAME.alice_multiplier,
                message = localize{type = 'variable', key = 'a_mult', vars = {card.ability.extra.mult*G.GAME.alice_multiplier}}
            }
        end
        if context.after and not context.blueprint and not context.retrigger_joker and not context.forcetrigger then
            for i, v in ipairs(G.jokers.cards) do
                if v == card then
                    if not table.contains(card.ability.extra.debuff_position, i) then
                        G.E_MANAGER:add_event(Event({
                            func = function()
                                table.insert(card.ability.extra.debuff_position, i)
                                return true
                            end
                        }))
                    end
                end
            end
        end
    end,
    add_to_deck = function(self, card, from_debuff)
        if not from_debuff then
            card.ability.extra.buffer_mult = card.ability.extra.mult
            if Sagatro.storyline_check(self and self.saga_group or "alice_in_wonderland") and not G.GAME.legacy_wonderland
            and not G.GAME.one_time_progress.mouse then
                if pseudorandom("flooded_mouse") < 1/2 then
                    local func = function()
                        card_eval_status_text(card, 'extra', nil, 1, nil, {message = localize('k_flooded_ex'), sound = "tarot1", volume = 1, instant = true})
                        ease_dollars(card.cost)
                    end
                    Sagatro.self_destruct(card, {no_destruction_context = true, no_sound = true}, func)
                else
                    card.ability.immutable.progress = card.ability.immutable.progress + 1
                    if card.ability.immutable.progress >= card.ability.immutable.progress_goal then
                        G.GAME.one_time_progress.mouse = true
                        card.ability.immutable.progress = card.ability.immutable.progress - card.ability.immutable.progress_goal
                        G.E_MANAGER:add_event(Event({func = function()
                            Sagatro.progress_chart(card.ability.immutable.progress_earnings)
                        return true end}))
                        SMODS.calculate_effect({message = localize("k_progress_ex"), colour = G.C.SGT_SAGADITION}, card)
                    end
                end
            end
        end
    end,
    in_pool = function(self, args)
        if G.GAME.story_mode then
            if G.GAME.legacy_wonderland then
                return not not next(SMODS.find_card("j_sgt_kid_gloves_and_fan", true))
            end
            return Sagatro.storyline_check(self and self.saga_group or "alice_in_wonderland")
        end
        return true
    end,
    loc_vars = function(self, info_queue, card)
        info_queue[#info_queue+1] = G.P_CENTERS["j_splash"]
        if (G.STAGE == G.STAGES.RUN and not card.fake_card
        and (Sagatro.event_check("cry_into_flood") or not G.GAME.legacy_wonderland) and Sagatro.storyline_check(self.saga_group))
        or Sagatro.debug then
            if G.GAME.legacy_wonderland then
                info_queue[#info_queue+1] = {generate_ui = saga_tooltip, set = "Saga Tooltip", key = "fusion_hint", title = localize("saga_fusion_tooltip")}
            elseif not G.GAME.one_time_progress.mouse then
                info_queue[#info_queue+1] = {generate_ui = saga_tooltip, set = "Saga Tooltip", key = "mouse_new", specific_vars = {card.ability.immutable.progress_earnings, card.ability.immutable.progress, card.ability.immutable.progress_goal, colours = {darken(G.C.GREEN, 0.15)}}}
            end
        end
        local ret = {vars = {card.ability.extra.mult*G.GAME.alice_multiplier, localize{type = 'name_text', set = "Joker", key = "j_splash", nodes = {}}}}
        if Ortalab then
            ret.main_end = {}
            localize{type = "other", key = "sgt_only_joker_area", nodes = ret.main_end, vars = {}}
            ret.main_end = ret.main_end[1]
        end
        return ret
    end,
    set_badges = function(self, card, badges)
        badges[#badges+1] = create_badge(localize('ph_alice_in_wond'), G.C.SGT_SAGADITION, G.C.WHITE, 1 )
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
                { ref_table = "card.joker_display_values", ref_value = "debuff_position" },
                { text = ")" },
            },
            calc_function = function(card)
                local positions = card.ability.extra.debuff_position
                if #positions == 0 then positions = nil
                else table.sort(positions, function(a, b) return a < b end) end

                card.joker_display_values.mult = card.ability.extra.mult*G.GAME.alice_multiplier
                card.joker_display_values.debuff_position = positions and table.concat(positions, ", ") or ""
            end,
            scoring_function = function(playing_card, scoring_hand, joker_card)
                return true
            end
        }
    end,
}

SMODS.Joker{ -- Kid-gloves And The Fan (5)
    key = "kid_gloves_and_fan",
    name = "Kid-gloves And The Fan",
    artist_credits = {"amy"},
    atlas = "alice_in_wonderland",
    saga_group = "alice_in_wonderland",
    pools = { [SAGA_GROUP_POOL.fsd] = true, [SAGA_GROUP_POOL.alice] = true },
    pos = { x = 5, y = 0 },
    config = {immutable = {progress = 0, progress_goal = 1, progress_earnings = 3}, extra = {rank_drop = 1, chips = 0}},
    attributes = {"modify_card", "position", "destroy_card"},
    rarity = 2,
    cost = 8,
    blueprint_compat = false,
    demicoloncompat = false,
    eternal_compat = true,
    perishable_compat = true,
    calculate = function(self, card, context)
        if context.joker_main and to_big(card.ability.extra.chips) > to_big(0) then
            return {
                chip_mod = card.ability.extra.chips*G.GAME.alice_multiplier,
                message = localize{type = 'variable', key = 'a_chips', vars = {card.ability.extra.chips*G.GAME.alice_multiplier}}
            }
        end
        if G and G.jokers and G.jokers.cards and G.jokers.cards[1]
        and G.jokers.cards[1] == card and not context.blueprint then
            if context.individual and context.cardarea == G.play then
                if not context.other_card.debuff then
                    local temp = context.other_card
                    if not SMODS.has_no_rank(temp) and temp:get_id() ~= 2 then
                        G.E_MANAGER:add_event(Event({
                            func = function()
                                for _ = 1, G.GAME.alice_multiplier do
                                    if temp:get_id() == 2 then break end
                                    assert(SMODS.modify_rank(temp, -card.ability.extra.rank_drop))
                                end

                                return true
                            end
                        }))
                        return nil, true
                    end
                end
            end
            if context.destroy_card and context.cardarea == G.play and not context.blueprint and not context.retrigger_joker then
                if not context.destroy_card.debuff then
                    local temp = context.destroy_card
                    if not SMODS.has_no_rank(temp) and temp:get_id() == 2 then
                        if Sagatro.storyline_check(self and self.saga_group or "alice_in_wonderland") and not G.GAME.legacy_wonderland then
                            card.ability.immutable.progress = card.ability.immutable.progress + 1
                            if card.ability.immutable.progress >= card.ability.immutable.progress_goal then
                                card.ability.immutable.progress = card.ability.immutable.progress - card.ability.immutable.progress_goal
                                G.E_MANAGER:add_event(Event({func = function()
                                    Sagatro.progress_chart(card.ability.immutable.progress_earnings)
                                return true end}))
                            end
                        end
                        return {
                            message = localize("k_poof_ex"),
                            colour = G.C.FILTER,
                            remove = true
                        }
                    end
                end
            end
        end
    end,
    add_to_deck = function(self, card, from_debuff)
        if not from_debuff then
            if G.GAME.legacy_wonderland then
                Sagatro.progress_storyline("cry_into_flood", "add", self.saga_group)
            end
        end
    end,
    in_pool = function(self, args)
        if G.GAME.story_mode then
            if G.GAME.legacy_wonderland then
                return false
            end
            return Sagatro.storyline_check(self and self.saga_group or "alice_in_wonderland")
        end
        return true
    end,
    loc_vars = function(self, info_queue, card)
        if (G.STAGE == G.STAGES.RUN and not card.fake_card
        and (Sagatro.event_check("cry_into_flood") or not G.GAME.legacy_wonderland) and Sagatro.storyline_check(self.saga_group))
        or Sagatro.debug then
            if G.GAME.legacy_wonderland then
                info_queue[#info_queue+1] = {generate_ui = saga_tooltip, set = "Saga Tooltip", key = "kid_gloves_and_fan"}
            else
                info_queue[#info_queue+1] = {generate_ui = saga_tooltip, set = "Saga Tooltip", key = "kid_gloves_and_fan_new", specific_vars = {card.ability.immutable.progress_earnings, card.ability.immutable.progress, card.ability.immutable.progress_goal}}
            end
        end
        local ret = {vars = {card.ability.extra.rank_drop*G.GAME.alice_multiplier}}
        if (G.GAME.story_mode or (G.STAGE == G.STAGES.MAIN_MENU and Sagatro.config.DisableOtherJokers) or card.displaying_save)
        and G.GAME.legacy_wonderland then
            ret.key = self.key.."_storymode"
            ret.vars[#ret.vars+1] = card.ability.extra.chips*G.GAME.alice_multiplier
        end
        ret.vars.colours = {G.STAGE == G.STAGES.RUN and G.jokers and G.jokers.cards[1] == card and G.C.GREEN or G.C.FILTER}
        if Ortalab then
            ret.main_end = {}
            localize{type = "other", key = "sgt_only_joker_area", nodes = ret.main_end, vars = {}}
            ret.main_end = ret.main_end[1]
        end
        return ret
    end,
    set_badges = function(self, card, badges)
        badges[#badges+1] = create_badge(localize('ph_alice_in_wond'), G.C.SGT_SAGADITION, G.C.WHITE, 1 )
    end,
    joker_display_def = function(JokerDisplay)
        return {
            text = {
                { text = "(" },
                { ref_table = "card.joker_display_values", ref_value = "active" },
                { text = ")" },
                { ref_table = "card.joker_display_values", ref_value = "plus", colour = G.C.CHIPS },
                { ref_table = "card.joker_display_values", ref_value = "chips", retrigger_type = "mult", colour = G.C.CHIPS }
            },
            text_config = { colour = G.C.UI.TEXT_INACTIVE },
            reminder_text = {
                { text = "(" },
                { ref_table = "card.joker_display_values", ref_value = "ranks_per_decrease" },
                { text = " "..localize("k_rank") },
                { text = ")" },
            },
            calc_function = function(card)
                card.joker_display_values.active = G.jokers.cards[1] == card
                and localize("jdis_active") or localize("jdis_inactive")
                card.joker_display_values.ranks_per_decrease = card.ability.extra.rank_drop*G.GAME.alice_multiplier
                card.joker_display_values.plus = G.GAME.story_mode and G.GAME.legacy_wonderland and "+" or ""
                card.joker_display_values.chips = G.GAME.story_mode and G.GAME.legacy_wonderland and card.ability.extra.chips*G.GAME.alice_multiplier or ""
            end,
        }
    end,
}

SMODS.Joker{ -- Dodo Bird (6)
    key = "dodo_bird",
    name = "Dodo Bird",
    artist_credits = {"amy"},
    atlas = "alice_in_wonderland",
    saga_group = "alice_in_wonderland",
    pools = { [SAGA_GROUP_POOL.fsd] = true, [SAGA_GROUP_POOL.alice] = true },
    pos = { x = 0, y = 1 },
    config = {immutable = {progress = 0, progress_goal = 20, progress_earnings = 3}, extra = {xmult = 1.5}},
    attributes = {"xmult", "hands", "discard"},
    rarity = 3,
    cost = 9,
    blueprint_compat = true,
    demicoloncompat = true,
    eternal_compat = true,
    perishable_compat = true,
    calculate = function(self, card, context)
        if (context.post_trigger and not context.blueprint and not context.retrigger_joker
        and context.other_card.ability and context.other_card.ability.set == "Joker")
        or context.forcetrigger then
            if Sagatro.storyline_check(self and self.saga_group or "alice_in_wonderland") and not G.GAME.legacy_wonderland then
                card.ability.immutable.progress = card.ability.immutable.progress + 1
                if card.ability.immutable.progress >= card.ability.immutable.progress_goal then
                    card.ability.immutable.progress = card.ability.immutable.progress - card.ability.immutable.progress_goal
                    G.E_MANAGER:add_event(Event({func = function()
                        Sagatro.progress_chart(card.ability.immutable.progress_earnings)
                    return true end}))
                    SMODS.calculate_effect({message = localize("k_progress_ex"), colour = G.C.SGT_SAGADITION}, card)
                end
            end
        end
        if context.other_joker and not context.forcetrigger then
            if not context.other_joker.ability.inactive then
                if G.GAME.current_round.hands_left == 0 and G.GAME.current_round.discards_left == 0 then
                    G.E_MANAGER:add_event(Event({
                        func = function()
                            context.other_joker:juice_up(0.5, 0.5)
                            return true
                        end
                    }))
                    return {
                        message = localize{type='variable', key='a_xmult', vars={card.ability.extra.xmult*G.GAME.alice_multiplier}},
                        Xmult_mod = card.ability.extra.xmult*G.GAME.alice_multiplier
                    }
                end
            end
        end
        if context.forcetrigger then
            return {
                message = localize{type='variable', key='a_xmult', vars={card.ability.extra.xmult*G.GAME.alice_multiplier}},
                Xmult_mod = card.ability.extra.xmult*G.GAME.alice_multiplier
            }
        end
    end,
    add_to_deck = function(self, card, from_debuff)
        if not from_debuff then
            if G.GAME.legacy_wonderland then
                Sagatro.progress_storyline("cry_into_flood", "finish", self.saga_group)
                if next(SMODS.find_card("j_sgt_white_rabbit", true)) then
                    Sagatro.progress_storyline("white_rabbit_house", "add", self.saga_group)
                end
            end
        end
    end,
    remove_from_deck = function(self, card, from_debuff)
        if not from_debuff then
            if G.GAME.legacy_wonderland then
                Sagatro.progress_storyline("white_rabbit_house", "remove", self.saga_group)
                if Sagatro.event_check("white_rabbit_house", nil, true) then
                    Sagatro.progress_storyline("game_over", "force_add", self.saga_group)
                end
            end
        end
    end,
    in_pool = function(self, args)
        if G.GAME.story_mode then
            if G.GAME.legacy_wonderland then
                return false
            end
            return Sagatro.storyline_check(self and self.saga_group or "alice_in_wonderland")
        end
        return true
    end,
    loc_vars = function(self, info_queue, card)
        if (G.STAGE == G.STAGES.RUN and not card.fake_card
        and ((Sagatro.event_check("cry_into_flood", nil, {contain = true})
        and Sagatro.event_check("white_rabbit_house", nil, true)) or not G.GAME.legacy_wonderland) and Sagatro.storyline_check(self.saga_group))
        or Sagatro.debug then
            if G.GAME.legacy_wonderland then
                info_queue[#info_queue+1] = {generate_ui = saga_tooltip, set = "Saga Tooltip", key = "dodo_bird"}
            else
                info_queue[#info_queue+1] = {generate_ui = saga_tooltip, set = "Saga Tooltip", key = "dodo_bird_new", specific_vars = {card.ability.immutable.progress_earnings, card.ability.immutable.progress, card.ability.immutable.progress_goal}}
            end
        end
        return {vars = {card.ability.extra.xmult*G.GAME.alice_multiplier}}
    end,
    set_badges = function(self, card, badges)
        badges[#badges+1] = create_badge(localize('ph_alice_in_wond'), G.C.SGT_SAGADITION, G.C.WHITE, 1 )
    end,
    joker_display_def = function(JokerDisplay)
        return {
            text = {
                { text = "(" },
                { ref_table = "card.joker_display_values", ref_value = "active" },
                { text = ")" },
            },
            text_config = { colour = G.C.UI.TEXT_INACTIVE },
            mod_function = function(card, mod_joker)
                card.joker_display_values.active = G.GAME
                and G.GAME.current_round.hands_left <= 1
                and G.GAME.current_round.discards_left == 0
                and localize("jdis_active") or localize("jdis_inactive")
                return { x_mult = (card.ability.set == "Joker" and not card.ability.inactive and G.GAME.current_round.hands_left <= 1 and G.GAME.current_round.discards_left == 0 and mod_joker:can_calculate() and (mod_joker.ability.extra.xmult*G.GAME.alice_multiplier) ^ JokerDisplay.calculate_joker_triggers(mod_joker) or nil) }
            end
        }
    end,
}

SMODS.Joker{ -- Unlabeled Bottle (7)
    key = "unlabeled_bottle",
    name = "Unlabeled Bottle",
    artist_credits = {"amy"},
    atlas = "alice_in_wonderland",
    saga_group = "alice_in_wonderland",
    pools = { [SAGA_GROUP_POOL.fsd] = true, [SAGA_GROUP_POOL.alice] = true },
    pos = { x = 1, y = 1 },
    config = {immutable = {progress = 0, progress_goal = 3, progress_earnings = 3}, extra = 2},
    attributes = {"food", "modify_card", "position"},
    rarity = 2,
    cost = 6,
    blueprint_compat = false,
    demicoloncompat = false,
    eternal_compat = false,
    perishable_compat = true,
    set_ability = function(self, card, initial, delay_sprites)
        card.ability.taken = not (G.GAME.story_mode and G.GAME.legacy_wonderland)
    end,
    calculate = function(self, card, context)
        if G and G.jokers and G.jokers.cards and G.jokers.cards[1]
        and G.jokers.cards[1] == card and not context.blueprint and not context.retrigger_joker then
            if context.before then
                for _, v in ipairs(context.scoring_hand) do
                    if not SMODS.has_no_rank(v) and v:get_id() ~= 14 then
                        G.E_MANAGER:add_event(Event({
                            func = function()
                                v:juice_up()
                                assert(SMODS.change_base(v, nil, "Ace"))
                                if Sagatro.storyline_check(self and self.saga_group or "alice_in_wonderland") and not G.GAME.legacy_wonderland then
                                    card.ability.immutable.progress = card.ability.immutable.progress + 1
                                end
                                return true
                            end
                        }))
                    end
                end
                G.E_MANAGER:add_event(Event({func = function()
                    if Sagatro.storyline_check(self and self.saga_group or "alice_in_wonderland") and not G.GAME.legacy_wonderland then
                        if card.ability.immutable.progress >= card.ability.immutable.progress_goal then
                            card.ability.immutable.progress = card.ability.immutable.progress - card.ability.immutable.progress_goal
                            Sagatro.progress_chart(card.ability.immutable.progress_earnings)
                        end
                    end
                return true end}))
                return {
                    message = localize("k_enlarged_ex"),
                    colour = G.C.FILTER,
                    no_retrigger = true
                }
            end
            if context.after then
                for _, v in ipairs(SMODS.find_card("j_sgt_white_rabbit", true)) do
                    local yeet_text = function()
                        G.E_MANAGER:add_event(Event({
                            trigger = "immediate",
                            blockable = false,
                            func = function()
                                card_eval_status_text(v, 'extra', nil, nil, nil, {message = localize('k_yeet_ex'), instant = true})
                                return true
                            end
                        }))
                    end
                    Sagatro.self_destruct(v, {sound = "sgt_run_away", pitch = 1, volume = 1}, yeet_text)
                end
                if card.ability.extra - 1 <= 0 then
                    Sagatro.self_destruct(card)
                    if G.GAME.legacy_wonderland then
                        Sagatro.progress_storyline("little_bill", "add", self.saga_group)
                    end
                    return {
                        message = localize('k_drank_ex'),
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
        end
    end,
    add_to_deck = function(self, card, from_debuff)
        card.ability.taken = true
        if not from_debuff then
            card.ability.extra = card.ability.extra*(G.GAME.story_mode and 1 or G.GAME.alice_multiplier)
        end
        if G.GAME.legacy_wonderland then
            Sagatro.progress_storyline("white_rabbit_house", "finish", self.saga_group)
        end
    end,
    in_pool = function(self, args)
        if G.GAME.story_mode then
            if G.GAME.legacy_wonderland then
                return false
            end
            return Sagatro.storyline_check(self and self.saga_group or "alice_in_wonderland")
        end
        return true
    end,
    loc_vars = function(self, info_queue, card)
        if (G.STAGE == G.STAGES.RUN and not card.fake_card
        and ((Sagatro.event_check("white_rabbit_house", nil, {contain = true})
        and Sagatro.event_check("little_bill", false)) or not G.GAME.legacy_wonderland) and Sagatro.storyline_check(self.saga_group))
        or Sagatro.debug then
            if G.GAME.legacy_wonderland then
                info_queue[#info_queue+1] = {generate_ui = saga_tooltip, set = "Saga Tooltip", key = "unlabeled_bottle"}
            else
                info_queue[#info_queue+1] = {generate_ui = saga_tooltip, set = "Saga Tooltip", key = "unlabeled_bottle_new", specific_vars = {card.ability.immutable.progress_earnings, card.ability.immutable.progress, card.ability.immutable.progress_goal}}
            end
        end
        local ret
        if card.ability.taken or Sagatro.debug then
            ret = {
                key = "j_sgt_unlabeled_bottle",
                vars = {card.ability.taken and card.ability.extra or card.ability.extra*(G.GAME.story_mode and 1 or G.GAME.alice_multiplier)}
            }
            ret.vars.colours = {G.STAGE == G.STAGES.RUN and G.jokers and G.jokers.cards[1] == card and G.C.GREEN or G.C.FILTER}
            if Ortalab then
                ret.main_end = {}
                localize{type = "other", key = "sgt_only_joker_area", nodes = ret.main_end, vars = {}}
                ret.main_end = ret.main_end[1]
            end
        else ret = {
            key = "j_sgt_unlabeled_bottle_collection"
        }
        end
        return ret
    end,
    set_badges = function(self, card, badges)
        badges[#badges+1] = create_badge(localize('ph_alice_in_wond'), G.C.SGT_SAGADITION, G.C.WHITE, 1 )
    end,
    joker_display_def = function(JokerDisplay)
        return {
            text = {
                { text = "(" },
                { ref_table = "card.joker_display_values", ref_value = "active" },
                { text = ")" },
            },
            text_config = { colour = G.C.UI.TEXT_INACTIVE },
            reminder_text = {
                { text = "(" },
                { ref_table = "card.ability", ref_value = "extra" },
                { text = "/" },
                { ref_table = "card.joker_display_values", ref_value = "start_count" },
                { text = ")" },
            },
            calc_function = function(card)
                card.joker_display_values.active = G.jokers.cards[1] == card
                and localize("jdis_active") or localize("jdis_inactive")
                card.joker_display_values.start_count = card.joker_display_values.start_count or card.ability.extra
            end,
        }
    end,
}

SMODS.Joker{ -- Little Bill (8)
    key = "little_bill",
    name = "Little Bill",
    artist_credits = {"amy"},
    atlas = "alice_in_wonderland",
    saga_group = "alice_in_wonderland",
    pools = { [SAGA_GROUP_POOL.fsd] = true, [SAGA_GROUP_POOL.alice] = true },
    pos = { x = 2, y = 1 },
    config = {immutable = {progress = 0, progress_goal = 5, progress_earnings = 3}, type = "Full House", extra = 2},
    attributes = {"retrigger", "hand_type"},
    rarity = 1,
    cost = 5,
    blueprint_compat = true,
    demicoloncompat = false,
    eternal_compat = false,
    perishable_compat = true,
    calculate = function(self, card, context)
        if context.poker_hands and next(context.poker_hands[card.ability.type]) and context.repetition and context.cardarea == G.play then
            if context.other_card == context.scoring_hand[1] then
                return {
                    message = localize('k_again_ex'),
                    repetitions = card.ability.extra*G.GAME.alice_multiplier,
                    card = card
                }
            end
        end
    end,
    in_pool = function(self, args)
        if G.GAME.story_mode then
            if G.GAME.legacy_wonderland then
                return Sagatro.event_check("little_bill")
            end
            return Sagatro.storyline_check(self and self.saga_group or "alice_in_wonderland")
        end
        return true
    end,
    loc_vars = function(self, info_queue, card)
        info_queue[#info_queue+1] = G.P_CENTERS["j_sgt_eat_me"]
        if (G.STAGE == G.STAGES.RUN and not card.fake_card
        and (Sagatro.event_check("little_bill") or not G.GAME.legacy_wonderland) and Sagatro.storyline_check(self.saga_group))
        or Sagatro.debug then
            if G.GAME.legacy_wonderland then
                info_queue[#info_queue+1] = {generate_ui = saga_tooltip, set = "Saga Tooltip", key = "little_bill"}
            else
                info_queue[#info_queue+1] = {generate_ui = saga_tooltip, set = "Saga Tooltip", key = "little_bill_new", specific_vars = {card.ability.immutable.progress_earnings, card.ability.immutable.progress, card.ability.immutable.progress_goal}}
            end
        end
        return {vars = {card.ability.extra*G.GAME.alice_multiplier, localize(card.ability.type, 'poker_hands'), localize{type = 'name_text', set = "Joker", key = "j_sgt_eat_me", nodes = {}}}}
    end,
    set_badges = function(self, card, badges)
        badges[#badges+1] = create_badge(localize('ph_alice_in_wond'), G.C.SGT_SAGADITION, G.C.WHITE, 1 )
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
                card.joker_display_values.localized_text = localize{type = 'name_text', set = "Joker", key = "j_sgt_eat_me", nodes = {}}
                card.joker_display_values.is_full_house = false
                local _, poker_hands, _ = JokerDisplay.evaluate_hand()
                if poker_hands[card.ability.type] and next(poker_hands[card.ability.type]) then
                    card.joker_display_values.is_full_house = true
                end
                card.joker_display_values.retriggers = card.joker_display_values.is_full_house
                and card.ability.extra*G.GAME.alice_multiplier or 0
            end,
            retrigger_function = function(playing_card, scoring_hand, held_in_hand, joker_card)
                if not joker_card:can_calculate() then
                    return 0
                end
                if held_in_hand then return 0 end
                local first_card = scoring_hand and JokerDisplay.calculate_leftmost_card(scoring_hand)
                return first_card and playing_card == first_card and joker_card.joker_display_values.is_full_house and
                    joker_card.ability.extra*G.GAME.alice_multiplier*JokerDisplay.calculate_joker_triggers(joker_card) or 0
            end,
        }
    end,
}

SMODS.Joker{ -- Huge Puppy (9)
    key = "huge_dog",
    name = "Huge Puppy",
    artist_credits = {"huycorn"},
    atlas = "alice_in_wonderland",
    saga_group = "alice_in_wonderland",
    pools = { [SAGA_GROUP_POOL.fsd] = true, [SAGA_GROUP_POOL.alice] = true },
    pos = { x = 3, y = 1 },
    config = {immutable = {progress = 0, progress_goal = 2, progress_earnings = 16}, extra = {times = 1, extra_times = 1}},
    attributes = {"retrigger", "rank", "ace", "two"},
    rarity = 2,
    cost = 6,
    blueprint_compat = true,
    demicoloncompat = false,
    eternal_compat = true,
    perishable_compat = true,
    calculate = function(self, card, context)
        if Sagatro.storyline_check(self and self.saga_group or "alice_in_wonderland") and not G.GAME.legacy_wonderland
        and not G.GAME.one_time_progress.huge_dog then
            if context.setting_blind and not card.getting_sliced and not context.blueprint and not context.retrigger_joker then
                local available_ranks = {}
                for _, v in ipairs(G.playing_cards) do
                    if not (SMODS.has_no_rank(v) or table.contains(available_ranks, v.base.value)) then
                        table.insert(available_ranks, v.base.value)
                    end
                end
                if next(available_ranks) then
                    local selected_ranks = {}
                    table.sort(available_ranks)
                    pseudoshuffle(available_ranks, "huge_dog_ranks")
                    for i = 1, 5 do table.insert(selected_ranks, available_ranks[i]) end
                    if next(selected_ranks) then
                        table.sort(selected_ranks)
                        card.ability.immutable.selected_ranks = selected_ranks
                    end
                end
            end
            if context.after and not context.blueprint and not context.retrigger_joker then
                if card.ability.immutable.selected_ranks then
                    for _, v in ipairs(context.scoring_hand) do
                        if not SMODS.has_no_rank(v) and table.contains(card.ability.immutable.selected_ranks, v.base.value) then
                            Sagatro.self_destruct(card, {sound = "sgt_run_away", pitch = 1, volume = 1})
                            return {
                                message = localize('k_yeet_ex'),
                                colour = G.C.FILTER,
                                no_retrigger = true
                            }
                        end
                    end
                end
            end
            if context.ante_change and context.ante_end then
                if Sagatro.storyline_check(self and self.saga_group or "alice_in_wonderland") and not G.GAME.legacy_wonderland then
                    card.ability.immutable.progress = card.ability.immutable.progress + 1
                    if card.ability.immutable.progress >= card.ability.immutable.progress_goal then
                        card.ability.immutable.progress = card.ability.immutable.progress - card.ability.immutable.progress_goal
                        card.ability.extra_slots_used = 0
                        G.GAME.one_time_progress.huge_dog = true
                        card.ability.immutable.selected_ranks = nil
                        G.E_MANAGER:add_event(Event({func = function()
                            Sagatro.progress_chart(card.ability.immutable.progress_earnings)
                        return true end}))
                        SMODS.calculate_effect({message = localize("k_progress_ex"), colour = G.C.SGT_SAGADITION}, card)
                    end
                end
            end
        end
        if context.repetition and context.cardarea == G.play then
            local valid_cards, all_cards = 0, 0
            local temp = context.other_card
            for _, v in ipairs(context.scoring_hand) do
                all_cards = all_cards + 1
                if v:get_id() == 14 or v:get_id() == 2 then
                    valid_cards = valid_cards + 1
                end
            end
            if temp:get_id() == 14 or temp:get_id() == 2 then
                return {
                    message = localize("k_again_ex"),
                    repetitions = (card.ability.extra.times + (valid_cards == all_cards and card.ability.extra.extra_times or 0))*G.GAME.alice_multiplier,
                    card = card,
                }
            end
        end
    end,
    add_to_deck = function(self, card, from_debuff)
        if not from_debuff then
            if G.GAME.legacy_wonderland then
                Sagatro.progress_storyline("huge_dog", "finish", self.saga_group)
            end
        end
    end,
    remove_from_deck = function(self, card, from_debuff)
        if not from_debuff then
            if G.GAME.legacy_wonderland then
                Sagatro.progress_storyline("caterpillar", "add", self.saga_group)
            end
        end
    end,
    in_pool = function(self, args)
        if G.GAME.story_mode then
            if G.GAME.legacy_wonderland then
                return Sagatro.event_check("huge_dog")
            end
            return false
        end
        return true
    end,
    loc_vars = function(self, info_queue, card)
        if (G.STAGE == G.STAGES.RUN and not card.fake_card
        and ((Sagatro.event_check("huge_dog", nil, {contain = true})
        and Sagatro.event_check("caterpillar", false)) or not G.GAME.legacy_wonderland) and Sagatro.storyline_check(self.saga_group))
        or Sagatro.debug then
            if G.GAME.legacy_wonderland then
                info_queue[#info_queue+1] = {generate_ui = saga_tooltip, set = "Saga Tooltip", key = "huge_dog"}
            elseif not G.GAME.one_time_progress.huge_dog then
                local text = localize("k_none")
                if card.ability.immutable.selected_ranks then
                    local localized_ranks = {}
                    for _, rank in ipairs(card.ability.immutable.selected_ranks) do
                        table.insert(localized_ranks, localize(rank, "ranks"))
                    end
                    text = table.concat(localized_ranks, ", ")
                end
                info_queue[#info_queue+1] = {generate_ui = saga_tooltip, set = "Saga Tooltip", key = "huge_dog_new", specific_vars = {card.ability.immutable.progress_earnings, card.ability.immutable.progress, card.ability.immutable.progress_goal, text}}
            end
        end
        return {vars = {card.ability.extra.times*G.GAME.alice_multiplier, card.ability.extra.extra_times*G.GAME.alice_multiplier}}
    end,
    set_badges = function(self, card, badges)
        badges[#badges+1] = create_badge(localize('ph_alice_in_wond'), G.C.SGT_SAGADITION, G.C.WHITE, 1 )
    end,
    joker_display_def = function(JokerDisplay)
        return {
            text = {
                { text = "x" },
                { ref_table = "card.joker_display_values", ref_value = "retriggers", retrigger_type = "mult" },
            },
            reminder_text = {
                { text = "(2, " },
                { ref_table = "card.joker_display_values", ref_value = "localized_text_ace" },
                { text = ")" },
            },
            calc_function = function(card)
                local playing_hand = next(G.play.cards) or next(G.hand.highlighted)
                local valid_cards, all_cards = 0, 0
                local text, _, scoring_hand = JokerDisplay.evaluate_hand()
                if text ~= 'Unknown' then
                    for _, scoring_card in pairs(scoring_hand) do
                        all_cards = all_cards + 1
                        if scoring_card:get_id() == 2 or scoring_card:get_id() == 14 then
                            valid_cards = valid_cards + 1
                        end
                    end
                else
                    valid_cards = 1 -- Face down cards force retrigger count to be 1
                end
                local count = playing_hand and valid_cards == all_cards
                and (card.ability.extra.times+card.ability.extra.extra_times)*G.GAME.alice_multiplier
                or card.ability.extra.times*G.GAME.alice_multiplier

                card.joker_display_values.retriggers = count
                card.joker_display_values.localized_text_ace = localize("Ace", "ranks")
            end,
            retrigger_function = function(playing_card, scoring_hand, held_in_hand, joker_card)
                if not joker_card:can_calculate() then
                    return 0
                end
                if held_in_hand then return 0 end
                local valid_cards, all_cards = 0, 0
                for _, playing_card in ipairs(scoring_hand or {}) do
                    all_cards = all_cards + 1
                    if playing_card:get_id() == 2 or playing_card:get_id() == 14 then
                        valid_cards = valid_cards + 1
                    end
                end
                if all_cards == 0 then valid_cards = 1 end
                local count = valid_cards == all_cards
                and (joker_card.ability.extra.times+joker_card.ability.extra.extra_times)*G.GAME.alice_multiplier
                or joker_card.ability.extra.times*G.GAME.alice_multiplier
                return (playing_card:get_id() == 2 or playing_card:get_id() == 14)
                and count * JokerDisplay.calculate_joker_triggers(joker_card) or 0
            end,
        }
    end
}

SMODS.Joker{ -- SauKhongHu (10)
    key = "caterpillar",
    name = "SauKhongHu",
    artist_credits = {"huycorn", "amy"},
    atlas = "alice_in_wonderland",
    saga_group = "alice_in_wonderland",
    pools = { [SAGA_GROUP_POOL.fsd] = true, [SAGA_GROUP_POOL.alice] = true },
    pos = { x = 4, y = 1 },
    config = {immutable = {progress = 0, progress_goal = 1, progress_earnings = 8}, extra = 12},
    attributes = {"modify_card"},
    rarity = 1,
    cost = 1,
    blueprint_compat = false,
    demicoloncompat = false,
    eternal_compat = false,
    perishable_compat = true,
    calculate = function(self, card, context)
        if context.individual and context.cardarea == G.play and not context.blueprint
        and not context.retrigger_joker and card.ability.extra > 0 then
            if not context.other_card.debuff then
                local temp = context.other_card
                G.E_MANAGER:add_event(Event({
                    func = function()
                        if not SMODS.has_no_rank(temp) then
                            local _rank = pseudorandom_element(SMODS.Ranks, pseudoseed('caterpillar_random_rank'))
                            local _suit = pseudorandom_element(SMODS.Suits, pseudoseed('caterpillar_random_suit'))
                            assert(SMODS.change_base(temp, _suit.key, _rank.key))
                        end
                        return true
                    end
                }))
                card.ability.extra = card.ability.extra - 1
                return nil, true
            end
        end
        if context.after and not context.blueprint and not context.retrigger_joker then
            if card.ability.extra <= 0 then
                if Sagatro.storyline_check(self and self.saga_group or "alice_in_wonderland") and not G.GAME.legacy_wonderland
                and not G.GAME.one_time_progress.caterpillar then
                    card.ability.immutable.progress = card.ability.immutable.progress + 1
                    if card.ability.immutable.progress >= card.ability.immutable.progress_goal then
                        card.ability.immutable.progress = card.ability.immutable.progress - card.ability.immutable.progress_goal
                        G.GAME.one_time_progress.caterpillar = true
                        G.E_MANAGER:add_event(Event({func = function()
                            Sagatro.progress_chart(card.ability.immutable.progress_earnings)
                        return true end}))
                    end
                end
                G.E_MANAGER:add_event(Event({
                    trigger = "immediate",
                    func = function()
                        local mushroom = SMODS.add_card({
                            set = "Joker",
                            skip_materialize = true,
                            key = "j_sgt_mushroom",
                            edition = card.edition and card.edition.key or nil,
                            stickers = card.ability.sgt_mirrored and {"sgt_mirrored"} or nil,
                            force_stickers = card.ability.sgt_mirrored and true or nil,
                        })
                        if card.ability.pumpkin_edition then
                            mushroom.ability.pumpkin_edition = true
                        end
                        return true
                    end
                }))
                Sagatro.self_destruct(card)
                if G.GAME.legacy_wonderland then
                    Sagatro.progress_storyline("caterpillar", "finish", self.saga_group)
                end
                return {
                    message = localize('k_go_off_ex'),
                    colour = G.C.FILTER,
                    no_retrigger = true
                }
            end
        end
    end,
    in_pool = function(self, args)
        if G.GAME.story_mode then
            if G.GAME.legacy_wonderland then
                return Sagatro.event_check("caterpillar")
            end
            return Sagatro.storyline_check(self and self.saga_group or "alice_in_wonderland")
        end
        return true
    end,
    loc_vars = function(self, info_queue, card)
        info_queue[#info_queue+1] = G.P_CENTERS["j_sgt_mushroom"]
        if (G.STAGE == G.STAGES.RUN and not card.fake_card
        and (Sagatro.event_check("caterpillar") or not G.GAME.legacy_wonderland) and Sagatro.storyline_check(self.saga_group))
        or Sagatro.debug then
            if G.GAME.legacy_wonderland then
                info_queue[#info_queue+1] = {generate_ui = saga_tooltip, set = "Saga Tooltip", key = "caterpillar"}
            elseif not G.GAME.one_time_progress.caterpillar then
                info_queue[#info_queue+1] = {generate_ui = saga_tooltip, set = "Saga Tooltip", key = "caterpillar_new", specific_vars = {card.ability.immutable.progress_earnings, card.ability.immutable.progress, card.ability.immutable.progress_goal}}
            end
        end
        return {vars = {card.ability.extra, localize{type = 'name_text', set = "Joker", key = "j_sgt_mushroom", nodes = {}}}}
    end,
    set_badges = function(self, card, badges)
        badges[#badges+1] = create_badge(localize('ph_alice_in_wond'), G.C.SGT_SAGADITION, G.C.WHITE, 1 )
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

SMODS.Joker{ -- Mushroom (11)
    key = "mushroom",
    name = "Mushroom",
    artist_credits = {"huycorn"},
    atlas = "alice_in_wonderland",
    saga_group = "alice_in_wonderland",
    pools = { [SAGA_GROUP_POOL.fsd] = true, [SAGA_GROUP_POOL.alice] = true },
    pos = { x = 5, y = 1 },
    config = {immutable = {progress = 0, progress_goal = 1, progress_earnings = 16}, extra = 10, times = 1, taken = false},
    attributes = {"food", "modify_card", "position"},
    rarity = 2,
    cost = 7,
    blueprint_compat = false,
    demicoloncompat = false,
    eternal_compat = false,
    perishable_compat = true,
    calculate = function(self, card, context)
        if G and G.jokers and G.jokers.cards and G.jokers.cards[1] and not context.blueprint and not context.retrigger_joker then
            if G.jokers.cards[1] == card and G.jokers.cards[#G.jokers.cards].config.center_key ~= "j_sgt_eat_me" then
                if context.before then
                    for _, v in ipairs(context.scoring_hand) do
                        G.E_MANAGER:add_event(Event({
                            func = function()
                                v:juice_up()
                                for _ = 1, card.ability.times*G.GAME.alice_multiplier do
                                    assert(SMODS.modify_rank(v, -1))
                                end

                                return true
                            end
                        }))
                    end
                    return {
                        message = localize("k_shrunk_ex"),
                        colour = G.C.BLUE,
                        no_retrigger = true
                    }
                end
                if context.after then
                    local game_over = Sagatro.event_check("pig_and_pepper", nil, {contain = true})
                    if G.GAME.legacy_wonderland then
                        Sagatro.progress_storyline("pig_and_pepper", "add", self.saga_group)
                        if Sagatro.event_check("mad_hatter") then -- allows leniency (you don't have to take March Hare and Dormouse)
                            Sagatro.progress_storyline("the_party", "force_finish", self.saga_group)
                            Sagatro.progress_storyline("red_queen", "add", self.saga_group)
                            game_over = false
                        end
                    end
                    if card.ability.extra - 1 <= 0 then
                        if game_over and G.GAME.legacy_wonderland then
                            Sagatro.progress_storyline("game_over", "force_add", self.saga_group)
                        end
                        if Sagatro.storyline_check(self and self.saga_group or "alice_in_wonderland") and not G.GAME.legacy_wonderland
                        and not G.GAME.one_time_progress.mushroom then
                            card.ability.immutable.progress = card.ability.immutable.progress + 1
                            if card.ability.immutable.progress >= card.ability.immutable.progress_goal then
                                card.ability.immutable.progress = card.ability.immutable.progress - card.ability.immutable.progress_goal
                                G.GAME.one_time_progress.mushroom = true
                                G.E_MANAGER:add_event(Event({func = function()
                                    Sagatro.progress_chart(card.ability.immutable.progress_earnings)
                                return true end}))
                            end
                        end
                        Sagatro.self_destruct(card)
                        return {
                            message = localize('k_eaten_ex'),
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
            elseif G.jokers.cards[#G.jokers.cards] == card and (G.jokers.cards[1].config.center_key ~= "j_sgt_drink_me" and G.jokers.cards[1].config.center_key ~= "j_sgt_unlabeled_bottle") then
                if context.before then
                    for _, v in ipairs(context.scoring_hand) do
                        G.E_MANAGER:add_event(Event({
                            func = function()
                                v:juice_up()
                                for _ = 1, card.ability.times*G.GAME.alice_multiplier do
                                    assert(SMODS.modify_rank(v, 1))
                                end

                                return true
                            end
                        }))
                    end
                    return {
                        message = localize("k_enlarged_ex"),
                        colour = G.C.BLUE,
                        no_retrigger = true
                    }
                end
                if context.after then
                    local game_over = Sagatro.event_check("pig_and_pepper", nil, {contain = true})
                    if G.GAME.legacy_wonderland then
                        Sagatro.progress_storyline("pig_and_pepper", "add", self.saga_group)
                        if Sagatro.event_check("mad_hatter") then -- allows leniency (you don't have to take March Hare and Dormouse)
                            Sagatro.progress_storyline("the_party", "force_finish", self.saga_group)
                            Sagatro.progress_storyline("red_queen", "add", self.saga_group)
                            game_over = false
                        end
                    end
                    if card.ability.extra - 1 <= 0 then
                        if game_over and G.GAME.legacy_wonderland then
                            Sagatro.progress_storyline("game_over", "force_add", self.saga_group)
                        end
                        if Sagatro.storyline_check(self and self.saga_group or "alice_in_wonderland") and not G.GAME.legacy_wonderland
                        and not G.GAME.one_time_progress.mushroom then
                            card.ability.immutable.progress = card.ability.immutable.progress + 1
                            if card.ability.immutable.progress >= card.ability.immutable.progress_goal then
                                card.ability.immutable.progress = card.ability.immutable.progress - card.ability.immutable.progress_goal
                                G.GAME.one_time_progress.mushroom = true
                                G.E_MANAGER:add_event(Event({func = function()
                                    Sagatro.progress_chart(card.ability.immutable.progress_earnings)
                                return true end}))
                            end
                        end
                        Sagatro.self_destruct(card)
                        return {
                            message = localize('k_eaten_ex'),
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
            end
        end
    end,
    add_to_deck = function(self, card, from_debuff)
        if not from_debuff then
            card.ability.extra = card.ability.extra*(G.GAME.story_mode and 1 or G.GAME.alice_multiplier)
        end
        card.ability.taken = true
    end,
    in_pool = function(self, args)
        return not G.GAME.story_mode
    end,
    loc_vars = function(self, info_queue, card)
        if (G.STAGE == G.STAGES.RUN and not card.fake_card
        and ((Sagatro.event_check("caterpillar", nil, {contain = true})
        and Sagatro.event_check("pig_and_pepper", false)) or not G.GAME.legacy_wonderland) and Sagatro.storyline_check(self.saga_group))
        or Sagatro.debug then
            if G.GAME.legacy_wonderland then
                info_queue[#info_queue+1] = {generate_ui = saga_tooltip, set = "Saga Tooltip", key = "mushroom"}
            elseif not G.GAME.one_time_progress.mushroom then
                info_queue[#info_queue+1] = {generate_ui = saga_tooltip, set = "Saga Tooltip", key = "mushroom_new", specific_vars = {card.ability.immutable.progress_earnings, card.ability.immutable.progress, card.ability.immutable.progress_goal}}
            end
        end
        local ret = {vars = {card.ability.taken and card.ability.extra or card.ability.extra*(G.GAME.story_mode and 1 or G.GAME.alice_multiplier), card.ability.times*G.GAME.alice_multiplier}}
        ret.vars.colours = {
            G.STAGE == G.STAGES.RUN and G.jokers and G.jokers.cards[1] == card and G.jokers.cards[#G.jokers.cards].config.center_key ~= "j_sgt_eat_me" and G.C.GREEN or G.C.FILTER,
            G.STAGE == G.STAGES.RUN and G.jokers and G.jokers.cards[#G.jokers.cards] == card and (G.jokers.cards[1].config.center_key ~= "j_sgt_drink_me" and G.jokers.cards[1].config.center_key ~= "j_sgt_unlabeled_bottle") and G.C.GREEN or G.C.FILTER,
        }
        if Ortalab then
            ret.main_end = {}
            localize{type = "other", key = "sgt_only_joker_area", nodes = ret.main_end, vars = {}}
            ret.main_end = ret.main_end[1]
        end
        return ret
    end,
    set_badges = function(self, card, badges)
        badges[#badges+1] = create_badge(localize('ph_alice_in_wond'), G.C.SGT_SAGADITION, G.C.WHITE, 1 )
    end,
    joker_display_def = function(JokerDisplay)
        return {
            text = {
                { text = "(" },
                { ref_table = "card.joker_display_values", ref_value = "active" },
                { text = ")" },
            },
            text_config = { colour = G.C.UI.TEXT_INACTIVE },
            reminder_text = {
                { text = "(" },
                { ref_table = "card.ability", ref_value = "extra" },
                { text = "/" },
                { ref_table = "card.joker_display_values", ref_value = "start_count" },
                { text = ")" },
            },
            calc_function = function(card)
                card.joker_display_values.active =
                ((G.jokers.cards[1] == card and G.jokers.cards[#G.jokers.cards].config.center_key ~= "j_sgt_eat_me")
                or (G.jokers.cards[#G.jokers.cards] == card and (G.jokers.cards[1].config.center_key ~= "j_sgt_drink_me" and G.jokers.cards[1].config.center_key ~= "j_sgt_unlabeled_bottle")))
                and localize("jdis_active") or localize("jdis_inactive")
                card.joker_display_values.start_count = card.joker_display_values.start_count or card.ability.extra
            end,
        }
    end,
}

SMODS.Joker{ -- Pigeon (12)
    key = "pigeon",
    name = "Pigeon",
    artist_credits = {"amy"},
    atlas = "alice_in_wonderland",
    saga_group = "alice_in_wonderland",
    pools = { [SAGA_GROUP_POOL.fsd] = true, [SAGA_GROUP_POOL.alice] = true },
    pos = { x = 1, y = 2 },
    config = {immutable = {progress = 0, progress_goal = 1, progress_earnings = 3}, extra = 3, egg_boost = 1, triggered = false, value_loss = 2},
    attributes = {"sell_value", "scaling", "economy", "joker", "generation"},
    rarity = 2,
    cost = 8,
    blueprint_compat = false,
    demicoloncompat = true,
    eternal_compat = false,
    perishable_compat = true,
    calculate = function(self, card, context)
        if (context.end_of_round and not context.game_over and context.main_eval and not context.blueprint) or context.forcetrigger then
            if context.forcetrigger then
                if Sagatro.storyline_check(self and self.saga_group or "alice_in_wonderland") and not G.GAME.legacy_wonderland then
                    card.ability.immutable.progress = card.ability.immutable.progress + 1
                    if card.ability.immutable.progress >= card.ability.immutable.progress_goal then
                        card.ability.immutable.progress = card.ability.immutable.progress - card.ability.immutable.progress_goal
                        G.E_MANAGER:add_event(Event({func = function()
                            Sagatro.progress_chart(-card.ability.immutable.progress_earnings)
                        return true end}))
                    end
                end
            end
            for _, v in ipairs(G.jokers.cards) do
                if v.config.center_key == "j_egg" then
                    card.ability.triggered = true
                    SMODS.scale_card(card, {
                        ref_table = v.ability,
                        ref_value = "extra_value",
                        scalar_table = card.ability,
                        scalar_value = "egg_boost",
                        operation = function(ref_table, ref_value, initial, scaling)
                            ref_table[ref_value] = initial + scaling*G.GAME.alice_multiplier
                        end,
                        no_message = true
                    })
                    v:set_cost()
                end
            end
            if card.ability.triggered then
                card.ability.triggered = false
                return {
                    message = localize('k_val_up'),
                    colour = G.C.MONEY,
                    card = card,
                }
            end
        end
        if context.selling_card and not context.blueprint and not context.retrigger_joker and not context.forcetrigger then
            if context.card.config.center_key == "j_egg" then
                if Sagatro.storyline_check(self and self.saga_group or "alice_in_wonderland") and not G.GAME.legacy_wonderland then
                    card.ability.immutable.progress = card.ability.immutable.progress + 1
                    if card.ability.immutable.progress >= card.ability.immutable.progress_goal then
                        card.ability.immutable.progress = card.ability.immutable.progress - card.ability.immutable.progress_goal
                        G.E_MANAGER:add_event(Event({func = function()
                            Sagatro.progress_chart(-card.ability.immutable.progress_earnings)
                        return true end}))
                    end
                end
                card.ability.extra_value = (card.ability.extra_value or 0) - card.ability.value_loss
                card.ability.value_loss = card.ability.value_loss*2
                card:set_cost()
                card:juice_up(0.5, 0.5)
            end
        end
        if context.selling_self and not context.blueprint and not context.retrigger_joker and not context.forcetrigger then
            local found_egg = false
            for _, v in ipairs(G.jokers.cards) do
                if v.config.center_key == "j_egg" then
                    SMODS.debuff_card(v, true, "j_sgt_pigeon")
                    v:juice_up(0.5, 0.5)
                    if not found_egg then found_egg = true end
                end
            end
            if found_egg then
                G.E_MANAGER:add_event(Event({trigger = 'after', delay = 0.06*G.SETTINGS.GAMESPEED, blockable = false, blocking = false, func = function()
                    play_sound('tarot2', 0.76, 0.4);return true end}))
                play_sound('tarot2', 1, 0.4)
            end
        end
    end,
    add_to_deck = function(self, card, from_debuff)
        if not from_debuff then
            for _ = 1, card.ability.extra*G.GAME.alice_multiplier do
                G.E_MANAGER:add_event(Event({
                trigger = 'before',
                delay = 0.0,
                func = (function()
                    assert(SMODS.add_card({
                        set = "Joker",
                        skip_materialize = true,
                        key = "j_egg",
                    }))
                    return true
                end)}))
            end
            for _, v in ipairs(G.jokers.cards) do
                if v.config.center_key == "j_egg" and v.ability.debuff_sources and v.ability.debuff_sources.j_sgt_pigeon then
                    SMODS.debuff_card(v, false, "j_sgt_pigeon")
                    v:juice_up(0.5, 0.5)
                end
            end
        end
    end,
    in_pool = function(self, args)
        if G.GAME.story_mode then
            if G.GAME.legacy_wonderland then
                return next(SMODS.find_card("j_sgt_mushroom", true)) and not next(SMODS.find_card("j_sgt_mad_hatter"))
            end
            return Sagatro.storyline_check(self and self.saga_group or "alice_in_wonderland")
        end
        return true
    end,
    loc_vars = function(self, info_queue, card)
        info_queue[#info_queue+1] = G.P_CENTERS.j_egg
        if not card.fake_card then
            if (Sagatro.storyline_check(self and self.saga_group or "alice_in_wonderland") and not G.GAME.legacy_wonderland) or Sagatro.debug then
                info_queue[#info_queue+1] = {generate_ui = saga_tooltip, set = "Saga Tooltip", key = "pigeon_new", specific_vars = {card.ability.immutable.progress_earnings, card.ability.immutable.progress, card.ability.immutable.progress_goal}}
            end
        end
        return {vars = {localize{type = 'name_text', set = "Joker", key = "j_egg", nodes = {}}, card.ability.extra*G.GAME.alice_multiplier, card.ability.egg_boost*G.GAME.alice_multiplier, card.ability.value_loss}}
    end,
    set_badges = function(self, card, badges)
        badges[#badges+1] = create_badge(localize('ph_alice_in_wond'), G.C.SGT_SAGADITION, G.C.WHITE, 1 )
    end,
    joker_display_def = function(JokerDisplay)
        return {
            text = {
                { text = "+$", colour = G.C.GOLD },
                { ref_table = "card.joker_display_values", ref_value = "egg_boost", colour = G.C.GOLD },
            },
            reminder_text = {
                { text = "(" },
                { ref_table = "card.joker_display_values", ref_value = "localized_text", colour = G.C.ORANGE },
                { text = ", " },
                { text = "-$", colour = G.C.RED },
                { ref_table = "card.ability", ref_value = "value_loss", colour = G.C.RED },
                { text = ")" },
            },
            calc_function = function(card)
                card.joker_display_values.egg_boost = card.ability.egg_boost*G.GAME.alice_multiplier
                card.joker_display_values.localized_text = localize{type = 'name_text', set = "Joker", key = "j_egg", nodes = {}}
            end,
        }
    end,
}

SMODS.Joker{ -- Frog-Footman (13)
    key = "frog_footman",
    name = "Frog-Footman",
    artist_credits = {"huycorn"},
    atlas = "alice_in_wonderland",
    saga_group = "alice_in_wonderland",
    pools = { [SAGA_GROUP_POOL.fsd] = true, [SAGA_GROUP_POOL.alice] = true },
    pos = { x = 0, y = 2 },
    config = {immutable = {progress = 0, progress_goal = 1, progress_earnings = 8}, extra = 2, consumable_slot = 1, alice_mult_buffer = 1, taken = false},
    attributes = {"consumable_slot", "tarot", "planet", "spectral", "generation"},
    rarity = 1,
    cost = 5,
    blueprint_compat = false,
    demicoloncompat = true,
    eternal_compat = false,
    perishable_compat = true,
    calculate = function(self, card, context)
        if ((context.open_booster and not context.blueprint and not context.retrigger_joker) or context.forcetrigger)
        and #G.consumeables.cards + G.GAME.consumeable_buffer < G.consumeables.config.card_limit then
            local times = G.consumeables.config.card_limit - #G.consumeables.cards
            G.GAME.consumeable_buffer = G.GAME.consumeable_buffer + times
            G.E_MANAGER:add_event(Event({
                trigger = 'before',
                delay = 0.0,
                func = (function()
                    for _ = 1, times do
                        local chosen_set = pseudorandom_element({"Tarot", "Planet", "Spectral"}, pseudoseed("frog_footman"))
                        SMODS.add_card{set = chosen_set, key_append = "fro"}
                    end
                    G.GAME.consumeable_buffer = 0
                    return true
                end)}))
            card_eval_status_text(card, 'extra', nil, nil, nil, {message = localize('k_ouch_ex'), colour = G.C.SECONDARY_SET.Tarot})
            card.ability.extra = card.ability.extra - 1
            if card.ability.extra <= 0 then
                if Sagatro.storyline_check(self and self.saga_group or "alice_in_wonderland") and not G.GAME.legacy_wonderland
                and not G.GAME.one_time_progress.frog_footman then
                    card.ability.immutable.progress = card.ability.immutable.progress + 1
                    if card.ability.immutable.progress >= card.ability.immutable.progress_goal then
                        card.ability.immutable.progress = card.ability.immutable.progress - card.ability.immutable.progress_goal
                        G.GAME.one_time_progress.frog_footman = true
                        G.E_MANAGER:add_event(Event({func = function()
                            Sagatro.progress_chart(card.ability.immutable.progress_earnings)
                        return true end}))
                    end
                end
                Sagatro.self_destruct(card)
                if G.GAME.legacy_wonderland then
                    if Sagatro.event_check("goodbye_frog", false) then
                        Sagatro.progress_storyline("pig_and_pepper", "finish", self.saga_group)
                        Sagatro.progress_storyline("goodbye_frog", "add", self.saga_group)
                    end
                end
                return {
                    message = localize('k_goodbye_ex'),
                    colour = G.C.FILTER,
                    no_retrigger = true
                }
            end
        end
    end,
    add_to_deck = function(self, card, from_debuff)
        -- G.E_MANAGER:add_event(Event({trigger = "immediate", func = function()
        G.consumeables:change_size(card.ability.consumable_slot*G.GAME.alice_multiplier)
        -- return true end }))
        if G.GAME and G.GAME.alice_multiplier then
            card.ability.alice_mult_buffer = G.GAME.alice_multiplier
        end
        if not from_debuff then
            card.ability.extra = card.ability.extra*(G.GAME.story_mode and 1 or G.GAME.alice_multiplier)
        end
        card.ability.taken = true
    end,
    remove_from_deck = function(self, card, from_debuff)
        -- G.E_MANAGER:add_event(Event({trigger = "immediate", func = function()
        G.consumeables:change_size(-1*card.ability.consumable_slot*G.GAME.alice_multiplier)
        -- return true end }))
    end,
    in_pool = function(self, args)
        if G.GAME.story_mode then
            if G.GAME.legacy_wonderland then
                return Sagatro.event_check("pig_and_pepper")
            end
            return Sagatro.storyline_check(self and self.saga_group or "alice_in_wonderland")
        end
        return true
    end,
    loc_vars = function(self, info_queue, card)
        if (G.STAGE == G.STAGES.RUN and not card.fake_card
        and (Sagatro.event_check("pig_and_pepper") or not G.GAME.legacy_wonderland) and Sagatro.storyline_check(self.saga_group))
        or Sagatro.debug then
            if G.GAME.legacy_wonderland then
                info_queue[#info_queue+1] = {generate_ui = saga_tooltip, set = "Saga Tooltip", key = "frog_footman"}
            elseif not G.GAME.one_time_progress.frog_footman then
                info_queue[#info_queue+1] = {generate_ui = saga_tooltip, set = "Saga Tooltip", key = "frog_footman_new", specific_vars = {card.ability.immutable.progress_earnings, card.ability.immutable.progress, card.ability.immutable.progress_goal}}
            end
        end
        return {vars = {card.ability.consumable_slot*G.GAME.alice_multiplier, card.ability.taken and card.ability.extra or card.ability.extra*(G.GAME.story_mode and 1 or G.GAME.alice_multiplier)}}
    end,
    set_badges = function(self, card, badges)
        badges[#badges+1] = create_badge(localize('ph_alice_in_wond'), G.C.SGT_SAGADITION, G.C.WHITE, 1 )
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

SMODS.Joker{ -- The Cook (14)
    key = "the_cook",
    name = "The Cook",
    artist_credits = {"huycorn"},
    atlas = "alice_in_wonderland",
    saga_group = "alice_in_wonderland",
    pools = { [SAGA_GROUP_POOL.fsd] = true, [SAGA_GROUP_POOL.alice] = true, [SAGA_GROUP_POOL.gfrog] = true },
    pos = { x = 2, y = 2 },
    config = {immutable = {progress = 0, progress_goal = 5, progress_earnings = 4}, extra = {odds = 4, xmult = 2, card_list = {}}, value_shift_init = {{3, 1.8}, {4, 2}, {5, 2.2}, {6, 2.4}}},
    attributes = {"xmult", "chance"},
    rarity = 3,
    cost = 6,
    blueprint_compat = true,
    demicoloncompat = true,
    eternal_compat = true,
    perishable_compat = true,
    set_ability = function(self, card, initial, delay_sprites)
        card.ability.extra.odds = card.ability.value_shift_init[2][1]
        card.ability.extra.xmult = card.ability.value_shift_init[2][2]
    end,
    calculate = function(self, card, context)
        if context.sgt_stay_flipped and context.trigger == card
        and not context.blueprint and not context.retrigger_joker and not context.forcetrigger then
            card:juice_up(0.7)
        end
        if context.sgt_played_cards and not context.blueprint and not context.retrigger_joker and not context.forcetrigger then
            card.ability.extra.card_list = {}
            for i = 1, #context.sgt_played_cards do
                if context.sgt_played_cards[i].facing == 'back' then
                    table.insert(card.ability.extra.card_list, context.sgt_played_cards[i])
                    if Sagatro.storyline_check(self and self.saga_group or "alice_in_wonderland") and not G.GAME.legacy_wonderland then
                        card.ability.immutable.progress = card.ability.immutable.progress + 1
                        if card.ability.immutable.progress >= card.ability.immutable.progress_goal then
                            card.ability.immutable.progress = card.ability.immutable.progress - card.ability.immutable.progress_goal
                            G.E_MANAGER:add_event(Event({func = function()
                                Sagatro.progress_chart(card.ability.immutable.progress_earnings)
                            return true end}))
                            SMODS.calculate_effect({message = localize("k_progress_ex"), colour = G.C.SGT_SAGADITION}, card)
                        end
                    end
                end
            end
        end
        if context.individual and context.cardarea == G.play and not context.forcetrigger then
            local condition = false
            for i = 1, #card.ability.extra.card_list do
                local flipped_card = card.ability.extra.card_list[i]
                if context.other_card == flipped_card then
                    condition = true
                    break
                end
            end
            if condition then return {
                x_mult = card.ability.extra.xmult*G.GAME.alice_multiplier,
                colour = G.C.RED,
                card = card
            }
            end
        end
        if context.forcetrigger then
            return {
                message = localize{type='variable', key='a_xmult', vars={card.ability.extra.xmult*G.GAME.alice_multiplier}},
                Xmult_mod = card.ability.extra.xmult*G.GAME.alice_multiplier
            }
        end
        if context.end_of_round and not context.game_over and context.main_eval
        and not context.blueprint and not context.retrigger_joker and not context.forcetrigger then
            -- My attempt to make The Cook unique from a Bunco's joker called Vandalism
            local value_shift_list = {}
            for _, v in ipairs(card.ability.value_shift_init) do
                if card.ability.extra.odds ~= v[1] then
                    value_shift_list[#value_shift_list+1] = v
                end
            end
            local chosen_pair = pseudorandom_element(value_shift_list, pseudoseed("the_cook_shift"))
            card.ability.extra.odds = chosen_pair[1]
            card.ability.extra.xmult = chosen_pair[2]
            return {
                message = localize("k_stirred_ex"),
                colour = G.C.RED,
                no_retrigger = true
            }
        end
    end,
    in_pool = function(self, args)
        if G.GAME.story_mode then
            if G.GAME.legacy_wonderland then
                return Sagatro.event_check("goodbye_frog")
            end
            return Sagatro.storyline_check(self and self.saga_group or "alice_in_wonderland")
        end
        return true
    end,
    loc_vars = function(self, info_queue, card)
        if not card.fake_card then
            if (Sagatro.storyline_check(self and self.saga_group or "alice_in_wonderland") and not G.GAME.legacy_wonderland) or Sagatro.debug then
                info_queue[#info_queue+1] = {generate_ui = saga_tooltip, set = "Saga Tooltip", key = "the_cook_new", specific_vars = {card.ability.immutable.progress_earnings, card.ability.immutable.progress, card.ability.immutable.progress_goal}}
            end
        end
        local n, d = SMODS.get_probability_vars(card, 1, card.ability.extra.odds, "thecook")
        return {vars = {n, d, card.ability.extra.xmult*G.GAME.alice_multiplier}}
    end,
    set_badges = function(self, card, badges)
        badges[#badges+1] = create_badge(localize('ph_alice_in_wond'), G.C.SGT_SAGADITION, G.C.WHITE, 1 )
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
                        { ref_table = "card.joker_display_values", ref_value = "xmult" }
                    }
                },
                { ref_table = "card.joker_display_values", ref_value = "localized_text" }
            },
            calc_function = function(card)
                card.joker_display_values.xmult = card.ability.extra.xmult*G.GAME.alice_multiplier
                card.joker_display_values.odds = localize { type = 'variable', key = "jdis_odds", vars = { SMODS.get_probability_vars(card, 1, card.ability.extra.odds, "thecook") } }
                card.joker_display_values.localized_text = localize("ph_per_face_down")
            end,
        }
    end
}

SMODS.Joker{ -- Pepper-caster (15)
    key = "pepper_caster",
    name = "Pepper-caster",
    artist_credits = {"amy"},
    atlas = "alice_in_wonderland",
    saga_group = "alice_in_wonderland",
    pools = { [SAGA_GROUP_POOL.fsd] = true, [SAGA_GROUP_POOL.alice] = true },
    pos = { x = 5, y = 2 },
    config = {immutable = {progress = 0, progress_goal = 1, progress_earnings = 3}, extra = {retriggers = 1, uses = 10}, taken = false},
    attributes = {"food", "retrigger", "joker"},
    rarity = "sgt_obscure",
    cost = 12,
    blueprint_compat = true,
    demicoloncompat = false,
    eternal_compat = false,
    perishable_compat = true,
    calculate = function(self, card, context)
        if context.retrigger_joker_check and not context.retrigger_joker then
            return {
                message = localize("k_again_ex"),
                repetitions = card.ability.extra.retriggers*(not Sagatro.mod_compat.talisman and 1 or G.GAME.alice_multiplier),
                card = card,
            }
        end
        if context.end_of_round and not context.game_over and context.main_eval and not context.blueprint and not context.retrigger_joker then
            if Sagatro.storyline_check(self and self.saga_group or "alice_in_wonderland") and not G.GAME.legacy_wonderland then
                card.ability.immutable.progress = card.ability.immutable.progress + 1
                if card.ability.immutable.progress >= card.ability.immutable.progress_goal then
                    card.ability.immutable.progress = card.ability.immutable.progress - card.ability.immutable.progress_goal
                    G.E_MANAGER:add_event(Event({func = function()
                        Sagatro.progress_chart(card.ability.immutable.progress_earnings)
                    return true end}))
                end
            end
            if card.ability.extra.uses - 1 <= 0 then
                Sagatro.self_destruct(card)
                return {
                    message = localize('k_eaten_ex'),
                    colour = G.C.FILTER,
                    no_retrigger = true
                }
            else
                card.ability.extra.uses = card.ability.extra.uses - 1
                return {
                    message = card.ability.extra.uses..'',
                    colour = G.C.FILTER,
                    no_retrigger = true
                }
            end
        end
    end,
    add_to_deck = function(self, card, from_debuff)
        if not from_debuff then
            card.ability.extra.uses = card.ability.extra.uses*G.GAME.alice_multiplier
        end
        card.ability.taken = true
    end,
    in_pool = function(self, args)
        if G.GAME.story_mode then
            if G.GAME.legacy_wonderland then
                return not not next(SMODS.find_card("j_sgt_the_cook", true))
            end
            return Sagatro.storyline_check(self and self.saga_group or "alice_in_wonderland")
        end
        return true
    end,
    loc_vars = function(self, info_queue, card)
        if not card.fake_card then
            if (Sagatro.storyline_check(self and self.saga_group or "alice_in_wonderland") and not G.GAME.legacy_wonderland) or Sagatro.debug then
                info_queue[#info_queue+1] = {generate_ui = saga_tooltip, set = "Saga Tooltip", key = "pepper_caster_new", specific_vars = {card.ability.immutable.progress_earnings, card.ability.immutable.progress, card.ability.immutable.progress_goal}}
            end
        end
        local ret = {vars = {card.ability.extra.retriggers*(not Sagatro.mod_compat.talisman and 1 or G.GAME.alice_multiplier), card.ability.taken and card.ability.extra.uses or card.ability.extra.uses*G.GAME.alice_multiplier}}
        if next(SMODS.find_card("j_sgt_alice")) then
            ret.main_end = {}
            if not Sagatro.mod_compat.talisman then
                localize{type = "other", key = "sgt_require_talisman_for_retriggers", nodes = ret.main_end, vars = {}}
            else
                localize{type = "other", key = "sgt_talisman_detected", nodes = ret.main_end, vars = {}}
            end
            ret.main_end = ret.main_end[1]
        end
        return ret
    end,
    set_badges = function(self, card, badges)
        badges[#badges+1] = create_badge(localize('ph_alice_in_wond'), G.C.SGT_SAGADITION, G.C.WHITE, 1 )
    end,
    joker_display_def = function(JokerDisplay)
        return {
            text = {
                { text = "x" },
                { ref_table = "card.joker_display_values", ref_value = "retriggers" },
            },
            reminder_text = {
                { text = "(" },
                { ref_table = "card.ability.extra", ref_value = "uses" },
                { text = "/" },
                { ref_table = "card.joker_display_values", ref_value = "start_count" },
                { text = ")" },
            },
            calc_function = function(card)
                card.joker_display_values.retriggers = card.ability.extra.retriggers*(not Sagatro.mod_compat.talisman and 1 or G.GAME.alice_multiplier)
                card.joker_display_values.start_count = card.joker_display_values.start_count or card.ability.extra.uses
            end,
            retrigger_joker_function = function(card, retrigger_joker)
                if not retrigger_joker:can_calculate() then
                    return 0
                end
                return retrigger_joker.ability.extra.retriggers*(not Sagatro.mod_compat.talisman and 1 or G.GAME.alice_multiplier)
            end,
        }
    end,
}

SMODS.Joker{ -- Cheshire Cat (16)
    key = "cheshire_cat",
    name = "Cheshire Cat",
    artist_credits = {"huycorn"},
    atlas = "alice_in_wonderland",
    saga_group = "alice_in_wonderland",
    pools = { [SAGA_GROUP_POOL.fsd] = true, [SAGA_GROUP_POOL.alice] = true, [SAGA_GROUP_POOL.gfrog] = true },
    pos = { x = 3, y = 0 },
    config = {immutable = {progress = 0, progress_goal = 1, progress_earnings = 3}, extra = {odds = 3}, taken = false},
    attributes = {"copying", "chance"},
    rarity = 1,
    cost = 6,
    blueprint_compat = true,
    demicoloncompat = false,
    eternal_compat = false,
    perishable_compat = true,
    set_ability = function(self, card, initial, delay_sprites)
        card.ability.extra.odds = Sagatro.event_check("goodbye_frog") and G.GAME.legacy_wonderland and 1 or 3
    end,
    calculate = function(self, card, context)
        if context.end_of_round and not context.game_over and context.main_eval and not context.game_over and not context.blueprint and not context.retrigger_joker then
            if SMODS.pseudorandom_probability(card, 'cheshire_cat_vanish', 1, card.ability.extra.odds*(Sagatro.event_check("goodbye_frog") and G.GAME.legacy_wonderland and 1 or G.GAME.alice_multiplier), "cheshire_cat") then
                Sagatro.self_destruct(card)
                if Sagatro.event_check("goodbye_frog") and G.GAME.legacy_wonderland then
                    Sagatro.progress_storyline("goodbye_frog", "finish", self.saga_group)
                    Sagatro.progress_storyline("the_party", "add", self.saga_group)
                end
                return {
                    message = localize("k_gone_ex"),
                    no_retrigger = true
                }
            else
                if Sagatro.storyline_check(self and self.saga_group or "alice_in_wonderland") and not G.GAME.legacy_wonderland then
                    card.ability.immutable.progress = card.ability.immutable.progress + 1
                    if card.ability.immutable.progress >= card.ability.immutable.progress_goal then
                        card.ability.immutable.progress = card.ability.immutable.progress - card.ability.immutable.progress_goal
                        G.E_MANAGER:add_event(Event({func = function()
                            Sagatro.progress_chart(-card.ability.immutable.progress_earnings)
                        return true end}))
                    end
                end
                return {
                    message = localize("k_grin_ex"),
                    no_retrigger = true
                }
            end
        end
        local left_joker = nil
        for i = 1, #G.jokers.cards do
            if G.jokers.cards[i] == card then
                left_joker = G.jokers.cards[i-1]
            end
        end
        if not left_joker and #G.jokers.cards > 1 then
            for i = 1, #G.consumeables.cards do
                if G.consumeables.cards[i] == card then
                    if G.consumeables.cards[i-1] then
                        if G.consumeables.cards[i-1].ability.set == "Joker" then
                            left_joker = G.consumeables.cards[i-1]
                        end
                    else
                        left_joker = G.jokers.cards[#G.jokers.cards]
                    end
                end
            end
        end
        local left_joker_ret = SMODS.blueprint_effect(card, left_joker, context)
        if left_joker_ret then
            left_joker_ret.colour = G.C.SECONDARY_SET.Tarot
        end
        return left_joker_ret
    end,
    in_pool = function(self, args)
        if G.GAME.story_mode then
            if G.GAME.legacy_wonderland then
                return Sagatro.event_check("pig_and_pepper", nil, {contain = true})
            end
            return Sagatro.storyline_check(self and self.saga_group or "alice_in_wonderland")
        end
        return true
    end,
    loc_vars = function(self, info_queue, card)
        if (G.STAGE == G.STAGES.RUN and not card.fake_card
        and (Sagatro.event_check("goodbye_frog") or not G.GAME.legacy_wonderland) and Sagatro.storyline_check(self.saga_group))
        or Sagatro.debug then
            if G.GAME.legacy_wonderland then
                info_queue[#info_queue+1] = {generate_ui = saga_tooltip, set = "Saga Tooltip", key = "cheshire_cat"}
            else
                info_queue[#info_queue+1] = {generate_ui = saga_tooltip, set = "Saga Tooltip", key = "cheshire_cat_new", specific_vars = {card.ability.immutable.progress_earnings, card.ability.immutable.progress, card.ability.immutable.progress_goal}}
            end
        end
        local ret = {vars = {SMODS.get_probability_vars(card, 1, card.ability.extra.odds*(Sagatro.event_check("goodbye_frog") and G.GAME.legacy_wonderland and 1 or G.GAME.alice_multiplier), "cheshire_cat")}}
        if card.area and (card.area == G.jokers or card.area == G.consumeables) then
            local left_joker = nil
            for i = 1, #G.jokers.cards do
                if G.jokers.cards[i] == card then
                    left_joker = G.jokers.cards[i-1]
                end
            end
            if not left_joker and #G.jokers.cards > 1 then
                for i = 1, #G.consumeables.cards do
                    if G.consumeables.cards[i] == card then
                        if G.consumeables.cards[i-1] then
                            if G.consumeables.cards[i-1].ability.set == "Joker" then
                                left_joker = G.consumeables.cards[i-1]
                            end
                        else
                            left_joker = G.jokers.cards[#G.jokers.cards]
                        end
                    end
                end
            end
            local left_compatible = left_joker and left_joker ~= card and left_joker.config.center.blueprint_compat
            ret.main_end = {
                {
                    n = G.UIT.C,
                    config = { align = "bm", minh = 0.4 },
                    nodes = {
                        {
                            n = G.UIT.C,
                            config = { ref_table = card, align = "m", colour = left_compatible and mix_colours(G.C.GREEN, G.C.JOKER_GREY, 0.8) or mix_colours(G.C.RED, G.C.JOKER_GREY, 0.8), r = 0.05, padding = 0.06 },
                            nodes = {
                                { n = G.UIT.T, config = { text = ' ' .. localize('k_' .. (left_compatible and 'compatible' or 'incompatible')) .. ' ', colour = G.C.UI.TEXT_LIGHT, scale = 0.32 * 0.8 } },
                            }
                        }
                    }
                }
            }
        end
        return ret
    end,
    set_badges = function(self, card, badges)
        badges[#badges+1] = create_badge(localize('ph_alice_in_wond'), G.C.SGT_SAGADITION, G.C.WHITE, 1 )
    end,
    joker_display_def = function(JokerDisplay)
        return {
            extra = {
                {
                    { text = "(" },
                    { ref_table = "card.joker_display_values", ref_value = "cat_odds" },
                    { text = ")" },
                }
            },
            extra_config = { colour = G.C.GREEN, scale = 0.3 },
            text = {
                { text = "(" },
                { ref_table = "card.joker_display_values", ref_value = "blueprint_compat", colour = G.C.RED },
                { text = ")" }
            },
            text_config = { colour = G.C.UI.TEXT_INACTIVE },
            calc_function = function(card)
                card.joker_display_values.cat_odds = localize { type = 'variable', key = "jdis_odds", vars = { SMODS.get_probability_vars(card, 1, card.ability.extra.odds*(Sagatro.event_check("goodbye_frog") and 1 or G.GAME.alice_multiplier), "cheshire_cat") } }
                local copied_joker, copied_debuff = JokerDisplay.calculate_blueprint_copy(card)
                card.joker_display_values.blueprint_compat = localize('k_incompatible')
                JokerDisplay.copy_display(card, copied_joker, copied_debuff)
                card.joker_display_values.copy = card.joker_display_values.copy or card
                if copied_joker and copied_joker ~= card.joker_display_values.copy then
                    if Sagatro.init_JDdebug then
                        print(card.joker_display_values.copy)
                        Sagatro.init_JDdebug = nil
                    end
                    card.children.joker_display:add_extra({
                        {
                            { text = "(" },
                            { ref_table = "card.joker_display_values", ref_value = "cat_odds" },
                            { text = ")" },
                        }
                    }, { colour = G.C.GREEN, scale = 0.3 })
                end
                card.joker_display_values.copy = copied_joker
            end,
            get_blueprint_joker = function(card)
                for i = 1, #G.jokers.cards do
                    if G.jokers.cards[i] == card then
                        return G.jokers.cards[i-1]
                    end
                end
                for i = 1, #G.consumeables.cards do
                if G.consumeables.cards[i] == card then
                    if G.consumeables.cards[i-1] then
                        if G.consumeables.cards[i-1].ability.set == "Joker" then
                            return G.consumeables.cards[i-1]
                        end
                    else
                        return G.jokers.cards[#G.jokers.cards]
                    end
                end
            end
                return nil
            end
        }
    end,
}

SMODS.Joker{ -- Duchess (17)
    key = "duchess",
    name = "Duchess",
    artist_credits = {"amy"},
    atlas = "alice_in_wonderland",
    saga_group = "alice_in_wonderland",
    pools = { [SAGA_GROUP_POOL.fsd] = true, [SAGA_GROUP_POOL.alice] = true, [SAGA_GROUP_POOL.gfrog] = true },
    pos = { x = 3, y = 2 },
    config = {immutable = {progress = 0, progress_goal = 2, progress_earnings = 6}, triggered = false, extra = {e_mult = 1.5, odds = 3, probability_list = {}}},
    attributes = {"emult", "face", "destroy_card", "chance"},
    rarity = "sgt_obscure",
    cost = 12,
    blueprint_compat = true,
    demicoloncompat = true,
    eternal_compat = true,
    perishable_compat = true,
    calculate = function(self, card, context)
        if context.before and not context.blueprint and not context.retrigger_joker and not context.forcetrigger then
            card.ability.extra.probability_list = {}
            for i = 1, #context.scoring_hand do
                if context.scoring_hand[i]:is_face() then
                    card.ability.extra.probability_list[#card.ability.extra.probability_list+1]
                    = SMODS.pseudorandom_probability(card, 'duchess_execute', 1, card.ability.extra.odds, "duchess")
                else
                    card.ability.extra.probability_list[#card.ability.extra.probability_list+1] = false
                end
            end
            for _, v in ipairs(card.ability.extra.probability_list) do
                if v then card.ability.triggered = true break end
            end
        end
        if context.destroy_card and context.cardarea == G.play and not context.blueprint and not context.retrigger_joker and not context.forcetrigger then
            for i = 1, #context.scoring_hand do
                if context.scoring_hand[i] == context.destroy_card and card.ability.extra.probability_list[i] then
                    if Sagatro.storyline_check(self and self.saga_group or "alice_in_wonderland") and not G.GAME.legacy_wonderland then
                        card.ability.immutable.progress = card.ability.immutable.progress + 1
                        if card.ability.immutable.progress >= card.ability.immutable.progress_goal then
                            card.ability.immutable.progress = card.ability.immutable.progress - card.ability.immutable.progress_goal
                            G.E_MANAGER:add_event(Event({func = function()
                                Sagatro.progress_chart(card.ability.immutable.progress_earnings)
                            return true end}))
                        end
                    end
                    return {
                        message = localize("k_die_ex"),
                        colour = G.C.RED,
                        remove = true,
                        no_retrigger = true
                    }
                end
            end
        end
        if (context.joker_main and card.ability.triggered) or context.forcetrigger then
            return {
                sgt_e_mult = card.ability.extra.e_mult*(not Sagatro.mod_compat.talisman and 1 or G.GAME.alice_multiplier),
            }
        end
        if context.after and not context.blueprint and not context.retrigger_joker and not context.forcetrigger then
            G.E_MANAGER:add_event(Event({func = function()
                card.ability.triggered = false
            return true end }))
        end
    end,
    in_pool = function(self, args)
        if G.GAME.story_mode then
            if G.GAME.legacy_wonderland then
                return Sagatro.event_check("goodbye_frog")
            end
            return Sagatro.storyline_check(self and self.saga_group or "alice_in_wonderland")
        end
        return true
    end,
    loc_vars = function(self, info_queue, card)
        if not card.fake_card then
            if (Sagatro.storyline_check(self and self.saga_group or "alice_in_wonderland") and not G.GAME.legacy_wonderland) or Sagatro.debug then
                info_queue[#info_queue+1] = {generate_ui = saga_tooltip, set = "Saga Tooltip", key = "duchess_new", specific_vars = {card.ability.immutable.progress_earnings, card.ability.immutable.progress, card.ability.immutable.progress_goal}}
            end
        end
        local n, d = SMODS.get_probability_vars(card, 1, card.ability.extra.odds, "duchess")
        local ret = {vars = {n, d, card.ability.extra.e_mult*(not Sagatro.mod_compat.talisman and 1 or G.GAME.alice_multiplier)}}
        if next(SMODS.find_card("j_sgt_alice")) then
            ret.main_end = {}
            if not Sagatro.mod_compat.talisman then
                localize{type = "other", key = "sgt_require_talisman_for_emult", nodes = ret.main_end, vars = {}}
            else
                localize{type = "other", key = "sgt_talisman_detected", nodes = ret.main_end, vars = {}}
            end
            ret.main_end = ret.main_end[1]
        end
        return ret
    end,
    set_badges = function(self, card, badges)
        badges[#badges+1] = create_badge(localize('ph_alice_in_wond'), G.C.SGT_SAGADITION, G.C.WHITE, 1 )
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
            calc_function = function(card)
                card.joker_display_values.odds = localize { type = 'variable', key = "jdis_odds", vars = { SMODS.get_probability_vars(card, 1, card.ability.extra.odds, "duchess") } }
                card.joker_display_values.e_mult = card.ability.triggered and card.ability.extra.e_mult*(not Sagatro.mod_compat.talisman and 1 or G.GAME.alice_multiplier) or 1
            end,
        }
    end,
}

SMODS.Joker{ -- The Baby (18)
    key = "the_baby",
    name = "The Baby",
    artist_credits = {"huycorn"},
    atlas = "alice_in_wonderland",
    saga_group = "alice_in_wonderland",
    pools = { [SAGA_GROUP_POOL.fsd] = true, [SAGA_GROUP_POOL.alice] = true, [SAGA_GROUP_POOL.gfrog] = true },
    pos = { x = 4, y = 2 },
    config = {immutable = {progress = 0, progress_goal = 1, progress_earnings = 16}, extra = 3},
    attributes = {"retrigger", "hands"},
    rarity = 2,
    cost = 7,
    blueprint_compat = true,
    demicoloncompat = false,
    eternal_compat = false,
    perishable_compat = true,
    calculate = function(self, card, context)
        if G.GAME.current_round.hands_left == 0 then
            if context.repetition and context.cardarea == G.play then
                return {
                    message = localize("k_again_ex"),
                    repetitions = card.ability.extra*G.GAME.alice_multiplier,
                    card = card,
                }
            end
            if context.after and not context.blueprint and not context.retrigger_joker then
                if not next(SMODS.find_card("j_sgt_duchess", true)) then
                    Sagatro.self_destruct(card, {sound = "sgt_run_away", pitch = 1, volume = 1})
                    return {
                        message = localize('k_yeet_ex'),
                        colour = G.C.FILTER,
                        no_retrigger = true
                    }
                end
            end
        end
        if Sagatro.storyline_check(self and self.saga_group or "alice_in_wonderland") and not G.GAME.legacy_wonderland
        and not G.GAME.one_time_progress.the_baby then
            if context.selling_card and not context.blueprint and not context.retrigger_joker and not context.forcetrigger then
                if context.card.config.center_key == "j_sgt_duchess" then
                    card.ability.immutable.progress = card.ability.immutable.progress + 1
                    if card.ability.immutable.progress >= card.ability.immutable.progress_goal then
                        card.ability.immutable.progress = card.ability.immutable.progress - card.ability.immutable.progress_goal
                        G.GAME.one_time_progress.the_baby = true
                        G.E_MANAGER:add_event(Event({func = function()
                            Sagatro.progress_chart(card.ability.immutable.progress_earnings)
                        return true end}))
                    end
                end
            end
        end
    end,
    in_pool = function(self, args)
        if G.GAME.story_mode then
            if G.GAME.legacy_wonderland then
                return Sagatro.event_check("goodbye_frog")
            end
            return Sagatro.storyline_check(self and self.saga_group or "alice_in_wonderland")
        end
        return true
    end,
    loc_vars = function(self, info_queue, card)
        info_queue[#info_queue+1] = G.P_CENTERS["j_sgt_duchess"]
        if not card.fake_card then
            if (Sagatro.storyline_check(self and self.saga_group or "alice_in_wonderland") and not G.GAME.legacy_wonderland and not G.GAME.one_time_progress.the_baby) or Sagatro.debug then
                info_queue[#info_queue+1] = {generate_ui = saga_tooltip, set = "Saga Tooltip", key = "the_baby_new", specific_vars = {card.ability.immutable.progress_earnings, card.ability.immutable.progress, card.ability.immutable.progress_goal}}
            end
        end
        return {vars = {card.ability.extra*G.GAME.alice_multiplier, localize{type = 'name_text', set = "Joker", key = "j_sgt_duchess", nodes = {}}}}
    end,
    set_badges = function(self, card, badges)
        badges[#badges+1] = create_badge(localize('ph_alice_in_wond'), G.C.SGT_SAGADITION, G.C.WHITE, 1 )
    end,
    joker_display_def = function(JokerDisplay)
        return {
            text = {
                { text = "(" },
                { ref_table = "card.joker_display_values", ref_value = "active" },
                { text = ")" },
            },
            text_config = { colour = G.C.UI.TEXT_INACTIVE },
            reminder_text = {
                { text = "(" },
                { ref_table = "card.joker_display_values", ref_value = "localized_text" },
                { text = ")" },
            },
            calc_function = function(card)
                card.joker_display_values.active = G.GAME and G.GAME.current_round.hands_left <= 1
                and localize("jdis_active") or localize("jdis_inactive")
                card.joker_display_values.localized_text = next(SMODS.find_card("j_sgt_duchess", true)) and localize("k_safe_ex") or localize("k_self_destruct_ex")
            end,
            style_function = function(card, text, reminder_text, extra)
                if reminder_text and reminder_text.children[2] then
                    reminder_text.children[2].config.colour = next(SMODS.find_card("j_sgt_duchess", true))
                    and G.C.GREEN or G.C.RED
                end
                return false
            end,
            retrigger_function = function(playing_card, scoring_hand, held_in_hand, joker_card)
                if not joker_card:can_calculate() then
                    return 0
                end
                if held_in_hand then return 0 end
                return G.GAME and G.GAME.current_round.hands_left <= 1
                and (joker_card.ability.extra*G.GAME.alice_multiplier)*JokerDisplay.calculate_joker_triggers(joker_card) or 0
            end,
        }
    end,
}

SMODS.Joker{ -- Mad Hatter (19)
    key = "mad_hatter",
    name = "Mad Hatter",
    artist_credits = {"huycorn"},
    atlas = "alice_in_wonderland",
    saga_group = "alice_in_wonderland",
    pools = { [SAGA_GROUP_POOL.fsd] = true, [SAGA_GROUP_POOL.alice] = true },
    pos = { x = 0, y = 3 },
    config = {immutable = {progress = 0, progress_goal = 1, progress_earnings = 6}, extra = {ante_loss = 1}, temp_table = {}},
    attributes = {"modify_ante", "modify_weight"},
    rarity = "sgt_obscure",
    cost = 16,
    blueprint_compat = false,
    demicoloncompat = false,
    eternal_compat = false,
    perishable_compat = true,
    update = function(self, card, dt)
        if G.STAGE == G.STAGES.RUN then
            if card.ability then
                if card.ability.inactive and not card.ability.extra.trivial_off then
                    card.ability.extra.trivial_off = true
                    Sagatro.update_blind_amounts()
                    for k, v in pairs(G.GAME) do
                        if string.len(k) > 4 and string.find(k, "_mod")
                        and type(v) == "number" and k ~= "sgt_trivial_mod" then
                            if (k ~= "uncommon_mod" or not G.GAME.story_mode)
                            and not table.contains(Sagatro.mad_hatter_whitelist, k)
                            then
                                G.GAME[k] = G.GAME[k]*1e18
                            end
                        end
                    end
                elseif not card.ability.inactive and card.ability.extra.trivial_off then
                    card.ability.extra.trivial_off = nil
                    Sagatro.update_blind_amounts()
                    for k, v in pairs(G.GAME) do
                        if string.len(k) > 4 and string.find(k, "_mod")
                        and type(v) == "number" and k ~= "sgt_trivial_mod" then
                            if (k ~= "uncommon_mod" or not G.GAME.story_mode)
                            and not table.contains(Sagatro.mad_hatter_whitelist, k)
                            then
                                G.GAME[k] = G.GAME[k]/1e18
                            end
                        end
                    end
                end
            end
        end
    end,
    calculate = function(self, card, context)
        if context.sgt_ante_interrupt and not context.blueprint and not context.retrigger_joker then
            if Sagatro.storyline_check(self and self.saga_group or "alice_in_wonderland") and not G.GAME.legacy_wonderland then
                card.ability.immutable.progress = card.ability.immutable.progress + 1
                if card.ability.immutable.progress >= card.ability.immutable.progress_goal then
                    card.ability.immutable.progress = card.ability.immutable.progress - card.ability.immutable.progress_goal
                    G.E_MANAGER:add_event(Event({func = function()
                        Sagatro.progress_chart(-card.ability.immutable.progress_earnings)
                    return true end}))
                end
            end
        end
    end,
    add_to_deck = function(self, card, from_debuff)
        if not from_debuff then
            Sagatro.progress_storyline("mad_hatter", "force_add", self.saga_group)
        end
        Sagatro.update_blind_amounts()
        for k, v in pairs(G.GAME) do
            if string.len(k) > 4 and string.find(k, "_mod")
            and type(v) == "number" and k ~= "sgt_trivial_mod" then
                if (k ~= "uncommon_mod" or not G.GAME.story_mode)
                and not table.contains(Sagatro.mad_hatter_whitelist, k)
                then
                    -- consider this infinitesimal, I can't find another way that wouldn't break with multiple Mad Hatters
                    G.GAME[k] = G.GAME[k]/1e18
                end
            end
        end
    end,
    remove_from_deck = function(self, card, from_debuff)
        if not from_debuff then
            Sagatro.progress_storyline("mad_hatter", G.GAME.legacy_storyline and "force_finish" or "remove", self.saga_group)
            if G.GAME.story_mode and not Sagatro.event_check("the_party", nil, {contain = true}) and G.GAME.legacy_wonderland then
                Sagatro.progress_storyline("game_over", "force_add", self.saga_group)
            end
        end
        Sagatro.update_blind_amounts()
        for k, v in pairs(G.GAME) do
            if string.len(k) > 4 and string.find(k, "_mod")
            and type(v) == "number" and k ~= "sgt_trivial_mod" then
                if (k ~= "uncommon_mod" or not G.GAME.story_mode)
                and not table.contains(Sagatro.mad_hatter_whitelist, k)
                then
                    G.GAME[k] = G.GAME[k]*1e18
                end
            end
        end
    end,
    in_pool = function(self, args)
        if G.GAME.story_mode then
            if G.GAME.legacy_wonderland then
                return Sagatro.event_check("the_party") and Sagatro.event_check("mad_hatter", false)
            end
            return Sagatro.storyline_check(self and self.saga_group or "alice_in_wonderland") and not G.GAME.won
        end
        return not G.GAME.won
    end,
    loc_vars = function(self, info_queue, card)
        if (G.STAGE == G.STAGES.RUN and not card.fake_card
        and (Sagatro.event_check("the_party", nil, true) or not G.GAME.legacy_wonderland) and Sagatro.storyline_check(self.saga_group))
        or Sagatro.debug then
            if G.GAME.legacy_wonderland then
                info_queue[#info_queue+1] = {generate_ui = saga_tooltip, set = "Saga Tooltip", key = "mad_hatter"}
            else
                info_queue[#info_queue+1] = {generate_ui = saga_tooltip, set = "Saga Tooltip", key = "mad_hatter_new", specific_vars = {card.ability.immutable.progress_earnings, card.ability.immutable.progress, card.ability.immutable.progress_goal}}
            end
        end
    end,
    set_badges = function(self, card, badges)
        badges[#badges+1] = create_badge(localize('ph_alice_in_wond'), G.C.SGT_SAGADITION, G.C.WHITE, 1 )
    end,
    joker_display_def = function(JokerDisplay)
        return {
            reminder_text = {
                { text = "(" },
                { ref_table = "card.joker_display_values", ref_value = "localized_text" },
                { text = ")" },
            },
            calc_function = function(card)
                card.joker_display_values.localized_text = localize('k_sgt_trivial')
            end,
        }
    end,
}

SMODS.Joker{ -- Tea (20)
    key = "tea",
    name = "Tea",
    artist_credits = {"huycorn"},
    atlas = "alice_in_wonderland",
    saga_group = "alice_in_wonderland",
    pools = { [SAGA_GROUP_POOL.fsd] = true, [SAGA_GROUP_POOL.alice] = true },
    pos = { x = 1, y = 3 },
    config = {extra = {chips = 10, uses = 1}, taken = false},
    attributes = {"food", "chips"},
    rarity = "sgt_trivial",
    cost = 1,
    blueprint_compat = true,
    demicoloncompat = true,
    eternal_compat = false,
    perishable_compat = true,
    calculate = function(self, card, context)
        if context.joker_main or context.forcetrigger then
            return {
                chip_mod = card.ability.extra.chips*G.GAME.alice_multiplier,
                message = localize {type = 'variable', key = 'a_chips', vars = {card.ability.extra.chips*G.GAME.alice_multiplier}}
            }
        end
        if (context.after and not context.blueprint and not context.retrigger_joker) or context.forcetrigger then
            if Sagatro.storyline_check("alice_in_wonderland") and not G.GAME.legacy_wonderland then
                for _, v in ipairs(Sagatro.find_active_card("j_sgt_march_hare")) do
                    v.ability.immutable.progress = v.ability.immutable.progress + 1
                    if v.ability.immutable.progress >= v.ability.immutable.progress_goal then
                        v.ability.immutable.progress = v.ability.immutable.progress - v.ability.immutable.progress_goal
                        G.E_MANAGER:add_event(Event({func = function()
                            Sagatro.progress_chart(v.ability.immutable.progress_earnings)
                        return true end}))
                        SMODS.calculate_effect({message = localize("k_progress_ex"), colour = G.C.SGT_SAGADITION}, v)
                    end
                end
            end
            if card.ability.extra.uses - 1 <= 0 then
                Sagatro.self_destruct(card)
                return {
                    message = localize('k_drank_ex'),
                    colour = G.C.FILTER,
                    no_retrigger = true
                }
            else
                card.ability.extra.uses = card.ability.extra.uses - 1
                return {
                    message = card.ability.extra.uses..'',
                    colour = G.C.FILTER,
                    no_retrigger = true
                }
            end
        end
    end,
    add_to_deck = function(self, card, from_debuff)
        if not from_debuff then
            card.ability.extra.uses = card.ability.extra.uses*G.GAME.alice_multiplier*(G.GAME.story_mode and 1 or 24)
        end
        card.ability.taken = true
    end,
    in_pool = function(self, args)
        return next(Sagatro.find_active_card("j_sgt_mad_hatter")) or not G.GAME.story_mode, {allow_duplicates = true}
    end,
    loc_vars = function(self, info_queue, card)
        return {vars = {card.ability.extra.chips*G.GAME.alice_multiplier, card.ability.taken and card.ability.extra.uses or card.ability.extra.uses*G.GAME.alice_multiplier*(G.GAME.story_mode and 1 or 24)}}
    end,
    set_badges = function(self, card, badges)
        badges[#badges+1] = create_badge(localize('ph_alice_in_wond'), G.C.SGT_SAGADITION, G.C.WHITE, 1 )
    end,
    joker_display_def = function(JokerDisplay)
        return {
            text = {
                { text = "+" },
                { ref_table = "card.joker_display_values", ref_value = "chips", retrigger_type = "mult" }
            },
            text_config = { colour = G.C.CHIPS },
            reminder_text = {
                { text = "(" },
                { ref_table = "card.ability.extra", ref_value = "uses" },
                { text = "/" },
                { ref_table = "card.joker_display_values", ref_value = "start_count" },
                { text = ")" },
            },
            calc_function = function(card)
                card.joker_display_values.start_count = card.joker_display_values.start_count or card.ability.extra.uses
                card.joker_display_values.chips = card.ability.extra.chips*G.GAME.alice_multiplier
            end,
        }
    end,
}

SMODS.Joker{ -- Teapot (21)
    key = "bread",
    name = "Teapot",
    artist_credits = {"huycorn"},
    atlas = "alice_in_wonderland",
    saga_group = "alice_in_wonderland",
    pools = { [SAGA_GROUP_POOL.fsd] = true, [SAGA_GROUP_POOL.alice] = true },
    pos = { x = 2, y = 3 },
    config = {extra = {chips = 20, uses = 1}, taken = false},
    attributes = {"food", "chips"},
    rarity = "sgt_trivial",
    cost = 1,
    blueprint_compat = true,
    demicoloncompat = true,
    eternal_compat = false,
    perishable_compat = true,
    calculate = function(self, card, context)
        if context.joker_main or context.forcetrigger then
            return {
                chip_mod = card.ability.extra.chips*G.GAME.alice_multiplier,
                message = localize {type = 'variable', key = 'a_chips', vars = {card.ability.extra.chips*G.GAME.alice_multiplier}}
            }
        end
        if (context.after and not context.blueprint and not context.retrigger_joker) or context.forcetrigger then
            if Sagatro.storyline_check("alice_in_wonderland") and not G.GAME.legacy_wonderland then
                for _, v in ipairs(Sagatro.find_active_card("j_sgt_march_hare")) do
                    v.ability.immutable.progress = v.ability.immutable.progress + 1
                    if v.ability.immutable.progress >= v.ability.immutable.progress_goal then
                        v.ability.immutable.progress = v.ability.immutable.progress - v.ability.immutable.progress_goal
                        G.E_MANAGER:add_event(Event({func = function()
                            Sagatro.progress_chart(v.ability.immutable.progress_earnings)
                        return true end}))
                        SMODS.calculate_effect({message = localize("k_progress_ex"), colour = G.C.SGT_SAGADITION}, v)
                    end
                end
            end
            if card.ability.extra.uses - 1 <= 0 then
                Sagatro.self_destruct(card)
                return {
                    message = localize('k_eaten_ex'),
                    colour = G.C.FILTER,
                    no_retrigger = true
                }
            else
                card.ability.extra.uses = card.ability.extra.uses - 1
                return {
                    message = card.ability.extra.uses..'',
                    colour = G.C.FILTER,
                    no_retrigger = true
                }
            end
        end
    end,
    add_to_deck = function(self, card, from_debuff)
        if not from_debuff then
            card.ability.extra.uses = card.ability.extra.uses*G.GAME.alice_multiplier*(G.GAME.story_mode and 1 or 24)
        end
        card.ability.taken = true
    end,
    in_pool = function(self, args)
        return next(Sagatro.find_active_card("j_sgt_mad_hatter")) or not G.GAME.story_mode, {allow_duplicates = true}
    end,
    loc_vars = function(self, info_queue, card)
        return {vars = {card.ability.extra.chips*G.GAME.alice_multiplier, card.ability.taken and card.ability.extra.uses or card.ability.extra.uses*G.GAME.alice_multiplier*(G.GAME.story_mode and 1 or 24)}}
    end,
    set_badges = function(self, card, badges)
        badges[#badges+1] = create_badge(localize('ph_alice_in_wond'), G.C.SGT_SAGADITION, G.C.WHITE, 1 )
    end,
    joker_display_def = function(JokerDisplay)
        return {
            text = {
                { text = "+" },
                { ref_table = "card.joker_display_values", ref_value = "chips", retrigger_type = "mult" }
            },
            text_config = { colour = G.C.CHIPS },
            reminder_text = {
                { text = "(" },
                { ref_table = "card.ability.extra", ref_value = "uses" },
                { text = "/" },
                { ref_table = "card.joker_display_values", ref_value = "start_count" },
                { text = ")" },
            },
            calc_function = function(card)
                card.joker_display_values.start_count = card.joker_display_values.start_count or card.ability.extra.uses
                card.joker_display_values.chips = card.ability.extra.chips*G.GAME.alice_multiplier
            end,
        }
    end,
}

SMODS.Joker{ -- Sugarcube (22)
    key = "butter",
    name = "Sugarcube",
    artist_credits = {"huycorn"},
    atlas = "alice_in_wonderland",
    saga_group = "alice_in_wonderland",
    pools = { [SAGA_GROUP_POOL.fsd] = true, [SAGA_GROUP_POOL.alice] = true },
    pos = { x = 3, y = 3 },
    config = {extra = {mult = 2, uses = 1}, taken = false},
    attributes = {"food", "mult"},
    rarity = "sgt_trivial",
    cost = 1,
    blueprint_compat = true,
    demicoloncompat = true,
    eternal_compat = false,
    perishable_compat = true,
    calculate = function(self, card, context)
        if context.joker_main or context.forcetrigger then
            return {
                mult_mod = card.ability.extra.mult*G.GAME.alice_multiplier,
                message = localize{type = 'variable', key = 'a_mult', vars = {card.ability.extra.mult*G.GAME.alice_multiplier}}
            }
        end
        if (context.after and not context.blueprint and not context.retrigger_joker) or context.forcetrigger then
            if Sagatro.storyline_check("alice_in_wonderland") and not G.GAME.legacy_wonderland then
                for _, v in ipairs(Sagatro.find_active_card("j_sgt_march_dormouse")) do
                    v.ability.immutable.progress = v.ability.immutable.progress + 1
                    if v.ability.immutable.progress >= v.ability.immutable.progress_goal then
                        v.ability.immutable.progress = v.ability.immutable.progress - v.ability.immutable.progress_goal
                        G.E_MANAGER:add_event(Event({func = function()
                            Sagatro.progress_chart(v.ability.immutable.progress_earnings)
                        return true end}))
                        SMODS.calculate_effect({message = localize("k_progress_ex"), colour = G.C.SGT_SAGADITION}, v)
                    end
                end
            end
            if card.ability.extra.uses - 1 <= 0 then
                Sagatro.self_destruct(card)
                return {
                    message = localize('k_eaten_ex'),
                    colour = G.C.FILTER,
                    no_retrigger = true
                }
            else
                card.ability.extra.uses = card.ability.extra.uses - 1
                return {
                    message = card.ability.extra.uses..'',
                    colour = G.C.FILTER,
                    no_retrigger = true
                }
            end
        end
    end,
    add_to_deck = function(self, card, from_debuff)
        if not from_debuff then
            card.ability.extra.uses = card.ability.extra.uses*G.GAME.alice_multiplier*(G.GAME.story_mode and 1 or 24)
        end
        card.ability.taken = true
    end,
    in_pool = function(self, args)
        return next(Sagatro.find_active_card("j_sgt_mad_hatter")) or not G.GAME.story_mode, {allow_duplicates = true}
    end,
    loc_vars = function(self, info_queue, card)
        return {vars = {card.ability.extra.mult*G.GAME.alice_multiplier, card.ability.taken and card.ability.extra.uses or card.ability.extra.uses*G.GAME.alice_multiplier*(G.GAME.story_mode and 1 or 24)}}
    end,
    set_badges = function(self, card, badges)
        badges[#badges+1] = create_badge(localize('ph_alice_in_wond'), G.C.SGT_SAGADITION, G.C.WHITE, 1 )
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
                { ref_table = "card.ability.extra", ref_value = "uses" },
                { text = "/" },
                { ref_table = "card.joker_display_values", ref_value = "start_count" },
                { text = ")" },
            },
            calc_function = function(card)
                card.joker_display_values.start_count = card.joker_display_values.start_count or card.ability.extra.uses
                card.joker_display_values.mult = card.ability.extra.mult*G.GAME.alice_multiplier
            end,
        }
    end,
}

SMODS.Joker{ -- March Hare (23)
    key = "march_hare",
    name = "March Hare",
    artist_credits = {"amy"},
    atlas = "alice_in_wonderland",
    saga_group = "alice_in_wonderland",
    pools = { [SAGA_GROUP_POOL.fsd] = true, [SAGA_GROUP_POOL.alice] = true },
    pos = { x = 4, y = 3 },
    config = {immutable = {progress = 0, progress_goal = 1, progress_earnings = 3}, extra = {mult = 0, mult_mod = 3}},
    attributes = {"mult", "scaling", "discard"},
    rarity = 2,
    cost = 7,
    blueprint_compat = true,
    demicoloncompat = true,
    eternal_compat = true,
    perishable_compat = false,
    calculate = function(self, card, context)
        if context.joker_main and to_big(card.ability.extra.mult) > to_big(0) then
            return {
                mult_mod = card.ability.extra.mult*G.GAME.alice_multiplier,
                message = localize{type = 'variable', key = 'a_mult', vars = {card.ability.extra.mult*G.GAME.alice_multiplier}}
            }
        end
        if context.before and G.GAME.current_round.discards_used <= 0 and not context.blueprint then
            SMODS.scale_card(card, {
                ref_table = card.ability.extra,
                ref_value = "mult",
                scalar_value = "mult_mod",
                scaling_message = {
                    message = localize("k_shared_ex"),
                    colour = G.C.FILTER,
                    card = card
                }
            })
            return nil, true
        end
        if context.pre_discard and not context.blueprint and not context.retrigger_joker and not context.forcetrigger and not context.hook then
            if G.GAME.current_round.discards_used <= 0 then
                return {
                    message = localize("k_avoided_ex"),
                    colour = G.C.RED,
                    card = card,
                    no_retrigger = true
                }
            end
        end
        if context.forcetrigger then
            SMODS.scale_card(card, {
                ref_table = card.ability.extra,
                ref_value = "mult",
                scalar_value = "mult_mod",
                no_message = true
            })
            return {
                mult_mod = card.ability.extra.mult*G.GAME.alice_multiplier,
                message = localize{type = 'variable', key = 'a_mult', vars = {card.ability.extra.mult*G.GAME.alice_multiplier}}
            }
        end
    end,
    in_pool = function(self, args)
        if G.GAME.story_mode then
            if G.GAME.legacy_wonderland then
                return Sagatro.event_check("mad_hatter")
            end
            return Sagatro.storyline_check(self and self.saga_group or "alice_in_wonderland")
        end
        return true
    end,
    loc_vars = function(self, info_queue, card)
        if not card.fake_card then
            if (Sagatro.storyline_check(self and self.saga_group or "alice_in_wonderland") and not G.GAME.legacy_wonderland) or Sagatro.debug then
                info_queue[#info_queue+1] = {generate_ui = saga_tooltip, set = "Saga Tooltip", key = "march_hare_new", specific_vars = {card.ability.immutable.progress_earnings, card.ability.immutable.progress, card.ability.immutable.progress_goal}}
            end
        end
        return {vars = {card.ability.extra.mult*G.GAME.alice_multiplier, card.ability.extra.mult_mod*G.GAME.alice_multiplier}}
    end,
    set_badges = function(self, card, badges)
        badges[#badges+1] = create_badge(localize('ph_alice_in_wond'), G.C.SGT_SAGADITION, G.C.WHITE, 1 )
    end,
    joker_display_def = function(JokerDisplay)
        return {
            text = {
                { text = "+" },
                { ref_table = "card.joker_display_values", ref_value = "mult", retrigger_type = "mult" }
            },
            text_config = { colour = G.C.MULT },
            calc_function = function(card)
                card.joker_display_values.mult = card.ability.extra.mult*G.GAME.alice_multiplier
            end
        }
    end,
}

SMODS.Joker{ -- Dormouse (24)
    key = "dormouse",
    name = "Dormouse",
    artist_credits = {"amy"},
    atlas = "alice_in_wonderland",
    saga_group = "alice_in_wonderland",
    pools = { [SAGA_GROUP_POOL.fsd] = true, [SAGA_GROUP_POOL.alice] = true },
    pos = { x = 5, y = 3 },
    config = {immutable = {progress = 0, progress_goal = 1, progress_earnings = 6}, extra = {mult = 80, odds = 4}},
    attributes = {"mult", "chance"},
    rarity = 2,
    cost = 8,
    blueprint_compat = true,
    demicoloncompat = true,
    eternal_compat = true,
    perishable_compat = true,
    calculate = function(self, card, context)
        if (context.joker_main and SMODS.pseudorandom_probability(card, "dormouse", 1, card.ability.extra.odds, "dormouse")) or context.forcetrigger then
            return {
                mult_mod = card.ability.extra.mult*G.GAME.alice_multiplier,
                message = localize{type = 'variable', key = 'a_mult', vars = {card.ability.extra.mult*G.GAME.alice_multiplier}}
            }
        end
    end,
    in_pool = function(self, args)
        if G.GAME.story_mode then
            if G.GAME.legacy_wonderland then
                return Sagatro.event_check("mad_hatter")
            end
            return Sagatro.storyline_check(self and self.saga_group or "alice_in_wonderland")
        end
        return true
    end,
    loc_vars = function(self, info_queue, card)
        if not card.fake_card then
            if (Sagatro.storyline_check(self and self.saga_group or "alice_in_wonderland") and not G.GAME.legacy_wonderland) or Sagatro.debug then
                info_queue[#info_queue+1] = {generate_ui = saga_tooltip, set = "Saga Tooltip", key = "dormouse_new", specific_vars = {card.ability.immutable.progress_earnings, card.ability.immutable.progress, card.ability.immutable.progress_goal}}
            end
        end
        local n, d = SMODS.get_probability_vars(card, 1, card.ability.extra.odds, "dormouse")
        return {vars = {n, d, card.ability.extra.mult*G.GAME.alice_multiplier}}
    end,
    set_badges = function(self, card, badges)
        badges[#badges+1] = create_badge(localize('ph_alice_in_wond'), G.C.SGT_SAGADITION, G.C.WHITE, 1 )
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
                card.joker_display_values.odds = localize { type = 'variable', key = "jdis_odds", vars = { SMODS.get_probability_vars(card, 1, card.ability.extra.odds, "dormouse") } }
                card.joker_display_values.mult = card.ability.extra.mult*G.GAME.alice_multiplier
            end
        }
    end,
}

SMODS.Joker{ -- Queen of Hearts (25)
    key = "red_queen",
    name = "Queen Of Hearts",
    artist_credits = {"huycorn"},
    atlas = "alice_in_wonderland",
    saga_group = "alice_in_wonderland",
    pools = { [SAGA_GROUP_POOL.alice] = true },
    pos = { x = 0, y = 4 },
    config = {immutable = {progress = 0, progress_goal = 1, progress_earnings = 6}, extra = {e_mult = 1.1, odds = 1}},
    attributes = {"emult", "destroy_card", "chance"},
    rarity = "sgt_obscure",
    cost = 16,
    blueprint_compat = true,
    demicoloncompat = true,
    eternal_compat = true,
    perishable_compat = true,
    calculate = function(self, card, context)
        if context.setting_blind and G.GAME.story_mode and next(SMODS.find_card("j_sgt_cheshire_cat", true))
        and not context.blueprint and not card.getting_sliced and not context.retrigger_joker and not context.forcetrigger then
            if G.GAME.legacy_wonderland then
                for _, v in ipairs(G.jokers.cards) do
                    if v ~= card and not SMODS.is_eternal(v, card) then
                        v.getting_sliced = true
                        G.GAME.joker_buffer = G.GAME.joker_buffer - 1
                    end
                end
                G.E_MANAGER:add_event(Event({func = function()
                    G.GAME.joker_buffer = 0
                    card:juice_up(0.8, 0.8)
                    for _, v in ipairs(G.jokers.cards) do
                        if v ~= card and v.getting_sliced then
                            v:start_dissolve({G.C.RED}, nil, 1.6)
                        end
                    end
                return true end }))
            else
                G.E_MANAGER:add_event(Event({func = function()
                    Sagatro.progress_chart(-100)
                return true end}))
            end
            card_eval_status_text(card, 'extra', nil, nil, nil, {message = localize('k_enraged_ex'), colour = G.C.RED})
        end
        if context.first_hand_drawn and not context.blueprint and not context.retrigger_joker
        and #G.jokers.cards == 1 and G.GAME.legacy_wonderland then
            Sagatro.progress_storyline("game_over", "force_add", self.saga_group)
        end
        if context.individual and context.cardarea == G.play and not context.forcetrigger then
            if not context.other_card.debuff then
                return {
                    sgt_e_mult = card.ability.extra.e_mult*(not Sagatro.mod_compat.talisman and 1 or G.GAME.alice_multiplier),
                }
            end
        end
        if context.forcetrigger then
            return {
                sgt_e_mult = card.ability.extra.e_mult*(not Sagatro.mod_compat.talisman and 1 or G.GAME.alice_multiplier),
                card = card,
            }
        end
        if context.destroy_card and context.cardarea == G.play and not context.blueprint and not context.retrigger_joker and not context.forcetrigger then
            if not context.destroy_card.debuff and SMODS.pseudorandom_probability(card, "red_queen_decapitate", 1, card.ability.extra.odds*G.GAME.alice_multiplier*G.GAME.relief_factor, "red_queen") then
                if Sagatro.storyline_check(self and self.saga_group or "alice_in_wonderland") and not G.GAME.legacy_wonderland then
                    card.ability.immutable.progress_failed = true
                end
                return {
                    message = localize("k_die_ex"),
                    colour = G.C.RED,
                    remove = true,
                    no_retrigger = true
                }
            end
        end
        if context.end_of_round and not context.game_over and context.main_eval
        and not context.blueprint and not context.retrigger_joker then
            if Sagatro.storyline_check(self and self.saga_group or "alice_in_wonderland") and not G.GAME.legacy_wonderland then
                if not card.ability.immutable.progress_failed then
                    card.ability.immutable.progress = card.ability.immutable.progress + 1
                    if card.ability.immutable.progress >= card.ability.immutable.progress_goal then
                        card.ability.immutable.progress = card.ability.immutable.progress - card.ability.immutable.progress_goal
                        G.E_MANAGER:add_event(Event({func = function()
                            Sagatro.progress_chart(card.ability.immutable.progress_earnings)
                        return true end}))
                        SMODS.calculate_effect({message = localize("k_progress_ex"), colour = G.C.SGT_SAGADITION}, card)
                    end
                end
                card.ability.immutable.progress_failed = nil
            end
        end
    end,
    add_to_deck = function(self, card, from_debuff)
        if not from_debuff and G.GAME.story_mode and G.GAME.legacy_wonderland then
            if not card.ability.perishable or G.GAME.modifiers.cry_eternal_perishable_compat then
                card:set_eternal(true)
            end
        end
    end,
    in_pool = function(self, args)
        if G.GAME.story_mode then
            if G.GAME.legacy_wonderland then
                return Sagatro.event_check("red_queen")
            end
            return Sagatro.storyline_check(self and self.saga_group or "alice_in_wonderland")
        end
        return not G.GAME.red_queen_blind
    end,
    loc_vars = function(self, info_queue, card)
        if (G.STAGE == G.STAGES.RUN and not card.fake_card
        and (Sagatro.event_check("red_queen") or not G.GAME.legacy_wonderland) and Sagatro.storyline_check(self.saga_group))
        or Sagatro.debug then
            if G.GAME.legacy_wonderland then
                info_queue[#info_queue+1] = {generate_ui = saga_tooltip, set = "Saga Tooltip", key = "red_queen"}
            else
                info_queue[#info_queue+1] = {generate_ui = saga_tooltip, set = "Saga Tooltip", key = "red_queen_new", specific_vars = {card.ability.immutable.progress_earnings, card.ability.immutable.progress, card.ability.immutable.progress_goal}}
            end
        end
        local n, d = SMODS.get_probability_vars(card, 1, card.ability.extra.odds*G.GAME.alice_multiplier*G.GAME.relief_factor, "red_queen")
        local ret = {vars = {n, d, card.ability.extra.e_mult*(not Sagatro.mod_compat.talisman and 1 or G.GAME.alice_multiplier)}}
        if next(SMODS.find_card("j_sgt_alice")) then
            ret.main_end = {}
            if not Sagatro.mod_compat.talisman then
                localize{type = "other", key = "sgt_require_talisman_for_emult", nodes = ret.main_end, vars = {}}
            else
                localize{type = "other", key = "sgt_talisman_detected", nodes = ret.main_end, vars = {}}
            end
            ret.main_end = ret.main_end[1]
        end
        return ret
    end,
    set_badges = function(self, card, badges)
        badges[#badges+1] = create_badge(localize('ph_alice_in_wond'), G.C.SGT_SAGADITION, G.C.WHITE, 1 )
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
            calc_function = function(card)
                local count = 0
                local emult = card.ability.extra.e_mult*(not Sagatro.mod_compat.talisman and 1 or G.GAME.alice_multiplier)
                local text, _, scoring_hand = JokerDisplay.evaluate_hand()
                if text ~= 'Unknown' then
                    for _, scoring_card in pairs(scoring_hand) do
                        count = count + JokerDisplay.calculate_card_triggers(scoring_card, scoring_hand)
                    end
                end
                card.joker_display_values.odds = localize { type = 'variable', key = "jdis_odds", vars = { SMODS.get_probability_vars(card, 1, card.ability.extra.odds*G.GAME.alice_multiplier*G.GAME.relief_factor, "red_queen") } }
                card.joker_display_values.e_mult = emult^count
            end,
        }
    end,
}

SMODS.Joker{ -- The King (26)
    key = "king",
    name = "The King",
    artist_credits = {"huycorn"},
    atlas = "alice_in_wonderland",
    saga_group = "alice_in_wonderland",
    pools = { [SAGA_GROUP_POOL.alice] = true },
    pos = { x = 1, y = 4 },
    config = {extra = {mult = 10, relief = 5}},
    attributes = {"mult"},
    rarity = 2,
    cost = 5,
    blueprint_compat = true,
    demicoloncompat = true,
    eternal_compat = true,
    perishable_compat = true,
    calculate = function(self, card, context)
        if context.joker_main or context.forcetrigger then
            return {
                mult_mod = card.ability.extra.mult*G.GAME.alice_multiplier,
                message = localize{type = 'variable', key = 'a_mult', vars = {card.ability.extra.mult*G.GAME.alice_multiplier}}
            }
        end
    end,
    add_to_deck = function(self, card, from_debuff)
        G.GAME.relief_factor = G.GAME.relief_factor*card.ability.extra.relief
        if G.GAME.relief_factor >= 25 and Sagatro.event_check("red_queen") then
            if next(SMODS.find_card("j_sgt_flamingo", true)) then
                for _, v in ipairs(G.jokers.cards) do
                    if v.config.center_key == "j_sgt_red_queen" then
                        v:set_eternal(nil)
                        card_eval_status_text(v, 'extra', nil, nil, nil, {message = localize('k_amnestied_ex'), colour = Sagatro.badge_colour, instant = true})
                    end
                end
            end
            if G.GAME.legacy_wonderland then
                Sagatro.progress_storyline("red_queen", "finish", self.saga_group)
                Sagatro.progress_storyline("gryphon", "add", self.saga_group)
            end
        end
    end,
    remove_from_deck = function(self, card, from_debuff)
        G.GAME.relief_factor = G.GAME.relief_factor/card.ability.extra.relief
    end,
    in_pool = function(self, args)
        if G.GAME.story_mode then
            if G.GAME.legacy_wonderland then
                return not not next(SMODS.find_card("j_sgt_red_queen", true))
            end
            return Sagatro.storyline_check(self and self.saga_group or "alice_in_wonderland")
        end
        return true
    end,
    loc_vars = function(self, info_queue, card)
        info_queue[#info_queue+1] = G.P_CENTERS["j_sgt_red_queen"]
        return {vars = {card.ability.extra.mult*G.GAME.alice_multiplier, localize{type = 'name_text', set = "Joker", key = "j_sgt_red_queen", nodes = {}}, card.ability.extra.relief}}
    end,
    set_badges = function(self, card, badges)
        badges[#badges+1] = create_badge(localize('ph_alice_in_wond'), G.C.SGT_SAGADITION, G.C.WHITE, 1 )
    end,
    joker_display_def = function(JokerDisplay)
        return {
            text = {
                { text = "+" },
                { ref_table = "card.joker_display_values", ref_value = "mult", retrigger_type = "mult" }
            },
            text_config = { colour = G.C.MULT },
            calc_function = function(card)
                card.joker_display_values.mult = card.ability.extra.mult*G.GAME.alice_multiplier
            end,
        }
    end,
}

SMODS.Joker{ -- The Flamingo (27)
    key = "flamingo",
    name = "The Flamingo",
    artist_credits = {"amy"},
    atlas = "alice_in_wonderland",
    saga_group = "alice_in_wonderland",
    pools = { [SAGA_GROUP_POOL.fsd] = true, [SAGA_GROUP_POOL.alice] = true },
    pos = { x = 2, y = 4 },
    config = {extra = {chips = 50, relief = 5}},
    attributes = {"chips"},
    rarity = 2,
    cost = 5,
    blueprint_compat = true,
    demicoloncompat = true,
    eternal_compat = true,
    perishable_compat = true,
    calculate = function(self, card, context)
        if context.joker_main or context.forcetrigger then
            return {
                chip_mod = card.ability.extra.chips*G.GAME.alice_multiplier,
                message = localize{type = 'variable', key = 'a_chips', vars = {card.ability.extra.chips*G.GAME.alice_multiplier}}
            }
        end
    end,
    add_to_deck = function(self, card, from_debuff)
        G.GAME.relief_factor = G.GAME.relief_factor*card.ability.extra.relief
        if G.GAME.relief_factor >= 25 and Sagatro.event_check("red_queen") then
            if next(SMODS.find_card("j_sgt_king", true)) then
                for _, v in ipairs(G.jokers.cards) do
                    if v.config.center_key == "j_sgt_red_queen" then
                        v:set_eternal(nil)
                        card_eval_status_text(v, 'extra', nil, nil, nil, {message = localize('k_amnestied_ex'), colour = Sagatro.badge_colour, instant = true})
                    end
                end
            end
            if G.GAME.legacy_wonderland then
                Sagatro.progress_storyline("red_queen", "finish", self.saga_group)
                Sagatro.progress_storyline("gryphon", "add", self.saga_group)
            end
        end
    end,
    remove_from_deck = function(self, card, from_debuff)
        G.GAME.relief_factor = G.GAME.relief_factor/card.ability.extra.relief
    end,
    in_pool = function(self, args)
        if G.GAME.story_mode then
            if G.GAME.legacy_wonderland then
                return not not next(SMODS.find_card("j_sgt_red_queen", true))
            end
            return Sagatro.storyline_check(self and self.saga_group or "alice_in_wonderland")
        end
        return true
    end,
    loc_vars = function(self, info_queue, card)
        info_queue[#info_queue+1] = G.P_CENTERS["j_sgt_red_queen"]
        return {vars = {card.ability.extra.chips*G.GAME.alice_multiplier, localize{type = 'name_text', set = "Joker", key = "j_sgt_red_queen", nodes = {}}, card.ability.extra.relief}}
    end,
    set_badges = function(self, card, badges)
        badges[#badges+1] = create_badge(localize('ph_alice_in_wond'), G.C.SGT_SAGADITION, G.C.WHITE, 1 )
    end,
    joker_display_def = function(JokerDisplay)
        return {
            text = {
                { text = "+" },
                { ref_table = "card.joker_display_values", ref_value = "chips", retrigger_type = "mult" }
            },
            text_config = { colour = G.C.CHIPS },
            calc_function = function(card)
                card.joker_display_values.chips = card.ability.extra.chips*G.GAME.alice_multiplier
            end,
        }
    end,
}

SMODS.Joker{ -- Gryphon (28)
    key = "gryphon",
    name = "Gryphon",
    artist_credits = {"amy"},
    atlas = "alice_in_wonderland",
    saga_group = "alice_in_wonderland",
    pools = { [SAGA_GROUP_POOL.fsd] = true, [SAGA_GROUP_POOL.alice] = true },
    pos = { x = 3, y = 4 },
    config = {immutable = {progress = 0, progress_goal = 1, progress_earnings = 4}, extra = {e_mult = 1.1}},
    attributes = {"emult", "rank", "queen"},
    rarity = "sgt_obscure",
    cost = 14,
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
                        card = card,
                    }
                else
                    return {
                        sgt_e_mult = card.ability.extra.e_mult*(not Sagatro.mod_compat.talisman and 1 or G.GAME.alice_multiplier),
                        card = card,
                    }
                end
            end
        end
        if context.forcetrigger then
            return {
                sgt_e_mult = card.ability.extra.e_mult*(not Sagatro.mod_compat.talisman and 1 or G.GAME.alice_multiplier),
                card = card,
            }
        end
        if context.end_of_round and not context.game_over and context.main_eval
        and not context.blueprint and not context.retrigger_joker then
            if Sagatro.storyline_check(self and self.saga_group or "alice_in_wonderland") and not G.GAME.legacy_wonderland then
                local queens = 0
                for _, v in ipairs(G.playing_cards or {}) do
                    if v:get_id() == 12 then
                        queens = queens + 1
                    end
                end
                if queens >= 4 then
                    G.E_MANAGER:add_event(Event({func = function()
                        Sagatro.progress_chart(card.ability.immutable.progress_earnings*math.floor(queens/4))
                    return true end}))
                    SMODS.calculate_effect({message = localize("k_progress_ex"), colour = G.C.SGT_SAGADITION}, card)
                end
            end
        end
    end,
    in_pool = function(self, args)
        if G.GAME.story_mode then
            if G.GAME.legacy_wonderland then
                return Sagatro.event_check("gryphon")
            end
            return Sagatro.storyline_check(self and self.saga_group or "alice_in_wonderland")
        end
        return true
    end,
    loc_vars = function(self, info_queue, card)
        if (G.STAGE == G.STAGES.RUN and not card.fake_card
        and (Sagatro.event_check("gryphon") or not G.GAME.legacy_wonderland) and Sagatro.storyline_check(self.saga_group))
        or Sagatro.debug then
            if G.GAME.legacy_wonderland then
                info_queue[#info_queue+1] = {generate_ui = saga_tooltip, set = "Saga Tooltip", key = "gryphon"}
            else
                info_queue[#info_queue+1] = {generate_ui = saga_tooltip, set = "Saga Tooltip", key = "gryphon_new", specific_vars = {card.ability.immutable.progress_earnings, card.ability.immutable.progress, card.ability.immutable.progress_goal}}
            end
        end
        local ret = {vars = {card.ability.extra.e_mult*(not Sagatro.mod_compat.talisman and 1 or G.GAME.alice_multiplier)}}
        if next(SMODS.find_card("j_sgt_alice")) then
            ret.main_end = {}
            if not Sagatro.mod_compat.talisman then
                localize{type = "other", key = "sgt_require_talisman_for_emult", nodes = ret.main_end, vars = {}}
            else
                localize{type = "other", key = "sgt_talisman_detected", nodes = ret.main_end, vars = {}}
            end
            ret.main_end = ret.main_end[1]
        end
        return ret
    end,
    set_badges = function(self, card, badges)
        badges[#badges+1] = create_badge(localize('ph_alice_in_wond'), G.C.SGT_SAGADITION, G.C.WHITE, 1 )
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
                local emult = card.ability.extra.e_mult*(not Sagatro.mod_compat.talisman and 1 or G.GAME.alice_multiplier)
                local playing_hand = next(G.play.cards)
                for _, playing_card in ipairs(G.hand.cards) do
                    if playing_hand or not playing_card.highlighted then
                        if playing_card.facing and not (playing_card.facing == 'back') and not playing_card.debuff and playing_card:get_id() == 12 then
                            count = count + JokerDisplay.calculate_card_triggers(playing_card, nil, true)
                        end
                    end
                end
                card.joker_display_values.e_mult = emult^count
            end,
        }
    end,
}

SMODS.Joker{ -- Mock Turtle (29)
    key = "mock_turtle",
    name = "Mock Turtle",
    artist_credits = {"huycorn"},
    atlas = "alice_in_wonderland",
    saga_group = "alice_in_wonderland",
    pools = { [SAGA_GROUP_POOL.fsd] = true, [SAGA_GROUP_POOL.alice] = true },
    pos = { x = 4, y = 4 },
    config = {immutable = {progress = 0, progress_goal = 1, progress_earnings = 4}, extra = {e_mult = 2, e_mult_odds = 6, self_destruct_odds = 18, probability_list = {e_mult = false, self_destruct = false}}},
    attributes = {"emult", "chance"},
    rarity = 3,
    cost = 10,
    blueprint_compat = true,
    demicoloncompat = true,
    eternal_compat = false,
    perishable_compat = true,
    set_ability = function(self, card, initial, delay_sprites)
        card.ability.extra.self_destruct_odds = G.GAME.story_mode and G.GAME.legacy_wonderland and 100 or 18
    end,
    calculate = function(self, card, context)
        if context.before and not context.blueprint and not context.retrigger_joker and not context.forcetrigger then
            card.ability.extra.probability_list.e_mult
            = SMODS.pseudorandom_probability(card, "mock_turtle_critical", 1, card.ability.extra.e_mult_odds)
            card.ability.extra.probability_list.self_destruct
            = SMODS.pseudorandom_probability(card, "mock_turtle_vanish", 1, card.ability.extra.self_destruct_odds)
        end
        if (context.joker_main and (card.ability.extra.probability_list.e_mult or card.ability.extra.probability_list.self_destruct)) or context.forcetrigger then
            if not context.blueprint then
                G.E_MANAGER:add_event(Event({func = function()
                    card.ability.extra.self_destruct_odds = card.ability.extra.self_destruct_odds - 1
                    if card.ability.extra.self_destruct_odds < (Cryptid and 0.001 or 1) then
                        card.ability.extra.self_destruct_odds = Cryptid and 0.001 or 1
                    end
                return true end }))
            end
            if Sagatro.storyline_check(self and self.saga_group or "alice_in_wonderland") and not G.GAME.legacy_wonderland then
                card.ability.immutable.progress = card.ability.immutable.progress + 1
                if card.ability.immutable.progress >= card.ability.immutable.progress_goal then
                    card.ability.immutable.progress = card.ability.immutable.progress - card.ability.immutable.progress_goal
                    G.E_MANAGER:add_event(Event({func = function()
                        Sagatro.progress_chart(card.ability.immutable.progress_earnings)
                    return true end}))
                end
            end
            return {
                sgt_e_mult = card.ability.extra.e_mult*(not Sagatro.mod_compat.talisman and 1 or G.GAME.alice_multiplier),
            }
        end
        if context.after and not context.blueprint and not context.retrigger_joker and not context.forcetrigger then
            if card.ability.extra.probability_list.self_destruct then
                Sagatro.self_destruct(card)
                return {
                    message = localize('k_poof_ex'),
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
    add_to_deck = function(self, card, from_debuff)
        if not from_debuff and Sagatro.event_check("gryphon") and G.GAME.legacy_wonderland then
            card_eval_status_text(card, 'extra', nil, nil, nil, {message = localize('ph_trial_begins'), colour = G.C.RED, instant = true})
            Sagatro.progress_storyline("gryphon", "finish", self.saga_group)
            Sagatro.progress_storyline("final_showdown", "add", self.saga_group)
        end
    end,
    in_pool = function(self, args)
        if G.GAME.story_mode then
            if G.GAME.legacy_wonderland then
                return not not next(SMODS.find_card("j_sgt_gryphon", true))
            end
            return Sagatro.storyline_check(self and self.saga_group or "alice_in_wonderland")
        end
        return true
    end,
    loc_vars = function(self, info_queue, card)
        if not card.fake_card then
            if (Sagatro.storyline_check(self and self.saga_group or "alice_in_wonderland") and not G.GAME.legacy_wonderland) or Sagatro.debug then
                info_queue[#info_queue+1] = {generate_ui = saga_tooltip, set = "Saga Tooltip", key = "mock_turtle_new", specific_vars = {card.ability.immutable.progress_earnings, card.ability.immutable.progress, card.ability.immutable.progress_goal}}
            end
        end
        local n, d = SMODS.get_probability_vars(card, 1, card.ability.extra.e_mult_odds, "mock_turtle_critical")
        local ret = {vars = {n, d,
        card.ability.extra.e_mult*(not Sagatro.mod_compat.talisman and 1 or G.GAME.alice_multiplier),
        SMODS.get_probability_vars(card, 1, card.ability.extra.self_destruct_odds, "mock_turtle_vanish")}}
        if next(SMODS.find_card("j_sgt_alice")) then
            ret.main_end = {}
            if not Sagatro.mod_compat.talisman then
                localize{type = "other", key = "sgt_require_talisman_for_emult", nodes = ret.main_end, vars = {}}
            else
                localize{type = "other", key = "sgt_talisman_detected", nodes = ret.main_end, vars = {}}
            end
            ret.main_end = ret.main_end[1]
        end
        return ret
    end,
    set_badges = function(self, card, badges)
        badges[#badges+1] = create_badge(localize('ph_alice_in_wond'), G.C.SGT_SAGADITION, G.C.WHITE, 1 )
    end,
    joker_display_def = function(JokerDisplay)
        return {
            extra = {
                {
                    { text = "(" },
                    { ref_table = "card.joker_display_values", ref_value = "e_mult_odds" },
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
                },
            },
            reminder_text = {
                { text = "(" },
                { ref_table = "card.joker_display_values", ref_value = "self_destruct_odds", colour = G.C.GREEN },
                { text = " "..localize("k_to") },
                { text = " "..localize("k_self_destruct"), colour = G.C.RED },
                { text = ")" },
            },
            reminder_text_config = { scale = 0.2 },
            calc_function = function(card)
                card.joker_display_values.e_mult = card.ability.extra.e_mult*(not Sagatro.mod_compat.talisman and 1 or G.GAME.alice_multiplier)
                card.joker_display_values.e_mult_odds = localize { type = 'variable', key = "jdis_odds", vars = { SMODS.get_probability_vars(card, 1, card.ability.extra.e_mult_odds, "mock_turtle_critical") } }
                card.joker_display_values.self_destruct_odds = localize { type = 'variable', key = "jdis_odds", vars = { SMODS.get_probability_vars(card, 1, card.ability.extra.self_destruct_odds, "mock_turtle_vanish") } }
            end,
        }
    end,
}

SMODS.Joker{ -- Alice (30)
    key = "alice",
    name = "Alice",
    artist_credits = {"amy"},
    atlas = "alice",
    saga_group = "alice_in_wonderland",
    pools = { [SAGA_GROUP_POOL.legend] = true },
    pos = { x = 0, y = 0 },
    soul_pos = { x = 1, y = 0 },
    config = {extra = 3},
    attributes = {"modify_joker"},
    rarity = 4,
    cost = 20,
    blueprint_compat = false,
    demicoloncompat = false,
    eternal_compat = true,
    perishable_compat = true,
    add_to_deck = function(self, card, from_debuff)
        if not from_debuff then
            Sagatro.init_storyline(self.saga_group)
        end
        if G.STAGE == G.STAGES.RUN then
            G.GAME.alice_multiplier = G.GAME.alice_multiplier*card.ability.extra
            for _, v in ipairs(G.jokers.cards) do
                if v.config.center_key == "j_sgt_frog_footman" then
                    -- G.E_MANAGER:add_event(Event({trigger = "immediate", func = function()
                    G.consumeables:change_size(G.GAME.alice_multiplier-v.ability.alice_mult_buffer)
                    -- return true end })) -- For some ducking reason events don't work here
                    v.ability.alice_mult_buffer = G.GAME.alice_multiplier
                end
            end
        end
    end,
    remove_from_deck = function(self, card, from_debuff)
        if G.STAGE == G.STAGES.RUN then
            G.GAME.alice_multiplier = G.GAME.alice_multiplier/card.ability.extra
            for _, v in ipairs(G.jokers.cards) do
                if v.config.center_key == "j_sgt_frog_footman" then
                    -- G.E_MANAGER:add_event(Event({trigger = "immediate", func = function()
                    G.consumeables:change_size(G.GAME.alice_multiplier-v.ability.alice_mult_buffer)
                    -- return true end }))
                    v.ability.alice_mult_buffer = G.GAME.alice_multiplier
                end
            end
        end
    end,
    in_pool = function(self, args)
        if G.GAME.story_mode then
            return Sagatro.storyline_check(self.saga_group) and not G.GAME.invsersed_scaling
        end
        return true
    end,
    loc_vars = function(self, info_queue, card)
        return {vars = {card.ability.extra}}
    end,
    set_badges = function(self, card, badges)
        badges[#badges+1] = create_badge(localize('ph_alice_in_wond'), G.C.SGT_SAGADITION, G.C.WHITE, 1 )
    end,
    joker_display_def = function(JokerDisplay)
        return {
            text = {
                { text = "X" },
                { ref_table = "card.ability", ref_value = "extra"},
            },
            text_config = { colour = G.C.ORANGE },
        }
    end,
}