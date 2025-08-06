module suihub::token_economy {
    use sui::object::UID;
    use sui::tx_context::TxContext;
    use sui::coin;
    use sui::transfer;
    use std::vector;
    use sui::event;
    use std::option;
    use sui::url;

    const DECIMALS: u8 = 9;
    const E_AUTH: u64 = 1;

    public struct SKILL has drop, store {}
    public struct TokenTreasury has key {
        id: UID,
        mint_cap: coin::MintCapability<SKILL>,
        burn_cap: coin::BurnCapability<SKILL>,
    }
    public struct TokensMinted has copy, drop {
        user: address,
        amount: u64,
    }

    public entry fun init_treasury(ctx: &mut TxContext) {
        let (m, b) = coin::create_currency<SKILL>(DECIMALS, b"SKILL", b"Skill", b"", option::none<url::Url>(), option::none<url::Url>(), ctx);
        let t = TokenTreasury { id: object::new(ctx), mint_cap: m, burn_cap: b };
        transfer::share_object(t);
    }

    public entry fun mint_tokens(
        treasury: &mut TokenTreasury,
        recipient: address,
        amount: u64,
        ctx: &mut TxContext
    ) {
        let _sender = tx_context::sender(ctx);
        let coins = coin::mint(&mut treasury.mint_cap, amount, ctx);
        transfer::public_transfer(coins, recipient);
        event::emit(TokensMinted { user: recipient, amount });
    }
}
