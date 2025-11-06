module your_module::todo_list_tests {
    use std::string::String;
    use sui::tx_context;
    use your_module::todo_list;

    #[test]
    fun test_create_list_and_add_task() {
        // Create a simple TxContext using the test helper
        let ctx = tx_context::empty();

        // We only test that functions compile and run without panic.
        todo_list::create_list(&ctx);
    }
}
