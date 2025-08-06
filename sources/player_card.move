module suihub::player_card {
    use sui::object::{UID, ID};
    use sui::tx_context::TxContext;
    use sui::transfer;
    use sui::table;
    use std::vector;
    use std::string;
    use std::option;
    use sui::url;
    use sui::event;

    // Rarity tiers
    const RARITY_COMMON: u8 = 0;
    const RARITY_UNCOMMON: u8 = 1;
    const RARITY_RARE: u8 = 2;
    const MIN_GIGS_RARE: u64 = 25;
    const MIN_RATING_RARE: u64 = 45;

    // Errors
    const E_NOT_OWNER: u64 = 0;
    const E_INVALID_UPGRADE: u64 = 1;

    // Card struct
    public struct PlayerCard has key, store {
        id: UID,
        owner: address,
        reliability: u64,
        quality: u64,
        rarity: u8,
        total_gigs: u64,
        average_rating: u64,
        version: u64,
    }

    // Registry
    public struct PlayerCardRegistry has key {
        id: UID,
        total_cards: u64,
        cards_by_owner: table::Table<address, vector<ID>>,
        cards_by_rarity: table::Table<u8, vector<ID>>,
    }

    // Events
    public struct PlayerCardMinted has copy, drop {
        card_id: ID,
        owner: address,
        rarity: u8,
    }
    public struct PlayerCardUpgraded has copy, drop {
        card_id: ID,
        old_rarity: u8,
        new_rarity: u8,
    }

    public entry fun init_registry(ctx: &mut TxContext) {
        let registry = PlayerCardRegistry {
            id: object::new(ctx),
            total_cards: 0,
            cards_by_owner: table::new(ctx),
            cards_by_rarity: table::new(ctx),
        };
        transfer::share_object(registry);
    }

    public entry fun mint_player_card(
        registry: &mut PlayerCardRegistry,
        reliability: u64,
        quality: u64,
        total_gigs: u64,
        average_rating: u64,
        ctx: &mut TxContext
    ) {
        let owner = tx_context::sender(ctx);
        let rarity = if (total_gigs >= MIN_GIGS_RARE && average_rating >= MIN_RATING_RARE) { RARITY_RARE } else { RARITY_COMMON };
        let card = PlayerCard {
            id: object::new(ctx), owner, reliability, quality,
            rarity, total_gigs, average_rating, version: 1,
        };
        let id = object::id(&card);
        add_card_to_registry(registry, owner, id, rarity);
        registry.total_cards = registry.total_cards + 1;
        transfer::transfer(card, owner);
        event::emit(PlayerCardMinted { card_id: id, owner, rarity });
    }

    public entry fun upgrade_card(
        registry: &mut PlayerCardRegistry,
        card_ref: &mut PlayerCard,
        new_reliability: u64,
        new_quality: u64,
        new_total_gigs: u64,
        new_average_rating: u64,
        ctx: &mut TxContext
    ) {
        let owner = tx_context::sender(ctx);
        assert!(card_ref.owner == owner, E_NOT_OWNER);
        let old = card_ref.rarity;
        let new = if (new_total_gigs >= MIN_GIGS_RARE && new_average_rating >= MIN_RATING_RARE) { RARITY_RARE } else { RARITY_COMMON };
        assert!(new >= old, E_INVALID_UPGRADE);
        card_ref.reliability = new_reliability;
        card_ref.quality = new_quality;
        card_ref.total_gigs = new_total_gigs;
        card_ref.average_rating = new_average_rating;
        card_ref.rarity = new;
        card_ref.version = card_ref.version + 1;
        if (new != old) { update_card_rarity(registry, owner, object::id(card_ref), old, new); }
        event::emit(PlayerCardUpgraded { card_id: object::id(card_ref), old_rarity: old, new_rarity: new });
    }

    fun add_card_to_registry(
        registry: &mut PlayerCardRegistry,
        owner: address,
        cid: ID,
        rarity: u8
    ) {
        if (!table::contains(&registry.cards_by_owner, owner)) {
            table::add(&mut registry.cards_by_owner, owner, vector::empty<ID>());
        };
        let mut v = table::borrow_mut(&mut registry.cards_by_owner, owner);
        vector::push_back(&mut v, cid);
        if (!table::contains(&registry.cards_by_rarity, rarity)) {
            table::add(&mut registry.cards_by_rarity, rarity, vector::empty<ID>());
        };
        let mut r = table::borrow_mut(&mut registry.cards_by_rarity, rarity);
        vector::push_back(&mut r, cid);
    }

    fun update_card_rarity(
        registry: &mut PlayerCardRegistry,
        owner: address,
        cid: ID,
        old: u8,
        new: u8
    ) {
        let mut or = table::borrow_mut(&mut registry.cards_by_rarity, old);
        vector::remove(or, vector::index_of(or, cid));
        if (!table::contains(&registry.cards_by_rarity, new)) {
            table::add(&mut registry.cards_by_rarity, new, vector::empty<ID>());
        };
        let mut nr = table::borrow_mut(&mut registry.cards_by_rarity, new);
        vector::push_back(&mut nr, cid);
    }
} 