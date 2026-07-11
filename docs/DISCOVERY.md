# Adaptive Product and Domain Discovery

## Purpose

The harness should guide a creator without requiring them to know the right prompt or
the right product-development vocabulary. Discovery is a conversation that becomes
structured state.

## First-exchange contract

The `product-maker` must learn, or explicitly mark unknown:

- what the creator wants to build;
- the user or buyer and the problem they experience;
- the desired outcome and business reason;
- the product's domain and important domain vocabulary;
- actors, permissions, trust boundaries, and sensitive data;
- jurisdiction, regulation, safety, or policy concerns;
- constraints, dependencies, and non-goals;
- what evidence exists and what is only an assumption;
- who decides when a choice must be approved.
- whether the run is human-gated or explicitly autonomous non-production, and who authorizes it.

## Conversation behavior

- Start with a plain-language prompt, not a taxonomy of industries.
- Ask one to three high-value questions at a time.
- Explain why a question matters when the user may not know the terminology.
- Reflect back the current understanding and ask for correction.
- Offer multiple product directions only after the problem is understood.
- Never treat a guessed domain as confirmed context.
- Detect when the user is answering in examples, metaphors, or mixed languages.
- Preserve user language while adding canonical terms to the context record.
- Pause and request expertise when the decision is regulated, safety-sensitive, or disputed.

## Stop conditions

Discovery can hand off when:

- the problem, user, product boundary, and intended outcome are clear enough;
- the domain is named or explicitly still unknown;
- material assumptions and unknowns are visible;
- the next stage and required agent expertise are clear;
- the working brief can enter its mode-specific research decision process.

Discovery must continue when the agent would otherwise invent domain rules, choose a
product direction silently, or create a generic screen/workflow to hide uncertainty.
