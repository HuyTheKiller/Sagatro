SMODS.Joker{ -- Goldia (121)
    key = "goldia",
    name = "Goldia",
    artist_credits = {"huycorn", "amy"},
    atlas = "pocket_mirror",
    saga_group = "pocket_mirror",
    saga_difficulty = function() return 5 end,
    pools = { [SAGA_GROUP_POOL.pmirror] = true, [SAGA_GROUP_POOL.legend] = true },
    pos = { x = 0, y = 4 },
    soul_pos = { x = 2, y = 4, sgt_extra = { x = 1, y = 4, no_scale = true }, name_tag = { x = 3, y = 4 } },
    config = {immutable = {dt = 0, stage = 0, tolerance_index = 0}, extra = {
        stage0_mult = 2, stage0_mult_xmod = 2,
        full_queen_xmult = 2, full_glass_xmult = 2,
        retriggers = 4,
    }, shatters_on_destroy = true},
    attributes = {"mult", "scaling"},
    rarity = 4,
    cost = 20,
    blueprint_compat = true,
    demicoloncompat = true,
    eternal_compat = true,
    perishable_compat = true,
    set_ability = function(self, card, initial, delay_sprites)
        card.ability.extra.stage0_mult =
        card.ability.extra.stage0_mult*math.floor(2^(G.GAME.round_resets.ante + (G.GAME.ante_reduced or 0)))
    end,
    calculate = function(self, card, context)
        if G.GAME.story_mode and not context.blueprint and not context.retrigger_joker then
            if context.setting_blind and not card.getting_sliced then
                if Sagatro.event_check("entering_mirror_maze") and not G.GAME.entering_mirror_maze then
                    G.GAME.entering_mirror_maze = true
                    Sagatro.progress_storyline("entering_mirror_maze", "finish", self.saga_group)
                    Sagatro.progress_storyline("mirror_maze", "add", self.saga_group)
                    for _, v in ipairs(G.playing_cards) do
                        v.ability.old_enh = v.config.center_key
                        v.ability.old_edition = v.edition and v.edition.key or nil
                        v.ability.old_seal = v.seal
                        v:set_ability("m_sgt_mirror")
                        if v.ability.old_edition then v:set_edition(nil, nil, true) end
                        if v.ability.old_seal then v:set_seal(nil, true) end
                    end
                    G.E_MANAGER:add_event(Event({trigger = "after", delay = 0.06*G.SETTINGS.GAMESPEED, func = function()
                        ease_background_colour_blind(G.STATE)
                    return true end }))
                end
                if Sagatro.event_check("harpae_patience", nil, {contain = true})
                and not (Sagatro.event_check("dull_glass") or Sagatro.event_check("dull_glass", nil, {contain = true})) then
                    Sagatro.progress_storyline("dull_glass", "add", self.saga_group)
                    for _, v in ipairs(G.playing_cards) do
                        v.ability.old_enh = v.config.center_key
                        v.ability.old_edition = v.edition and v.edition.key or nil
                        v.ability.old_seal = v.seal
                        v:set_ability("m_sgt_mirror")
                        if v.ability.old_edition then v:set_edition(nil, nil, true) end
                        if v.ability.old_seal then v:set_seal(nil, true) end
                    end
                    G.E_MANAGER:add_event(Event({trigger = "after", delay = 0.06*G.SETTINGS.GAMESPEED, func = function()
                        ease_background_colour_blind(G.STATE)
                    return true end }))
                end
                if Sagatro.event_check("door_puzzle") and not G.GAME.door_puzzle_active then
                    G.GAME.door_puzzle_active = true
                    G.GAME.delay_door_puzzle_colour = true
                    G.GAME.shelved_chains.hand_drawn = "sgt_door_puzzle_prep"
                    if context.blind.boss then
                        G.E_MANAGER:add_event(Event({func = function()
                            G.GAME.blind:disable()
                        return true end }))
                    end
                end
            end
            if context.first_hand_drawn then
                if Sagatro.event_check("mirror_maze")
                and not (G.GAME.entering_mirror_maze or G.GAME.leaving_mirror_maze) then
                    G.GAME.leaving_mirror_maze = true
                    G.GAME.sgt_no_saving = true
                    Sagatro.progress_storyline("mirror_maze", "finish", self.saga_group)
                    Sagatro.progress_storyline("lisette_chase", "add", self.saga_group)
                    card:add_sticker("pinned", true)
                end
                if Sagatro.event_check("dull_glass") then
                    if card.ability.immutable.tolerance_index >= 2 and not next(SMODS.find_card("m_sgt_mirror", true)) then
                        local mirror = SMODS.add_card{key = "m_sgt_mirror", area = G.jokers, edition = "e_holo"}
                        mirror.ability.extra_slots_used = -1
                    end
                end
            end
            if context.sgt_draw_from_play and Sagatro.event_check("door_puzzle") and G.GAME.door_puzzle_active then
                if SMODS.has_enhancement(context.other_card, "m_sgt_pm_door") then
                    return {
                        sgt_draw_card = {
                            to = G.hand,
                            dir = "up",
                        }
                    }
                end
            end
            if context.before then
                if Sagatro.event_check("door_puzzle") and G.GAME.door_puzzle_active then
                    local i = G.GAME.current_round.hands_played + 1
                    G.GAME.door_completed[i] = context.scoring_hand[1].ability.door_colour
                    if G.GAME.door_order[i] ~= G.GAME.door_completed[i] then
                        G.E_MANAGER:add_event(Event({func = function()
                            Sagatro.game_over("ph_dead_end_door")
                        return true end}))
                    elseif G.GAME.current_round.hands_left == 0 then
                        card.ability.immutable.plot_armor = true
                    end
                end
            end
            if context.end_of_round then
                if not context.game_over and context.main_eval then
                    if Sagatro.event_check("dull_glass") then
                        card.ability.immutable.tolerance_index = card.ability.immutable.tolerance_index or 0
                        local lisette_pos = {}
                        for _, lisette in ipairs(SMODS.find_card("j_sgt_lisette", true)) do
                            table.insert(lisette_pos, Sagatro.get_pos(lisette))
                        end
                        for _, pos in ipairs(lisette_pos) do
                            if math.abs(Sagatro.get_pos(card) - pos) >= 2 or math.abs(Sagatro.get_pos(card) - pos) <= 4 then
                                card.ability.immutable.tolerance_index = card.ability.immutable.tolerance_index + 1
                                return {
                                    message = localize("k_calm_down_ex"),
                                }
                            end
                        end
                    end
                end
                if not context.individual and not context.repetition
                and context.game_over then
                    if card.ability.immutable.plot_armor then
                        if Sagatro.event_check("door_puzzle") and G.GAME.door_puzzle_active then
                            SMODS.destroy_cards(G.hand.cards, nil, true)
                            SMODS.change_play_limit((G.GAME.old_play_limit or 5) - 1)
                            card.ability.immutable.plot_armor = nil
                            G.GAME.solving_door_puzzle = nil
                            G.GAME.old_play_limit = nil
                        end
                        return {
                            saved = G.GAME.door_puzzle_active and "ph_door_solved" or "ph_plot_armor",
                        }
                    end
                end
            end
        end
        if card.ability.immutable.stage == 0 or card.ability.immutable.stage == "dawn" then
            if context.ante_change and context.ante_end
            and not context.blueprint and not context.retrigger_joker then
                SMODS.scale_card(card, {
                    ref_table = card.ability.extra,
                    ref_value = "stage0_mult",
                    scalar_value = "stage0_mult_xmod",
                    operation = function(ref_table, ref_value, initial, scaling)
                        ref_table[ref_value] = initial * scaling
                    end,
                    no_message = true
                })
                return nil, true
            end
            if context.joker_main or context.forcetrigger then
                if context.forcetrigger then
                    SMODS.scale_card(card, {
                        ref_table = card.ability.extra,
                        ref_value = "stage0_mult",
                        scalar_value = "stage0_mult_xmod",
                        operation = function(ref_table, ref_value, initial, scaling)
                            ref_table[ref_value] = initial * scaling
                        end,
                        no_message = true
                    })
                end
                return not G.GAME.door_puzzle_active and {
                    mult = card.ability.extra.stage0_mult,
                } or nil
            end
        elseif card.ability.immutable.stage == "name_recalled" then
            if context.repetition and context.cardarea == G.play then
                if context.other_card:get_id() == 12 then
                    return {
                        message = localize("k_again_ex"),
                        repetitions = card.ability.extra.retriggers,
                        card = card,
                    }
                end
            end
            if context.individual and context.cardarea == G.play then
                if context.other_card:get_id() == 12 and context.other_card:is_suit("Hearts") then
                    return {
                        xmult = card.ability.extra.full_queen_xmult,
                        extra = Sagatro.fragile_enhancement(context.other_card) and
                        {xmult = card.ability.extra.full_glass_xmult} or nil,
                    }
                end
                if Sagatro.fragile_enhancement(context.other_card) then
                    return {
                        xmult = card.ability.extra.full_glass_xmult,
                    }
                end
            end
            if context.forcetrigger then
                return {
                    xmult = card.ability.extra.full_queen_xmult,
                    extra = {xmult = card.ability.extra.full_glass_xmult},
                }
            end
        end
    end,
    add_to_deck = function(self, card, from_debuff)
        if not from_debuff then
            Sagatro.init_storyline(self.saga_group)
            Sagatro.progress_storyline("the_pocket_mirror", "add", self.saga_group)
            if G.GAME.story_mode then
                G.GAME.regalia_list = G.GAME.regalia_list or {}
                G.E_MANAGER:add_event(Event({trigger = "after", delay = 0.06*G.SETTINGS.GAMESPEED, func = function()
                    ease_background_colour_blind(G.STATE)
                return true end }))
            end
        end
    end,
    remove_from_deck = function(self, card, from_debuff)
        if G.GAME.story_mode and not from_debuff and not Sagatro.event_check("goldia_transformation") then
            G.E_MANAGER:add_event(Event({trigger = "after", delay = 0.2*G.SETTINGS.GAMESPEED, func = function()
                Sagatro.game_over("ph_shattered_pm")
            return true end}))
        end
    end,
    update = function(self, card, dt)
        local pos_x = card.ability.immutable.stage ~= "name_recalled"
        and card.ability.immutable.stage ~= "dawn" and (G.GAME.story_mode or card.displaying_save) and 4 or 3
        if card.area and card.area == G.title_top
        and not (SMODS.Achievements.ach_sgt_pm_normal_end_2.earned
        or SMODS.Achievements.ach_sgt_pm_normal_end_3.earned) then
            pos_x = 4
        end
        card.children.floating_name_tag:set_sprite_pos{x = pos_x, y = 4}
        if G.STAGE == G.STAGES.RUN then
            if card.area and card.area == G.jokers then
                if Sagatro.event_check("dull_glass") then
                    if (G.STATE == G.STATES.SELECTING_HAND or G.STATE == G.STATES.HAND_PLAYED or (G.STATE == G.STATES.PLAY_TAROT and G.TAROT_INTERRUPT == G.STATES.SELECTING_HAND)) then
                        card.ability.immutable.dt = card.ability.immutable.dt + dt/G.SPEEDFACTOR
                        if card.ability.immutable.dt > (120*48/135) then
                            card.ability.immutable.dt = card.ability.immutable.dt - (120*48/135)
                            local lisette = SMODS.add_card{key = "j_sgt_lisette"}
                            lisette.ability.extra_slots_used = -1
                            if Sagatro.get_pos(card) > math.floor(#G.jokers.cards/2) then
                                Sagatro.swap(lisette, "leftmost")
                            end
                        end
                    else
                        card.ability.immutable.dt = 120*48/135
                    end
                elseif Sagatro.event_check("pocket_mirror_chase") then
                    G.GAME.pm_chase = G.GAME.pm_chase or {}
                    G.GAME.pm_chase.goldia_pos = Sagatro.get_pos(card)
                    if (G.STATE == G.STATES.SELECTING_HAND or G.STATE == G.STATES.HAND_PLAYED or (G.STATE == G.STATES.PLAY_TAROT and G.TAROT_INTERRUPT == G.STATES.SELECTING_HAND)) then
                        card.ability.immutable.dt = card.ability.immutable.dt + dt/G.SPEEDFACTOR
                        if card.ability.immutable.dt > (240/170) then
                            card.ability.immutable.dt = card.ability.immutable.dt - (240/170)
                            if not card.states.drag.is and G.jokers.cards[Sagatro.get_pos(card)+1]
                            and not G.jokers.cards[Sagatro.get_pos(card)+1].states.drag.is
                            and G.jokers.cards[Sagatro.get_pos(card)+1].config.center_key ~= "j_sgt_enjel" then
                                Sagatro.swap(card)
                            end
                        end
                    else
                        card.ability.immutable.dt = 0
                    end
                elseif Sagatro.event_check("enjel_chase") then
                    if (G.STATE == G.STATES.SELECTING_HAND or G.STATE == G.STATES.HAND_PLAYED or (G.STATE == G.STATES.PLAY_TAROT and G.TAROT_INTERRUPT == G.STATES.SELECTING_HAND)) then
                        card.ability.immutable.dt = card.ability.immutable.dt + dt/G.SPEEDFACTOR
                        if card.ability.immutable.dt > (120/170) then
                            card.ability.immutable.dt = card.ability.immutable.dt - (120/170)
                            if not card.states.drag.is and G.jokers.cards[Sagatro.get_pos(card)+1]
                            and not G.jokers.cards[Sagatro.get_pos(card)+1].states.drag.is
                            and G.jokers.cards[Sagatro.get_pos(card)+1].config.center_key ~= "j_sgt_enjel" then
                                Sagatro.swap(card)
                            end
                        end
                    else
                        card.ability.immutable.dt = 0
                    end
                end
            end
        end
    end,
    in_pool = function(self, args)
        if G.GAME.story_mode then
            return Sagatro.storyline_check("none")
        end
        return true
    end,
    loc_vars = function(self, info_queue, card)
        if G.STAGE == G.STAGES.RUN and not card.fake_card
        and Sagatro.storyline_check(self.saga_group) then
            local events = {
                "the_pocket_mirror",
                "knife_and_fork",
                "facing_egliette",
                "pm_mirrorworld",
                "fleta_challenges",
                "entering_mirror_maze",
                "mirror_maze",
                "lisette_chase",
                "harpae_patience",
                "facing_lisette",
                "dull_glass",
            }
            for _, event in ipairs(events) do
                if G.GAME.goldia_tooltip_key then
                    info_queue[#info_queue+1] = {generate_ui = saga_tooltip, set = "Saga Tooltip", key = G.GAME.goldia_tooltip_key}
                    break
                elseif Sagatro.event_check(event)
                or (event == "facing_lisette" and Sagatro.event_check("harpae_patience", nil, {contain = true})
                and not (Sagatro.event_check("dull_glass") or Sagatro.event_check("dull_glass", nil, {contain = true}))) then
                    if event == "dull_glass" then
                        info_queue[#info_queue+1] = {generate_ui = saga_tooltip, set = "Saga Tooltip", key = event, specific_vars = {card.ability.immutable.tolerance_index}}
                    elseif event ~= "facing_egliette" then
                        info_queue[#info_queue+1] = {generate_ui = saga_tooltip, set = "Saga Tooltip", key = event}
                        break
                    elseif Sagatro.event_check("pm_mirrorworld", nil, true) then
                        info_queue[#info_queue+1] = {generate_ui = saga_tooltip, set = "Saga Tooltip", key = event}
                        break
                    elseif Sagatro.event_check("pm_mirrorworld", nil, {contain = true}) then
                        info_queue[#info_queue+1] = {generate_ui = saga_tooltip, set = "Saga Tooltip", key = "exiting_pm_mirrorworld"}
                        break
                    end
                end
            end
        end
        if Sagatro.storyline_check("none") or (G.STAGE == G.STAGES.MAIN_MENU and Sagatro.config.DisableOtherJokers and not card.displaying_save) then
            info_queue[#info_queue+1] = {generate_ui = saga_tooltip, set = "Saga Tooltip", key = "storyline_start",
            specific_vars = {localize('ph_pmirror'), self.saga_difficulty(), colours = {G.C.SAGA_DIFFICULTY[self.saga_difficulty()]}}, title = localize("saga_storyline_start")}
            info_queue[#info_queue+1] = {generate_ui = saga_tooltip, set = "Saga Tooltip", key = "pocket_mirror_mech", title = localize("saga_mechanic")}
        end
        local ret = {vars = {number_format(card.ability.extra.stage0_mult, 1000000), card.ability.extra.stage0_mult_xmod}}
        if card.area and card.area ~= Sagatro.temp_areas.jokers and card.area.config.type == "title" then
            info_queue[#info_queue+1] = {set = "Other", key = "sgt_play_pocket_mirror"}
        end
        if G.GAME.story_mode or (G.STAGE == G.STAGES.MAIN_MENU and Sagatro.config.DisableOtherJokers) or card.displaying_save then
            ret.key = self.key.."_stage_"..card.ability.immutable.stage
            if card.ability.immutable.stage == 0 or card.ability.immutable.stage == "dawn" then
                ret.vars = {number_format(card.ability.extra.stage0_mult, 1000000), card.ability.extra.stage0_mult_xmod}
            elseif card.ability.immutable.stage == "name_recalled" then
                ret.vars = {card.ability.extra.retriggers, card.ability.extra.full_queen_xmult, card.ability.extra.full_glass_xmult}
                Sagatro.enh_group_info_queue(info_queue, Sagatro.fragile_enhancement_list)
            end
        end
        return ret
    end,
    set_badges = function(self, card, badges)
        badges[#badges+1] = create_badge(localize('ph_pmirror'), G.C.SGT_SAGADITION, G.C.WHITE, 1 )
    end,
    joker_display_def = function(JokerDisplay)
        return {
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
                card.joker_display_values.plus = (card.ability.immutable.stage == 0 or card.ability.immutable.stage == "dawn")
                and "+" or ""
                card.joker_display_values.mult = (card.ability.immutable.stage == 0 or card.ability.immutable.stage == "dawn")
                and card.ability.extra.stage0_mult or ""
                if G.GAME.door_puzzle_active then
                    card.joker_display_values.mult = 0
                end
                card.joker_display_values.times = ""
                card.joker_display_values.xmult = ""
                if card.ability.immutable.stage == "name_recalled" then
                    local text, _, scoring_hand = JokerDisplay.evaluate_hand()
                    local queen_count, glass_count = 0, 0
                    if text ~= 'Unknown' then
                        for _, scoring_card in pairs(scoring_hand) do
                            if scoring_card:get_id() == 12 then
                                queen_count = queen_count + JokerDisplay.calculate_card_triggers(scoring_card, scoring_hand)
                            end
                            if Sagatro.fragile_enhancement(scoring_card) then
                                glass_count = glass_count + JokerDisplay.calculate_card_triggers(scoring_card, scoring_hand)
                            end
                        end
                    end
                    local final_queen_xmult = card.ability.extra.full_queen_xmult ^ queen_count
                    local final_glass_xmult = card.ability.extra.full_glass_xmult ^ glass_count
                    card.joker_display_values.times = "X"
                    card.joker_display_values.xmult = final_queen_xmult * final_glass_xmult
                    if G.GAME.door_puzzle_active then
                        card.joker_display_values.mult = 0
                    end
                end
            end,
            retrigger_function = function(playing_card, scoring_hand, held_in_hand, joker_card)
                if not joker_card:can_calculate() then return 0 end
                if held_in_hand then return 0 end
                return joker_card.ability.immutable.stage == "name_recalled" and playing_card:get_id() == 12
                and JokerDisplay.calculate_joker_triggers(joker_card) or 0
            end,
            style_function = function(card, text, reminder_text, extra)
                if text and text.children[3] then
                    text.children[3].config.colour = card.ability.immutable.stage == "name_recalled"
                    and G.C.MULT or G.C.CLEAR
                end
                return false
            end,
        }
    end,
}

SMODS.Joker{ -- Fleta (122)
    key = "fleta",
    name = "Fleta",
    artist_credits = {"amy", "huycorn"},
    atlas = "pocket_mirror",
    saga_group = "pocket_mirror",
    pools = { [SAGA_GROUP_POOL.pmirror] = true, [SAGA_GROUP_POOL.legend] = true },
    pos = { x = 0, y = 0 },
    soul_pos = { x = 2, y = 0, sgt_extra = { x = 1, y = 0, no_scale = true }, name_tag = { x = 3, y = 0 } },
    config = {immutable = {stage = 0, butterfly_collected = {goldia = 0, fleta = 0}, hands = {}, completed = {}}, extra = {xmult = 5}, shatters_on_destroy = true},
    attributes = {"xmult", "rank", "queen", "suit", "hearts"},
    rarity = 4,
    cost = 20,
    blueprint_compat = true,
    demicoloncompat = true,
    eternal_compat = true,
    perishable_compat = true,
    calculate = function(self, card, context)
        if G.GAME.story_mode and not context.blueprint and not context.retrigger_joker
        and not card.ability.platinum_reflection then
            if context.ending_shop and G.GAME.round_resets.blind_states.Small == "Upcoming"
            and card.ability.immutable.stage == 0 then
                card.ability.immutable.ready = true
                G.GAME.modifiers.sgt_no_tags = true
                card.ability.immutable.stage = 1
                card.ability.immutable.pairs_played = 0
            end
            if context.before and not G.GAME.shelved_chains.end_of_round
            and G.GAME.blind_on_deck == "Boss" and card.ability.immutable.stage == 3 then
                G.GAME.shelved_chains.end_of_round = "sgt_fleta_crashout"
            end
            if context.ante_change and context.ante_end then
                if not card.ability.immutable.ready then
                    card.ability.immutable.ready = true
                    G.GAME.modifiers.sgt_no_tags = true
                    card.ability.immutable.stage = 1
                elseif card.ability.immutable.stage < 3 then
                    card.ability.immutable.stage = card.ability.immutable.stage + 1
                end
            end
            if card.ability.immutable.stage == 1 then
                if (context.ante_change and context.ante_end)
                or (context.end_of_round and not context.game_over and context.main_eval) then
                    card.ability.immutable.pairs_played = card.ability.immutable.pairs_played or 0
                    if card.ability.immutable.pairs_played >= 3 then
                        card.ability.immutable.completed.memory = true
                    else
                        card.ability.immutable.pairs_played = 0
                    end
                end
                if context.before and context.scoring_name == "Pair"
                and not card.ability.immutable.completed.memory then
                    card.ability.immutable.pairs_played = card.ability.immutable.pairs_played + 1
                end
            elseif card.ability.immutable.stage == 2 then
                if context.setting_blind and not card.getting_sliced
                and not card.ability.immutable.butterfly_uncaged then
                    card.ability.immutable.butterfly_uncaged = true
                    local i = 0
                    while i < math.min(#G.playing_cards, 20) do -- yikes, this is not the optimal way to mass-assign stickers
                        for _, v in ipairs(G.playing_cards) do
                            if not v.ability.sgt_butterfly and i < 20 then
                                if pseudorandom("uncaged_butterfly") > 0.67 or #G.playing_cards <= 20 then
                                    v:add_sticker("sgt_butterfly", true)
                                    i = i + 1
                                end
                            end
                        end
                    end
                end
                if context.before then
                    local goldia_collected, fleta_collected = false, false
                    for _, v in ipairs(context.scoring_hand) do
                        if v.ability.sgt_butterfly then
                            goldia_collected = true
                            card.ability.immutable.butterfly_collected.goldia =
                            card.ability.immutable.butterfly_collected.goldia + 1
                            G.E_MANAGER:add_event(Event({
                                func = function()
                                    v:remove_sticker("sgt_butterfly")
                                    v:juice_up()
                                    return true
                                end
                            }))
                        end
                    end
                    if goldia_collected then
                        local goldia = SMODS.find_card("j_sgt_goldia", true)[1]
                        if goldia then
                            SMODS.calculate_effect({message = localize('k_caught_ex'), colour = G.C.FILTER}, goldia)
                        end
                    end
                    local eligible_cards, chosen_cards = {}, {}
                    for _, v in ipairs(G.playing_cards) do
                        if v.ability.sgt_butterfly and not table.contains(context.scoring_hand, v) then
                            table.insert(eligible_cards, v)
                        end
                    end
                    if next(eligible_cards) then
                        local times = pseudorandom("fleta_catches", 0, 2)
                        for _ = 1, math.min(times, #eligible_cards) do
                            local chosen_card = pseudorandom_element(eligible_cards, pseudoseed("fleta_target"))
                            local i = 1
                            while table.contains(chosen_cards, chosen_card) do
                                chosen_card = pseudorandom_element(eligible_cards, pseudoseed("fleta_target_resample"..i))
                                i = i + 1
                            end
                            table.insert(chosen_cards, chosen_card)
                        end
                        for _, v in ipairs(chosen_cards) do
                            fleta_collected = true
                            card.ability.immutable.butterfly_collected.fleta =
                            card.ability.immutable.butterfly_collected.fleta + 1
                            G.E_MANAGER:add_event(Event({
                                func = function()
                                    v:remove_sticker("sgt_butterfly")
                                    v:juice_up()
                                    return true
                                end
                            }))
                        end
                    end
                    if fleta_collected then
                        return {
                            message = localize('k_caught_ex'),
                            colour = G.C.FILTER,
                            card = card,
                        }
                    end
                end
                if context.end_of_round and not context.game_over and context.main_eval then
                    if G.GAME.blind_on_deck == "Boss"
                    and card.ability.immutable.butterfly_collected.goldia
                    > card.ability.immutable.butterfly_collected.fleta then
                        card.ability.immutable.completed.butterflies = true
                    end
                end
            elseif card.ability.immutable.stage == 3 then
                if context.setting_blind and not card.getting_sliced then
                    for _, v in ipairs(G.playing_cards) do
                        v:remove_sticker("sgt_butterfly")
                    end
                end
                if context.before then
                    G.E_MANAGER:add_event(Event({func = function()
                        if card.ability.immutable.hands[context.scoring_name] then
                            -- game over screen blocks the Notification box from appearing for some reason
                            -- this notify_alert call serves as a scapegoat, allowing the real one to be on a proper queue
                            notify_alert("ach_sgt_pm_bad_end_1")
                            check_for_unlock{type = "pm_bad_end_1"}
                            Sagatro.game_over("ph_losing_musical_chair")
                        end
                    return true end}))
                end
                if context.after then
                    G.E_MANAGER:add_event(Event({func = function()
                        card.ability.immutable.hands[context.scoring_name] = true
                    return true end}))
                end
                if context.end_of_round and not context.game_over and context.main_eval then
                    card.ability.immutable.hands = {}
                end
            end
        elseif not card.ability.platinum_reflection or Sagatro.event_check("ending_reached", nil, {contain = true}) or (card.ability.platinum_reflection
        and (card.area.cards[Sagatro.get_pos(card)+1] or {config = {}}).config.center_key == "j_sgt_platinum") then
            if context.individual and context.cardarea == G.play then
                if context.other_card:get_id() == 12 and context.other_card:is_suit("Hearts") then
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
        end
    end,
    add_to_deck = function(self, card, from_debuff)
        if G.GAME.story_mode and not from_debuff then
            G.E_MANAGER:add_event(Event({trigger = "after", delay = 0.06*G.SETTINGS.GAMESPEED, func = function()
                ease_background_colour_blind(G.STATE)
            return true end }))
        end
    end,
    remove_from_deck = function(self, card, from_debuff)
        if G.GAME.story_mode and not from_debuff then
            G.E_MANAGER:add_event(Event({trigger = "after", delay = 0.06*G.SETTINGS.GAMESPEED, func = function()
                ease_background_colour_blind(G.STATE)
            return true end }))
        end
    end,
    in_pool = function(self, args)
        return not G.GAME.story_mode
    end,
    loc_vars = function(self, info_queue, card)
        local ret = {vars = {card.ability.extra.xmult}}
        if ((G.GAME.story_mode or card.displaying_save) or (G.STAGE == G.STAGES.MAIN_MENU and Sagatro.config.DisableOtherJokers)) and not card.ability.platinum_reflection then
            ret.key = self.key.."_stage_"..card.ability.immutable.stage
            if card.ability.immutable.stage == 1 then
                ret.vars = {card.ability.immutable.pairs_played, colours = {card.ability.immutable.completed.memory and G.C.GREEN or G.C.FILTER}}
            elseif card.ability.immutable.stage == 2 then
                ret.vars = {card.ability.immutable.butterfly_collected.goldia,
                card.ability.immutable.butterfly_collected.fleta}
            elseif card.ability.immutable.stage == 3 then
            end
        end
        return ret
    end,
    set_badges = function(self, card, badges)
        badges[#badges+1] = create_badge(localize('ph_pmirror'), G.C.SGT_SAGADITION, G.C.WHITE, 1 )
    end,
    joker_display_def = function(JokerDisplay)
        return {
            text = {
                { ref_table = "card.joker_display_values", ref_value = "open_bracket", colour = G.C.UI.TEXT_INACTIVE },
                { ref_table = "card.joker_display_values", ref_value = "current_progress" },
                { ref_table = "card.joker_display_values", ref_value = "slash", colour = G.C.UI.TEXT_INACTIVE },
                { ref_table = "card.joker_display_values", ref_value = "target_value" },
                { ref_table = "card.joker_display_values", ref_value = "close_bracket", colour = G.C.UI.TEXT_INACTIVE },
                {
                    border_nodes = {
                        { ref_table = "card.joker_display_values", ref_value = "times" },
                        { ref_table = "card.joker_display_values", ref_value = "xmult", retrigger_type = "exp" }
                    },
                }
            },
            reminder_text = {
                { text = "(" },
                { ref_table = "card.joker_display_values", ref_value = "fleta_reminder", colour = G.C.FILTER },
                { text = ")" },
            },
            calc_function = function(card)
                card.joker_display_values.open_bracket = ""
                card.joker_display_values.close_bracket = ""
                card.joker_display_values.current_progress = ""
                card.joker_display_values.slash = ""
                card.joker_display_values.target_value = ""
                card.joker_display_values.times = ""
                card.joker_display_values.xmult = ""
                card.joker_display_values.fleta_reminder = ""
                if G.GAME.story_mode and not card.ability.platinum_reflection then
                    if card.ability.immutable.stage == 1 then
                        card.joker_display_values.open_bracket = " ("
                        card.joker_display_values.close_bracket = ") "
                        card.joker_display_values.current_progress = card.ability.immutable.pairs_played
                        card.joker_display_values.slash = "/"
                        card.joker_display_values.target_value = 3
                        card.joker_display_values.fleta_reminder = localize("Pair", "poker_hands")
                    elseif card.ability.immutable.stage == 2 then
                        card.joker_display_values.open_bracket = " ("
                        card.joker_display_values.close_bracket = ") "
                        card.joker_display_values.current_progress = card.ability.immutable.butterfly_collected.goldia
                        card.joker_display_values.slash = "/"
                        card.joker_display_values.target_value = card.ability.immutable.butterfly_collected.fleta
                    elseif card.ability.immutable.stage == 3 or card.ability.immutable.stage == 0 then
                        card.joker_display_values.open_bracket = " ("
                        card.joker_display_values.close_bracket = ") "
                        card.joker_display_values.current_progress = 0
                        card.joker_display_values.slash = "/"
                        card.joker_display_values.target_value = 0
                    end
                else
                    local text, _, scoring_hand = JokerDisplay.evaluate_hand()
                    local count = 0
                    if text ~= 'Unknown' then
                        for _, scoring_card in pairs(scoring_hand) do
                            if scoring_card:get_id() == 12 and scoring_card:is_suit("Hearts") then
                                count = count + 1
                            end
                        end
                    end
                    card.joker_display_values.times = "X"
                    card.joker_display_values.xmult = 1
                    if not card.ability.platinum_reflection or Sagatro.event_check("ending_reached", nil, {contain = true}) or (card.ability.platinum_reflection
                    and (card.area.cards[Sagatro.get_pos(card)+1] or {config = {}}).config.center_key == "j_sgt_platinum") then
                        card.joker_display_values.xmult = card.ability.extra.xmult ^ count
                    end
                    card.joker_display_values.fleta_reminder = localize { type = 'variable', key = "jdis_rank_of_suit", vars = { localize("Queen", 'ranks'), localize("Hearts", 'suits_plural') } }
                end
            end,
            style_function = function(card, text, reminder_text, extra)
                if text then
                    if text.children[2] then
                        text.children[2].config.colour =
                        (card.ability.immutable.stage == 1 and (card.ability.immutable.completed.memory and G.C.GREEN or G.C.FILTER))
                        or (card.ability.immutable.stage == 2 and G.C.SGT_GOLDIATTENTION)
                        or G.C.UI.TEXT_INACTIVE
                    end
                    if text.children[4] then
                        text.children[4].config.colour =
                        (card.ability.immutable.stage == 1 and G.C.UI.TEXT_INACTIVE)
                        or (card.ability.immutable.stage == 2 and G.C.GREEN)
                        or G.C.UI.TEXT_INACTIVE
                    end
                    if text.children[6] then
                        text.children[6].config.colour = (G.GAME.story_mode and not card.ability.platinum_reflection) and G.C.CLEAR
                        or (not card.ability.platinum_reflection or Sagatro.event_check("ending_reached", nil, {contain = true}) or (card.ability.platinum_reflection
                        and (card.area.cards[Sagatro.get_pos(card)+1] or {config = {}}).config.center_key == "j_sgt_platinum")) and G.C.MULT
                        or G.C.CLEAR
                    end
                end
                return false
            end,
        }
    end,
}

SMODS.Joker{ -- Harpae (123)
    key = "harpae",
    name = "Harpae",
    artist_credits = {"amy", "huycorn"},
    atlas = "pocket_mirror",
    saga_group = "pocket_mirror",
    pools = { [SAGA_GROUP_POOL.pmirror] = true, [SAGA_GROUP_POOL.legend] = true },
    pos = { x = 0, y = 1 },
    soul_pos = { x = 2, y = 1, sgt_extra = { x = 1, y = 1, no_scale = true }, name_tag = { x = 3, y = 1 } },
    config = {immutable = {blindness = true, obedience_count = 0}, extra = {poker_hand = "High Card", xmult = 4}, shatters_on_destroy = true},
    attributes = {"xmult", "hand_type"},
    rarity = 4,
    cost = 20,
    blueprint_compat = true,
    demicoloncompat = true,
    eternal_compat = true,
    perishable_compat = true,
    set_ability = function(self, card, initial, delay_sprites)
        card.pending_poker_hand = true
    end,
    calculate = function(self, card, context)
        if G.GAME.story_mode and not context.blueprint and not context.retrigger_joker
        and not card.ability.platinum_reflection then
            if context.starting_shop then
                card.ability.immutable.appeared = nil
            end
            if context.before then
                if context.scoring_name == card.ability.extra.poker_hand then
                    card.ability.immutable.obedience_count = card.ability.immutable.obedience_count + 1
                    if card.ability.immutable.obedience_count >= 10 then
                        G.GAME.shelved_chains.end_of_round = "sgt_harpae_ending"
                    end
                    return {
                        message = localize("k_good_ex"),
                        colour = G.C.FILTER,
                        card = card,
                    }
                else
                    card.ability.immutable.blindness = nil
                    if card.ability.immutable.down then
                        card.ability.immutable.bad_end = true
                    end
                end
            end
            if context.after then
                local _poker_hands = {"Full House", "Flush", "Straight", "Three of a Kind", "Two Pair", "Pair", "High Card"}
                card.ability.extra.poker_hand = pseudorandom_element(_poker_hands, pseudoseed('moon_hairbrush'))
                card.ability.immutable.down = pseudorandom("harpae_down") < 0.25
                return {
                    message = localize(card.ability.extra.poker_hand, "poker_hands"),
                    colour = G.C.FILTER,
                    card = card,
                    extra = card.ability.immutable.down and {
                        message = localize("k_down_ex"),
                        colour = G.C.FILTER,
                    } or nil,
                }
            end
        elseif not card.ability.platinum_reflection or Sagatro.event_check("ending_reached", nil, {contain = true}) or (card.ability.platinum_reflection
        and (card.area.cards[Sagatro.get_pos(card)+1] or {config = {}}).config.center_key == "j_sgt_platinum") then
            if context.starting_shop then
                card.ability.immutable.appeared = nil
            end
            if context.individual and context.cardarea == G.play then
                if context.scoring_name == card.ability.extra.poker_hand then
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
            if context.after and not context.blueprint and not context.retrigger_joker then
                local _poker_hands = {}
                for k, v in pairs(G.GAME.hands) do
                    if SMODS.is_poker_hand_visible(k) then _poker_hands[#_poker_hands+1] = k end
                end
                card.ability.extra.poker_hand = pseudorandom_element(_poker_hands, pseudoseed('moon_hairbrush'))
                return {
                    message = localize(card.ability.extra.poker_hand, "poker_hands"),
                    colour = G.C.FILTER,
                    card = card,
                }
            end
        end
    end,
    add_to_deck = function(self, card, from_debuff)
        if G.GAME.story_mode and not from_debuff then
            G.E_MANAGER:add_event(Event({trigger = "after", delay = 0.06*G.SETTINGS.GAMESPEED, func = function()
                ease_background_colour_blind(G.STATE)
            return true end }))
        end
    end,
    remove_from_deck = function(self, card, from_debuff)
        if G.GAME.story_mode and not from_debuff then
            G.E_MANAGER:add_event(Event({trigger = "after", delay = 0.06*G.SETTINGS.GAMESPEED, func = function()
                ease_background_colour_blind(G.STATE)
            return true end }))
        end
    end,
    update = function(self, card, dt)
        if card.pending_poker_hand and card.area then
            card.pending_poker_hand = nil
            local _poker_hands = {}
            if G.GAME.story_mode or (G.STAGE == G.STAGES.MAIN_MENU and Sagatro.config.DisableOtherJokers) then
                card.ability.immutable.appeared = true
                -- Fixed list so that modded poker hands won't interfere with story mode\
                -- Also exclude harder hands for ease of access
                _poker_hands = {"Full House", "Flush", "Straight", "Three of a Kind", "Two Pair", "Pair", "High Card"}
            else
                for k, v in pairs(G.GAME.hands) do
                    if SMODS.is_poker_hand_visible(k) then _poker_hands[#_poker_hands+1] = k end
                end
            end
            card.ability.extra.poker_hand = pseudorandom_element(_poker_hands, pseudoseed((card.area and card.area.config.type == 'title') and 'false_harpae' or 'harpae'))
        end
        if G.GAME.story_mode and G.STAGE == G.STAGES.RUN and card.area == G.jokers then
            G.GAME.no_savebox = card.ability.immutable.appeared and not card.ability.platinum_reflection
        end
    end,
    in_pool = function(self, args)
        return not G.GAME.story_mode
    end,
    loc_vars = function(self, info_queue, card)
        local ret = {vars = {card.ability.extra.xmult, localize(card.ability.extra.poker_hand, 'poker_hands')}}
        if ((G.GAME.story_mode or card.displaying_save) or (G.STAGE == G.STAGES.MAIN_MENU and Sagatro.config.DisableOtherJokers)) and not card.ability.platinum_reflection then
            ret.key = self.key.."_storymode"
            ret.vars[1] = card.ability.immutable.obedience_count
            ret.vars.colours = {card.ability.immutable.obedience_count >= 10 and G.C.GREEN or G.C.FILTER,
            card.ability.immutable.down and G.C.RED or G.C.UI.TEXT_INACTIVE}
        end
        return ret
    end,
    set_badges = function(self, card, badges)
        badges[#badges+1] = create_badge(localize('ph_pmirror'), G.C.SGT_SAGADITION, G.C.WHITE, 1 )
    end,
    joker_display_def = function(JokerDisplay)
        return {
            text = {
                { ref_table = "card.joker_display_values", ref_value = "open_bracket", colour = G.C.UI.TEXT_INACTIVE },
                { ref_table = "card.joker_display_values", ref_value = "current_progress", colour = G.C.FILTER },
                { ref_table = "card.joker_display_values", ref_value = "slash", colour = G.C.UI.TEXT_INACTIVE },
                { ref_table = "card.joker_display_values", ref_value = "target_value", colour = G.C.UI.TEXT_INACTIVE },
                { ref_table = "card.joker_display_values", ref_value = "close_bracket", colour = G.C.UI.TEXT_INACTIVE },
                {
                    border_nodes = {
                        { ref_table = "card.joker_display_values", ref_value = "times" },
                        { ref_table = "card.joker_display_values", ref_value = "xmult", retrigger_type = "exp" }
                    },
                }
            },
            reminder_text = {
                { text = "(" },
                { ref_table = "card.joker_display_values", ref_value = "harpae_reminder", colour = G.C.FILTER },
                { text = ")" },
            },
            calc_function = function(card)
                card.joker_display_values.open_bracket = ""
                card.joker_display_values.close_bracket = ""
                card.joker_display_values.current_progress = ""
                card.joker_display_values.slash = ""
                card.joker_display_values.target_value = ""
                card.joker_display_values.times = ""
                card.joker_display_values.xmult = ""
                card.joker_display_values.harpae_reminder = localize(card.ability.extra.poker_hand, "poker_hands")
                if G.GAME.story_mode and not card.ability.platinum_reflection then
                    card.joker_display_values.open_bracket = " ("
                    card.joker_display_values.close_bracket = ") "
                    card.joker_display_values.current_progress = card.ability.immutable.obedience_count
                    card.joker_display_values.slash = "/"
                    card.joker_display_values.target_value = 10
                else
                    local text, _, scoring_hand = JokerDisplay.evaluate_hand()
                    local count = 0
                    if text == card.ability.extra.poker_hand then
                        for _, scoring_card in pairs(scoring_hand) do
                            count = count + 1
                        end
                    end
                    card.joker_display_values.times = "X"
                    card.joker_display_values.xmult = 1
                    if not card.ability.platinum_reflection or Sagatro.event_check("ending_reached", nil, {contain = true}) or (card.ability.platinum_reflection
                    and (card.area.cards[Sagatro.get_pos(card)+1] or {config = {}}).config.center_key == "j_sgt_platinum") then
                        card.joker_display_values.xmult = card.ability.extra.xmult ^ count
                    end
                end
            end,
            style_function = function(card, text, reminder_text, extra)
                if text then
                    if text.children[3] then
                        text.children[3].config.colour =
                        card.ability.immutable.down and G.C.RED
                        or G.C.UI.TEXT_INACTIVE
                    end
                    if text.children[6] then
                        text.children[6].config.colour = (G.GAME.story_mode and not card.ability.platinum_reflection) and G.C.CLEAR
                        or (not card.ability.platinum_reflection or Sagatro.event_check("ending_reached", nil, {contain = true}) or (card.ability.platinum_reflection
                        and (card.area.cards[Sagatro.get_pos(card)+1] or {config = {}}).config.center_key == "j_sgt_platinum")) and G.C.MULT
                        or G.C.CLEAR
                    end
                end
                return false
            end,
        }
    end,
}

SMODS.Joker{ -- Lisette (124)
    key = "lisette",
    name = "Lisette",
    artist_credits = {"amy", "huythekiller"},
    atlas = "pocket_mirror",
    saga_group = "pocket_mirror",
    pools = { [SAGA_GROUP_POOL.pmirror] = true, [SAGA_GROUP_POOL.legend] = true },
    pos = { x = 0, y = 2 },
    soul_pos = { x = 2, y = 2, sgt_extra = { x = 1, y = 2, no_scale = true }, name_tag = { x = 3, y = 2 } },
    config = {immutable = {dt = 0, random_interval = (120*3/135)}, extra = {xmult = 2.5, glass_odds_mod = 2}, shatters_on_destroy = true},
    attributes = {"xmult", "enhancements", "mod_chance"},
    rarity = 4,
    cost = 20,
    blueprint_compat = true,
    demicoloncompat = true,
    eternal_compat = true,
    perishable_compat = true,
    calculate = function(self, card, context)
        if G.GAME.story_mode and not card.ability.platinum_reflection then
            if Sagatro.event_check("dull_glass") then
                if context.repetition and context.cardarea == G.play then
                    if SMODS.has_enhancement(context.other_card, "m_sgt_mirror") then
                        return {
                            message = localize("k_again_ex"),
                            repetitions = 1,
                            card = card,
                        }
                    end
                end
            end
        elseif not card.ability.platinum_reflection or Sagatro.event_check("ending_reached", nil, {contain = true}) or (card.ability.platinum_reflection
        and (card.area.cards[Sagatro.get_pos(card)+1] or {config = {}}).config.center_key == "j_sgt_platinum") then
            if context.mod_probability and not context.blueprint then
                if context.trigger_obj and ((context.trigger_obj.is and context.trigger_obj:is(Card)
                and Sagatro.fragile_enhancement(context.trigger_obj)) or (context.trigger_obj.fake_card
                and table.contains({"m_glass", "m_sgt_nyx_glass", "m_sgt_omniscient"}, context.trigger_obj.fake_card))) then
                    return { denominator = context.denominator*card.ability.extra.glass_odds_mod }
                end
            end
            if context.individual and context.cardarea == G.play then
                if Sagatro.fragile_enhancement(context.other_card) then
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
        end
    end,
    update = function(self, card, dt)
        if G.STAGE == G.STAGES.RUN then
            if card.area and card.area == G.jokers then
                if Sagatro.event_check("lisette_chase") then
                    card.ability.immutable.dt = card.ability.immutable.dt + dt/G.SPEEDFACTOR
                    if card.ability.immutable.dt > (5/6) then
                        card.ability.immutable.dt = card.ability.immutable.dt - (5/6)
                        if not card.states.drag.is then
                            if G.STATE == G.STATES.HAND_PLAYED then
                                if Sagatro.get_pos(card) > 4 then
                                    if G.jokers.cards[Sagatro.get_pos(card)-1]
                                    and not G.jokers.cards[Sagatro.get_pos(card)-1].states.drag.is
                                    and G.jokers.cards[Sagatro.get_pos(card)-1].config.center_key ~= "j_sgt_lisette" then
                                        Sagatro.swap(card, "left")
                                    end
                                elseif Sagatro.get_pos(card) < 4 then
                                    if G.jokers.cards[Sagatro.get_pos(card)+1]
                                    and not G.jokers.cards[Sagatro.get_pos(card)+1].states.drag.is
                                    and G.jokers.cards[Sagatro.get_pos(card)+1].config.center_key ~= "j_sgt_lisette" then
                                        Sagatro.swap(card)
                                    end
                                end
                            elseif Sagatro.get_pos(card) > 2 then
                                if G.STATE ~= G.STATES.ROUND_EVAL and G.STATE ~= G.STATES.NEW_ROUND then
                                    if G.jokers.cards[Sagatro.get_pos(card)-1]
                                    and not G.jokers.cards[Sagatro.get_pos(card)-1].states.drag.is
                                    and G.jokers.cards[Sagatro.get_pos(card)-1].config.center_key ~= "j_sgt_lisette" then
                                        Sagatro.swap(card, "left")
                                    end
                                end
                            else
                                Sagatro.game_over("j_sgt_lisette")
                            end
                        end
                    end
                elseif Sagatro.event_check("dull_glass") and not card.executing_ending then
                    card.ability.immutable.dt = card.ability.immutable.dt + dt/G.SPEEDFACTOR
                    if card.ability.immutable.dt > card.ability.immutable.random_interval then
                        card.ability.immutable.dt = card.ability.immutable.dt - card.ability.immutable.random_interval
                        card.ability.immutable.random_interval = (120*3*pseudorandom("lisette_interval", 1, 2)/135)
                        if not card.states.drag.is then
                            if G.STATE ~= G.STATES.ROUND_EVAL and G.STATE ~= G.STATES.NEW_ROUND then
                                if math.abs(Sagatro.get_pos(card) - (Sagatro.get_pos(SMODS.find_card("j_sgt_goldia", true)[1] or {}) or 1)) > 1 then
                                    if Sagatro.get_pos(card) - (Sagatro.get_pos(SMODS.find_card("j_sgt_goldia", true)[1] or {}) or 1) > 0 then
                                        if G.jokers.cards[Sagatro.get_pos(card)-1]
                                        and not G.jokers.cards[Sagatro.get_pos(card)-1].states.drag.is
                                        and G.jokers.cards[Sagatro.get_pos(card)-1].config.center_key ~= "j_sgt_lisette" then
                                            Sagatro.swap(card, "left")
                                        end
                                    else
                                        if G.jokers.cards[Sagatro.get_pos(card)+1]
                                        and not G.jokers.cards[Sagatro.get_pos(card)+1].states.drag.is
                                        and G.jokers.cards[Sagatro.get_pos(card)+1].config.center_key ~= "j_sgt_lisette" then
                                            Sagatro.swap(card)
                                        end
                                    end
                                else
                                    Sagatro.game_over("j_sgt_lisette")
                                end
                            end
                        end
                    end
                else
                    card.ability.immutable.dt = 0
                end
            end
        end
    end,
    add_to_deck = function(self, card, from_debuff)
        if G.GAME.story_mode and not from_debuff then
            G.E_MANAGER:add_event(Event({trigger = "after", delay = 0.06*G.SETTINGS.GAMESPEED, func = function()
                ease_background_colour_blind(G.STATE)
            return true end }))
        end
    end,
    remove_from_deck = function(self, card, from_debuff)
        if G.GAME.story_mode and not from_debuff then
            G.E_MANAGER:add_event(Event({trigger = "after", delay = 0.06*G.SETTINGS.GAMESPEED, func = function()
                ease_background_colour_blind(G.STATE)
            return true end }))
        end
    end,
    in_pool = function(self, args)
        return not G.GAME.story_mode
    end,
    loc_vars = function(self, info_queue, card)
        local ret = {vars = {card.ability.extra.xmult, card.ability.extra.glass_odds_mod}}
        if ((G.GAME.story_mode or card.displaying_save) or (G.STAGE == G.STAGES.MAIN_MENU and Sagatro.config.DisableOtherJokers)) and not card.ability.platinum_reflection then
            ret.key = self.key.."_storymode"
            local goldia = SMODS.find_card("j_sgt_goldia", true)[1]
            if card.displaying_save then
                for _, v in ipairs((Sagatro.temp_areas or {jokers = {}}).jokers.cards or {}) do
                    if v.config.center_key == "j_sgt_goldia" then
                        goldia = v
                        break
                    end
                end
            end
            ret.vars = {localize{type = "name_text", set = "Joker",
            key = "j_sgt_goldia_stage_"..(goldia or {ability = {immutable = {stage = 0}}}).ability.immutable.stage}}
        else
            Sagatro.enh_group_info_queue(info_queue, Sagatro.fragile_enhancement_list)
        end
        return ret
    end,
    set_badges = function(self, card, badges)
        badges[#badges+1] = create_badge(localize('ph_pmirror'), G.C.SGT_SAGADITION, G.C.WHITE, 1 )
    end,
    joker_display_def = function(JokerDisplay)
        return {
            text = {
                { ref_table = "card.joker_display_values", ref_value = "open_bracket", colour = G.C.UI.TEXT_INACTIVE },
                { ref_table = "card.joker_display_values", ref_value = "current_progress", colour = G.C.UI.TEXT_INACTIVE },
                { ref_table = "card.joker_display_values", ref_value = "slash", colour = G.C.UI.TEXT_INACTIVE },
                { ref_table = "card.joker_display_values", ref_value = "target_value", colour = G.C.UI.TEXT_INACTIVE },
                { ref_table = "card.joker_display_values", ref_value = "close_bracket", colour = G.C.UI.TEXT_INACTIVE },
                {
                    border_nodes = {
                        { ref_table = "card.joker_display_values", ref_value = "times" },
                        { ref_table = "card.joker_display_values", ref_value = "xmult", retrigger_type = "exp" }
                    },
                }
            },
            reminder_text = {
                { text = "(" },
                { ref_table = "card.joker_display_values", ref_value = "lisette_reminder", colour = G.C.FILTER },
                { text = ")" },
            },
            calc_function = function(card)
                card.joker_display_values.open_bracket = ""
                card.joker_display_values.close_bracket = ""
                card.joker_display_values.current_progress = ""
                card.joker_display_values.slash = ""
                card.joker_display_values.target_value = ""
                card.joker_display_values.times = ""
                card.joker_display_values.xmult = ""
                card.joker_display_values.lisette_reminder = ""
                if G.GAME.story_mode and not card.ability.platinum_reflection then
                    card.joker_display_values.open_bracket = " ("
                    card.joker_display_values.close_bracket = ") "
                    card.joker_display_values.current_progress = 0
                    card.joker_display_values.slash = "/"
                    card.joker_display_values.target_value = 0
                else
                    local text, _, scoring_hand = JokerDisplay.evaluate_hand()
                    local count = 0
                    if text ~= 'Unknown' then
                        for _, scoring_card in pairs(scoring_hand) do
                            if Sagatro.fragile_enhancement(scoring_card) then
                                count = count + 1
                            end
                        end
                    end
                    card.joker_display_values.times = "X"
                    card.joker_display_values.xmult = 1
                    if not card.ability.platinum_reflection or Sagatro.event_check("ending_reached", nil, {contain = true}) or (card.ability.platinum_reflection
                    and (card.area.cards[Sagatro.get_pos(card)+1] or {config = {}}).config.center_key == "j_sgt_platinum") then
                        card.joker_display_values.xmult = card.ability.extra.xmult ^ count
                    end
                    card.joker_display_values.lisette_reminder = localize{type = 'name_text', set = "Enhanced", key = "m_glass", nodes = {}}
                end
            end,
            style_function = function(card, text, reminder_text, extra)
                if text then
                    if text.children[6] then
                        text.children[6].config.colour = (G.GAME.story_mode and not card.ability.platinum_reflection) and G.C.CLEAR
                        or (not card.ability.platinum_reflection or Sagatro.event_check("ending_reached", nil, {contain = true}) or (card.ability.platinum_reflection
                        and (card.area.cards[Sagatro.get_pos(card)+1] or {config = {}}).config.center_key == "j_sgt_platinum")) and G.C.MULT
                        or G.C.CLEAR
                    end
                end
                return false
            end,
        }
    end,
}

SMODS.Joker{ -- Enjel (125)
    key = "enjel",
    name = "Enjel",
    artist_credits = {"amy", "huythekiller"},
    atlas = "pocket_mirror",
    saga_group = "pocket_mirror",
    pools = { [SAGA_GROUP_POOL.pmirror] = true, [SAGA_GROUP_POOL.legend] = true },
    pos = { x = 0, y = 3 },
    soul_pos = { x = 2, y = 3, sgt_extra = { x = 1, y = 3, no_scale = true }, name_tag = { x = 3, y = 3 } },
    config = {immutable = {dt = 0}, extra = {chips = 25, chip_xmod = 2}, shatters_on_destroy = true},
    attributes = {"chips", "scaling"},
    rarity = 4,
    cost = 20,
    blueprint_compat = true,
    demicoloncompat = true,
    eternal_compat = true,
    perishable_compat = true,
    set_ability = function(self, card, initial, delay_sprites)
        card.ability.extra.chips =
        card.ability.extra.chips*math.floor(2^(G.GAME.round_resets.ante - 1 + (G.GAME.ante_reduced or 0)))
    end,
    calculate = function(self, card, context)
        if G.GAME.story_mode and not context.blueprint and not context.retrigger_joker
        and not card.ability.platinum_reflection then
        elseif not card.ability.platinum_reflection or Sagatro.event_check("ending_reached", nil, {contain = true}) or (card.ability.platinum_reflection
        and (card.area.cards[Sagatro.get_pos(card)+1] or {config = {}}).config.center_key == "j_sgt_platinum") then
            if context.ante_change and context.ante_end
            and not context.blueprint and not context.retrigger_joker then
                SMODS.scale_card(card, {
                    ref_table = card.ability.extra,
                    ref_value = "chips",
                    scalar_value = "chip_xmod",
                    operation = function(ref_table, ref_value, initial, scaling)
                        ref_table[ref_value] = initial * scaling
                    end,
                    no_message = true
                })
                return nil, true
            end
            if context.joker_main or context.forcetrigger then
                if context.forcetrigger then
                    SMODS.scale_card(card, {
                        ref_table = card.ability.extra,
                        ref_value = "chips",
                        scalar_value = "chip_xmod",
                        operation = function(ref_table, ref_value, initial, scaling)
                            ref_table[ref_value] = initial * scaling
                        end,
                        no_message = true
                    })
                end
                return {
                    chip_mod = card.ability.extra.chips,
                    message = localize{type = 'variable', key = 'a_chips', vars = {card.ability.extra.chips}}
                }
            end
        end
    end,
    add_to_deck = function(self, card, from_debuff)
        if G.GAME.story_mode and not from_debuff then
            G.E_MANAGER:add_event(Event({trigger = "after", delay = 0.06*G.SETTINGS.GAMESPEED, func = function()
                ease_background_colour_blind(G.STATE)
            return true end }))
        end
    end,
    update = function(self, card, dt)
        if G.STAGE == G.STAGES.RUN then
            if card.area and card.area == G.jokers then
                if Sagatro.event_check("pocket_mirror_chase") then
                    G.GAME.pm_chase = G.GAME.pm_chase or {}
                    G.GAME.pm_chase.enjel_pos = Sagatro.get_pos(card)
                    if (G.STATE == G.STATES.SELECTING_HAND or G.STATE == G.STATES.HAND_PLAYED or (G.STATE == G.STATES.PLAY_TAROT and G.TAROT_INTERRUPT == G.STATES.SELECTING_HAND)) then
                        card.ability.immutable.dt = card.ability.immutable.dt + dt/G.SPEEDFACTOR
                        if card.ability.immutable.dt > (120/170) then
                            card.ability.immutable.dt = card.ability.immutable.dt - (120/170)
                            if not card.states.drag.is and G.jokers.cards[Sagatro.get_pos(card)+1]
                            and not G.jokers.cards[Sagatro.get_pos(card)+1].states.drag.is
                            and G.jokers.cards[Sagatro.get_pos(card)+1].config.center_key ~= "j_sgt_goldia" then
                                Sagatro.swap(card)
                            end
                        end
                    else
                        card.ability.immutable.dt = 0
                    end
                elseif Sagatro.event_check("enjel_chase") then
                    if (G.STATE == G.STATES.SELECTING_HAND or G.STATE == G.STATES.HAND_PLAYED or (G.STATE == G.STATES.PLAY_TAROT and G.TAROT_INTERRUPT == G.STATES.SELECTING_HAND)) then
                        card.ability.immutable.dt = card.ability.immutable.dt + dt/G.SPEEDFACTOR
                        if card.ability.immutable.dt > (120/170) then
                            card.ability.immutable.dt = card.ability.immutable.dt - (120/170)
                            if not card.states.drag.is and G.jokers.cards[Sagatro.get_pos(card)+1]
                            and not G.jokers.cards[Sagatro.get_pos(card)+1].states.drag.is
                            and G.jokers.cards[Sagatro.get_pos(card)+1].config.center_key ~= "j_sgt_goldia"
                            and (not G.jokers.cards[Sagatro.get_pos(card)+2]
                            or G.jokers.cards[Sagatro.get_pos(card)+2].config.center_key ~= "j_sgt_goldia") then
                                Sagatro.swap(card)
                            end
                        end
                    else
                        card.ability.immutable.dt = 0
                    end
                end
            end
        end
    end,
    in_pool = function(self, args)
        return not G.GAME.story_mode
    end,
    loc_vars = function(self, info_queue, card)
        local ret = {vars = {number_format(card.ability.extra.chips, 1000000), card.ability.extra.chip_xmod}}
        if ((G.GAME.story_mode or card.displaying_save) or (G.STAGE == G.STAGES.MAIN_MENU and Sagatro.config.DisableOtherJokers)) and not card.ability.platinum_reflection then
            ret.key = self.key.."_storymode"
        end
        return ret
    end,
    set_badges = function(self, card, badges)
        badges[#badges+1] = create_badge(localize('ph_pmirror'), G.C.SGT_SAGADITION, G.C.WHITE, 1 )
    end,
    joker_display_def = function(JokerDisplay)
        return {
            text = {
                { ref_table = "card.joker_display_values", ref_value = "open_bracket", colour = G.C.UI.TEXT_INACTIVE },
                { ref_table = "card.joker_display_values", ref_value = "current_progress", colour = G.C.UI.TEXT_INACTIVE },
                { ref_table = "card.joker_display_values", ref_value = "slash", colour = G.C.UI.TEXT_INACTIVE },
                { ref_table = "card.joker_display_values", ref_value = "target_value", colour = G.C.UI.TEXT_INACTIVE },
                { ref_table = "card.joker_display_values", ref_value = "close_bracket", colour = G.C.UI.TEXT_INACTIVE },
                { ref_table = "card.joker_display_values", ref_value = "plus" },
                { ref_table = "card.joker_display_values", ref_value = "chips", retrigger_type = "mult" }
            },
            calc_function = function(card)
                card.joker_display_values.open_bracket = ""
                card.joker_display_values.close_bracket = ""
                card.joker_display_values.current_progress = ""
                card.joker_display_values.slash = ""
                card.joker_display_values.target_value = ""
                card.joker_display_values.plus = ""
                card.joker_display_values.chips = ""
                if G.GAME.story_mode and not card.ability.platinum_reflection then
                    card.joker_display_values.open_bracket = "("
                    card.joker_display_values.close_bracket = ")"
                    card.joker_display_values.current_progress = 0
                    card.joker_display_values.slash = "/"
                    card.joker_display_values.target_value = 0
                else
                    card.joker_display_values.plus = "+"
                    card.joker_display_values.chips = 0
                    if not card.ability.platinum_reflection or Sagatro.event_check("ending_reached", nil, {contain = true}) or (card.ability.platinum_reflection
                    and (card.area.cards[Sagatro.get_pos(card)+1] or {config = {}}).config.center_key == "j_sgt_platinum") then
                        card.joker_display_values.chips = card.ability.extra.chips
                    end
                end
            end,
            style_function = function(card, text, reminder_text, extra)
                if text then
                    if text.children[6] then
                        text.children[6].config.colour = (G.GAME.story_mode and not card.ability.platinum_reflection) and G.C.CLEAR
                        or (not card.ability.platinum_reflection or Sagatro.event_check("ending_reached", nil, {contain = true}) or (card.ability.platinum_reflection
                        and (card.area.cards[Sagatro.get_pos(card)+1] or {config = {}}).config.center_key == "j_sgt_platinum")) and G.C.CHIPS
                        or G.C.CLEAR
                    end
                    if text.children[7] then
                        text.children[7].config.colour = (G.GAME.story_mode and not card.ability.platinum_reflection) and G.C.CLEAR
                        or (not card.ability.platinum_reflection or Sagatro.event_check("ending_reached", nil, {contain = true}) or (card.ability.platinum_reflection
                        and (card.area.cards[Sagatro.get_pos(card)+1] or {config = {}}).config.center_key == "j_sgt_platinum")) and G.C.CHIPS
                        or G.C.CLEAR
                    end
                end
                return false
            end,
        }
    end,
}

SMODS.Joker{ -- Pocket Mirror (126)
    key = "pocket_mirror",
    name = "Pocket Mirror",
    artist_credits = {"huycorn"},
    atlas = "pocket_mirror",
    saga_group = "pocket_mirror",
    pools = { [SAGA_GROUP_POOL.pmirror] = true },
    pos = { x = 4, y = 0 },
    soul_pos = { x = 5, y = 4 },
    config = {shatters_on_destroy = true},
    attributes = {"retrigger", "joker"},
    rarity = "sgt_obscure",
    cost = 16,
    blueprint_compat = true,
    demicoloncompat = false,
    eternal_compat = true,
    perishable_compat = true,
    calculate = function(self, card, context)
        if context.retrigger_joker_check and not context.retrigger_joker then
            if card.area and card.area == context.other_card.area then
                local pos, other_pos = Sagatro.get_pos(card), Sagatro.get_pos(context.other_card)
                if math.abs(pos - other_pos) == 1 then
                    return {
                        message = localize("k_again_ex"),
                        repetitions = 1,
                        card = card,
                    }
                end
            end
        end
        if context.end_of_round and not context.game_over and context.main_eval
        and not context.blueprint and not context.retrigger_joker then
            local goldia = SMODS.find_card("j_sgt_goldia", true)[1]
            if goldia then
                local pos, other_pos = Sagatro.get_pos(card), Sagatro.get_pos(goldia)
                if math.abs(pos - other_pos) ~= 1 and not card.shattered and not Sagatro.event_check("ending_reached", nil, {contain = true}) then
                    card.shattered = true
                    G.GAME.sgt_no_saving = true
                    G.E_MANAGER:add_event(Event({func = function()
                        card:shatter()
                    return true end}))
                end
            end
        end
    end,
    add_to_deck = function(self, card, from_debuff)
        if G.GAME.story_mode and not from_debuff then
            Sagatro.progress_storyline("the_pocket_mirror", "finish", self.saga_group)
            Sagatro.progress_storyline("knife_and_fork", "add", self.saga_group)
            table.insert(G.GAME.regalia_list, card.config.center_key)
        end
    end,
    remove_from_deck = function(self, card, from_debuff)
        if G.GAME.story_mode and not from_debuff and not Sagatro.event_check("goldia_transformation") then
            local goldia = SMODS.find_card("j_sgt_goldia", true)[1]
            if goldia and not goldia.shattered then
                goldia.shattered = true
                G.E_MANAGER:add_event(Event({trigger = "after", delay = 0.2*G.SETTINGS.GAMESPEED, func = function()
                    goldia:shatter()
                return true end}))
            end
        end
    end,
    in_pool = function(self, args)
        return not G.GAME.story_mode
    end,
    loc_vars = function(self, info_queue, card)
        local ret = {vars = {colours = {G.C.GOLD}}}
        if G.GAME.story_mode or (G.STAGE == G.STAGES.MAIN_MENU and Sagatro.config.DisableOtherJokers) or card.displaying_save then
            ret.key = self.key.."_storymode"
            local goldia = SMODS.find_card("j_sgt_goldia", true)[1]
            if card.displaying_save then
                for _, v in ipairs((Sagatro.temp_areas or {jokers = {}}).jokers.cards or {}) do
                    if v.config.center_key == "j_sgt_goldia" then
                        goldia = v
                        break
                    end
                end
            end
            if not Sagatro.event_check("ending_reached", nil, {contain = true}) then
                info_queue[#info_queue+1] = {set = "Other", key = "sgt_pocket_mirror", specific_vars = {
                    localize{type = "name_text", set = "Joker",
                    key = "j_sgt_goldia_stage_"..(goldia and goldia.ability.immutable.stage or 0)}
                }}
            end
        end
        return ret
    end,
    set_badges = function(self, card, badges)
        badges[#badges+1] = create_badge(localize('ph_pmirror'), G.C.SGT_SAGADITION, G.C.WHITE, 1 )
    end,
    joker_display_def = function(JokerDisplay)
        return {
            retrigger_joker_function = function(card, retrigger_joker)
                if not retrigger_joker:can_calculate() then
                    return 0
                end
                return (card == retrigger_joker.area.cards[Sagatro.get_pos(retrigger_joker)-1]
                or card == retrigger_joker.area.cards[Sagatro.get_pos(retrigger_joker)+1])
                and 1 or 0
            end,
        }
    end,
}

SMODS.Joker{ -- Rosen Glöckchen (127)
    key = "rose_bell",
    name = "Rosen Glöckchen",
    artist_credits = {"huycorn"},
    atlas = "pocket_mirror",
    saga_group = "pocket_mirror",
    pools = { [SAGA_GROUP_POOL.pmirror] = true },
    pos = { x = 4, y = 0 },
    soul_pos = { x = 5, y = 0 },
    config = {extra = {xmult = 1, xmult_mod = 0.25}, shatters_on_destroy = true},
    attributes = {"xmult", "scaling", "rank", "queen", "suit", "hearts"},
    rarity = 3,
    cost = 8,
    blueprint_compat = true,
    demicoloncompat = true,
    eternal_compat = true,
    perishable_compat = false,
    calculate = function(self, card, context)
        if context.individual and context.cardarea == G.play and not context.blueprint then
            if context.other_card:get_id() == 12 and context.other_card:is_suit("Hearts") then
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
                xmult = card.ability.extra.xmult,
            }
        end
    end,
    add_to_deck = function(self, card, from_debuff)
        if G.GAME.story_mode and not from_debuff then
            table.insert(G.GAME.regalia_list, card.config.center_key)
        end
    end,
    remove_from_deck = function(self, card, from_debuff)
        if G.GAME.story_mode and not from_debuff and not Sagatro.event_check("goldia_transformation") then
            local pmirror = SMODS.find_card("j_sgt_pocket_mirror", true)[1]
            if pmirror and not pmirror.shattered then
                pmirror.shattered = true
                G.GAME.sgt_no_saving = true
                G.E_MANAGER:add_event(Event({trigger = "after", delay = 0.2*G.SETTINGS.GAMESPEED, func = function()
                    for _, regalia in ipairs{"j_sgt_knife_fork", "j_sgt_rose_bell", "j_sgt_moon_hairbrush", "j_sgt_snow_scissors", "j_sgt_angel_scythe"} do
                        regalia = SMODS.find_card(regalia, true)[1]
                        if regalia and not regalia.shattered then
                            regalia:shatter()
                        end
                    end
                    pmirror:shatter()
                return true end}))
            end
        end
    end,
    in_pool = function(self, args)
        return not G.GAME.story_mode
    end,
    loc_vars = function(self, info_queue, card)
        local ret = {vars = {card.ability.extra.xmult, card.ability.extra.xmult_mod, colours = {G.C.GOLD}}}
        if G.GAME.story_mode or (G.STAGE == G.STAGES.MAIN_MENU and Sagatro.config.DisableOtherJokers) or card.displaying_save then
            ret.key = self.key.."_storymode"
        end
        return ret
    end,
    set_badges = function(self, card, badges)
        badges[#badges+1] = create_badge(localize('ph_pmirror'), G.C.SGT_SAGADITION, G.C.WHITE, 1 )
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
            reminder_text = {
                { text = "(" },
                { ref_table = "card.joker_display_values", ref_value = "bell_card", colour = G.C.FILTER },
                { text = ")" },
            },
            calc_function = function(card)
                card.joker_display_values.bell_card = localize { type = 'variable', key = "jdis_rank_of_suit", vars = {localize("Queen", 'ranks'), localize("Hearts", 'suits_plural') } }
                card.joker_display_values.xmult = card:can_calculate()
                and card.ability.extra.xmult or 1
            end,
        }
    end,
}

SMODS.Joker{ -- Haarbürste des Mondes (128)
    key = "moon_hairbrush",
    name = "Haarbürste des Mondes",
    artist_credits = {"huycorn"},
    atlas = "pocket_mirror",
    saga_group = "pocket_mirror",
    pools = { [SAGA_GROUP_POOL.pmirror] = true },
    pos = { x = 4, y = 0 },
    soul_pos = { x = 5, y = 1 },
    config = {extra = {poker_hand = "High Card", xmult = 4}, shatters_on_destroy = true},
    attributes = {"xmult", "hand_type"},
    rarity = 2,
    cost = 7,
    blueprint_compat = true,
    demicoloncompat = true,
    eternal_compat = true,
    perishable_compat = true,
    set_ability = function(self, card, initial, delay_sprites)
        card.pending_poker_hand = true
    end,
    update = function(self, card, dt)
        if card.pending_poker_hand and card.area then
            card.pending_poker_hand = nil
            local _poker_hands = {}
            if G.GAME.story_mode or (G.STAGE == G.STAGES.MAIN_MENU and Sagatro.config.DisableOtherJokers) then
                -- Fixed list so that modded poker hands won't interfere with story mode\
                -- Also exclude harder hands for ease of access
                _poker_hands = {"Full House", "Flush", "Straight", "Three of a Kind", "Two Pair", "Pair", "High Card"}
            else
                for k, v in pairs(G.GAME.hands) do
                    if SMODS.is_poker_hand_visible(k) then _poker_hands[#_poker_hands+1] = k end
                end
            end
            card.ability.extra.poker_hand = pseudorandom_element(_poker_hands, pseudoseed((card.area and card.area.config.type == 'title') and 'false_moon_hairbrush' or 'moon_hairbrush'))
        end
    end,
    calculate = function(self, card, context)
        if (context.joker_main and context.scoring_name == card.ability.extra.poker_hand) or context.forcetrigger then
            return {
                xmult = card.ability.extra.xmult,
            }
        end
        if context.after and not context.blueprint and not context.retrigger_joker then
            local _poker_hands = {}
            if G.GAME.story_mode then
                _poker_hands = {"Full House", "Flush", "Straight", "Three of a Kind", "Two Pair", "Pair", "High Card"}
            else
                for k, v in pairs(G.GAME.hands) do
                    if SMODS.is_poker_hand_visible(k) then _poker_hands[#_poker_hands+1] = k end
                end
            end
            card.ability.extra.poker_hand = pseudorandom_element(_poker_hands, pseudoseed('moon_hairbrush'))
            return {
                message = localize(card.ability.extra.poker_hand, "poker_hands"),
                colour = G.C.FILTER,
                card = card,
            }
        end
    end,
    add_to_deck = function(self, card, from_debuff)
        if G.GAME.story_mode and not from_debuff then
            table.insert(G.GAME.regalia_list, card.config.center_key)
        end
    end,
    remove_from_deck = function(self, card, from_debuff)
        if G.GAME.story_mode and not from_debuff and not Sagatro.event_check("goldia_transformation") then
            local pmirror = SMODS.find_card("j_sgt_pocket_mirror", true)[1]
            if pmirror and not pmirror.shattered then
                pmirror.shattered = true
                G.GAME.sgt_no_saving = true
                G.E_MANAGER:add_event(Event({trigger = "after", delay = 0.2*G.SETTINGS.GAMESPEED, func = function()
                    for _, regalia in ipairs{"j_sgt_knife_fork", "j_sgt_rose_bell", "j_sgt_moon_hairbrush", "j_sgt_snow_scissors", "j_sgt_angel_scythe"} do
                        regalia = SMODS.find_card(regalia, true)[1]
                        if regalia and not regalia.shattered then
                            regalia:shatter()
                        end
                    end
                    pmirror:shatter()
                return true end}))
            end
        end
    end,
    in_pool = function(self, args)
        return not G.GAME.story_mode
    end,
    loc_vars = function(self, info_queue, card)
        local ret = {vars = {card.ability.extra.xmult, localize(card.ability.extra.poker_hand, 'poker_hands'), colours = {G.C.GOLD}}}
        if G.GAME.story_mode or (G.STAGE == G.STAGES.MAIN_MENU and Sagatro.config.DisableOtherJokers) or card.displaying_save then
            ret.key = self.key.."_storymode"
        end
        return ret
    end,
    set_badges = function(self, card, badges)
        badges[#badges+1] = create_badge(localize('ph_pmirror'), G.C.SGT_SAGADITION, G.C.WHITE, 1 )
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
            reminder_text = {
                { text = "(" },
                { ref_table = "card.joker_display_values", ref_value = "poker_hand", colour = G.C.ORANGE },
                { text = ")" },
            },
            calc_function = function(card)
                card.joker_display_values.poker_hand = localize(card.ability.extra.poker_hand, 'poker_hands')
                card.joker_display_values.is_poker_hand = false
                local text, _, _ = JokerDisplay.evaluate_hand()
                if text == card.ability.extra.poker_hand then
                    card.joker_display_values.is_poker_hand = true
                end
                card.joker_display_values.xmult = card:can_calculate()
                and card.joker_display_values.is_poker_hand and card.ability.extra.xmult or 1
            end,
        }
    end,
}

SMODS.Joker{ -- Schnee Schere (129)
    key = "snow_scissors",
    name = "Schnee Schere",
    artist_credits = {"huycorn"},
    atlas = "pocket_mirror",
    saga_group = "pocket_mirror",
    pools = { [SAGA_GROUP_POOL.pmirror] = true },
    pos = { x = 4, y = 0 },
    soul_pos = { x = 5, y = 2 },
    config = {extra = {xmult = 1.5}, shatters_on_destroy = true},
    attributes = {"xmult", "enhancements"},
    rarity = 3,
    cost = 9,
    blueprint_compat = true,
    demicoloncompat = true,
    eternal_compat = true,
    perishable_compat = true,
    calculate = function(self, card, context)
        if context.individual and context.cardarea == G.play then
            if Sagatro.fragile_enhancement(context.other_card) then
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
        if G.GAME.story_mode and not from_debuff then
            table.insert(G.GAME.regalia_list, card.config.center_key)
        end
    end,
    remove_from_deck = function(self, card, from_debuff)
        if G.GAME.story_mode and not from_debuff and not Sagatro.event_check("goldia_transformation") then
            local pmirror = SMODS.find_card("j_sgt_pocket_mirror", true)[1]
            if pmirror and not pmirror.shattered then
                pmirror.shattered = true
                G.GAME.sgt_no_saving = true
                G.E_MANAGER:add_event(Event({trigger = "after", delay = 0.2*G.SETTINGS.GAMESPEED, func = function()
                    for _, regalia in ipairs{"j_sgt_knife_fork", "j_sgt_rose_bell", "j_sgt_moon_hairbrush", "j_sgt_snow_scissors", "j_sgt_angel_scythe"} do
                        regalia = SMODS.find_card(regalia, true)[1]
                        if regalia and not regalia.shattered then
                            regalia:shatter()
                        end
                    end
                    pmirror:shatter()
                return true end}))
            end
        end
    end,
    in_pool = function(self, args)
        return not G.GAME.story_mode
    end,
    loc_vars = function(self, info_queue, card)
        Sagatro.enh_group_info_queue(info_queue, Sagatro.fragile_enhancement_list)
        local ret = {vars = {card.ability.extra.xmult, colours = {G.C.GOLD}}}
        if G.GAME.story_mode or (G.STAGE == G.STAGES.MAIN_MENU and Sagatro.config.DisableOtherJokers) or card.displaying_save then
            ret.key = self.key.."_storymode"
        end
        return ret
    end,
    set_badges = function(self, card, badges)
        badges[#badges+1] = create_badge(localize('ph_pmirror'), G.C.SGT_SAGADITION, G.C.WHITE, 1 )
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
                { ref_table = "card.joker_display_values", ref_value = "localized_text",  colour = G.C.ORANGE },
                { text = ")" },
            },
            calc_function = function(card)
                local count = 0
                local text, _, scoring_hand = JokerDisplay.evaluate_hand()
                if text ~= 'Unknown' then
                    for _, scoring_card in pairs(scoring_hand) do
                        if Sagatro.fragile_enhancement(scoring_card) then
                            count = count + JokerDisplay.calculate_card_triggers(scoring_card, scoring_hand)
                        end
                    end
                end
                card.joker_display_values.xmult = card:can_calculate() and card.ability.extra.xmult ^ count or 1
                card.joker_display_values.localized_text = localize{type = 'name_text', set = "Enhanced", key = "m_glass", nodes = {}}
            end
        }
    end,
}

SMODS.Joker{ -- Engelssense (130)
    key = "angel_scythe",
    name = "Engelssense",
    artist_credits = {"huycorn"},
    atlas = "pocket_mirror",
    saga_group = "pocket_mirror",
    pools = { [SAGA_GROUP_POOL.pmirror] = true },
    pos = { x = 4, y = 0 },
    soul_pos = { x = 5, y = 3 },
    config = {extra = {xchip = 1, xchip_mod = 0.15}, shatters_on_destroy = true},
    attributes = {"xchips", "scaling"},
    rarity = 2,
    cost = 6,
    blueprint_compat = true,
    demicoloncompat = true,
    eternal_compat = true,
    perishable_compat = false,
    calculate = function(self, card, context)
        if context.end_of_round and not context.game_over and context.main_eval then
            SMODS.scale_card(card, {
                ref_table = card.ability.extra,
                ref_value = "xchip",
                scalar_value = "xchip_mod",
                scaling_message = {
                    message = localize('k_upgrade_ex'),
                    colour = G.C.FILTER,
                    card = card,
                }
            })
            return nil, true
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
                xchips = card.ability.extra.xchip,
            }
        end
    end,
    add_to_deck = function(self, card, from_debuff)
        if G.GAME.story_mode and not from_debuff then
            table.insert(G.GAME.regalia_list, card.config.center_key)
        end
    end,
    remove_from_deck = function(self, card, from_debuff)
        if G.GAME.story_mode and not from_debuff and not Sagatro.event_check("goldia_transformation") then
            local pmirror = SMODS.find_card("j_sgt_pocket_mirror", true)[1]
            if pmirror and not pmirror.shattered then
                pmirror.shattered = true
                G.GAME.sgt_no_saving = true
                G.E_MANAGER:add_event(Event({trigger = "after", delay = 0.2*G.SETTINGS.GAMESPEED, func = function()
                    for _, regalia in ipairs{"j_sgt_knife_fork", "j_sgt_rose_bell", "j_sgt_moon_hairbrush", "j_sgt_snow_scissors", "j_sgt_angel_scythe"} do
                        regalia = SMODS.find_card(regalia, true)[1]
                        if regalia and not regalia.shattered then
                            regalia:shatter()
                        end
                    end
                    pmirror:shatter()
                return true end}))
            end
        end
    end,
    in_pool = function(self, args)
        return not G.GAME.story_mode
    end,
    loc_vars = function(self, info_queue, card)
        local ret = {vars = {card.ability.extra.xchip, card.ability.extra.xchip_mod, colours = {G.C.GOLD}}}
        if G.GAME.story_mode or (G.STAGE == G.STAGES.MAIN_MENU and Sagatro.config.DisableOtherJokers) or card.displaying_save then
            ret.key = self.key.."_storymode"
        end
        return ret
    end,
    set_badges = function(self, card, badges)
        badges[#badges+1] = create_badge(localize('ph_pmirror'), G.C.SGT_SAGADITION, G.C.WHITE, 1 )
    end,
    joker_display_def = function(JokerDisplay)
        return {
            text = {
                {
                    border_nodes = {
                        { text = "X" },
                        { ref_table = "card.joker_display_values", ref_value = "xchips", retrigger_type = "exp" }
                    },
                    border_colour = G.C.CHIPS
                }
            },
            calc_function = function(card)
                card.joker_display_values.xchips = card:can_calculate() and card.ability.extra.xchip or 1
            end,
        }
    end,
}

SMODS.Joker{ -- Egliette (131)
    key = "egliette",
    name = "Egliette",
    artist_credits = {"amy", "huythekiller"},
    atlas = "pocket_mirror",
    saga_group = "pocket_mirror",
    pools = { [SAGA_GROUP_POOL.pmirror] = true },
    pos = { x = 5, y = 6 },
    config = {extra = {retriggers = 6}},
    attributes = {"retrigger", "rank", "queen"},
    rarity = "sgt_obscure",
    cost = 12,
    blueprint_compat = true,
    demicoloncompat = false,
    eternal_compat = true,
    perishable_compat = true,
    calculate = function(self, card, context)
        if G.GAME.story_mode then
            if context.setting_blind and not card.getting_sliced
            and not context.blueprint and not context.retrigger_joker and G.GAME.pm_mirrorworld
            and Sagatro.event_check("conditional_game_over", false) then
                Sagatro.progress_storyline("conditional_game_over", "force_add", "pocket_mirror")
            end
            if context.end_of_round and not context.game_over and context.main_eval
            and not context.blueprint and not context.retrigger_joker then
                Sagatro.progress_storyline("pm_mirrorworld", "force_finish", self.saga_group)
                Sagatro.progress_chart(100, true)
                Sagatro.self_destruct(card)
                return {
                    message = localize("k_poof_ex"),
                    colour = G.C.FILTER
                }
            end
        else
            if context.repetition and context.cardarea == G.play then
                if context.other_card:get_id() == 12 then
                    return {
                        message = localize("k_again_ex"),
                        repetitions = card.ability.extra.retriggers,
                        card = card,
                    }
                end
            end
        end
    end,
    in_pool = function(self, args)
        return not G.GAME.story_mode
    end,
    loc_vars = function(self, info_queue, card)
        local ret = {vars = {card.ability.extra.retriggers}}
        if G.GAME.story_mode or (G.STAGE == G.STAGES.MAIN_MENU and Sagatro.config.DisableOtherJokers) or card.displaying_save then
            ret.key = self.key.."_storymode"
        end
        return ret
    end,
    set_badges = function(self, card, badges)
        badges[#badges+1] = create_badge(localize('ph_pmirror'), G.C.SGT_SAGADITION, G.C.WHITE, 1 )
    end,
    joker_display_def = function(JokerDisplay)
        return {
            retrigger_function = function(playing_card, scoring_hand, held_in_hand, joker_card)
                if not joker_card:can_calculate() then return 0 end
                if held_in_hand then return 0 end
                return not G.GAME.story_mode and playing_card:get_id() == 12 and
                joker_card.ability.extra.retriggers * JokerDisplay.calculate_joker_triggers(joker_card) or 0
            end,
        }
    end,
}

SMODS.Joker{ -- Messer And Gabel (132)
    key = "knife_fork",
    name = "Messer And Gabel",
    artist_credits = {"huycorn"},
    atlas = "pocket_mirror",
    saga_group = "pocket_mirror",
    pools = { [SAGA_GROUP_POOL.pmirror] = true },
    pos = { x = 4, y = 0 },
    soul_pos = { x = 5, y = 5 },
    config = {extra = {retriggers = 2}, shatters_on_destroy = true},
    attributes = {"retrigger", "rank", "queen"},
    rarity = 2,
    cost = 6,
    blueprint_compat = true,
    demicoloncompat = false,
    eternal_compat = true,
    perishable_compat = true,
    calculate = function(self, card, context)
        if context.repetition and context.cardarea == G.play then
            if context.other_card:get_id() == 12 then
                return {
                    message = localize("k_again_ex"),
                    repetitions = card.ability.extra.retriggers,
                    card = card,
                }
            end
        end
    end,
    add_to_deck = function(self, card, from_debuff)
        if G.GAME.story_mode and not from_debuff then
            Sagatro.progress_storyline("knife_and_fork", "finish", self.saga_group)
            Sagatro.progress_storyline("facing_egliette", "add", self.saga_group)
            table.insert(G.GAME.regalia_list, card.config.center_key)
        end
    end,
    remove_from_deck = function(self, card, from_debuff)
        if G.GAME.story_mode and not from_debuff and not Sagatro.event_check("goldia_transformation") then
            local pmirror = SMODS.find_card("j_sgt_pocket_mirror", true)[1]
            if pmirror and not pmirror.shattered then
                pmirror.shattered = true
                G.GAME.sgt_no_saving = true
                G.E_MANAGER:add_event(Event({trigger = "after", delay = 0.2*G.SETTINGS.GAMESPEED, func = function()
                    for _, regalia in ipairs{"j_sgt_knife_fork", "j_sgt_rose_bell", "j_sgt_moon_hairbrush", "j_sgt_snow_scissors", "j_sgt_angel_scythe"} do
                        regalia = SMODS.find_card(regalia, true)[1]
                        if regalia and not regalia.shattered then
                            regalia:shatter()
                        end
                    end
                    pmirror:shatter()
                return true end}))
            end
        end
    end,
    in_pool = function(self, args)
        if G.GAME.story_mode then
            return Sagatro.storyline_check(self.saga_group) and Sagatro.event_check("knife_and_fork")
        end
        return true
    end,
    loc_vars = function(self, info_queue, card)
        local ret = {vars = {card.ability.extra.retriggers, colours = {G.C.GOLD}}}
        if G.GAME.story_mode or (G.STAGE == G.STAGES.MAIN_MENU and Sagatro.config.DisableOtherJokers) or card.displaying_save then
            ret.key = self.key.."_storymode"
        end
        return ret
    end,
    set_badges = function(self, card, badges)
        badges[#badges+1] = create_badge(localize('ph_pmirror'), G.C.SGT_SAGADITION, G.C.WHITE, 1 )
    end,
    joker_display_def = function(JokerDisplay)
        return {
            retrigger_function = function(playing_card, scoring_hand, held_in_hand, joker_card)
                if not joker_card:can_calculate() then return 0 end
                if held_in_hand then return 0 end
                return playing_card:get_id() == 12 and
                joker_card.ability.extra.retriggers * JokerDisplay.calculate_joker_triggers(joker_card) or 0
            end,
        }
    end,
}

SMODS.Joker{ -- Rusty Scissors (133)
    key = "rusty_scissors",
    name = "Rusty Scissors",
    artist_credits = {"huythekiller"},
    atlas = "pocket_mirror",
    saga_group = "pocket_mirror",
    pools = { [SAGA_GROUP_POOL.pmirror] = true },
    pos = { x = 4, y = 6 },
    config = {},
    attributes = {"enhancements", "mod_chance"},
    rarity = 1,
    cost = 3,
    blueprint_compat = false,
    demicoloncompat = false,
    eternal_compat = true,
    perishable_compat = true,
    set_ability = function(self, card, initial, delay_sprites)
        if Sagatro.storyline_check("pocket_mirror") then
            card.ability.extra_slots_used = -1
        end
    end,
    can_use = function(self, card) -- evil joker trying to be a consumable trollface
        return card.area == G.jokers and ((G.jokers.cards[Sagatro.get_pos(card)+1]
        and G.jokers.cards[Sagatro.get_pos(card)+1].config.center_key == "m_sgt_mirror"
        and G.STATE == G.STATES.SELECTING_HAND) or G.CONTROLLER.HID.touch) and true
    end,
    use = function(self, card, area, copier)
        G.E_MANAGER:add_event(Event({
            trigger = 'after',
            delay = 0.4,
            func = function()
                play_sound('timpani')
                local mirror = SMODS.find_card("m_sgt_mirror", true)[1]
                if mirror then
                    mirror:shatter()
                    G.GAME.shelved_chains.end_of_round = "sgt_lisette_ending"
                    for _, scissors in ipairs(SMODS.find_card("j_sgt_rusty_scissors", true)) do
                        scissors:start_dissolve({G.C.GOLD})
                    end
                end
                card:juice_up(0.3, 0.5)
                return true
            end
        }))
        delay(0.6)
    end,
    calculate = function(self, card, context)
        if G.GAME.story_mode and not context.blueprint and not context.retrigger_joker then
        else
            if context.fix_probability then
                if context.trigger_obj and ((context.trigger_obj.is and context.trigger_obj:is(Card)
                and Sagatro.fragile_enhancement(context.trigger_obj)) or (context.trigger_obj.fake_card
                and table.contains({"m_glass", "m_sgt_nyx_glass", "m_sgt_omniscient"}, context.trigger_obj.fake_card))) then
                    return { numerator = context.denominator }
                end
            end
        end
    end,
    add_to_deck = function(self, card, from_debuff)
        if G.GAME.story_mode and #SMODS.find_card("j_sgt_rusty_scissors", true) >= 2 then
            local func = function()
                ease_dollars(card.cost)
            end
            Sagatro.self_destruct(card, {no_destruction_context = true, no_sound = true}, func)
        end
    end,
    update = function(self, card, dt)
        if G.STAGE == G.STAGES.RUN then
            if G.GAME.story_mode and card.area
            and card.area == G.jokers and not card.ability.consumeable then
                card.ability.consumeable = {}
            end
        end
    end,
    in_pool = function(self, args)
        if G.GAME.story_mode then
            local goldia, is_tolerating, options = SMODS.find_card("j_sgt_goldia", true)[1], false, nil
            if goldia then
                is_tolerating = goldia.ability.immutable.tolerance_index >= 4
                options = {allow_duplicates = (G.GAME.rusty_scissors_count or 0) < 2}
            end
            return Sagatro.event_check("dull_glass") and is_tolerating, options
        end
        return true
    end,
    loc_vars = function(self, info_queue, card)
        local ret = {vars = {}}
        if G.GAME.story_mode or (G.STAGE == G.STAGES.MAIN_MENU and Sagatro.config.DisableOtherJokers) or card.displaying_save then
            ret.key = self.key.."_storymode"
            info_queue[#info_queue+1] = G.P_CENTERS.m_sgt_mirror
            info_queue[#info_queue+1] = G.P_CENTERS.j_sgt_lisette
        else
            Sagatro.enh_group_info_queue(info_queue, Sagatro.fragile_enhancement_list)
        end
        return ret
    end,
    set_badges = function(self, card, badges)
        badges[#badges+1] = create_badge(localize('ph_pmirror'), G.C.SGT_SAGADITION, G.C.WHITE, 1 )
    end,
    joker_display_def = function(JokerDisplay)
        return {
            reminder_text = {
                { text = "(" },
                { ref_table = "card.joker_display_values", ref_value = "localized_text", colour = G.C.FILTER },
                { text = ")" },
            },
            calc_function = function(card)
                card.joker_display_values.localized_text = ""
                if not G.GAME.story_mode then
                    card.joker_display_values.localized_text = localize{type = 'name_text', set = "Enhanced", key = "m_glass", nodes = {}}
                end
            end,
        }
    end,
}

SMODS.Joker{ -- Platinum (134)
    key = "platinum",
    name = "Platinum",
    artist_credits = {"amy"},
    atlas = "pocket_mirror",
    saga_group = "pocket_mirror",
    pools = { [SAGA_GROUP_POOL.pmirror] = true, [SAGA_GROUP_POOL.legend] = true },
    pos = { x = 0, y = 5 },
    soul_pos = { x = 2, y = 5, sgt_extra = { x = 1, y = 5, no_scale = true }, name_tag = { x = 3, y = 5 } },
    config = {shatters_on_destroy = true},
    attributes = {"position"},
    rarity = 4,
    cost = 20,
    blueprint_compat = false,
    demicoloncompat = false,
    eternal_compat = true,
    perishable_compat = true,
    add_to_deck = function(self, card, from_debuff)
        if not from_debuff then
            local reflections = {"j_sgt_fleta", "j_sgt_harpae", "j_sgt_lisette"}
            if not G.GAME.story_mode then
                table.insert(reflections, "j_sgt_enjel")
            end
            for _, v in ipairs(reflections) do
                local reflection = SMODS.add_card{key = v}
                if not G.GAME.story_mode then
                    reflection.ability.extra_slots_used = -1
                end
                reflection.ability.platinum_reflection = true
            end
        end
    end,
    remove_from_deck = function(self, card, from_debuff)
        if not from_debuff then
            for i = #G.jokers.cards, 1, -1 do
                if G.jokers.cards[i].ability.platinum_reflection then
                    G.jokers.cards[i]:remove()
                end
            end
        end
    end,
    in_pool = function(self, args)
        return not G.GAME.story_mode
    end,
    loc_vars = function(self, info_queue, card)
        local ret = {vars = {colours = {G.C.FLETA_RED, G.C.HARPAE_BLUE, G.C.LISETTE_PURPLE, G.C.ENJEL_MIDNIGHT, mix_colours(G.C.GOLDIA_PINK, G.C.PLATINUM_PINK, 0.5)}}}
        if G.GAME.story_mode or (G.STAGE == G.STAGES.MAIN_MENU and Sagatro.config.DisableOtherJokers) or card.displaying_save then
            ret.key = "j_sgt_platinum_ending"
        end
        return ret
    end,
    set_badges = function(self, card, badges)
        badges[#badges+1] = create_badge(localize('ph_pmirror'), G.C.SGT_SAGADITION, G.C.WHITE, 1 )
    end,
}

SMODS.Joker{ -- Ozzy (135)
    key = "ozzy",
    name = "Ozzy",
    artist_credits = {"amy", "huycorn"},
    atlas = "pocket_mirror",
    saga_group = "pocket_mirror",
    pools = { [SAGA_GROUP_POOL.pmirror] = true, [SAGA_GROUP_POOL.legend] = true },
    pos = { x = 0, y = 6 },
    soul_pos = { x = 2, y = 6, sgt_extra = { x = 1, y = 6, no_scale = true }, name_tag = { x = 3, y = 6 } },
    config = {extra = {shop_slots = 1, spectral_rate = 20}},
    attributes = {"shop_slot", "spectral", "modify_weight"},
    rarity = 4,
    cost = 20,
    blueprint_compat = false,
    demicoloncompat = false,
    eternal_compat = true,
    perishable_compat = true,
    set_ability = function(self, card, initial, delay_sprites)
        if G.GAME.story_mode and G.STATE == G.STATES.PLAY_TAROT then
            if to_big(G.GAME.chips) >= to_big(G.GAME.blind.chips) then
                card.ability.saved_once = true
            end
        end
    end,
    calculate = function(self, card, context)
        if G.GAME.story_mode and not context.blueprint and not context.trigger_joker then
            if context.end_of_round and not context.individual
            and not context.repetition and context.game_over and not card.ability.saved_once then
                card.ability.saved_once = true
                return {
                    saved = "ph_ozzy_saved",
                }
            end
        end
    end,
    add_to_deck = function(self, card, from_debuff)
        change_shop_size(card.ability.extra.shop_slots)
        for k, v in pairs(G.GAME) do
            if string.len(k) > 5 and string.find(k, "_rate")
            and type(v) == "number" and k ~= "joker_rate" and k ~= "edition_rate"
            and k ~= "spectral_rate" and k ~= "eldritch_rate" and k ~= "playing_card_rate" then
                if v ~= 0 then
                    G.GAME[k] = G.GAME[k]/1e18
                end
            end
        end
        if G.GAME.spectral_rate ~= 0 then
            G.GAME.old_spectral_rate = G.GAME.spectral_rate
        end
        G.GAME.spectral_rate = card.ability.extra.spectral_rate
        if G.GAME.used_vouchers.v_sgt_abyss_pact then
            G.GAME.eldritch_rate = 8
        end
    end,
    remove_from_deck = function(self, card, from_debuff)
        change_shop_size(-card.ability.extra.shop_slots)
        for k, v in pairs(G.GAME) do
            if string.len(k) > 5 and string.find(k, "_rate")
            and type(v) == "number" and k ~= "joker_rate" and k ~= "edition_rate"
            and k ~= "spectral_rate" and k ~= "eldritch_rate" and k ~= "playing_card_rate" then
                if v ~= 0 then
                    G.GAME[k] = G.GAME[k]*1e18
                end
            end
        end
        if not next(SMODS.find_card("j_sgt_ozzy")) then
            if G.GAME.old_spectral_rate then
                G.GAME.spectral_rate = G.GAME.old_spectral_rate
                G.GAME.old_spectral_rate = nil
            else
                G.GAME.spectral_rate = 0
            end
            if G.GAME.used_vouchers.v_sgt_abyss_pact then
                G.GAME.eldritch_rate = 1
            end
        end
    end,
    in_pool = function(self, args)
        return not G.GAME.story_mode
    end,
    loc_vars = function(self, info_queue, card)
        local ret = {vars = {card.ability.extra.shop_slots}}
        if G.GAME.story_mode or (G.STAGE == G.STAGES.MAIN_MENU and Sagatro.config.DisableOtherJokers) or card.displaying_save then
            ret.key = self.key.."_storymode"
            info_queue[#info_queue+1] = {set = "Other", key = "sgt_inflation"}
        end
        return ret
    end,
    set_badges = function(self, card, badges)
        badges[#badges+1] = create_badge(localize('ph_pmirror'), G.C.SGT_SAGADITION, G.C.WHITE, 1 )
    end,
    joker_display_def = function(JokerDisplay)
        return {
            reminder_text = {
                { text = "(" },
                { ref_table = "card.joker_display_values", ref_value = "localized_text", colour = G.C.SECONDARY_SET.Spectral },
                { text = ")" },
            },
            calc_function = function(card)
                card.joker_display_values.localized_text = localize("b_spectral_cards")
            end,
        }
    end,
}