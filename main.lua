Sagatro = SMODS.current_mod
Sagatro.load_table = {
    jokers = true,
    storylines = true,
    decks_n_sleeves = true,
    blinds = true,
    streaks = true,
    ultra = true,
    quips = true,
    tags = true,
    misc = true,
    enchantments = true,
    dice_n_pips = true,
    curses = true,
    wishes = true,
    boosters = true,
    deckskin = true,
    challenges = true,
    achievements = true,
    event_chains = true,
    dragging = true,
    controller = true,
}
Sagatro.load_order = {
    "jokers",
    "storylines",
    "decks_n_sleeves",
    "blinds",
    "streaks",
    "ultra",
    "quips",
    "tags",
    "misc",
    "enchantments",
    "dice_n_pips",
    "curses",
    "wishes",
    "boosters",
    "deckskin",
    "challenges",
    "achievements",
    "event_chains",
    "dragging",
    "controller",
}

Sagatro.secondary_colour = darken(Sagatro.badge_colour, 0.4)

Sagatro.mod_compat = {
    talisman = next(SMODS.find_mod("Talisman")) or false,
}

Sagatro.metallic_enhancement_list = {
    "m_steel",
    "m_gold",
    "m_sgt_titanium",
    "m_sgt_platinum",
}

Sagatro.fragile_enhancement_list = {
    "m_glass",
    "m_sgt_nyx_glass",
}

Sagatro.necronomicon = {
    rarity_weight = {Common = 0, Uncommon = 3, Rare = 10, sgt_obscure = 25},
    rarity_order = {"sgt_obscure", "Rare", "Uncommon", "Common"},
    enhancement_weight = {
        m_bonus = 1, m_mult = 1, m_wild = 1, m_glass = 1, m_steel = 1, m_stone = 1, m_gold = 1, m_lucky = 1,
        m_sgt_favor = 2, m_sgt_exponent = 2, m_sgt_strange = 2, m_sgt_nyx_glass = 2, m_sgt_titanium = 2,
        m_sgt_abyss_stone = 2, m_sgt_platinum = 2, m_sgt_ancient_lucky = 2, m_sgt_omniscient = 5
    },
    edition_weight = {e_foil = 2, e_holo = 3, e_polychrome = 5, e_negative = 10, generic = 4},
    seal_weight = {generic = 3},
}

Sagatro.mad_hatter_whitelist = {
    "legendary",
    "cry_exotic",
    "entr_entropic",
}

Sagatro.ankh_exclusion_list = {
    "j_sgt_submarine",
    "j_sgt_mirror",
    "j_sgt_goldia",
    "j_sgt_fleta",
    "j_sgt_egliette",
    "j_sgt_harpae",
    "j_sgt_lisette",
    "m_sgt_mirror",
    "j_sgt_enjel",
    "j_sgt_platinum",
    "j_sgt_ozzy",
    "j_sgt_dice_roller",
}

Sagatro.optional_features = {
    retrigger_joker = true,
    post_trigger = true,
}

Sagatro.temp_areas = {}

Sagatro.regalia_list = {
    "j_sgt_pocket_mirror",
    "j_sgt_knife_fork",
    "j_sgt_rose_bell",
    "j_sgt_moon_hairbrush",
    "j_sgt_snow_scissors",
    "j_sgt_angel_scythe",
}

Sagatro.save_slots = 20
Sagatro.save_name_list = {}
Sagatro.save_name = "storymodesave"
if Sagatro.mod_compat.talisman then
    Sagatro.save_name = Sagatro.save_name.."_talisman"
end

if SMODS.custom_debuff_handling then
    for _, v in ipairs{"j_sgt_gryphon", "j_sgt_clownfish",
    "j_sgt_blue_tang", "j_sgt_mahimahi", "j_sgt_white_queen",
    "j_sgt_white_king", "j_sgt_snap_dragon_fly", "j_sgt_thor"} do
        table.insert(SMODS.custom_debuff_handling, v)
    end
end

-- Danger zone
Sagatro.debug = false
Sagatro.init_JDdebug = false
Sagatro.debug_info = {
    ["Loading game"] = true,
}

-- Load library files
local mod_path = "" .. Sagatro.path
local files = NFS.getDirectoryItems(mod_path .. "lib")
for _, file in ipairs(files) do
    sendInfoMessage("Loading library file " .. file, "Sagatro")
    SMODS.load_file("lib/" .. file)()
end

-- Load items if enabled
for _, v in ipairs(Sagatro.load_order) do
    if Sagatro.load_table[v] then
        sendInfoMessage("Loading " .. v .. ".lua", "Sagatro")
        SMODS.load_file('items/'..v..'.lua')()
    end
end

if not SMODS.Atlases.sgt_modicon then
    SMODS.Atlas{
        key = "modicon",
        path = "icon.png",
        px = 34,
        py = 34
    }
end

Sagatro.description_loc_vars = function()
    return { background_colour = G.C.CLEAR, text_colour = G.C.WHITE, scale = 1.2 }
end

Sagatro.ui_config = {
    colour = Sagatro.badge_colour,
    outline_colour = Sagatro.secondary_colour,
    tab_button_colour = Sagatro.secondary_colour,
    back_colour = Sagatro.secondary_colour,
    collection_option_cycle_colour = Sagatro.secondary_colour,
}