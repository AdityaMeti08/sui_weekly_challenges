module your_module::todo_list {
    use sui::object::{Self, UID};
    use sui::transfer;
    use sui::tx_context::{Self, TxContext};
    use std::string::String;
    use std::vector;
    use sui::event;

    /// User's TODO list
    struct TodoList has key {
        id: UID,
        owner: address,
        tasks: vector<Task>,
        next_task_id: u64,
    }

    /// Individual task
    struct Task has store, drop {
        id: u64,
        title: String,
        description: String,
        completed: bool,
    }

    /// Events
    struct TaskAdded has drop, copy { list_owner: address, task_id: u64, title: String }
    struct TaskCompleted has drop, copy { list_owner: address, task_id: u64 }
    struct TaskDeleted has drop, copy { list_owner: address, task_id: u64 }

    /// Create a new TODO list owned by the sender
    public entry fun create_list(ctx: &mut TxContext) {
        let sender = tx_context::sender(ctx);
        let list = TodoList {
            id: object::new(ctx),
            owner: sender,
            tasks: vector::empty<Task>(),
            next_task_id: 0,
        };
        transfer::transfer(list, sender);
    }

    /// Add a task
    public entry fun add_task(list: &mut TodoList, title: String, description: String, ctx: &mut TxContext) {
        assert!(list.owner == tx_context::sender(ctx), 0);
        let id = list.next_task_id;
        let task = Task { id, title: title, description, completed: false };
        vector::push_back(&mut list.tasks, task);
        list.next_task_id = id + 1;
        event::emit(TaskAdded { list_owner: list.owner, task_id: id, title });
    }

    /// Mark a task as completed
    public entry fun complete_task(list: &mut TodoList, task_id: u64, ctx: &mut TxContext) {
        assert!(list.owner == tx_context::sender(ctx), 0);
        let len = vector::length(&list.tasks);
        let mut_index = 0;
        let mut_found = false;

        // Emulate mutability via recursion or shadowing
        let (found_final, _) = loop_mark_complete(&mut list.tasks, len, mut_index, mut_found, task_id);
        assert!(found_final, 1);
        event::emit(TaskCompleted { list_owner: list.owner, task_id });
    }

    fun loop_mark_complete(tasks: &mut vector<Task>, len: u64, i: u64, found: bool, task_id: u64): (bool, u64) {
        if (i >= len) {
            return (found, i);
        };

        let t_ref = vector::borrow_mut(tasks, i);
        if (t_ref.id == task_id) {
            t_ref.completed = true;
            return (true, i);
        };

        loop_mark_complete(tasks, len, i + 1, found, task_id)
    }

    /// Delete a task
    public entry fun delete_task(list: &mut TodoList, task_id: u64, ctx: &mut TxContext) {
        assert!(list.owner == tx_context::sender(ctx), 0);
        let len = vector::length(&list.tasks);
        let (found, index) = loop_find_index(&list.tasks, len, 0, task_id);
        assert!(found, 1);
        let _ = vector::swap_remove(&mut list.tasks, index);
        event::emit(TaskDeleted { list_owner: list.owner, task_id });
    }

    fun loop_find_index(tasks: &vector<Task>, len: u64, i: u64, task_id: u64): (bool, u64) {
        if (i >= len) return (false, len);
        let t_ref = vector::borrow(tasks, i);
        if (t_ref.id == task_id) return (true, i);
        loop_find_index(tasks, len, i + 1, task_id)
    }

    /// Get total task count
    public fun task_count(list: &TodoList): u64 {
        vector::length(&list.tasks)
    }

    /// Read-only getter for a task
    public fun get_task(list: &TodoList, index: u64): &Task {
        vector::borrow(&list.tasks, index)  
    }
}
