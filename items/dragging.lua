if SilkTouch then
    SilkTouch.DragTarget{
        key = "join",
        moveable_t = {
            x = {ref_table = "G.consumeables.T", ref_value = "x", mod_value = 0.3},
            y = {
                ref_table = {"G.consumeables.T", "G.consumeables.T"  },
                ref_value = {                 "y",                "h"},
                operation_table = {             "+"                  },
                mod_value = 0.5,
            },
            w = {ref_table = "G.consumeables.T", ref_value = "w", mod_value = -0.3},
            h = {ref_table = "G.consumeables.T", ref_value = "h", mod_value = 0.6},
        },
        text = function(card)
            local join_loc = copy_table(localize("ml_sgt_join"))
            join_loc[#join_loc+1] = localize("$")..card.saga_fusion_cost
            return join_loc
        end,
        colour = G.C.RARITY[4],
        drag_condition = function(card)
            return card.area and card.area == G.jokers and card.ability.saga_fusion and G.GAME.story_mode
        end,
        active_check = function(card)
            local e = {config = {ref_table = card}}
            G.FUNCS.can_fuse_saga(e)
            return e.config.button ~= nil
        end,
        release_func = function(card)
            G.FUNCS.fuse_saga{config = {ref_table = card}}
        end,
    }
    SilkTouch.DragTarget{
        key = "submarine_up",
        moveable_t = {
            x = {ref_table = "G.consumeables.T", ref_value = "x", mod_value = 0.3},
            y = {
                ref_table = {"G.consumeables.T", "G.consumeables.T"  },
                ref_value = {                 "y",                "h"},
                operation_table = {             "+"                  },
                mod_value = 0.5,
            },
            w = {ref_table = "G.consumeables.T", ref_value = "w", mod_value = -0.3},
            h = {ref_table = "G.consumeables.T", ref_value = "h", mod_value = -0.6},
        },
        text = function(card) return copy_table(localize("ml_sgt_up")) end,
        colour = G.C.SUBMARINE_DEPTH[1],
        drag_condition = function(card)
            return card.area and card.area == G.jokers and card.config.center_key == "j_sgt_submarine" and G.GAME.story_mode
        end,
        active_check = function(card)
            local e = {config = {ref_table = card}}
            Sagatro.FUNCS.submarine_can_go_up(e)
            return e.config.button ~= nil
        end,
        release_func = function(card)
            Sagatro.FUNCS.submarine_up{config = {ref_table = card}}
        end,
    }
    SilkTouch.DragTarget{
        key = "submarine_down",
        moveable_t = {
            x = {ref_table = "G.consumeables.T", ref_value = "x", mod_value = 0.3},
            y = {
                ref_table = {"G.consumeables.T", "G.consumeables.T", "G.consumeables.T"  },
                ref_value = {                 "y",                "h",                "h"},
                operation_table = {             "+",                "+"                  },
            },
            w = {ref_table = "G.consumeables.T", ref_value = "w", mod_value = -0.3},
            h = {ref_table = "G.consumeables.T", ref_value = "h", mod_value = -0.6},
        },
        text = function(card)
            local showdown = G.GAME.nyx_abyss_incoming
            local is_bottom_depth = card.ability.immutable.depth_level == 5
            if showdown and is_bottom_depth and not G.GAME.won then
                return copy_table(localize("ml_sgt_ready"))
            end
            return copy_table(localize("ml_sgt_down"))
        end,
        colour = G.C.SUBMARINE_DEPTH[1],
        drag_condition = function(card)
            return card.area and card.area == G.jokers and card.config.center_key == "j_sgt_submarine" and G.GAME.story_mode
        end,
        active_check = function(card)
            local e = {config = {ref_table = card}}
            Sagatro.FUNCS.submarine_can_go_down(e)
            return e.config.button ~= nil
        end,
        release_func = function(card)
            Sagatro.FUNCS.submarine_down{config = {ref_table = card}}
        end,
    }
    SilkTouch.DragTarget{
        key = "mirror_switch",
        moveable_t = "sgt_submarine_up",
        text = function(card) return copy_table(localize("ml_sgt_switch")) end,
        colour = mix_colours(G.C.GREY, G.C.WHITE, 0.5),
        drag_condition = function(card)
            return card.area and card.area == G.jokers and card.config.center_key == "j_sgt_mirror" and G.GAME.story_mode
        end,
        active_check = function(card)
            local e = {config = {ref_table = card}}
            Sagatro.FUNCS.mirror_can_switch(e)
            return e.config.button ~= nil
        end,
        release_func = function(card)
            Sagatro.FUNCS.mirror_switch{config = {ref_table = card}}
        end,
    }
    SilkTouch.DragTarget{
        key = "mirror_ready",
        moveable_t = "sgt_submarine_down",
        text = function(card) return copy_table(localize("ml_sgt_ready")) end,
        colour = mix_colours(G.C.GREY, G.C.WHITE, 0.5),
        drag_condition = function(card)
            return card.area and card.area == G.jokers and card.config.center_key == "j_sgt_mirror" and G.GAME.story_mode and not Sagatro.storyline_check("pocket_mirror")
        end,
        active_check = function(card)
            local e = {config = {ref_table = card}}
            Sagatro.FUNCS.mirror_can_ready(e)
            return e.config.button ~= nil
        end,
        release_func = function(card)
            Sagatro.FUNCS.mirror_ready{config = {ref_table = card}}
        end,
    }
    SilkTouch.DragTarget{
        key = "transform",
        moveable_t = "sgt_join",
        text = function(card)
            return copy_table(localize("ml_sgt_transform"))
        end,
        colour = HEX("b4417b"),
        drag_condition = function(card)
            return card.area and card.area == G.jokers and card.config.center_key == "j_sgt_goldia" and G.GAME.story_mode
        end,
        active_check = function(card)
            local e = {config = {ref_table = card}}
            Sagatro.FUNCS.goldia_can_transform(e)
            return e.config.button ~= nil
        end,
        release_func = function(card)
            Sagatro.FUNCS.goldia_transform{}
        end,
    }
    SilkTouch.DragTarget{
        key = "dice_roller_roll",
        moveable_t = function()
            return Moveable{
                T = {
                    x = G.jokers.T.x,
                    y = G.jokers.T.y + G.jokers.T.h + 0.4,
                    w = G.jokers.T.w,
                    h = G.jokers.T.h + 0.6,
                }
            }
        end,
        text = function(card)
            return copy_table(localize(G.GAME.story_mode and "ml_sgt_roll" or "ml_sgt_reveal"))
        end,
        colour = G.C.DICE_ROLLER,
        drag_condition = function(card)
            return card.area and card.area == G.jokers and card.config.center_key == "j_sgt_dice_roller"
        end,
        active_check = function(card)
            local e = {config = {ref_table = card}}
            Sagatro.FUNCS.dice_roller_can_roll(e)
            return e.config.button ~= nil
        end,
        release_func = function(card)
            Sagatro.FUNCS.dice_roller_roll{config = {ref_table = card}}
        end,
    }
    SilkTouch.DragTarget{
        key = "dice_roller_smash",
        moveable_t = function()
            return Moveable{
                T = {
                    x = G.jokers.T.x - 2.8,
                    y = G.jokers.T.y - 0.1,
                    w = 2.7,
                    h = G.jokers.T.h + 0.6,
                }
            }
        end,
        text = function(card)
            return copy_table(localize(card.ability.immutable.smashes < 9 and "ml_sgt_smash" or "ml_sgt_break"))
        end,
        colour = G.C.DICE_ROLLER,
        drag_condition = function(card)
            return card.area and card.area == G.jokers and card.config.center_key == "j_sgt_dice_roller" and G.GAME.story_mode
        end,
        active_check = function(card)
            local e = {config = {ref_table = card}}
            Sagatro.FUNCS.dice_roller_can_smash(e)
            return e.config.button ~= nil
        end,
        release_func = function(card)
            Sagatro.FUNCS.dice_roller_smash{config = {ref_table = card}}
        end,
    }
    SilkTouch.DragTarget{
        key = "die_roll",
        moveable_t = "sgt_dice_roller_roll",
        text = function(card)
            local roll_loc = copy_table(localize("ml_sgt_roll"))
            roll_loc[#roll_loc+1] = localize('$')..card.ability.roll_cost
            return roll_loc
        end,
        colour = G.C.DICE_ROLLER,
        drag_condition = function(card)
            return card.area and card.area == G.jokers and card.ability.set == "sgt_Die"
        end,
        active_check = function(card)
            local e = {config = {ref_table = card}}
            Sagatro.FUNCS.die_can_roll(e)
            return e.config.button ~= nil
        end,
        release_func = function(card)
            Sagatro.FUNCS.die_roll{config = {ref_table = card}}
        end,
    }
    SilkTouch.DragTarget{
        key = "pip_apply",
        moveable_t = "sgt_join",
        text = function(card)
            return copy_table(localize("ml_sgt_apply"))
        end,
        colour = G.C.DICE_ROLLER,
        drag_condition = function(card)
            return card.area and card.area == G.jokers and card.config.center.pip_index
        end,
        active_check = function(card)
            local e = {config = {ref_table = card}}
            Sagatro.FUNCS.pip_can_apply(e)
            return e.config.button ~= nil
        end,
        release_func = function(card)
            Sagatro.FUNCS.pip_apply{config = {ref_table = card}}
        end,
    }
    SilkTouch.DragTarget{
        key = "pip_buy_and_apply",
        moveable_t = "S_buy_and_use",
        text = function(card)
            local buy_use_loc = copy_table(localize("ml_sgt_buy_and_apply"))
            buy_use_loc[#buy_use_loc+1] = localize("$")..card.cost
            return buy_use_loc
        end,
        colour = G.C.DICE_ROLLER,
        drag_condition = function(card)
            return card.area and (card.area == G.shop_jokers or card.area == G.shop_vouchers or card.area == G.shop_booster) and card.config.center.pip_index
        end,
        active_check = function(card)
            local e = {config = {ref_table = card, id = "buy_and_apply"}}
            Sagatro.FUNCS.pip_can_apply(e)
            return e.config.button ~= nil
        end,
        release_func = function(card)
            Sagatro.FUNCS.pip_apply{config = {ref_table = card, id = "buy_and_apply"}}
        end,
    }
end