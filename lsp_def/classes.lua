---@meta

---@class Sagatro.EventChain: SMODS.GameObject
---@field delay? number Delay between events in the chain.
---@field first_delay? boolean `true` if the first function in chain has a delay.
---@field func_list? (fun(): (number?, (fun(): boolean)?))[] An array of functions that may return the delay value and/or a function that returns boolean.
---@field super? SMODS.GameObject|table Parent class.
---@field obj_table? table<string, Sagatro.EventChain|table> Table of objects registered to this class.
---@field obj_buffer? string[] Array of keys to all objects registered to this class.
---@field __call? fun(self: Sagatro.EventChain|table, o: Sagatro.EventChain|table): nil|table|Sagatro.EventChain
---@field extend? fun(self: Sagatro.EventChain|table, o: Sagatro.EventChain|table): table Primary method of creating a class.
---@field check_duplicate_register? fun(self: Sagatro.EventChain|table): boolean? Ensures objects already registered will not register.
---@field check_duplicate_key? fun(self: Sagatro.EventChain|table): boolean? Ensures objects with duplicate keys will not register. Checked on `__call` but not `take_ownership`. For take_ownership, the key must exist.
---@field register? fun(self: Sagatro.EventChain|table) Registers the object.
---@field check_dependencies? fun(self: Sagatro.EventChain|table): boolean? Returns `true` if there's no failed dependencies.
---@field process_loc_text? fun(self: Sagatro.EventChain|table) Called during `inject_class`. Handles injecting loc_text.
---@field send_to_subclasses? fun(self: Sagatro.EventChain|table, func: string, ...: any) Starting from this class, recusively searches for functions with the given key on all subordinate classes and run all found functions with the given arguments.
---@field pre_inject_class? fun(self: Sagatro.EventChain|table) Called before `inject_class`. Injects and manages class information before object injection.
---@field post_inject_class? fun(self: Sagatro.EventChain|table) Called after `inject_class`. Injects and manages class information after object injection.
---@field inject_class? fun(self: Sagatro.EventChain|table) Injects all direct instances of class objects by calling `obj:inject` and `obj:process_loc_text`. Also injects anything necessary for the class itself. Only called if class has defined both `obj_table` and `obj_buffer`.
---@field inject? fun(self: Sagatro.EventChain|table, i?: number) Called during `inject_class`. Injects the object into the game.
---@field take_ownership? fun(self: Sagatro.EventChain|table, key: string, obj: Sagatro.EventChain|table, silent?: boolean): nil|table|Sagatro.EventChain Takes control of vanilla objects. Child class must have get_obj for this to function.
---@field get_obj? fun(self: Sagatro.EventChain|table, key: string): Sagatro.EventChain|table? Returns an object if one matches the `key`.
---@overload fun(self: Sagatro.EventChain): Sagatro.EventChain
Sagatro.EventChain = setmetatable({}, {
    __call = function(self)
        return self
    end
})

---@type table<string, Sagatro.EventChain|table>
Sagatro.EventChains = {}

---@type {chain_key?: string, new_chain_delay?: number, chain_block?: fun():boolean}
Sagatro.EventChainUtils = {}

---@class Sagatro.Storyline: SMODS.Center
---@field obj_table? table<string, Sagatro.Storyline|table> Table of objects registered to this class. 
---@field super? SMODS.Center|table Parent class. 
---@field atlas? string Key to the center's atlas. 
---@field pos? table|{x: integer, y: integer} Position of the center's sprite. 
---@field soul_atlas? string Key to the center's soul atlas. 
---@field soul_pos? table|{x: integer, y: integer, draw?: fun(card: Card|table, scale_mod?: number, rotate_mod?: number)} Position of the "soul" sprite. Separate front layer sprite that hovers over the card. 
---@field unlocked? boolean Sets the unlock state of the center. 
---@field discovered? boolean Sets the discovery state of the center. 
---@field no_collection? boolean|fun(self: Sagatro.Storyline|table, args?:table):boolean Sets whether the card shows up in the collections menu. 
---@field loc_txt? table|{name: string|string[], text: string[]|string[][]} Contains strings used for displaying text related to this object. 
---@field pools? string[] Array of keys to ObjectTypes this center will be added to.
---@field cost? number Sell cost of this center. 
---@field no_pool_flag? string Key to a pool flag defined in `G.GAME.pool_flags`. This center is removed from pools as long as this flag is `true`. 
---@field yes_pool_flag? string Key to the pool flag defined in `G.GAME.pool_flags`. This center is removed from pools as long as this flag is `false`. 
---@field eternal_compat? boolean Sets whether the center can have "Eternal" sticker. 
---@field perishable_compat? boolean Sets whether the center can have "Perishable" sticker. 
---@field display_size? table|{w: integer, h: integer} Changes the display size of card. 
---@field pixel_size? table|{w: integer, h: integer} Change the size of the sprite drawn onto the card.
---@field badge_text_colour? table Colour of the label for the badge (supersedes Rarities and ConsumableTypes).
---@field badge_colour? table Colour of the badge (supersedes Rarities and ConsumableTypes).
---@field starting_jokers? string[] Jokers to add at run start to instantly initialize a certain storyline.
---@field joker_list? string[] The list of joker keys to add to `Sagatro.StorylinePools[storyline_key]`.
---@field __call? fun(self: Sagatro.Storyline|table, o: Sagatro.Storyline|table): nil|table|Sagatro.Storyline
---@field extend? fun(self: Sagatro.Storyline|table, o: Sagatro.Storyline|table): table Primary method of creating a class. 
---@field check_duplicate_register? fun(self: Sagatro.Storyline|table): boolean? Ensures objects already registered will not register. 
---@field check_duplicate_key? fun(self: Sagatro.Storyline|table): boolean? Ensures objects with duplicate keys will not register. Checked on `__call` but not `take_ownership`. For take_ownership, the key must exist. 
---@field register? fun(self: Sagatro.Storyline|table) Registers the object. 
---@field check_dependencies? fun(self: Sagatro.Storyline|table): boolean? Returns `true` if there's no failed dependencies. 
---@field process_loc_text? fun(self: Sagatro.Storyline|table) Called during `inject_class`. Handles injecting loc_text. 
---@field send_to_subclasses? fun(self: Sagatro.Storyline|table, func: string, ...: any) Starting from this class, recusively searches for functions with the given key on all subordinate classes and run all found functions with the given arguments. 
---@field pre_inject_class? fun(self: Sagatro.Storyline|table) Called before `inject_class`. Injects and manages class information before object injection. 
---@field post_inject_class? fun(self: Sagatro.Storyline|table) Called after `inject_class`. Injects and manages class information after object injection. 
---@field inject_class? fun(self: Sagatro.Storyline|table) Injects all direct instances of class objects by calling `obj:inject` and `obj:process_loc_text`. Also injects anything necessary for the class itself. Only called if class has defined both `obj_table` and `obj_buffer`. 
---@field inject? fun(self: Sagatro.Storyline|table, i?: number) Called during `inject_class`. Injects the object into the game. 
---@field take_ownership? fun(self: Sagatro.Storyline|table, key: string, obj: Sagatro.Storyline|table, silent?: boolean): nil|table|Sagatro.Storyline Takes control of vanilla objects. Child class must have get_obj for this to function
---@field get_obj? fun(self: Sagatro.Storyline|table, key: string): Sagatro.Storyline|table? Returns an object if one matches the `key`. 
---@field delete? fun(self: Sagatro.Storyline|table): boolean? Removes provided center. 
---@field generate_ui? fun(self: Sagatro.Storyline|table, info_queue: table, card: Card|table, desc_nodes: table, specific_vars: table, full_UI_table: table) Provides complex control over the UI display of the card. See [`generate_ui`](https://docs.smods.dev/API%20Documentation/Localization#generate_ui-advanced) documentation for details. 
---@field loc_vars? fun(self: Sagatro.Storyline|table, info_queue: table, card: Card|table): table? Provides simple control over displaying descriptions and tooltips of the card. See [`loc_vars`](https://docs.smods.dev/API%20Documentation/Localization#loc_vars) documentation for return value details. 
---@field locked_loc_vars? fun(self: Sagatro.Storyline|table, info_queue: table, card: Card|table): table Provides simple control over displaying descriptions and toolips of this center when not unlocked. 
---@field check_for_unlock? fun(self: Sagatro.Storyline|table, args: table): boolean? Configures unlock conditions. See vanilla implementation of `check_for_unlock` for details on `args` parameters. 
---@field set_badges? fun(self: Sagatro.Storyline|table, card: Card|table, badges: table) Append `badges` for additional badges on the UI display of the card. To override the rarity/card type badge, see `Sagatro.Storyline:set_card_type_badge()`. 
---@field set_card_type_badge? fun(self: Sagatro.Storyline|table, card: Card|table, badges: table) Overrides the rarity/card type badges, allowing you to Append `badges` to replace them. To add extra badges, see `Sagatro.Storyline:set_badges()`. 
---@field draw? fun(self: Sagatro.Storyline|table, card: Card|table, layer: string) Draws the sprite and shader of the card. 
---@field update? fun(self: Sagatro.Storyline|table, card: Card|table, dt: number) Allows logic for this card to be run per-frame. 
---@field set_sprites? fun(self: Sagatro.Storyline|table, card: Card|table, front?: Card|table) Used for setting and manipulating sprites of the card when created or loaded. 
---@field load? fun(self: Sagatro.Storyline|table, card: Card|table, card_table: table, other_card?: table) Used when the card itself is being reloaded. 
---@field set_ability? fun(self: Sagatro.Storyline|table, card: Card|table, initial?: boolean, delay_sprites?: boolean) Sets up initial ability and size parameters for the card. 
---@field add_to_deck? fun(self: Sagatro.Storyline|table, card: Card|table, from_debuff: boolean) Allows modifying the game state when the card is being added. 
---@field remove_from_deck? fun(self: Sagatro.Storyline|table, card: Card|table, from_debuff: boolean) Allows modifying the game state when the card is being removed. 
---@field in_pool? fun(self: Sagatro.Storyline|table, args: table): boolean? , table? Allows configuring if the card is allowed to spawn. 
---@field calculate? fun(self: Sagatro.Storyline|table, card: Card|table, context: CalcContext|table): table?, boolean?  Calculates effects based on parameters in `context`. See [SMODS calculation](https://docs.smods.dev/API%20Documentation/Calculate-Functions) docs for details. 
---@field create_fake_card? fun(self: Sagatro.Storyline|table): table Creates a fake card representing this center. Used internally for `generate_ui` in cases where recieved `card` param is nil. 
---@field on_select? fun(self: Sagatro.Storyline|table, card: Card|table) Called when the card is selected from a booster pack. 
---@field select_card? string|{[string]: string}|(fun(self: Sagatro.Storyline|table, card: Card|table, pack: SMODS.Booster|table): string|{[string]: string}, boolean?) Key to the CardArea (e.x. `G[Sagatro.Storyline.select_card]`). As a table, each key-value pair is a card set as key and CardArea string as values. Or return either formers as a function. May also return a second value of boolean to indicate card can be selected and used at the same time. 
---@overload fun(self: Sagatro.Storyline): Sagatro.Storyline
Sagatro.Storyline = setmetatable({}, {
    __call = function(self)
        return self
    end
})

---@type table<string, Sagatro.Storyline|table>
Sagatro.Storylines = {}

---@type SMODS.Center[]
Sagatro.StorylinePools = {}

---@class Sagatro.Enchantment: SMODS.Consumable
---@field super? SMODS.Consumable|table Parent class. 
---@field hidden? boolean Sets if this consumable is considered "legendary" (e.x. behaves like "The Soul"). 
---@field soul_set? string Key to the ConsumableType set this consumable can replace. Requires `hidden` to be true.
---@field soul_rate? number Chance this card replaces a consumable. Requires `hidden` to be true.
---@field type? SMODS.ConsumableType|table ConsumableType this center belongs to. 
---@field legendaries? (Sagatro.Enchantment|table)[] All injected "legendary" consumables.
---@field disable_shine? boolean If true, disables the default shine shader (for Spectrals).
---@field max_level? 1|2|3|4 Highest possible level for the Enchantment linked to this consumable.
---@field identifier? string The string key without consumable prefix.
---@field use_funcs? (fun(self: Sagatro.Enchantment|table, card: Card|table, area: CardArea|table, copier?: table))[] Define a set of behaviors corresponding to each level when this consumable is used.
---@field undo_funcs? fun()[] Define a set of behaviors to undo effects corresponding to each level when the respective enchantment of this consumable is removed.
---@field __call? fun(self: Sagatro.Enchantment|table, o: Sagatro.Enchantment|table): nil|table|Sagatro.Enchantment
---@field extend? fun(self: Sagatro.Enchantment|table, o: Sagatro.Enchantment|table): table Primary method of creating a class. 
---@field check_duplicate_register? fun(self: Sagatro.Enchantment|table): boolean? Ensures objects already registered will not register. 
---@field check_duplicate_key? fun(self: Sagatro.Enchantment|table): boolean? Ensures objects with duplicate keys will not register. Checked on `__call` but not `take_ownership`. For take_ownership, the key must exist. 
---@field register? fun(self: Sagatro.Enchantment|table) Registers the object. 
---@field check_dependencies? fun(self: Sagatro.Enchantment|table): boolean? Returns `true` if there's no failed dependencies. 
---@field process_loc_text? fun(self: Sagatro.Enchantment|table) Called during `inject_class`. Handles injecting loc_text. 
---@field send_to_subclasses? fun(self: Sagatro.Enchantment|table, func: string, ...: any) Starting from this class, recusively searches for functions with the given key on all subordinate classes and run all found functions with the given arguments. 
---@field pre_inject_class? fun(self: Sagatro.Enchantment|table) Called before `inject_class`. Injects and manages class information before object injection. 
---@field post_inject_class? fun(self: Sagatro.Enchantment|table) Called after `inject_class`. Injects and manages class information after object injection. 
---@field inject_class? fun(self: Sagatro.Enchantment|table) Injects all direct instances of class objects by calling `obj:inject` and `obj:process_loc_text`. Also injects anything necessary for the class itself. Only called if class has defined both `obj_table` and `obj_buffer`. 
---@field inject? fun(self: Sagatro.Enchantment|table, i?: number) Called during `inject_class`. Injects the object into the game. 
---@field take_ownership? fun(self: Sagatro.Enchantment|table, key: string, obj: Sagatro.Enchantment|table, silent?: boolean): nil|table|Sagatro.Enchantment Takes control of vanilla objects. Child class must have get_obj for this to function
---@field get_obj? fun(self: Sagatro.Enchantment|table, key: string): Sagatro.Enchantment|table? Returns an object if one matches the `key`. 
---@field use? fun(self: Sagatro.Enchantment|table, card: Card|table, area: CardArea|table, copier?: table) Defines behaviour when this consumable is used. 
---@field can_use? fun(self: Sagatro.Enchantment|table, card: Card|table): boolean? Return `true` if the consumable is allowed to be used. 
---@field keep_on_use? fun(self: Sagatro.Enchantment|table, card: Card|table): boolean? Return `true` if the consumable should stay after use.
---@field calc_dollar_bonus? fun(self: Sagatro.Enchantment|table, card: Card|table): number?, {text?:string, text_colour?:table, scale?:number, key?:string, set?:string}? Calculates reward money. 
---@field calc_scaling? fun(self: Sagatro.Enchantment|table, card: Card|table, other_card: Card|table, scaling_value: number, scalar_value: number, args: table): table? @**[DEPRECATED]** Use `calculate` with `context.scaling_card` instead. ~Called by `SMODS.scale_card`. Allows detection and modification of cards when scaling values. The return may include a `scaling_value` or `scalar_value` field to modify those values or any standard calculation return.~
---@field can_sell? fun(self: Sagatro.Enchantment|table, card: Card|table, context: unknown?):boolean? Allows configuring if the card is allowed to be sold. (Context is not used in vanilla and it's not the same as `calculate`)
---@overload fun(self: Sagatro.Enchantment): Sagatro.Enchantment
Sagatro.Enchantment = setmetatable({}, {
    __call = function(self)
        return self
    end
})

---@type table<string, Sagatro.Enchantment|table>
Sagatro.Enchantments = {}

---@class Sagatro.Die: SMODS.Center
---@field obj_table? table<string, Sagatro.Die|table> Table of objects registered to this class. 
---@field super? SMODS.Center|table Parent class. 
---@field atlas? string Key to the center's atlas. 
---@field pos? table|{x: integer, y: integer} Position of the center's sprite. 
---@field soul_atlas? string Key to the center's soul atlas. 
---@field soul_pos? table|{x: integer, y: integer, draw?: fun(card: Card|table, scale_mod?: number, rotate_mod?: number)} Position of the "soul" sprite. Separate front layer sprite that hovers over the card. 
---@field unlocked? boolean Sets the unlock state of the center. 
---@field discovered? boolean Sets the discovery state of the center. 
---@field no_collection? boolean|fun(self: Sagatro.Die|table, args?:table):boolean Sets whether the card shows up in the collections menu. 
---@field loc_txt? table|{name: string|string[], text: string[]|string[][]} Contains strings used for displaying text related to this object. 
---@field pools? string[] Array of keys to ObjectTypes this center will be added to.
---@field cost? number Sell cost of this center. 
---@field no_pool_flag? string Key to a pool flag defined in `G.GAME.pool_flags`. This center is removed from pools as long as this flag is `true`. 
---@field yes_pool_flag? string Key to the pool flag defined in `G.GAME.pool_flags`. This center is removed from pools as long as this flag is `false`. 
---@field eternal_compat? boolean Sets whether the center can have "Eternal" sticker. 
---@field perishable_compat? boolean Sets whether the center can have "Perishable" sticker. 
---@field display_size? table|{w: integer, h: integer} Changes the display size of card. 
---@field pixel_size? table|{w: integer, h: integer} Change the size of the sprite drawn onto the card.
---@field badge_text_colour? table Colour of the label for the badge (supersedes Rarities and ConsumableTypes).
---@field badge_colour? table Colour of the badge (supersedes Rarities and ConsumableTypes).
---@field get_initial_pips? fun(self: Sagatro.Die|table, card: Card|table): string[] The initial array of pips (pips are jokers) this die holds.
---@field __call? fun(self: Sagatro.Die|table, o: Sagatro.Die|table): nil|table|Sagatro.Die
---@field extend? fun(self: Sagatro.Die|table, o: Sagatro.Die|table): table Primary method of creating a class. 
---@field check_duplicate_register? fun(self: Sagatro.Die|table): boolean? Ensures objects already registered will not register. 
---@field check_duplicate_key? fun(self: Sagatro.Die|table): boolean? Ensures objects with duplicate keys will not register. Checked on `__call` but not `take_ownership`. For take_ownership, the key must exist. 
---@field register? fun(self: Sagatro.Die|table) Registers the object. 
---@field check_dependencies? fun(self: Sagatro.Die|table): boolean? Returns `true` if there's no failed dependencies. 
---@field process_loc_text? fun(self: Sagatro.Die|table) Called during `inject_class`. Handles injecting loc_text. 
---@field send_to_subclasses? fun(self: Sagatro.Die|table, func: string, ...: any) Starting from this class, recusively searches for functions with the given key on all subordinate classes and run all found functions with the given arguments. 
---@field pre_inject_class? fun(self: Sagatro.Die|table) Called before `inject_class`. Injects and manages class information before object injection. 
---@field post_inject_class? fun(self: Sagatro.Die|table) Called after `inject_class`. Injects and manages class information after object injection. 
---@field inject_class? fun(self: Sagatro.Die|table) Injects all direct instances of class objects by calling `obj:inject` and `obj:process_loc_text`. Also injects anything necessary for the class itself. Only called if class has defined both `obj_table` and `obj_buffer`. 
---@field inject? fun(self: Sagatro.Die|table, i?: number) Called during `inject_class`. Injects the object into the game. 
---@field take_ownership? fun(self: Sagatro.Die|table, key: string, obj: Sagatro.Die|table, silent?: boolean): nil|table|Sagatro.Die Takes control of vanilla objects. Child class must have get_obj for this to function
---@field get_obj? fun(self: Sagatro.Die|table, key: string): Sagatro.Die|table? Returns an object if one matches the `key`. 
---@field delete? fun(self: Sagatro.Die|table): boolean? Removes provided center. 
---@field generate_ui? fun(self: Sagatro.Die|table, info_queue: table, card: Card|table, desc_nodes: table, specific_vars: table, full_UI_table: table) Provides complex control over the UI display of the card. See [`generate_ui`](https://docs.smods.dev/API%20Documentation/Localization#generate_ui-advanced) documentation for details. 
---@field loc_vars? fun(self: Sagatro.Die|table, info_queue: table, card: Card|table): table? Provides simple control over displaying descriptions and tooltips of the card. See [`loc_vars`](https://docs.smods.dev/API%20Documentation/Localization#loc_vars) documentation for return value details. 
---@field locked_loc_vars? fun(self: Sagatro.Die|table, info_queue: table, card: Card|table): table Provides simple control over displaying descriptions and toolips of this center when not unlocked. 
---@field check_for_unlock? fun(self: Sagatro.Die|table, args: table): boolean? Configures unlock conditions. See vanilla implementation of `check_for_unlock` for details on `args` parameters. 
---@field set_badges? fun(self: Sagatro.Die|table, card: Card|table, badges: table) Append `badges` for additional badges on the UI display of the card. To override the rarity/card type badge, see `Sagatro.Die:set_card_type_badge()`. 
---@field set_card_type_badge? fun(self: Sagatro.Die|table, card: Card|table, badges: table) Overrides the rarity/card type badges, allowing you to Append `badges` to replace them. To add extra badges, see `Sagatro.Die:set_badges()`. 
---@field draw? fun(self: Sagatro.Die|table, card: Card|table, layer: string) Draws the sprite and shader of the card. 
---@field update? fun(self: Sagatro.Die|table, card: Card|table, dt: number) Allows logic for this card to be run per-frame. 
---@field set_sprites? fun(self: Sagatro.Die|table, card: Card|table, front?: Card|table) Used for setting and manipulating sprites of the card when created or loaded. 
---@field load? fun(self: Sagatro.Die|table, card: Card|table, card_table: table, other_card?: table) Used when the card itself is being reloaded. 
---@field set_ability? fun(self: Sagatro.Die|table, card: Card|table, initial?: boolean, delay_sprites?: boolean) Sets up initial ability and size parameters for the card. 
---@field add_to_deck? fun(self: Sagatro.Die|table, card: Card|table, from_debuff: boolean) Allows modifying the game state when the card is being added. 
---@field remove_from_deck? fun(self: Sagatro.Die|table, card: Card|table, from_debuff: boolean) Allows modifying the game state when the card is being removed. 
---@field in_pool? fun(self: Sagatro.Die|table, args: table): boolean? , table? Allows configuring if the card is allowed to spawn. 
---@field calculate? fun(self: Sagatro.Die|table, card: Card|table, context: CalcContext|table): table?, boolean?  Calculates effects based on parameters in `context`. See [SMODS calculation](https://docs.smods.dev/API%20Documentation/Calculate-Functions) docs for details. 
---@field create_fake_card? fun(self: Sagatro.Die|table): table Creates a fake card representing this center. Used internally for `generate_ui` in cases where recieved `card` param is nil. 
---@field on_select? fun(self: Sagatro.Die|table, card: Card|table) Called when the card is selected from a booster pack. 
---@field select_card? string|{[string]: string}|(fun(self: Sagatro.Die|table, card: Card|table, pack: SMODS.Booster|table): string|{[string]: string}, boolean?) Key to the CardArea (e.x. `G[Sagatro.Die.select_card]`). As a table, each key-value pair is a card set as key and CardArea string as values. Or return either formers as a function. May also return a second value of boolean to indicate card can be selected and used at the same time. 
---@overload fun(self: Sagatro.Die): Sagatro.Die
Sagatro.Die = setmetatable({}, {
    __call = function(self)
        return self
    end
})

---@type table<string, Sagatro.Die|table>
Sagatro.Dice = {}

---@class Sagatro.Pip: SMODS.Center
---@field obj_table? table<string, Sagatro.Pip|table> Table of objects registered to this class. 
---@field super? SMODS.Center|table Parent class. 
---@field atlas? string Key to the center's atlas. 
---@field pos? table|{x: integer, y: integer} Position of the center's sprite. 
---@field soul_atlas? string Key to the center's soul atlas. 
---@field soul_pos? table|{x: integer, y: integer, draw?: fun(card: Card|table, scale_mod?: number, rotate_mod?: number)} Position of the "soul" sprite. Separate front layer sprite that hovers over the card. 
---@field unlocked? boolean Sets the unlock state of the center. 
---@field discovered? boolean Sets the discovery state of the center. 
---@field no_collection? boolean|fun(self: Sagatro.Pip|table, args?:table):boolean Sets whether the card shows up in the collections menu. 
---@field loc_txt? table|{name: string|string[], text: string[]|string[][]} Contains strings used for displaying text related to this object. 
---@field pools? string[] Array of keys to ObjectTypes this center will be added to.
---@field cost? number Sell cost of this center. 
---@field no_pool_flag? string Key to a pool flag defined in `G.GAME.pool_flags`. This center is removed from pools as long as this flag is `true`. 
---@field yes_pool_flag? string Key to the pool flag defined in `G.GAME.pool_flags`. This center is removed from pools as long as this flag is `false`. 
---@field eternal_compat? boolean Sets whether the center can have "Eternal" sticker. 
---@field perishable_compat? boolean Sets whether the center can have "Perishable" sticker. 
---@field display_size? table|{w: integer, h: integer} Changes the display size of card. 
---@field pixel_size? table|{w: integer, h: integer} Change the size of the sprite drawn onto the card.
---@field badge_text_colour? table Colour of the label for the badge (supersedes Rarities and ConsumableTypes).
---@field badge_colour? table Colour of the badge (supersedes Rarities and ConsumableTypes).
---@field pip_index? integer The pip count this pip represents.
---@field pip_family? string The pip family this pip belongs to. Pips may not always belong to a family.
---@field allow_any_pip_index? boolean Allow this pip to be applied to any pip index without requiring Dice Mastery.
---@field pip_calculate? fun(self: Sagatro.Pip|table, card: Card|table, context: CalcContext|table): table?, boolean?  Calculates effects based on parameters in `context`. See [SMODS calculation](https://docs.smods.dev/API%20Documentation/Calculate-Functions) docs for details. 
---@field pip_add_to_deck? fun(self: Sagatro.Pip|table, card: Card|table, from_debuff: boolean) Allows modifying the game state when a die rolls into this pip (undebuffing the die showing this pip also counts with `from_debuff` flag set to `true`). 
---@field pip_remove_from_deck? fun(self: Sagatro.Pip|table, card: Card|table, from_debuff: boolean) Allows modifying the game state when a die rolls from this pip (debuffing the die showing this pip also counts with `from_debuff` flag set to `true`). 
---@field pip_update? fun(self: Sagatro.Pip|table, card: Card|table, dt: number) Allows logic for this pip to be run per-frame while on a die. 
---@field no_front? boolean Flag to check if this pip's center is drawn as `card.children.front` while on its own.
---@field no_die_front? boolean Flag to check if this pip's center is drawn as `card.children.front` while on a die.
---@field __call? fun(self: Sagatro.Pip|table, o: Sagatro.Pip|table): nil|table|Sagatro.Pip
---@field extend? fun(self: Sagatro.Pip|table, o: Sagatro.Pip|table): table Primary method of creating a class. 
---@field check_duplicate_register? fun(self: Sagatro.Pip|table): boolean? Ensures objects already registered will not register. 
---@field check_duplicate_key? fun(self: Sagatro.Pip|table): boolean? Ensures objects with duplicate keys will not register. Checked on `__call` but not `take_ownership`. For take_ownership, the key must exist. 
---@field register? fun(self: Sagatro.Pip|table) Registers the object. 
---@field check_dependencies? fun(self: Sagatro.Pip|table): boolean? Returns `true` if there's no failed dependencies. 
---@field process_loc_text? fun(self: Sagatro.Pip|table) Called during `inject_class`. Handles injecting loc_text. 
---@field send_to_subclasses? fun(self: Sagatro.Pip|table, func: string, ...: any) Starting from this class, recusively searches for functions with the given key on all subordinate classes and run all found functions with the given arguments. 
---@field pre_inject_class? fun(self: Sagatro.Pip|table) Called before `inject_class`. Injects and manages class information before object injection. 
---@field post_inject_class? fun(self: Sagatro.Pip|table) Called after `inject_class`. Injects and manages class information after object injection. 
---@field inject_class? fun(self: Sagatro.Pip|table) Injects all direct instances of class objects by calling `obj:inject` and `obj:process_loc_text`. Also injects anything necessary for the class itself. Only called if class has defined both `obj_table` and `obj_buffer`. 
---@field inject? fun(self: Sagatro.Pip|table, i?: number) Called during `inject_class`. Injects the object into the game. 
---@field take_ownership? fun(self: Sagatro.Pip|table, key: string, obj: Sagatro.Pip|table, silent?: boolean): nil|table|Sagatro.Pip Takes control of vanilla objects. Child class must have get_obj for this to function
---@field get_obj? fun(self: Sagatro.Pip|table, key: string): Sagatro.Pip|table? Returns an object if one matches the `key`. 
---@field delete? fun(self: Sagatro.Pip|table): boolean? Removes provided center. 
---@field generate_ui? fun(self: Sagatro.Pip|table, info_queue: table, card: Card|table, desc_nodes: table, specific_vars: table, full_UI_table: table) Provides complex control over the UI display of the card. See [`generate_ui`](https://docs.smods.dev/API%20Documentation/Localization#generate_ui-advanced) documentation for details. 
---@field loc_vars? fun(self: Sagatro.Pip|table, info_queue: table, card: Card|table): table? Provides simple control over displaying descriptions and tooltips of the card. See [`loc_vars`](https://docs.smods.dev/API%20Documentation/Localization#loc_vars) documentation for return value details. 
---@field locked_loc_vars? fun(self: Sagatro.Pip|table, info_queue: table, card: Card|table): table Provides simple control over displaying descriptions and toolips of this center when not unlocked. 
---@field check_for_unlock? fun(self: Sagatro.Pip|table, args: table): boolean? Configures unlock conditions. See vanilla implementation of `check_for_unlock` for details on `args` parameters. 
---@field set_badges? fun(self: Sagatro.Pip|table, card: Card|table, badges: table) Append `badges` for additional badges on the UI display of the card. To override the rarity/card type badge, see `Sagatro.Pip:set_card_type_badge()`. 
---@field set_card_type_badge? fun(self: Sagatro.Pip|table, card: Card|table, badges: table) Overrides the rarity/card type badges, allowing you to Append `badges` to replace them. To add extra badges, see `Sagatro.Pip:set_badges()`. 
---@field draw? fun(self: Sagatro.Pip|table, card: Card|table, layer: string) Draws the sprite and shader of the card. 
---@field update? fun(self: Sagatro.Pip|table, card: Card|table, dt: number) Allows logic for this card to be run per-frame. 
---@field set_sprites? fun(self: Sagatro.Pip|table, card: Card|table, front?: Card|table) Used for setting and manipulating sprites of the card when created or loaded. 
---@field load? fun(self: Sagatro.Pip|table, card: Card|table, card_table: table, other_card?: table) Used when the card itself is being reloaded. 
---@field set_ability? fun(self: Sagatro.Pip|table, card: Card|table, initial?: boolean, delay_sprites?: boolean) Sets up initial ability and size parameters for the card. 
---@field add_to_deck? fun(self: Sagatro.Pip|table, card: Card|table, from_debuff: boolean) Allows modifying the game state when the card is being added. 
---@field remove_from_deck? fun(self: Sagatro.Pip|table, card: Card|table, from_debuff: boolean) Allows modifying the game state when the card is being removed. 
---@field in_pool? fun(self: Sagatro.Pip|table, args: table): boolean? , table? Allows configuring if the card is allowed to spawn. 
---@field calculate? fun(self: Sagatro.Pip|table, card: Card|table, context: CalcContext|table): table?, boolean?  Calculates effects based on parameters in `context`. See [SMODS calculation](https://docs.smods.dev/API%20Documentation/Calculate-Functions) docs for details. 
---@field create_fake_card? fun(self: Sagatro.Pip|table): table Creates a fake card representing this center. Used internally for `generate_ui` in cases where recieved `card` param is nil. 
---@field on_select? fun(self: Sagatro.Pip|table, card: Card|table) Called when the card is selected from a booster pack. 
---@field select_card? string|{[string]: string}|(fun(self: Sagatro.Pip|table, card: Card|table, pack: SMODS.Booster|table): string|{[string]: string}, boolean?) Key to the CardArea (e.x. `G[Sagatro.Pip.select_card]`). As a table, each key-value pair is a card set as key and CardArea string as values. Or return either formers as a function. May also return a second value of boolean to indicate card can be selected and used at the same time. 
---@overload fun(self: Sagatro.Pip): Sagatro.Pip
Sagatro.Pip = setmetatable({}, {
    __call = function(self)
        return self
    end
})

---@type table<string, Sagatro.Pip|table>
Sagatro.Pips = {}

---@type table<string, string[]>
Sagatro.PipFamilies = {}

---@class Sagatro.Curse: SMODS.Tag
---@field obj_table? table<string, Sagatro.Curse|table> Table of objects registered to this class. 
---@field super? SMODS.Tag|table Parent class. 
---@field atlas? string Key to the center's atlas. 
---@field pos? table|{x: integer, y: integer} Position of the center's sprite. 
---@field min_ante? number Minimum ante needed for this tag to appear. For more complex restrictions, use `Sagatro.Curse:in_pool()`. 
---@field discovered? boolean Sets the discovery state of the tag. 
---@field attributes? string[]|table<string,true> Array of Attributes this tag has. Converted into a dictionary after injection.
---@field no_mod_badges? boolean Hides the mod's badge from the tooltip.
---@field calculate? fun(self: Sagatro.Curse|table, tag: Tag|table, context: CalcContext): table?, boolean? Calculates effects based on parameters in `context`. See [SMODS calculation](https://docs.smods.dev/API%20Documentation/Calculate-Functions) docs for details. 
---@field add_to_deck? fun(self: Sagatro.Curse|table, tag: Tag|table) Allows modifying the game state when this curse is being added.
---@field remove_from_deck? fun(self: Sagatro.Curse|table, tag: Tag|table) Allows modifying the game state when this curse is being removed.
---@field __call? fun(self: Sagatro.Curse|table, o: Sagatro.Curse|table): nil|table|Sagatro.Curse
---@field extend? fun(self: Sagatro.Curse|table, o: Sagatro.Curse|table): table Primary method of creating a class. 
---@field check_duplicate_register? fun(self: Sagatro.Curse|table): boolean? Ensures objects already registered will not register. 
---@field check_duplicate_key? fun(self: Sagatro.Curse|table): boolean? Ensures objects with duplicate keys will not register. Checked on `__call` but not `take_ownership`. For take_ownership, the key must exist. 
---@field register? fun(self: Sagatro.Curse|table) Registers the object. 
---@field check_dependencies? fun(self: Sagatro.Curse|table): boolean? Returns `true` if there's no failed dependencies. 
---@field process_loc_text? fun(self: Sagatro.Curse|table) Called during `inject_class`. Handles injecting loc_text. 
---@field send_to_subclasses? fun(self: Sagatro.Curse|table, func: string, ...: any) Starting from this class, recusively searches for functions with the given key on all subordinate classes and run all found functions with the given arguments. 
---@field pre_inject_class? fun(self: Sagatro.Curse|table) Called before `inject_class`. Injects and manages class information before object injection. 
---@field post_inject_class? fun(self: Sagatro.Curse|table) Called after `inject_class`. Injects and manages class information after object injection. 
---@field inject_class? fun(self: Sagatro.Curse|table) Injects all direct instances of class objects by calling `obj:inject` and `obj:process_loc_text`. Also injects anything necessary for the class itself. Only called if class has defined both `obj_table` and `obj_buffer`. 
---@field inject? fun(self: Sagatro.Curse|table, i?: number) Called during `inject_class`. Injects the object into the game. 
---@field take_ownership? fun(self: Sagatro.Curse|table, key: string, obj: Sagatro.Curse|table, silent?: boolean): nil|table|Sagatro.Curse Takes control of vanilla objects. Child class must have get_obj for this to function
---@field get_obj? fun(self: Sagatro.Curse|table, key: string): Sagatro.Curse|table? Returns an object if one matches the `key`. 
---@field apply? fun(self: Sagatro.Curse|table, tag: Tag|table, context: table): any? Defines behaviour when a tag triggers. To trigger, call `Tag:yep()`. See [Sagatro.Curse](https://docs.smods.dev/Game%20Objects/Sagatro.Curse#api-methods) wiki for details. 
---@field set_ability? fun(self: Sagatro.Curse|table, tag: Tag|table) Sets up initial ability for the tag. Values should be stored in `tag.ability`. 
---@field generate_ui? fun(self: Sagatro.Curse|table, info_queue: table, tag: Tag|table, desc_nodes: table, specific_vars: table, full_UI_table: table) Provides complex control over the UI display of the tag. See [`generate_ui`](https://docs.smods.dev/API%20Documentation/Localization#generate_ui-advanced) documentation for details. 
---@field loc_vars? fun(self: Sagatro.Curse|table, info_queue: table, tag: Tag|table): table? Provides simple control over displaying descriptions and tooltips of the tag. See [`loc_vars`](https://docs.smods.dev/API%20Documentation/Localization#loc_vars) documentation for details. 
---@field in_pool? fun(self: Sagatro.Curse|table, args: table): nil|boolean, table? Allows configuring if the tag is allowed to spawn.
---@field get_weight? fun(self: Sagatro.Curse|table, weight: number, args: table?): number Used for finer control over this tag's weight with the object weights optional feature is enabled.
---@field draw? fun(self: Sagatro.Curse|table, sprite: Sprite|table) Draws the sprite and shader of the tag. 
---@overload fun(self: Sagatro.Curse): Sagatro.Curse
Sagatro.Curse = setmetatable({}, {
    __call = function(self)
        return self
    end
})

---@type table<string, Sagatro.Curse|table>
Sagatro.Curses = {}

---@class CalcContext: table
---@field sgt_played_cards? Card[]|table[] The list of cards being queued for playing a hand with. Happens at the same time as `context.press_play` but as a separate context.
---@field sgt_ante_interrupt? true Check if `true` for effects when "Up the Ante" is disabled.
---@field sgt_jjb_reduction? true Check if `true` for effects when Jubjub bird or similar cards make a cash-out into the previously defeated Boss Blind.
---@field sgt_undefined_roll? true Check if `true` for effects around an Indeterminate card being rolled.
---@field old_rank? string Key to the rank of a playing card before it is rolled, as Indeterminate or not.
---@field old_suit? string Key to the suit of a playing card before it is rolled, as Indeterminate or not.
---@field new_rank? string Key to the rank of a playing card after it is rolled, as Indeterminate or not.
---@field new_suit? string Key to the suit of a playing card after it is rolled, as Indeterminate or not.
---@field rolled_card? Card|table The card being rolled for a new rank and suit.
---@field sgt_undefined_rolls? true Check if `true` for effects around multiple Indeterminate cards being rolled at once.
---@field rolled_cards? Card[]|table[] The list of cards being rolled for a new rank and suit.
---@field sgt_mod_undefined_roll? true Check if `true` for effects around changing the desired rank and suit of a rolled playing card.
---@field sgt_mod_undefined_rolls? true Check if `true` for effects around changing the desired rank and suit of multiple rolled playing cards at once.
---@field sgt_mod_die_roll? true Check if `true` for effects around changing the desired index of a rolled die.
---@field die? Card|table The die being rolled.