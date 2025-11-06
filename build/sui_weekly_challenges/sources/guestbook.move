module your_module::guestbook {
    use sui::object::{Self, UID};
    use sui::transfer;
    use sui::tx_context::{Self, TxContext};
    use std::string::String;
    use std::vector;
    use sui::clock::{Self, Clock};
    use sui::event;

    /// Shared guestbook
    struct Guestbook has key {
        id: UID,
        messages: vector<Message>,
    }

    /// Individual message entry
    struct Message has store, drop {
        author: address,
        name: String,
        content: String,
        timestamp: u64,
    }

    /// Event when message is posted
    struct MessagePosted has drop, copy {
        author: address,
        name: String,
        message_number: u64,
    }

    /// Initialize the guestbook (module-internal)
    fun init_internal(ctx: &mut TxContext) {
        let gb = Guestbook {
            id: object::new(ctx),
            messages: vector::empty<Message>(),
        };
        transfer::share_object(gb);
    }

    /// Public entry point to initialize the guestbook
    public entry fun create_guestbook(ctx: &mut TxContext) {
        init_internal(ctx);
    }

    /// Post a message to the guestbook
    public entry fun post_message(
        guestbook: &mut Guestbook,
        name: String,
        content: String,
        clock: &Clock,
        ctx: &mut TxContext
    ) {
        let ts = clock::timestamp_ms(clock);
        let author = tx_context::sender(ctx);
        let m = Message { author, name: name, content, timestamp: ts };
        vector::push_back(&mut guestbook.messages, m);
        let idx = vector::length(&guestbook.messages) - 1;
        let ev = MessagePosted { author, name, message_number: idx };
        event::emit(ev);
    }

    /// Get total message count
    public fun message_count(guestbook: &Guestbook): u64 {
        vector::length(&guestbook.messages)
    }

    /// Get a specific message (for reading)
    public fun get_message(
        guestbook: &Guestbook,
        index: u64
    ): &Message {
        vector::borrow(&guestbook.messages, index)
    }
}
