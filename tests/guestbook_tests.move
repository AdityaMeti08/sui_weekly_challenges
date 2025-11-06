module your_module::guestbook_tests {
    use std::string::String;
    use sui::tx_context;
    use sui::clock;
    use your_module::guestbook;

    #[test]
    fun test_guestbook_create() {
        let ctx = tx_context::empty();
        guestbook::create_guestbook(&ctx);
    }

    #[test]
    fun test_post_message() {
        let ctx = tx_context::empty();
        let fake_clock: clock::Clock = clock::Clock { id: sui::object::UID { id: 0 }, timestamp_ms: 0 };
        let mut book = guestbook::Guestbook { id: sui::object::UID { id: 0 }, messages: vector::empty<guestbook::Message>() };
        guestbook::post_message(&mut book, String::utf8(b"Alice"), String::utf8(b"Hello Sui!"), &fake_clock, &ctx);
    }
}
