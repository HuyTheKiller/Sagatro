Sagatro.Curse{
    key = "fates_toll",
    name = "Fate's Toll",
    artist_credits = {"huycorn"},
    pos = { x = 0, y = 5 },
    config = {money_lost = 3},
    attributes = {"lose_economy"},
    calculate = function(self, tag, context)
        if context.end_of_round and context.main_eval and not context.retrigger_joker then
            G.GAME.dollar_buffer = (G.GAME.dollar_buffer or 0) - tag.config.money_lost
            if not (Talisman and Talisman.config_file.disable_anims) then G.E_MANAGER:add_event(Event({func = (function() G.GAME.dollar_buffer = 0; return true end)})) else G.GAME.dollar_buffer = 0 end
            return {
                dollars = -tag.config.money_lost
            }
        end
    end,
    loc_vars = function(self, info_queue, tag)
        local ret = Sagatro.Curse.loc_vars(self, info_queue, tag)
        table.insert(ret.vars, tag.config.money_lost)
        return ret
    end,
}

Sagatro.Curse{
    key = "overstimulation",
    name = "Overstimulation",
    artist_credits = {"huycorn"},
    pos = { x = 1, y = 5 },
    config = {},
    attributes = {"sgt_die"},
    calculate = function(self, tag, context)
        if context.ante_change and context.ante_end and not context.retrigger_joker then
            local has_die = false
            for _, v in ipairs(G.jokers.cards) do
                if v.ability.set == "sgt_Die" then
                    G.E_MANAGER:add_event(Event({func = function()
                        Sagatro.FUNCS.die_roll{config = {ref_table = v, from_automatic_roll = true}}
                    return true end}))
                    has_die = true
                end
            end
            if has_die then
                return {
                    message = localize("k_roll_ex"),
                }
            end
        end
    end,
}

Sagatro.Curse{
    key = "utter_exhaustion",
    name = "Utter Exhaustion",
    artist_credits = {"huycorn"},
    pos = { x = 2, y = 5 },
    config = {odds = 6},
    attributes = {"sgt_die", "chance"},
    calculate = function(self, tag, context)
        if context.sgt_mod_die_roll then
            if SMODS.pseudorandom_probability(tag, "detrimental_exhaustion", 1, tag.config.odds) then
                G.GAME.dice_roller_roll = G.GAME.blind.in_blind
                context.die.ability.old_edition = context.die.edition and context.die.edition.key or nil
                context.die:set_edition("e_sgt_detrimental", true)
                G.GAME.dice_roller_roll = nil
            else
                if context.die.ability.old_edition or (context.die.edition and context.die.edition.key == "e_sgt_detrimental") then
                    context.die:set_edition(context.die.ability.old_edition, nil, true)
                    context.die.ability.old_edition = nil
                end
            end
        end
    end,
    loc_vars = function(self, info_queue, tag)
        info_queue[#info_queue+1] = G.P_CENTERS.e_sgt_detrimental
        local ret = Sagatro.Curse.loc_vars(self, info_queue, tag)
        local n, d = SMODS.get_probability_vars(tag, 1, tag.config.odds, "detrimental_exhaustion")
        table.insert(ret.vars, n)
        table.insert(ret.vars, d)
        if G.GAME.story_mode and G.GAME.blind.in_blind then
            ret.key = self.key.."_w_sanity"
        end
        return ret
    end,
}

Sagatro.Curse{
    key = "unending_mayhem",
    name = "Unending Mayhem",
    artist_credits = {"huycorn"},
    pos = { x = 3, y = 5 },
    config = {},
    attributes = {"sgt_die"},
}

Sagatro.Curse{
    key = "phantom_shot",
    name = "Phantom Shot",
    artist_credits = {"huycorn"},
    pos = { x = 4, y = 5 },
    config = {odds = 2},
    attributes = {"sgt_die"},
    calculate = function(self, tag, context)
        if context.ante_change and context.ante_end and not context.retrigger_joker then
            if SMODS.pseudorandom_probability(tag, "phantom_shot", 1, tag.config.odds) then
                local dice = {}
                for _, v in ipairs(G.jokers.cards) do
                    if v.ability.set == "sgt_Die" then
                        table.insert(dice, v)
                    end
                end
                if next(dice) then
                    table.sort(dice, function (a,b) return a.sort_id < b.sort_id end)
                    local target = pseudorandom_element(dice, pseudoseed("phantom_shot_select"))
                    if target then
                        G.E_MANAGER:add_event(Event({func = function()
                            if not target.ability.shot_by_the_gun then
                                local gun_holes = {"j_sgt_cracked_gunhole", "j_sgt_bloody_gunhole", "j_sgt_festering_gunhole", "j_sgt_acid_reflux_gunhole"}
                                local chosen = pseudorandom_element(gun_holes, pseudoseed("the_phantom_shot"))
                                Sagatro.arbitrary_pip_apply(chosen, nil, target, true, true)
                                target.ability.shot_by_the_gun = true
                                target:juice_up()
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
            end
        end
    end,
    loc_vars = function(self, info_queue, tag)
        info_queue[#info_queue+1] = {set = "Other", key = "sgt_gun_holes"}
        info_queue[#info_queue+1] = {set = "Other", key = "sgt_eternal_pip"}
        local ret = Sagatro.Curse.loc_vars(self, info_queue, tag)
        local n, d = SMODS.get_probability_vars(tag, 1, tag.config.odds, "phantom_shot")
        table.insert(ret.vars, n)
        table.insert(ret.vars, d)
        return ret
    end,
}

Sagatro.Curse{
    key = "achilles_heel",
    name = "Achilles' Heel",
    artist_credits = {"huycorn"},
    pos = { x = 5, y = 5 },
    config = {odds = 2},
    attributes = {"sgt_die"},
    calculate = function(self, tag, context)
        if context.first_hand_drawn and not context.retrigger_joker then
            if SMODS.pseudorandom_probability(tag, "achilles_heel", 1, tag.config.odds) then
                local dice = {}
                for _, v in ipairs(G.jokers.cards) do
                    if v.ability.set == "sgt_Die" then
                        table.insert(dice, v)
                    end
                end
                if next(dice) then
                    local target = pseudorandom_element(dice, pseudoseed("achilles_heel_select"))
                    local it = 1
                    while target.debuff do
                        target = pseudorandom_element(dice, pseudoseed("achilles_heel_select_resample"..it))
                        it = it + 1
                    end
                    G.E_MANAGER:add_event(Event({func = function()
                        SMODS.debuff_card(target, true, "curse_sgt_achilles_heel")
                        target:juice_up()
                        G.E_MANAGER:add_event(Event({trigger = 'after', delay = 0.06*G.SETTINGS.GAMESPEED, blockable = false, blocking = false, func = function()
                            play_sound('tarot2', 0.76, 0.4);return true end}))
                        play_sound('tarot2', 1, 0.4)
                        save_run()
                    return true end}))
                    return {
                        message = localize("k_debuffed"),
                        colour = G.C.RED,
                    }
                end
            end
        end
        if context.round_eval and not context.retrigger_joker then
            for _, v in ipairs(G.jokers.cards) do
                if v.ability.set == "sgt_Die" then
                    G.E_MANAGER:add_event(Event({func = function()
                        SMODS.debuff_card(v, nil, "curse_sgt_achilles_heel")
                    return true end}))
                end
            end
        end
    end,
    remove_from_deck = function(self, tag)
        for _, v in ipairs(G.jokers.cards) do
            if v.ability.set == "sgt_Die" then
                SMODS.debuff_card(v, nil, "curse_sgt_achilles_heel")
            end
        end
    end,
    loc_vars = function(self, info_queue, tag)
        local ret = Sagatro.Curse.loc_vars(self, info_queue, tag)
        local n, d = SMODS.get_probability_vars(tag, 1, tag.config.odds, "achilles_heel")
        table.insert(ret.vars, n)
        table.insert(ret.vars, d)
        return ret
    end,
}

Sagatro.Curse{
    key = "self_destruction",
    name = "Self-destruction",
    artist_credits = {"huycorn"},
    pos = { x = 0, y = 6 },
    config = {times = 6},
    attributes = {"sgt_die"},
    calculate = function(self, tag, context)
        if context.sgt_mod_die_roll then
            if context.die.ability.rolls_this_ante > tag.config.times then
                Sagatro.self_destruct(context.die, {sound = "sgt_explosion", volume = 0.7})
                return {
                    message = localize("k_kaboom_ex"),
                }
            end
        end
    end,
    loc_vars = function(self, info_queue, tag)
        local ret = Sagatro.Curse.loc_vars(self, info_queue, tag)
        table.insert(ret.vars, tag.config.times)
        return ret
    end,
}

Sagatro.Curse{
    key = "greed_incarnate",
    name = "Greed Incarnate",
    artist_credits = {"huycorn"},
    pos = { x = 1, y = 6 },
    config = {extra_money = 1},
    attributes = {"sgt_die"},
    add_to_deck = function(self, tag)
        Sagatro.global_set_cost()
    end,
    remove_from_deck = function(self, tag)
        Sagatro.global_set_cost()
    end,
    loc_vars = function(self, info_queue, tag)
        local ret = Sagatro.Curse.loc_vars(self, info_queue, tag)
        table.insert(ret.vars, tag.config.extra_money)
        return ret
    end,
}

Sagatro.Curse{
    key = "dance_with_death",
    name = "Dance With Death",
    artist_credits = {"huycorn"},
    pos = { x = 2, y = 6 },
    config = {},
    attributes = {},
    -- This doesn't work here, so it's moved to `Sagatro.calculate`
    -- calculate = function(self, tag, context)
    --     if context.debuff_hand then
    --         local has_detrimental = false
    --         for _, v in ipairs(context.full_hand) do
    --             if v.edition and v.edition.key == "e_sgt_detrimental" then
    --                 has_detrimental = true
    --                 break
    --             end
    --         end
    --         if not has_detrimental then
    --             return {
    --                 debuff = true,
    --                 debuff_text = localize("ph_contains_detrimental"),
    --                 debuff_source = tag.tag_sprite,
    --             }
    --         end
    --     end
    -- end,
    loc_vars = function(self, info_queue, tag)
        info_queue[#info_queue+1] = G.P_CENTERS.e_sgt_detrimental
        return Sagatro.Curse.loc_vars(self, info_queue, tag)
    end
}

Sagatro.Curse{
    key = "eternal_presence",
    name = "Eternal Presence",
    artist_credits = {"huycorn"},
    pos = { x = 3, y = 6 },
    config = {},
    attributes = {"pips"},
    calculate = function(self, tag, context)
        if context.modify_shop_card and not context.retrigger_joker then
            if context.card.config.center.pip_index then
                context.card:add_sticker("sgt_eternal_pip", true)
            end
        end
        if context.modify_booster_card and not context.retrigger_joker then
            if context.card.config.center.pip_index then
                context.card:add_sticker("sgt_eternal_pip", true)
            end
        end
    end,
    add_to_deck = function(self, tag)
        if G.shop_jokers and G.shop_jokers.cards then
            for _, v in ipairs(G.shop_jokers.cards) do
                if v.config.center.pip_index then
                    v:add_sticker("sgt_eternal_pip", true)
                end
            end
        end
    end,
    remove_from_deck = function(self, tag)
        if G.shop_jokers and G.shop_jokers.cards then
            for _, v in ipairs(G.shop_jokers.cards) do
                if v.config.center.pip_index then
                    v:remove_sticker("sgt_eternal_pip")
                end
            end
        end
    end,
    loc_vars = function(self, info_queue, tag)
        info_queue[#info_queue+1] = {set = "Other", key = "sgt_eternal_pip"}
        return Sagatro.Curse.loc_vars(self, info_queue, tag)
    end,
}

Sagatro.Curse{
    key = "oppressive_hierarchy",
    name = "Oppressive Hierarchy",
    artist_credits = {"huycorn"},
    pos = { x = 4, y = 6 },
    config = {},
    attributes = {"sgt_die"},
    calculate = function(self, tag, context)
        if context.setting_blind and not context.retrigger_joker then
            local dice = {}
            for _, v in ipairs(G.jokers.cards) do
                if v.ability.set == "sgt_Die" then
                    table.insert(dice, v)
                    v:remove_sticker("pinned")
                end
            end
            if next(dice) then
                table.sort(dice, function(a, b) return a.sort_id < b.sort_id end)
                local die = pseudorandom_element(dice, pseudoseed("oppressive_hierarchy_choice"))
                if die then
                    die:add_sticker("pinned", true)
                end
                return {
                    message = localize("k_pinned_ex"),
                }
            end
        end
    end,
    remove_from_deck = function(self, tag)
        for _, v in ipairs(G.jokers.cards) do
            if v.ability.set == "sgt_Die" then
                v:remove_sticker("pinned")
            end
        end
    end,
    loc_vars = function(self, info_queue, tag)
        info_queue[#info_queue+1] = {set = "Other", key = "sgt_pinned_left_die"}
        return Sagatro.Curse.loc_vars(self, info_queue, tag)
    end,
}

Sagatro.Curse{
    key = "gambling_addiction",
    name = "Gambling Addiction",
    artist_credits = {"huycorn"},
    pos = { x = 5, y = 6 },
    config = {},
    attributes = {"sgt_die"},
}

Sagatro.Curse{
    key = "contagious_disease",
    name = "Contagious Disease",
    artist_credits = {"huycorn"},
    pos = { x = 0, y = 7 },
    config = {},
    attributes = {"modify_card", "editions"},
    calculate = function(self, tag, context)
        if context.before and not context.retrigger_joker then
            local detrimental_cards = {}
            for _, v in ipairs(context.full_hand) do
                if v.edition and v.edition.key == "e_sgt_detrimental" then
                    table.insert(detrimental_cards, v)
                end
            end
            if next(detrimental_cards) then
                for _, v in ipairs(detrimental_cards) do
                    local adjacent_left = v.area.cards[Sagatro.get_pos(v)-1]
                    if adjacent_left and (not adjacent_left.edition or adjacent_left.edition.key ~= "e_sgt_detrimental") then
                        adjacent_left.ability.old_edition = adjacent_left.edition and adjacent_left.edition.key or nil
                        adjacent_left:set_edition("e_sgt_detrimental", nil, nil, true)
                    end
                    local adjacent_right = v.area.cards[Sagatro.get_pos(v)+1]
                    if adjacent_right and (not adjacent_right.edition or adjacent_right.edition.key ~= "e_sgt_detrimental") then
                        adjacent_right.ability.old_edition = adjacent_right.edition and adjacent_right.edition.key or nil
                        adjacent_right:set_edition("e_sgt_detrimental", nil, nil, true)
                    end
                end
                return {
                    message = localize("k_infected_ex"),
                }
            end
        end
    end,
    loc_vars = function(self, info_queue, tag)
        info_queue[#info_queue+1] = G.P_CENTERS.e_sgt_detrimental
        return Sagatro.Curse.loc_vars(self, info_queue, tag)
    end,
}

Sagatro.Curse{
    key = "the_cowardice",
    name = "The Cowardice",
    artist_credits = {"huycorn"},
    pos = { x = 1, y = 7 },
    config = {},
    attributes = {"debuff", "editions"},
    calculate = function(self, tag, context)
        if context.discard and not context.retrigger_joker and not context.other_card.debuff then
            if context.other_card.edition and context.other_card.edition.key == "e_sgt_detrimental" then
                G.GAME.cowardice_safe_this_hand = true
            end
        end
        if context.before and not context.retrigger_joker then
            if not G.GAME.cowardice_safe_this_hand then
                for _, v in ipairs(context.full_hand) do
                    if v.edition and v.edition.key == "e_sgt_detrimental" then
                        G.GAME.cowardice_safe_next_hand = true
                    end
                    SMODS.debuff_card(v, true, "curse_sgt_the_cowardice", true)
                    G.E_MANAGER:add_event(Event({func = function()
                        v:juice_up()
                    return true end}))
                end
                return {
                    message = localize("k_debuffed"),
                    colour = G.C.RED,
                }
            else
                for _, v in ipairs(context.full_hand) do
                    if v.edition and v.edition.key == "e_sgt_detrimental" then
                        G.GAME.cowardice_safe_next_hand = true
                        break
                    end
                end
            end
        end
        if context.after and not context.retrigger_joker then
            G.E_MANAGER:add_event(Event({func = function()
                for _, v in ipairs(context.full_hand) do
                    SMODS.debuff_card(v, nil, "curse_sgt_the_cowardice")
                end
                G.GAME.cowardice_safe_this_hand = G.GAME.cowardice_safe_next_hand
                G.GAME.cowardice_safe_next_hand = nil
            return true end}))
        end
    end,
    add_to_deck = function(self, tag)
        G.GAME.cowardice_safe_this_hand = true
    end,
    remove_from_deck = function(self, tag)
        G.GAME.cowardice_safe_this_hand = nil
        G.GAME.cowardice_safe_next_hand = nil
    end,
}

Sagatro.Curse{
    key = "slums_trash",
    name = "Slum's Trash",
    artist_credits = {"huycorn"},
    pos = { x = 2, y = 7 },
    config = {},
    attributes = {"sgt_die"},
    add_to_deck = function(self, tag)
        Sagatro.global_set_cost()
    end,
    remove_from_deck = function(self, tag)
        Sagatro.global_set_cost()
    end,
}