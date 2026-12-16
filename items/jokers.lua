local storylines = {
    "alice_in_wonderland",
    "alice_in_mirrorworld",
    "20k_miles_under_the_sea",
    "pocket_mirror",
    "one_more_die",
    "misc_story",
}

for _, v in ipairs(storylines) do
    sendInfoMessage("Loading " .. v .. ".lua", "Sagatro")
    SMODS.load_file('items/jokers/'..v..'.lua')()
end

Sagatro.test_joker = {
    hyperscore = {1, 1}
}

if Sagatro.debug then
    SMODS.Joker{
        key = "test",
        name = "Test Joker",
        loc_txt = {
            name = "Test Joker",
            text = {
                "This joker does {C:attention}something{}",
                "on {C:dark_edition}HuyTheKiller{}'s demand",
                "",
                "Current effect:",
                "{X:dark_edition,C:white}#1##2##3##4#{} Score",
            }
        },
        config = {},
        blueprint_compat = true,
        eternal_compat = true,
        perishable_compat = true,
        calculate = function(self, card, context)
            if context.after then
                local ret = {}
                if next(Sagatro.test_joker.hyperscore) then
                    local operator = "sgt_e_score"
                    if Sagatro.test_joker.hyperscore[1] == 1 then
                        operator = "sgt_e_score"
                    elseif Sagatro.test_joker.hyperscore[1] == 2 then
                        operator = "sgt_ee_score"
                    elseif Sagatro.test_joker.hyperscore[1] == 3 then
                        operator = "sgt_eee_score"
                    elseif Sagatro.test_joker.hyperscore[1] >= 4 then
                        operator = "sgt_hyper_score"
                    end
                    if operator ~= "sgt_hyper_score" then
                        ret[operator] = Sagatro.test_joker.hyperscore[2]
                    else
                        ret[operator] = {Sagatro.test_joker.hyperscore[1], Sagatro.test_joker.hyperscore[2]}
                    end
                end
                return ret
            end
        end,
        in_pool = function(self, args)
            return false
        end,
        loc_vars = function(self, info_queue, card)
            return {vars = {"{", Sagatro.test_joker.hyperscore[1], "}", Sagatro.test_joker.hyperscore[2]}}
        end,
    }
end