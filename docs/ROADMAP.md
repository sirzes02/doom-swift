# Roadmap

The files of `reference/DOOM/linuxdoom-1.10/`, in the order we port them, with the part of Swift each one teaches.
Everything is written from scratch from the original C, not migrated from the other ports.
Mark a file when its Swift version and tests are done. Names and features may change when we reach them.

## Phase 1: foundations — values and protocols

At the end: the arithmetic of the whole game.

- [x] `m_fixed` → `Math/Fixed`: structs, operators, overflow, protocols that add code, literals
- [x] `m_random` → `Math/Random`: noncopyable types, `InlineArray`, `mutating`, `inout`
- [x] `m_bbox`, `r_defs.h` (vertex_t) → `Math/BoundingBox`, `Point`: memberwise initializers, optionals, value semantics
- [x] `tables`, `r_main` (R_PointToAngle) → `Math/Angle`: unsigned arithmetic, resources of a package, `static let`
- [x] `m_argv` → `App/Arguments`: enums with raw values, generic subscripts, `flatMap`, slices
- [x] `doomtype.h`, `m_swap`, `z_zone`: nothing to port, Swift replaces them

## Phase 2: the WAD file — safe memory

At the end: a program that lists the contents of `doom1.wad`.

- [x] `w_wad` → `Wad/Wad`, `Lump`: `Data`, `Span` and `RawSpan`, typed `throws`, enums with values
- [x] `doomdata.h` → `Wad/MapData`, `MapRecords`, `WadRecord`: protocols, generics, `inout`, `OptionSet`
- [x] Not in the original → `Wad/WadListing` and the program `wadlist`: `package` access, `Regex`, string interpolation

## Phase 3: pictures — closures and builders

At the end: the title screen saved as an image file.

- [x] `v_video`, `r_defs.h` (patch_t) → `Video/Patch`, `Screen`: iterators, `~Copyable`, `borrowing`, `MutableSpan`
- [x] Not in the original → `Tools/MapSvg`, `SvgElement`: the maps as images, result builders, patterns
- [x] `v_video` (gammatable), `i_video` (I_SetPalette) → `Video/Palette`, `Tools/Picture`, `WadTool`: `unsafe`, C interoperability, frameworks of the system

## Phase 4: window and input — concurrency and Metal

At the end: the title screen in a window.

- [x] `d_main` (IdentifyVersion), `i_video` (I_FinishUpdate), `i_main` → `App/Game` and the app: `public`, `Sendable`, `@MainActor`, `NSViewRepresentable`, Metal
- [x] `d_event.h`, `i_system` (I_GetTime), `i_video` (I_GetEvent) → `App/Event`, `Key`, `TicClock`, and an imp that walks: enums with associated values, exhaustive `switch`

## Phase 5: the renderer — fast Swift

At the end: walking through E1M1 in 3D, without collisions.

- [x] `r_defs.h`, `p_setup` → `Play/Level`: classes and structs, reference cycles, `unowned`
- [ ] `r_main`, `r_bsp`, `r_data`, `r_draw` → `Render`: hot loops, exclusivity, generic specialization
- [ ] `r_segs`, `r_plane`, `r_sky`, `r_things` → `Render`: generics with values, measuring with Instruments

## Phase 6: the simulation — designing with types

At the end: the game can be played.

- [ ] `info`, `sounds.h` → `Play`: enums, key paths, a macro of our own
- [ ] `d_think.h`, `p_tick`, `p_mobj`, `p_map*`, `p_sight` → `Play`: `some` and `any`, sequences and iterators
- [ ] `p_inter`, `p_user`, `p_pspr`, `p_enemy` → `Play`: pattern matching, `OptionSet`, property wrappers
- [ ] `p_doors`, `p_plats`, `p_floor`, `p_ceilng`, `p_switch`, `p_telept`, `p_spec`, `p_lights` → `Play`: protocols with default code

## Phase 7: the game around it — building a DSL

At the end: the whole game, with menus, demos and saved games.

- [ ] `d_main`, `g_game` → `Game`: state machines with enums
- [ ] `m_menu`, `m_cheat`, `m_misc` → `UI`: result builders, `Codable`
- [ ] `st_*`, `hu_*`, `am_map`, `wi_stuff`, `f_*` → `UI`
- [ ] `p_saveg` → `Game`

## Phase 8: sound — actors

At the end: the port is finished.

- [ ] `s_sound`, `sounds`, `i_sound` → `Sound`: actors, `AsyncStream`, atomics, `AVAudioEngine`
