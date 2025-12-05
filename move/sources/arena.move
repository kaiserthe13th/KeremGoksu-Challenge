module challenge::arena;

use challenge::hero::Hero;
use sui::event;

// ========= STRUCTS =========

public struct Arena has key, store {
    id: UID,
    warrior: Hero,
    owner: address,
}

// ========= EVENTS =========

public struct ArenaCreated has copy, drop {
    arena_id: ID,
    timestamp: u64,
}

public struct ArenaCompleted has copy, drop {
    winner_hero_id: ID,
    loser_hero_id: ID,
    timestamp: u64,
}

// ========= FUNCTIONS =========

public fun create_arena(hero: Hero, ctx: &mut TxContext) {
    // Create an arena object
    let arena = Arena {
        id: object::new(ctx),
        warrior: hero,
        owner: ctx.sender(),
    };
    // Emit ArenaCreated event
    event::emit(ArenaCreated {
        arena_id: object::id(&arena),
        timestamp: ctx.epoch_timestamp_ms(),
    });
    transfer::share_object(arena);
}

#[allow(lint(self_transfer))]
public fun battle(hero: Hero, arena: Arena, ctx: &mut TxContext) {
    let Arena {
        id,
        warrior,
        owner,
    } = arena;
    // Battle logic: I gave the warrior a home field advantage, he wins if they have the same power
    let (winner, loser, new_owner) = if (warrior.hero_power() < hero.hero_power()) {
        (hero, warrior, ctx.sender())
    } else {
        (warrior, hero, owner)
    };
    event::emit(ArenaCompleted {
        winner_hero_id: object::id(&winner),
        loser_hero_id: object::id(&loser),
        timestamp: ctx.epoch_timestamp_ms(),
    });
    transfer::public_transfer(winner, new_owner);
    transfer::public_transfer(loser, new_owner);
    id.delete();
}

