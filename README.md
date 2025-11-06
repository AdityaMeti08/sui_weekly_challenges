# Sui Weekly Challenges – TODO List & Digital Guestbook

Two simple Sui Move modules:

- `your_module::todo_list` – personal TODO list owned by a user.
- `your_module::guestbook` – shared guestbook where anyone can post immutable messages.

## Build

```bash
sui move build
```

## Test

```bash
sui move test
```



## Publish (optional)

```bash
sui client publish --gas-budget 100000000
```

## Package layout

```
sui_weekly_challenges/
  Move.toml
  sources/
    guestbook.move
    todo_list.move
  tests/
    guestbook_tests.move
    todo_list_tests.move
  README.md
```
