---@type SMODS.Achievement
local persistence = {
    key = "persistence",
    reset_on_startup = Sagatro.debug,
    unlock_condition = function(self, args)
        if args.type == "persistence" and args.amount >= 30 then
            return true
        end
    end
}

---@type SMODS.Achievement
local wet_solar_eclipse = {
    key = "wet_solar_eclipse",
    reset_on_startup = Sagatro.debug,
    unlock_condition = function(self, args)
        if args.type == "wet_solar_eclipse" and args.other_half then
            return true
        end
    end
}

---@type SMODS.Achievement
local peehs = {
    key = "peehs",
    reset_on_startup = Sagatro.debug,
    unlock_condition = function(self, args)
        if args.type == "peehs" then
            return true
        end
    end

}

---@type SMODS.Achievement
local porcelain = {
    key = "pm_bad_end_1",
    reset_on_startup = Sagatro.debug,
    unlock_condition = function(self, args)
        if args.type == "pm_bad_end_1" then
            return true
        end
    end
}

---@type SMODS.Achievement
local blindness = {
    key = "pm_bad_end_2",
    reset_on_startup = Sagatro.debug,
    unlock_condition = function(self, args)
        if args.type == "pm_bad_end_2" then
            return true
        end
    end
}

---@type SMODS.Achievement
local platinum = {
    key = "pm_normal_end_1",
    reset_on_startup = Sagatro.debug,
    unlock_condition = function(self, args)
        if args.type == "pm_normal_end_1" then
            return true
        end
    end
}

---@type SMODS.Achievement
local dawn = {
    key = "pm_normal_end_2",
    reset_on_startup = Sagatro.debug,
    unlock_condition = function(self, args)
        if args.type == "pm_normal_end_2" then
            return true
        end
    end
}

---@type SMODS.Achievement
local little_goody_2_shoes = {
    key = "pm_normal_end_3",
    reset_on_startup = Sagatro.debug,
    unlock_condition = function(self, args)
        if args.type == "pm_normal_end_3" then
            return true
        end
    end
}

---@type SMODS.Achievement
local witching_hour = {
    key = "pm_unknown_end_1",
    reset_on_startup = Sagatro.debug,
    unlock_condition = function(self, args)
        if args.type == "pm_unknown_end_1" then
            return true
        end
    end
}

---@type SMODS.Achievement
local shattered_delusion = {
    key = "pm_unknown_end_2",
    reset_on_startup = Sagatro.debug,
    unlock_condition = function(self, args)
        if args.type == "pm_unknown_end_2" then
            return true
        end
    end
}

---@type SMODS.Achievement
local curse_feast = {
    key = "curse_feast",
    reset_on_startup = Sagatro.debug,
    unlock_condition = function(self, args)
        if args.type == "curse_feast" then
            return true
        end
    end

}

local achievement_table = {
    persistence,
    wet_solar_eclipse,
    peehs,
    porcelain,
    blindness,
    platinum,
    dawn,
    little_goody_2_shoes,
    witching_hour,
    shattered_delusion,
    curse_feast,
}

for _, v in ipairs(achievement_table) do
    SMODS.Achievement(v)
end