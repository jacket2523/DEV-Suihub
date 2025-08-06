module suihub::marketplace {
    use sui::object::UID;
    use sui::tx_context::TxContext;
    use sui::transfer;
    use sui::coin;
    use sui::balance;
    use sui::table;
    use std::vector;
    use std::string;
    use sui::event;

    const MIN_PRICE: u64 = 1_000;
    const E_PRICE: u64 = 0;

    public struct ServiceListing has key, store {
        id: UID,
        provider: address,
        price: u64,
    }
    public struct Booking has key, store {
        id: UID,
        service_id: UID,
        buyer: address,
        amount: u64,
    }
    public struct Marketplace has key {
        id: UID,
        listings: table::Table<UID, ServiceListing>,
        bookings: table::Table<UID, Booking>,
        total_services: u64,
        total_bookings: u64,
    }

    public struct ServiceCreated has copy, drop {
        service_id: UID,
    }
    public struct ServiceBooked has copy, drop {
        booking_id: UID,
    }

    public entry fun init_market(ctx: &mut TxContext) {
        let m = Marketplace { id: object::new(ctx), listings: table::new(ctx), bookings: table::new(ctx), total_services: 0, total_bookings: 0 };
        transfer::share_object(m);
    }

    public entry fun create_service(
        market: &mut Marketplace,
        price: u64,
        ctx: &mut TxContext
    ) {
        assert!(price >= MIN_PRICE, E_PRICE);
        let provider = tx_context::sender(ctx);
        let s = ServiceListing { id: object::new(ctx), provider, price };
        let sid = object::id(&s);
        table::add(&mut market.listings, sid, s);
        market.total_services = market.total_services + 1;
        event::emit(ServiceCreated { service_id: sid });
    }

    public entry fun book_service(
        market: &mut Marketplace,
        service_id: UID,
        payment: coin::Coin<sui::sui::SUI>,
        ctx: &mut TxContext
    ) {
        let buyer = tx_context::sender(ctx);
        let s = table::borrow(&market.listings, service_id);
        let amount = coin::value(&payment);
        assert!(amount >= s.price, E_PRICE);
        let b = Booking { id: object::new(ctx), service_id, buyer, amount: s.price };
        let bid = object::id(&b);
        table::add(&mut market.bookings, bid, b);
        market.total_bookings = market.total_bookings + 1;
        event::emit(ServiceBooked { booking_id: bid });
    }
}
