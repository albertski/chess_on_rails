# Chess on Rails

A real-time, browser-based chess application built with Ruby on Rails 8.

## Features

- User registration and authentication (bcrypt, session tokens)
- Create and join matches; play as white or black
- Full chess rule enforcement (castling, en passant, pawn promotion, check/checkmate detection)
- Real-time board updates via Hotwire (Turbo Streams + Action Cable)
- Draw offers, draw acceptance/decline, and resignation
- Tailwind CSS UI


## Setup

```bash
bundle install
bin/rails db:create db:migrate db:seed
```

## Running the App

```bash
bin/dev
```

The app will be available at `http://localhost:3000`.

## Running the Test Suite

```bash
bundle exec rspec
```

## Data Model

- **User** — registered player with email, username, and password digest
- **Match** — a game between two users; tracks status (`pending`, `active`, `completed`), result, winner, and draw state
- **Gameplay** — join table linking a User to a Match with a side (`white` or `black`)
- **Move** — a single half-move, storing `from_coord`, `to_coord`, notation, and flags for castling, en passant, and promotion
