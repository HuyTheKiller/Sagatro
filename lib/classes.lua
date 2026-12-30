--#region Sagatro.EventChain

---@param func_list (fun(): (number?, (fun(): boolean)?))[] An array of functions that may return the delay value and/or a function that returns boolean.
---@param delay number Delay between each function.
---@param use_delay boolean Set to `true` to allow `delay` to be used.
---@param index? integer Internal counter to traverse the array, as well as controlling the recursion.
--- Recursive helper function to execute functions one by one, utilizing events.
--- Direct invocation is not recommended.
function Sagatro.recursive_chain(func_list, delay, use_delay, index)
    index = index or 1
    Sagatro.EventChainUtils.new_chain_delay = nil
    Sagatro.EventChainUtils.chain_block = nil
    G.CONTROLLER.locks.executing_chain = true
    if index == 1 then
        G.EVENT_CHAIN_INTERRUPT = G.STATE
        if G.STATE == G.STATES.PLAY_TAROT then
            G.EVENT_CHAIN_INTERRUPT = G.TAROT_INTERRUPT or G.STATE
        end
        G.STATE = G.STATES.PLAY_TAROT
        G.GAME.sgt_no_saving = true
    elseif index > #func_list then
        G.E_MANAGER:add_event(Event({
            trigger = "after",
            delay = delay*G.SETTINGS.GAMESPEED,
            func = function()
                G.CONTROLLER.locks.executing_chain = nil
                Sagatro.EventChainUtils.chain_key = nil
                G.STATE = G.EVENT_CHAIN_INTERRUPT
                G.EVENT_CHAIN_INTERRUPT = nil
                G.GAME.sgt_no_saving = nil
                return true
            end
        }))
        return
    end
    G.E_MANAGER:add_event(Event({
        trigger = "after",
        delay = use_delay and delay*G.SETTINGS.GAMESPEED or 0,
        func = function()
            local new_delay, check
            if not Sagatro.EventChainUtils.chain_block then
                new_delay, check = func_list[index]()
                if check then
                    Sagatro.EventChainUtils.new_chain_delay = new_delay
                    Sagatro.EventChainUtils.chain_block = check
                    G.CONTROLLER.locks.executing_chain = nil
                end
            end
            if not Sagatro.EventChainUtils.chain_block
            or (Sagatro.EventChainUtils.chain_block
            and Sagatro.EventChainUtils.chain_block()) then
                Sagatro.recursive_chain(func_list, Sagatro.EventChainUtils.new_chain_delay or new_delay or delay, true, index+1)
                return true
            end
        end
    }))
end

---@param key string
--- Execute a registered event chain.\
--- Invoke directly to perform at an arbitrary time.\
--- Otherwise, Set the following keys in `G.GAME.shelved_chains` to `key`:
--- * `end_of_round` to automatically invoke at end of round, before all other end-of-round calculations.
--- * `hand_drawn` automatically invoke after hand is drawn during a blind.
function Sagatro.execute_chain(key)
    local event_chain = Sagatro.EventChains[key]
    if not event_chain then
        sendWarnMessage(("Cannot execute %s: Does not exist."):format(key), Sagatro.EventChain.set)
        return
    end
    if Sagatro.EventChainUtils.chain_key then
        sendWarnMessage(("Cannot execute %s: Another chain (%s) is ongoing."):format(key, Sagatro.EventChainUtils.chain_key), Sagatro.EventChain.set)
        return
    end
    Sagatro.EventChainUtils.chain_key = event_chain.key
    G.CONTROLLER:L_cursor_release()
    Sagatro.recursive_chain(event_chain.func_list, event_chain.delay, event_chain.first_delay)
end

Sagatro.EventChains = {}
Sagatro.EventChainUtils = {}
Sagatro.EventChain = SMODS.GameObject:extend{
    obj_table = Sagatro.EventChains,
    obj_buffer = {},
    set = "EventChain",
    required_params = {
        "key",
    },
    delay = 0.8,
    first_delay = false,
    func_list = {},
    inject = function(self)
        assert(type(self.func_list) == "table", ("Field \"func_list\" must be a table."))
        for i, func in ipairs(self.func_list) do
            assert(type(func) == "function", ("Element No.%d of \"func_list\" is not a function."):format(i))
        end
    end,
    process_loc_text = function() end,
}
--#endregion

--#region Sagatro.Storyline

Sagatro.Storylines = {}
Sagatro.StorylinePools = {}
Sagatro.Storyline = SMODS.Center:extend{
    obj_table = Sagatro.Storylines,
    obj_buffer = {},
    set = "Storyline",
    class_prefix = 'strl',
    required_params = {
        "key",
        "atlas",
        "pos",
        "starting_jokers",
        "joker_list",
    },
    config = {},
    unlocked = false,
    discovered = false,
    starting_jokers = {},
    joker_list = {},
    inject = function(self)
        G.P_CENTER_POOLS[self.set] = G.P_CENTER_POOLS[self.set] or {}
        SMODS.Center.inject(self)
        Sagatro.StorylinePools[self.key] = Sagatro.StorylinePools[self.key] or {}
        ---@param table table
        local function table_contains(table, element)
            for _, v in pairs(table) do
                if v == element then
                    return true
                end
            end
            return false
        end
        for _, v in ipairs(self.joker_list) do
            if G.P_CENTERS[v] and not table_contains(Sagatro.StorylinePools[self.key], G.P_CENTERS[v]) then
                self:inject_card(G.P_CENTERS[v])
            end
        end
    end,
    inject_card = function(self, center)
        if center.set ~= self.key then SMODS.insert_pool(Sagatro.StorylinePools[self.key], center) end
    end,
    delete_card = function(self, center)
        if center.set ~= self.key then SMODS.remove_pool(Sagatro.StorylinePools[self.key], center.key) end
    end,
    set_card_type_badge = function(self, card, badges)
        badges[#badges+1] = create_badge(localize("k_storyline"), G.C.SGT_SAGADITION, G.C.WHITE, 1.2)
    end,
    update = function(self, card, dt)
        if card.area and card.area.config.collection and not card.bypass_lock then
            card.params.bypass_lock = true
            card.bypass_lock = true
            card.params.bypass_discovery_center = true
            card.bypass_discovery_center = true
            card.params.bypass_discovery_ui = true
            card.bypass_discovery_ui = true
            card:set_sprites(card.config.center)
        end
    end,
}
--#endregion

--#region Sagatro.Enchantment

Sagatro.Enchantments = {}
Sagatro.Enchantment = SMODS.Consumable:extend{
    obj_table = Sagatro.Enchantments,
    obj_buffer = {},
    set = "sgt_Enchantment",
    atlas = "sgt_enchantments",
    pos = { x = 0, y = 0 },
    cost = 1,
    required_params = {
        "key",
        "max_level",
        "use_funcs",
        "undo_funcs",
    },
    inject = function(self)
        SMODS.Consumable.inject(self)
        self.identifier = self.key:sub(3, -1)
    end,
    select_card = function(self, card, pack)
        return "consumeables", true
    end,
    set_ability = function(self, card, initial, delay_sprites)
        card.ability.extra = type(card.ability.extra) == "table" and card.ability.extra or {}
        card.ability.extra.level = 1
        Sagatro.get_enchantment_cost(card, self)
        card.awaiting_level = true
    end,
    update = function(self, card, dt)
        if card.ability and (self.discovered or card.bypass_discovery_center) then
            Sagatro.get_enchantment_cost(card, self)
            if card.awaiting_level and card.area then
                card.awaiting_level = nil
                if not card.area.config.collection then
                    local roll = pseudorandom(self.identifier.."_enchantment")
                    if self.max_level >= 4 and roll < (G.GAME.modifiers.sgt_enchantment_boost or 1)/16 then
                        card.ability.extra.level = 4
                    elseif self.max_level >= 3 and roll < (G.GAME.modifiers.sgt_enchantment_boost or 1)/8 then
                        card.ability.extra.level = 3
                    elseif self.max_level >= 2 and roll < (G.GAME.modifiers.sgt_enchantment_boost or 1)/4 then
                        card.ability.extra.level = 2
                    end
                end
            end
            if card.area and card.area.config.collection then
                card.ability.showcase_dt = (card.ability.showcase_dt or 0) + G.real_dt
                if card.ability.showcase_dt > 1 and not card.states.hover.is then
                    while card.ability.showcase_dt > 1 do
                        card.ability.showcase_dt = card.ability.showcase_dt - 1
                    end
                    if card.ability.extra.level == self.max_level then
                        card.ability.extra.level = 1
                    else
                        card.ability.extra.level = card.ability.extra.level + 1
                    end
                end
            end
            card.children.center:set_sprite_pos{x = card.ability.extra.level - 1, y = 0}
        end
    end,
    can_use = function(self, card)
        local overleveled = G.GAME.sgt_enchanted_table and G.GAME.sgt_enchanted_table[self.identifier]
        and G.GAME.sgt_enchanted_table[self.identifier] > card.ability.extra.level
        return to_big(card.ability.extra.required_cost) > to_big(0)
        and to_big(card.ability.extra.required_cost) <= to_big(G.GAME.dollars + G.GAME.bankrupt_at)
        and not overleveled
    end,
    use = function(self, card, area, copier)
        G.E_MANAGER:add_event(Event({
            trigger = 'after',
            delay = 0.4,
            func = function()
                local level = Sagatro.get_next_level(card, self)
                if level <= self.max_level then
                    play_sound('sgt_enchant', 1, 1)
                    card:juice_up(0.3, 0.5)
                    if G.deck then
                        (G.deck.cards[1] or G.deck):juice_up(0.3, 0.5)
                    end
                    ease_dollars(-card.ability.extra.required_cost, true)
                    Sagatro.add_enchantment(level, self, card, area, copier)
                    G.GAME.enchanting_inflation = (G.GAME.enchanting_inflation or 0) + 1
                end
                return true
            end
        }))
        delay(0.6)
    end,
    loc_vars = function(self, info_queue, card)
        if not card.ability.from_tag then
            info_queue[#info_queue+1] = {set = "Other", key = "sgt_max_enchantment", specific_vars = {G.GAME.sgt_max_enchantment or 3}}
        end
        card.ability.extra = type(card.ability.extra) == "table" and card.ability.extra or {}
        card.ability.extra.level = card.ability.extra.level or 1
        Sagatro.get_enchantment_cost(card, self)
        return {vars = {localize{type = 'name_text', set = "sgt_Enchantment", key = self.key, nodes = {}}, Sagatro.get_roman_level(Sagatro.get_next_level(card, self)), card.ability.extra.required_cost}}
    end,
}
--#endregion

--#region Sagatro.Die

Sagatro.Dice = {}
Sagatro.Die = SMODS.Center:extend{
    obj_table = Sagatro.Dice,
    obj_buffer = {},
    atlas = "sgt_die_bodies_n_pips",
    pos = { x = 0, y = 0 },
    class_prefix = "die",
    set = "sgt_Die",
    config = {},
    required_params = {
        "key",
    },
    pre_inject_class = function(self)
        G.P_CENTER_POOLS[self.set] = {}
    end,
    cost = 0,
    get_initial_pips = function(self, card)
        return {
            "j_sgt_normal_ace",
            "j_sgt_normal_deuce",
            "j_sgt_normal_trey",
            "j_sgt_normal_cater",
            "j_sgt_normal_five",
            "j_sgt_normal_sice",
        }
    end,
    set_ability = function(self, card, initial, delay_sprites)
        card.ability.pip_list = card.ability.pip_list or self:get_initial_pips(card)
        card.ability.current_pip = card.ability.current_pip or 1
        Sagatro.get_pip_abilities(card)
        card.ability.rolls = 0
        card.ability.rolls_this_ante = 0
        card.ability.init = true
    end,
    calculate = function(self, card, context)
        if context.starting_shop then
            card.ability.free_roll = true
            card:set_cost()
        end
        if context.ending_shop then
            card.ability.free_roll = nil
            card:set_cost()
        end
    end,
    add_to_deck = function(self, card, from_debuff)
        if card.from_area and card.from_area == G.shop_vouchers then
            G.GAME.sgt_die_bought_this_ante = true
        end
        if not from_debuff then
            G.GAME.sgt_die_next_id = G.GAME.sgt_die_next_id or 1
            card.ability.sgt_die_id = G.GAME.sgt_die_next_id
            G.GAME.sgt_die_next_id = G.GAME.sgt_die_next_id + 1
        end
        local pip = Sagatro.get_current_pip(card)
        if G.P_CENTERS[pip] then
            if G.P_CENTERS[pip].pip_add_to_deck and type(G.P_CENTERS[pip].pip_add_to_deck) == "function" then
                G.P_CENTERS[pip]:pip_add_to_deck(card, from_debuff)
            end
        end
    end,
    remove_from_deck = function(self, card, from_debuff)
        local pip = Sagatro.get_current_pip(card)
        if G.P_CENTERS[pip] then
            if G.P_CENTERS[pip].pip_remove_from_deck and type(G.P_CENTERS[pip].pip_remove_from_deck) == "function" then
                G.P_CENTERS[pip]:pip_remove_from_deck(card, from_debuff)
            end
        end
    end,
    update = function(self, card, dt)
        local pip = Sagatro.get_current_pip(card)
        if G.P_CENTERS[pip] then
            if G.P_CENTERS[pip].pip_update and type(G.P_CENTERS[pip].pip_update) == "function" then
                G.P_CENTERS[pip]:pip_update(card, dt)
            end
        end
        if card.ability.init and card.area then
            card.ability.init = nil
            if card.area == G.shop_vouchers then
                if G.GAME.force_pip_list then
                    local old_pips = card.ability.pip_list
                    card.ability.pip_list = copy_table(G.GAME.force_pip_list)
                    Sagatro.get_pip_abilities(card, old_pips)
                    G.GAME.force_pip_list = nil
                elseif G.GAME.used_vouchers.v_sgt_dice_mastery then
                    local old_pips = {}
                    for i, _ in ipairs(card.ability.pip_list) do
                        if pseudorandom("dice_mastery_pip"..i) > 0.6 then
                            local pool, pool_key = Sagatro.get_pip_pool(i)
                            local selected_pip = pseudorandom_element(pool, pseudoseed(pool_key))
                            local it = 1
                            while selected_pip == 'UNAVAILABLE' do
                                selected_pip = pseudorandom_element(pool, pseudoseed(pool_key.."_resample"..it))
                                it = it + 1
                            end
                            table.insert(old_pips, card.ability.pip_list[i])
                            card.ability.pip_list[i] = selected_pip
                        end
                    end
                    Sagatro.get_pip_abilities(card, old_pips)
                end
            end
            card.ability.current_pip = pseudorandom("random_pip_showcase", 1, 6)
            card:set_sprites(card.config.center)
            card.ability.free_roll = true
            card:set_cost()
        end
    end,
    in_pool = function(self, args)
        return true, {allow_duplicates = true}
    end,
    loc_vars = function(self, info_queue, card)
        info_queue[#info_queue+1] = {set = "Other", key = "sgt_automatic_roll"}
        if card.ability.pip_list and card.ability.current_pip and card.area and not card.area.config.collection then
            local pip_key = Sagatro.get_current_pip(card)
            local pip_center = G.P_CENTERS[pip_key]
            local pip_loc_vars = pip_center and pip_center:loc_vars(info_queue, card) or {}
            local ret = {
                actual_key = self.key..(G.GAME.used_vouchers.v_sgt_dice_mastery and "_mastery" or ""),
                key = pip_loc_vars.key or pip_key, set = "Joker",
                vars = pip_loc_vars.vars or {},
            }
            if Sagatro.has_curse("curse_sgt_self_destruction") then
                ret.main_end = {}
                localize{type = "other", key = "sgt_rolls_this_ante", nodes = ret.main_end, vars = {card.ability.rolls_this_ante}}
                ret.main_end = ret.main_end[1]
            end
            return ret
        end
    end,
    set_card_type_badge = function(self, card, badges)
        badges[#badges+1] = create_badge(localize("k_sgt_die"), G.C.DICE_ROLLER, G.C.WHITE, 1.2)
    end,
    set_badges = function(self, card, badges)
        local pip_center = G.P_CENTERS[Sagatro.get_current_pip(card)]
        if pip_center and card.area and not card.area.config.collection then
            badges[#badges+1] = create_badge(SMODS.Rarity:get_rarity_badge(pip_center.rarity), get_type_colour(pip_center, card), G.C.WHITE, 1.2)
        end
        badges[#badges+1] = create_badge(localize('ph_omd'), G.C.SGT_SAGADITION, G.C.WHITE, 1)
    end,
}
--#endregion

--#region Sagatro.Pip

Sagatro.Pips = {}
Sagatro.PipFamilies = {}
Sagatro.Pip = SMODS.Joker:extend{
    obj_table = Sagatro.Pips,
    obj_buffer = {},
    saga_group = "one_more_die",
    atlas = "sgt_die_bodies_n_pips",
    pos = { x = 1, y = 0 },
    required_params = {
        "key",
        "pip_index",
    },
    cost = 1,
    pre_inject_class = function(self)
        EMPTY(Sagatro.PipFamilies)
    end,
    inject = function(self)
        SMODS.Joker.inject(self)
        if self.pip_family then
            Sagatro.PipFamilies[self.pip_family] = Sagatro.PipFamilies[self.pip_family] or {}
            table.insert(Sagatro.PipFamilies[self.pip_family], self.key)
        end
    end,
    post_inject_class = function(self)
        for _, family in pairs(Sagatro.PipFamilies) do
            table.sort(family, function(a, b) return G.P_CENTERS[a] and G.P_CENTERS[b] and G.P_CENTERS[a].pip_index < G.P_CENTERS[b].pip_index end)
        end
    end,
    set_ability = function(self, card, initial, delay_sprites)
        card.ability.extra_slots_used = -0.5
        card:set_sprites(card.config.center)
        card.sprite_init = not not self.soul_pos
    end,
    update = function(self, card, dt)
        if card.ability and (self.discovered or card.bypass_discovery_center) then
            if card.area then
                if card.sprite_init then
                    card.sprite_init = nil
                    card:set_sprites(card.config.center)
                end
                card.children.center:set_sprite_pos{x = card.area.config.collection and 0 or 7, y = 0}
            end
        end
    end,
    in_pool = function(self, args)
        if G.GAME.used_vouchers.v_sgt_dice_rule then
            local has_die = false
            for _, v in ipairs(G.jokers.cards) do
                if v.ability.set == "sgt_Die" then
                    for _, pip in ipairs(v.ability.pip_list) do
                        if pip == self.key then return false end
                    end
                    has_die = true
                end
            end
            return has_die or not not G.GAME.dice_rule
        end
        return false
    end,
    set_badges = function(self, card, badges)
        badges[#badges+1] = create_badge(localize('ph_omd'), G.C.SGT_SAGADITION, G.C.WHITE, 1)
    end,
}
--#endregion

--#region Sagatro.Curse

Sagatro.Curses = {}
Sagatro.Curse = SMODS.Tag:extend{
    obj_table = Sagatro.Curses,
    obj_buffer = {},
    atlas = "sgt_tags",
    pos = { x = 0, y = 4 },
    set = "sgt_Curse",
    class_prefix = "curse",
    process_loc_text = function(self)
        SMODS.process_loc_text(G.localization.descriptions.sgt_Curse, self.key, self.loc_txt)
    end,
    pre_inject_class = function(self)
        G.P_CENTER_POOLS[self.set] = EMPTY(G.P_CENTER_POOLS[self.set])
        G.CURSE_META = STR_UNPACK(get_compressed(G.SETTINGS.profile..'/'..'meta.jkr') or 'return {}')
        G.CURSE_META.unlocked = G.CURSE_META.unlocked or {}
        G.CURSE_META.discovered = G.CURSE_META.discovered or {}
        G.CURSE_META.alerted = G.CURSE_META.alerted or {}
    end,
    inject = function(self)
        if not self.wip and not self.demo then
            if not self.discovered and G.CURSE_META.discovered[self.key] then
                self.discovered = true
            end
            if self.discovered and G.CURSE_META.alerted[self.key] then
                self.alerted = true
            elseif self.discovered then
                self.alerted = false
            end
        end
        SMODS.insert_pool(G.P_CENTER_POOLS[self.set], self)
        if self.attributes then
            for _, attribute in ipairs(self.attributes) do
                if SMODS.Attributes[attribute] then
                    self.attributes[attribute] = true
                    SMODS.Attributes[attribute].keys = SMODS.merge_lists({SMODS.Attributes[attribute].keys or {}, {self.key}})
                end
            end
        end
    end,
    post_inject_class = function(self)
        G.CURSE_META = nil
    end,
    set_ability = function(self, tag)
        tag.ability.curse = true
        tag.ability.round_tally = G.GAME.curse_round_tally
    end,
    in_pool = function(self, args)
        for i = 1, #G.GAME.tags do
            if G.GAME.tags[i].key == self.key then
                return false
            end
        end
        return true
    end,
    loc_vars = function(self, info_queue, tag)
        local ret = {vars = {}}
        ret.main_end = {}
        localize{type = "other", key = "sgt_curse_tally", nodes = ret.main_end, vars = {tag.ability.round_tally or G.GAME.curse_round_tally}}
        ret.main_end = ret.main_end[1]
        return ret
    end,
}
--#endregion