-- While this supports adding multiple die bodies, we only plan to have one
-- Therefore no collection page for dice (subject to change if cross-mod addition is considered)
Sagatro.Die{key = "default", name = "Default Die"}

-- Pips are defined in items/jokers/one_more_die.lua

---@type SMODS.Voucher
local dice_rule = {
    key = "dice_rule",
    name = "Dice Rule",
    artist_credits = {"huycorn"},
    atlas = "die_bodies_n_pips",
    pos = {x = 7, y = 1},
    attributes = {"sgt_die", "pips", "shop"},
    redeem = function(self, card)
        if G.shop_vouchers then
            G.E_MANAGER:add_event(Event({func = function()
                local die = SMODS.create_card{key = "die_sgt_default", area = G.shop_vouchers}
                if G.GAME.sgt_curses and G.GAME.sgt_curses.curse_sgt_oppressive_hierarchy
                and G.GAME.sgt_curses.curse_sgt_oppressive_hierarchy ~= "\"MANUAL_REPLACE\"" then
                    die:add_sticker("pinned", true)
                end
                create_shop_card_ui(die)
                G.shop_vouchers:emplace(die)
                G.shop_vouchers.config.card_limit = #G.shop_vouchers.cards
                if Sagatro.storyline_check("one_more_die") then
                    die.ability.couponed = true
                    die:set_cost()
                end
            return true end}))
        end
    end,
    calculate = function(self, card, context)
        if context.starting_shop and not G.GAME.sgt_die_bought_this_ante then
            local die = SMODS.create_card{key = "die_sgt_default", area = G.shop_vouchers}
            if G.GAME.sgt_curses and G.GAME.sgt_curses.curse_sgt_oppressive_hierarchy
            and G.GAME.sgt_curses.curse_sgt_oppressive_hierarchy ~= "\"MANUAL_REPLACE\"" then
                die:add_sticker("pinned", true)
            end
            create_shop_card_ui(die)
            G.shop_vouchers:emplace(die)
            G.shop_vouchers.config.card_limit = #G.shop_vouchers.cards
        end
        if context.ending_shop then
            for _, v in ipairs(G.shop_vouchers.cards) do
                if v.ability.set == "sgt_Die" then
                    G.GAME.force_pip_list = copy_table(v.ability.pip_list)
                    break
                end
            end
        end
    end,
    in_pool = function(self, args)
        for _, v in ipairs(G.playing_cards or {}) do
            if v.ability.sgt_undefined then
                return not G.GAME.modifiers.sgt_disable_sagatro_items
            end
        end
        return false
    end,
}

---@type SMODS.Voucher
local dice_mastery = {
    key = "dice_mastery",
    name = "Dice Mastery",
    artist_credits = {"huycorn"},
    atlas = "die_bodies_n_pips",
    pos = {x = 7, y = 2},
    attributes = {"sgt_die", "pips", "shop"},
    requires = {"v_sgt_dice_rule"},
    in_pool = function(self, args)
        return not G.GAME.modifiers.sgt_disable_sagatro_items
    end,
}

local voucher_table = {
    dice_rule,
    dice_mastery,
}

for _, v in ipairs(voucher_table) do
    if Sagatro.debug then
        v.unlocked = true
        v.discovered = true
    end
    SMODS.Voucher(v)
end

SMODS.Edition{
    key = "detrimental",
    shader = "cosmic",
    sound = { sound = "cancel", per = 1.0, vol = 1.0 },
    config = {xblindsize = 1.25},
    weight = 3,
    get_weight = function(self)
        return self.weight
    end,
    extra_cost = -2,
    calculate = function(self, card, context)
        if context.post_joker or (context.main_scoring and context.cardarea == G.play) then
            if not G.GAME.story_mode then
                for _, v in ipairs(G.jokers.cards) do
                    if v.ability.set == "sgt_Die" and Sagatro.get_current_pip(v) == "j_sgt_the_nose" then
                        return
                    end
                end
            end
            return {
                xblindsize = card.edition.xblindsize
            }
        end
    end,
    on_apply = function(card)
        if Sagatro.storyline_check("one_more_die") and G.GAME.dice_roller_roll then
            local dice_machine = SMODS.find_card("j_sgt_dice_roller", true)[1]
            if dice_machine then
                dice_machine.ability.immutable.sanity = dice_machine.ability.immutable.sanity - 1
                dice_machine:juice_up()
            end
            if G.GAME.sgt_curses and G.GAME.sgt_curses.curse_sgt_the_cowardice
            and G.GAME.sgt_curses.curse_sgt_the_cowardice ~= "\"MANUAL_REPLACE\"" then
                G.GAME.cowardice_safe_this_hand = true
            end
        end
    end,
    in_pool = function(self, args)
        return not Sagatro.storyline_check("one_more_die")
    end,
    loc_vars = function(self, info_queue, card)
        if G.STAGE == G.STAGES.RUN and not G.GAME.story_mode then
            for _, v in ipairs(G.jokers.cards) do
                if v.ability.set == "sgt_Die" and Sagatro.get_current_pip(v) == "j_sgt_the_nose" then
                    return {key = "e_sgt_detrimental_neutralized", vars = {card.edition.xblindsize}}
                end
            end
        end
        return {vars = {card.edition.xblindsize}}
    end,
}

SMODS.Sticker{
    key = "sgt_eternal_pip",
    name = "Eternal",
    atlas = "die_bodies_n_pips",
    pos = {x = 0, y = 4},
    badge_colour = HEX("c75985"),
    prefix_config = { key = false },
    sets = { Joker = true, sgt_Die = true },
    no_collection = true,
    no_sticker_sheet = true,
    should_apply = false,
}