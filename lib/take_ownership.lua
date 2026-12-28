SMODS.Booster:take_ownership_by_kind('Buffoon', {
    create_card = function(self, card, i)
        local _card = {set = "Joker", area = G.pack_cards, skip_materialize = true, soulable = true, key_append = "buf"}
        if G.GAME.story_mode then
            if Sagatro.storyline_check("none") then
                _card.set = "Story Starter"
            elseif Sagatro.event_check("white_rabbit_house") and i == 1 then
                _card.key = "j_sgt_unlabeled_bottle"
            elseif Sagatro.event_check("goodbye_frog") then
                _card.set = "Goodbye Frog"
            elseif Sagatro.event_check("goodbye_frog", nil, {contain = true}) and i == 1
            and Sagatro.event_check("mad_hatter", false) then
                _card.key = "j_sgt_mad_hatter"
            elseif Sagatro.event_check("red_queen") and i == 1
            and not next(SMODS.find_card("j_sgt_red_queen", true)) then
                _card.key = "j_sgt_red_queen"
            elseif Sagatro.event_check("gryphon") and i == 1 then
                if not next(SMODS.find_card("j_sgt_gryphon", true)) then
                    _card.key = "j_sgt_gryphon"
                else
                    _card.key = "j_sgt_mock_turtle"
                end
            elseif Sagatro.event_check("finding_the_submarine") and i == 1 then
                _card.key = "j_sgt_submarine"
            elseif Sagatro.event_check("the_sub_engineer") and i == 1 then
                _card.key = "j_sgt_sub_engineer"
            elseif Sagatro.event_check("the_pocket_mirror") and i == 1 then
                _card.key = "j_sgt_pocket_mirror"
            elseif Sagatro.event_check("the_dice_machine") and i == 1 then
                _card.key = "j_sgt_dice_roller"
            end
        end
        return _card
    end,
},
true
)

SMODS.Booster:take_ownership_by_kind('Arcana', {
    create_card = function(self, card, i)
        local _card = {set = "Tarot", area = G.pack_cards, skip_materialize = true, soulable = true, key_append = "ar1"}
        if G.GAME.used_vouchers.v_omen_globe and pseudorandom('omen_globe') > 0.8 then
            _card.set = "Spectral"
            _card.key_append = "ar2"
        end
        if not G.GAME.modifiers.sgt_disable_sagatro_items and G.GAME.used_vouchers.v_sgt_oculus_divina and pseudorandom('oculus_divina') > 0.8 then
            _card.set = "Divinatio"
            _card.soulable = false
            _card.key_append = "ar3"
        end
        return _card
    end,
},
true
)

SMODS.Booster:take_ownership_by_kind('Celestial', {
    create_card = function(self, card, i)
        local _card = {set = "Planet", area = G.pack_cards, skip_materialize = true, soulable = true, key_append = "pl1"}
        if G.GAME.used_vouchers.v_telescope and i == 1 then
            local _planet, _hand, _tally = nil, nil, 0
            for k, v in ipairs(G.handlist) do
                if SMODS.is_poker_hand_visible(v) and G.GAME.hands[v].played > _tally then
                    _hand = v
                    _tally = G.GAME.hands[v].played
                end
            end
            if _hand then
                for k, v in pairs(G.P_CENTER_POOLS.Planet) do
                    if v.config.hand_type == _hand then
                        _planet = v.key
                    end
                end
            end
            _card.key = _planet
        end
        if G.GAME.used_vouchers.v_sgt_alien_life and i == 2 then
            _card.set = "Celestara"
            _card.soulable = false
            _card.key_append = "pl2"
        end
        return _card
    end,
    select_card = {Celestara = "consumeables"},
    in_pool = function(self, args)
        if Sagatro.storyline_check("alice_in_mirrorworld") then
            return not G.GAME.inversed_scaling
        end
        return true
    end,
},
true
)

SMODS.Booster:take_ownership_by_kind('Spectral', {
    create_card = function(self, card, i)
        local _card = {set = "Spectral", area = G.pack_cards, skip_materialize = true, soulable = true, key_append = "spe"}
        if not G.GAME.modifiers.sgt_disable_sagatro_items and G.GAME.used_vouchers.v_sgt_shadow_oath and pseudorandom('shadow_oath') > 0.8 then
            _card.set = "Eldritch"
            _card.soulable = false
            _card.key_append = "spe2"
        end
        return _card
    end,
},
true
)

SMODS.Booster:take_ownership_by_kind('Standard', {
    create_card = function(self, card, i)
        local _edition = poll_edition('standard_edition'..G.GAME.round_resets.ante, 2, true)
        local _seal = SMODS.poll_seal({mod = 10})
        local mirrorify = Sagatro.event_check("mirror_maze") or Sagatro.event_check("lisette_chase") or Sagatro.event_check("dull_glass")
        local _card = SMODS.create_card{set = (pseudorandom(pseudoseed('stdset'..G.GAME.round_resets.ante)) > 0.6) and "Enhanced" or "Base", edition = not mirrorify and _edition or nil, seal = not mirrorify and _seal or nil, area = G.pack_cards, skip_materialize = true, soulable = true, key_append = "sta"}
        if mirrorify then
            _card.ability.old_enh = _card.config.center_key
            _card.ability.old_edition = _edition
            _card.ability.old_seal = _seal
            _card:set_ability("m_sgt_mirror")
        end
        return _card
    end,
},
true
)

local splash_add_to_deck = G.P_CENTERS.j_splash.add_to_deck
SMODS.Joker:take_ownership('splash',
    {
        add_to_deck = function(self, card, from_debuff)
            if splash_add_to_deck and type(splash_add_to_deck) == "function" then
                splash_add_to_deck(self, card, from_debuff)
            end
            if G.GAME.story_mode then
                if (#SMODS.find_card("j_splash", true) > 0 or (next(SMODS.find_card("j_sgt_dodo_bird", true))
                and Sagatro.event_check("white_rabbit_house", nil, true))) and not from_debuff then
                    local func = function()
                        card_eval_status_text(card, 'extra', nil, 1, nil, {message = localize('k_overflow_ex'), sound = "tarot1", volume = 1, instant = true})
                        ease_dollars(card.cost)
                    end
                    Sagatro.self_destruct(card, {no_destruction_context = true, no_sound = true}, func)
                end
            end
        end,
    },
    true
)

-- Make non-rerollable bosses not spawn Boss Tag (yea, this somehow isn't working but it's fine)
local boss_tag_in_pool = G.P_TAGS.tag_boss.in_pool
SMODS.Tag:take_ownership('boss',
    {
        in_pool = function(self, args)
            if G.GAME.story_mode and table.contains(Sagatro.story_mode_no_reroll, G.GAME.round_resets.blind_choices.Boss) then
                return false
            end
            if boss_tag_in_pool and type(boss_tag_in_pool) == "function" then
                return boss_tag_in_pool(self, args)
            end
            return true
        end,
    },
    true
)

-- Make High Priestess not spawn in Mirrorworld
local high_priestess_in_pool = G.P_CENTERS.c_high_priestess.in_pool
SMODS.Consumable:take_ownership('high_priestess',
    {
        in_pool = function(self, args)
            if Sagatro.storyline_check("alice_in_mirrorworld") and G.GAME.inversed_scaling then
                return false
            end
            if high_priestess_in_pool and type(high_priestess_in_pool) == "function" then
                return high_priestess_in_pool(self, args)
            end
            return true
        end,
    },
    true
)

-- Exclude several cases where ankh can only select blacklisted jokers
local ankh_can_use = G.P_CENTERS.c_ankh.can_use
SMODS.Consumable:take_ownership('ankh',
    {
        can_use = function(self, card)
            if G.GAME.story_mode then
                for _, v in pairs(G.jokers.cards) do
                    if not table.contains(Sagatro.ankh_exclusion_list, v.config.center_key)
                    and G.jokers.config.card_limit > 1 then
                        return true
                    end
                end
            elseif ankh_can_use and type(ankh_can_use) == "function" then
                return ankh_can_use(self, card)
            else
                for _, v in pairs(G.jokers.cards) do
                    if v.ability.set == 'Joker' and G.jokers.config.card_limit > 1 then
                        return true
                    end
                end
            end
        end,
    },
    true
)

-- Temperance also counts Dice towards total sell cost
SMODS.Consumable:take_ownership('temperance',
    {
        name = "Temperance (Sagatro)",
        update = function(self, card, dt)
            if G.STAGE == G.STAGES.RUN then
                card.ability.money = 0
                for i = 1, #G.jokers.cards do
                    if G.jokers.cards[i].ability.set == 'Joker' or G.jokers.cards[i].ability.set == 'sgt_Die' then
                        card.ability.money = card.ability.money + G.jokers.cards[i].sell_cost
                    end
                end
                card.ability.money = math.min(card.ability.money, card.ability.extra)
            else
                card.ability.money = 0
            end
        end,
        can_use = function(self, card)
            return true
        end,
        use = function(self, card, area, copier)
            G.E_MANAGER:add_event(Event({trigger = 'after', delay = 0.4, func = function()
                play_sound('timpani')
                card:juice_up(0.3, 0.5)
                ease_dollars(card.ability.money, true)
                return true end }))
            delay(0.6)
        end,
        loc_vars = function(self, info_queue, card)
            local _money = 0
            if G.STAGE == G.STAGES.RUN then
                for i = 1, #G.jokers.cards do
                    if G.jokers.cards[i].ability.set == 'Joker' or G.jokers.cards[i].ability.set == 'sgt_Die' then
                        _money = _money + G.jokers.cards[i].sell_cost
                    end
                end
            end
            return {vars = {card.ability.extra, math.min(card.ability.extra, _money)}}
        end,
    },
    true
)

-- Story mode stakes
local gold_modifiers = SMODS.Stakes.stake_gold.modifiers
SMODS.Stake:take_ownership("gold",
    {
        modifiers = function()
            if Sagatro.config.DisableOtherJokers then
                G.GAME.modifiers.sgt_joker_selling_rounds = 3
            elseif gold_modifiers and type(gold_modifiers) == "function" then
                gold_modifiers()
            else
                G.GAME.modifiers.enable_rentals_in_shop = true
            end
        end,
        loc_vars = function(self)
            if (G.GAME.story_mode and not Sagatro.run_setup_type) or (Sagatro.run_setup_type == "New Run" and Sagatro.config.DisableOtherJokers) or (Sagatro.run_setup_type == "Continue" and G.SAVED_GAME and G.SAVED_GAME.GAME.story_mode) then
                return {key = "stake_gold_story_mode"}
            end
        end
    },
    true
)

local orange_modifiers = SMODS.Stakes.stake_orange.modifiers
SMODS.Stake:take_ownership("orange",
    {
        modifiers = function()
            if Sagatro.config.DisableOtherJokers then
                G.GAME.modifiers.scaling = (G.GAME.modifiers.scaling or 1) + 1
            elseif orange_modifiers and type(orange_modifiers) == "function" then
                orange_modifiers()
            else
                G.GAME.modifiers.enable_perishables_in_shop = true
            end
        end,
        loc_vars = function(self)
            if (G.GAME.story_mode and not Sagatro.run_setup_type) or (Sagatro.run_setup_type == "New Run" and Sagatro.config.DisableOtherJokers) or (Sagatro.run_setup_type == "Continue" and G.SAVED_GAME and G.SAVED_GAME.GAME.story_mode) then
                return {key = "stake_orange_story_mode"}
            end
        end
    },
    true
)

local purple_modifiers = SMODS.Stakes.stake_purple.modifiers
SMODS.Stake:take_ownership("purple",
    {
        modifiers = function()
            if Sagatro.config.DisableOtherJokers then
                G.GAME.modifiers.sgt_reroll_limit = 8
            elseif purple_modifiers and type(purple_modifiers) == "function" then
                purple_modifiers()
            else
                G.GAME.modifiers.scaling = (G.GAME.modifiers.scaling or 1) + 1
            end
        end,
        loc_vars = function(self)
            if (G.GAME.story_mode and not Sagatro.run_setup_type) or (Sagatro.run_setup_type == "New Run" and Sagatro.config.DisableOtherJokers) or (Sagatro.run_setup_type == "Continue" and G.SAVED_GAME and G.SAVED_GAME.GAME.story_mode) then
                return {key = "stake_purple_story_mode"}
            end
        end
    },
    true
)

local blue_modifiers = SMODS.Stakes.stake_blue.modifiers
SMODS.Stake:take_ownership("blue",
    {
        calculate = function(self, context)
            if G.GAME.story_mode and context.setting_blind and context.blind.boss then
                G.E_MANAGER:add_event(Event({func = function()
                    if G.GAME.current_round.discards_left > 0 then
                        ease_discard(-1, nil, true)
                    end
                return true end }))
                return {no_retrigger = true}
            end
        end,
        modifiers = function()
            if Sagatro.config.DisableOtherJokers then
            elseif blue_modifiers and type(blue_modifiers) == "function" then
                blue_modifiers()
            else
                G.GAME.starting_params.discards = G.GAME.starting_params.discards - 1
            end
        end,
        loc_vars = function(self)
            if (G.GAME.story_mode and not Sagatro.run_setup_type) or (Sagatro.run_setup_type == "New Run" and Sagatro.config.DisableOtherJokers) or (Sagatro.run_setup_type == "Continue" and G.SAVED_GAME and G.SAVED_GAME.GAME.story_mode) then
                return {key = "stake_blue_story_mode"}
            end
        end
    },
    true
)

local black_modifiers = SMODS.Stakes.stake_black.modifiers
SMODS.Stake:take_ownership("black",
    {
        modifiers = function()
            if Sagatro.config.DisableOtherJokers then
                G.GAME.modifiers.sgt_ante_increased_cost = 0
            elseif black_modifiers and type(black_modifiers) == "function" then
                black_modifiers()
            else
                G.GAME.modifiers.enable_eternals_in_shop = true
            end
        end,
        loc_vars = function(self)
            if (G.GAME.story_mode and not Sagatro.run_setup_type) or (Sagatro.run_setup_type == "New Run" and Sagatro.config.DisableOtherJokers) or (Sagatro.run_setup_type == "Continue" and G.SAVED_GAME and G.SAVED_GAME.GAME.story_mode) then
                return {key = "stake_black_story_mode"}
            end
        end
    },
    true
)

local green_modifiers = SMODS.Stakes.stake_green.modifiers
SMODS.Stake:take_ownership("green",
    {
        modifiers = function()
            if Sagatro.config.DisableOtherJokers then
                G.GAME.modifiers.sgt_reduced_sell_cost = 1
            elseif green_modifiers and type(green_modifiers) == "function" then
                green_modifiers()
            else
                G.GAME.modifiers.scaling = (G.GAME.modifiers.scaling or 1) + 1
            end
        end,
        loc_vars = function(self)
            if (G.GAME.story_mode and not Sagatro.run_setup_type) or (Sagatro.run_setup_type == "New Run" and Sagatro.config.DisableOtherJokers) or (Sagatro.run_setup_type == "Continue" and G.SAVED_GAME and G.SAVED_GAME.GAME.story_mode) then
                return {key = "stake_green_story_mode"}
            end
        end
    },
    true
)

local red_modifiers = SMODS.Stakes.stake_red.modifiers
SMODS.Stake:take_ownership("red",
    {
        modifiers = function()
            if Sagatro.config.DisableOtherJokers then
                G.GAME.modifiers.sgt_blind_mult_mod = G.GAME.modifiers.sgt_blind_mult_mod or {}
                G.GAME.modifiers.sgt_blind_mult_mod.Small = 1.2
            elseif red_modifiers and type(red_modifiers) == "function" then
                red_modifiers()
            else
                G.GAME.modifiers.no_blind_reward = G.GAME.modifiers.no_blind_reward or {}
                G.GAME.modifiers.no_blind_reward.Small = true
            end
        end,
        loc_vars = function(self)
            if (G.GAME.story_mode and not Sagatro.run_setup_type) or (Sagatro.run_setup_type == "New Run" and Sagatro.config.DisableOtherJokers) or (Sagatro.run_setup_type == "Continue" and G.SAVED_GAME and G.SAVED_GAME.GAME.story_mode) then
                return {key = "stake_red_story_mode"}
            end
        end
    },
    true
)

SMODS.Stake:take_ownership("white",
    {
        loc_vars = function(self)
            if (G.GAME.story_mode and not Sagatro.run_setup_type) or (Sagatro.run_setup_type == "New Run" and Sagatro.config.DisableOtherJokers) or (Sagatro.run_setup_type == "Continue" and G.SAVED_GAME and G.SAVED_GAME.GAME.story_mode) then
                return {key = "stake_white_story_mode"}
            end
        end
    },
    true
)

SMODS.Enhancement:take_ownership("bonus",
    {
        loc_vars = function(self, info_queue, card)
            return { vars = { SMODS.signed(card.ability.bonus) } }
        end,
        generate_ui = function(self, info_queue, card, desc_nodes, specific_vars, full_UI_table)
            local always_show = self.config and self.config.always_show or {}
            if specific_vars and specific_vars.nominal_chips and not self.replace_base_card and not (card and card.ability.sgt_undefined) then
                localize { type = 'other', key = 'card_chips', nodes = desc_nodes, vars = { specific_vars.nominal_chips } }
            end
            if not self.replace_base_card and card and card.ability.sgt_undefined then
                localize { type = 'other', key = 'sgt_undefined', nodes = desc_nodes, vars = {} }
            end
            SMODS.Enhancement.super.generate_ui(self, info_queue, card, desc_nodes, specific_vars, full_UI_table)
            if specific_vars and specific_vars.bonus_chips then
                localize { type = 'other', key = 'card_extra_chips', nodes = desc_nodes, vars = { SMODS.signed(specific_vars.bonus_chips) } }
            end
            SMODS.localize_perma_bonuses(specific_vars, desc_nodes)
        end,
    },
    true
)

SMODS.Enhancement:take_ownership("mult",
    {
        loc_vars = function(self, info_queue, card)
            return { vars = { SMODS.signed(card.ability.mult) } }
        end,
        generate_ui = SMODS.Enhancement.generate_ui,
    },
    true
)

SMODS.Enhancement:take_ownership("wild",
    {
        generate_ui = SMODS.Enhancement.generate_ui,
    },
    true
)

SMODS.Enhancement:take_ownership("glass",
{
        loc_vars = function(self, info_queue, card)
            return { vars = { card.ability.Xmult, SMODS.get_probability_vars(card, 1, card.ability.extra, 'glass') } }
        end,
        generate_ui = SMODS.Enhancement.generate_ui,
    },
    true
)

SMODS.Enhancement:take_ownership("steel",
    {
        loc_vars = function(self, info_queue, card)
            return { vars = { card.ability.h_x_mult } }
        end,
        generate_ui = SMODS.Enhancement.generate_ui,
    },
    true
)

SMODS.Enhancement:take_ownership("stone",
    {
        loc_vars = function(self, info_queue, card)
            return { vars = { SMODS.signed(card.ability.bonus + (card.ability.perma_bonus or 0)) } }
        end,
        generate_ui = function(self, info_queue, card, desc_nodes, specific_vars, full_UI_table)
            local always_show = self.config and self.config.always_show or {}
            if specific_vars and specific_vars.nominal_chips and not self.replace_base_card and not (card and card.ability.sgt_undefined) then
                localize { type = 'other', key = 'card_chips', nodes = desc_nodes, vars = { specific_vars.nominal_chips } }
            end
            if not self.replace_base_card and card and card.ability.sgt_undefined then
                localize { type = 'other', key = 'sgt_undefined', nodes = desc_nodes, vars = {} }
            end
            SMODS.Enhancement.super.generate_ui(self, info_queue, card, desc_nodes, specific_vars, full_UI_table)
            SMODS.localize_perma_bonuses(specific_vars, desc_nodes)
        end,
    },
    true
)

SMODS.Enhancement:take_ownership("gold",
    {
        loc_vars = function(self, info_queue, card)
            return { vars = { SMODS.signed_dollars(card.ability.h_dollars) } }
        end,
        generate_ui = SMODS.Enhancement.generate_ui,
    },
    true
)

if SilkTouch and SilkTouch.ControllerButton then
    local sell_focus = SilkTouch.ControllerButtons.sell.focus_condition
    SilkTouch.ControllerButton:take_ownership("sell",
        {
            focus_condition = function(card)
                return sell_focus(card) and card.ability.set ~= "Storyline"
            end,
        },
        true
    )
end