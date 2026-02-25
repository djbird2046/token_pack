# Providers

## ToonProvider

- Reference: <https://github.com/toon-format/toon>
- Data model: JSON tree (`null/bool/num/string/list/map`)
- Format style: indentation + key/value + list markers

## IsonProvider

- Reference: <https://github.com/ISON-format/ison>
- Data model: `IsonDocument` with `kind.name` blocks
- Format style: block header, field row, data rows, optional summary rows

## Why separated

TOON and ISON have different canonical semantics in their official repos.
This library keeps them separate instead of forcing one merged pseudo-format.
