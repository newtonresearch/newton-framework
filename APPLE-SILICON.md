# Newton Framework on Apple Silicon: hand-off

Written 1 January 2027, for picking this up on an M4 Mac.

## Where it stands

`Newton.framework` (target `FrameWork`, used by NCX) and `NTK.framework` (target `NTKFrameWork`, used by NTX)
now build as universal binaries, arm64 and x86_64, in Debug and Release.

**Nothing has run on a real Apple Silicon Mac yet.** The work was done on an Intel Mac. There, the arm64 code
was run in a CPU emulator (Unicorn), with the C library and CoreFoundation replaced by stand-ins. Start-up,
the compiler, the interpreter, exceptions, garbage collection, soups and large objects all worked there and
gave the same results as x86_64.

The `MessagePad` target is still x86_64 only, see below.

## First steps on the M4

1. Build and check, Debug first. It is the easier one to debug if something is wrong.

   ```
   xcodebuild -target FrameWork -configuration Debug
   Testing/FrameworkCheck/run.sh build/Debug
   xcodebuild -target FrameWork -configuration Release
   Testing/FrameworkCheck/run.sh build/Release
   ```

   Expect `PASS: 48 cases, arm64`. `run.sh build/Release x86_64` does the same through Rosetta, for comparison.
   To look at one case: `run.sh build/Debug arm64 Testing/FrameworkCheck/cases/sort.ns`.

2. Build `NTKFrameWork` the same way. `run.sh` only knows Newton.framework; NTK.framework gets tested through NTX.

3. Build NCX and NTX against the new frameworks. Both bundle a prebuilt copy that is checked in
   (`Newton-Connection/Newton.framework`, `Newton-Toolkit/NTK.framework`): replace it with the new one, using
   `ditto` so that the symbolic links survive. Then:

   - **NCX**: `ARCHS = x86_64` appears 16 times in the project; change to `$(ARCHS_STANDARD)`.
   - **NTX**: the same, twice.
   - **Newton-Toolkit/Tools/Makefile**: has `-arch x86_64`.
   - **`dock-appletalk` in NCX**: cargo builds it for the Mac it runs on, so an M4 gives arm64 only. A universal
     NCX needs both Rust targets and `lipo`.

   Trial Debug builds of both apps with `ARCHS=arm64` on the command line succeeded without source changes.
   They have not been run.

4. Try what the emulator could not: NCX docking with a real Newton (serial and network), package install,
   backup and restore, import and export, sounds; NTX building a package and the Inspector.

## What was changed, and why

| What | Where | Why |
|---|---|---|
| Protocol dispatch | `Protocols/ProtoMacro.s`, `Protocols.h`, `Protocols.cc`, `ProtocolProto.s` | The glue that makes, calls and deletes protocol objects was x86_64 assembly. There is now an arm64 version. The `PrivateClassInfo...` helpers are plain C++ for both. |
| `classInfo()` | `Protocols/Protocols.h` | It is now a `naked` function. It used to undo a stack frame that optimized builds don't make, so the x86_64 Release framework crashed at start-up too. |
| ROM data | `ROMData/*/RefData.s`, `MagicPointers.s`, `RefStar.s`, `Frames/MagicPointers.s` and the generator `ResMaker.cc` | `;` starts a comment in Apple's arm64 assembler, so half of each macro vanished **without an error**. The `SEP` macro gives the right separator. |
| Calls to native functions | `Frames/Interpreter.cc`, `.h` | They went through a variadic pointer. On Apple arm64 variadic arguments go on the stack, so the callee would read garbage. They now use exact types. |
| `va_list` names | `NTK/TranslatorProto.s`, `REP.cc`, `Frames/Decompiler.cc` | The type has another mangled name on arm64. |
| Task registers | `OS/SharedTypes.h` | arm64 layout. |
| Start-up | `ObjectSystem.cc`, project | The current linker ignores `-init`. `InitObjectSystem` is now a constructor function, and the old linker (`-ld_classic`) is no longer needed. |
| `-no_fixup_chains` | project | The ROM data holds pointers that are not 8-byte aligned, which the newer fixup format rejects on arm64. |
| `ARCHS` | project | Standard for everything except `MessagePad`. |

Bugs found on the way, which affected Intel as well:

- Functions that ended without returning a value (`Dictionaries.cc`, `Stores/Flash*.cc`, `OS/Timers.h`,
  `OS/ROMDomainManager.cc`).
- One-character buffers overrun by the terminating nul (`InputStreams.cc`, `Hints.cc`, `Unicode.cc`) and two
  allocations one character short (`Locales.cc`). The first made the Release framework crash while compiling.
- Queries with `beginKey`/`endKey` compared against uninitialized memory, and going backwards used the wrong
  variable (`Stores/Cursors.cc`).
- `NumberStr` of a real gave garbage, and zero and negative reals were refused (`Locales.cc`, `Frames/Strings.cc`).
- `TrimString` crashed when there was space at the front (`Frames/Strings.cc`).
- The Mac's serial number is shorter than the code assumes, so part of it was uninitialized (`SerialNumber.cc`).

## What was checked

All on the final sources, on an Intel Mac with Xcode 26.6:

- Both frameworks, both architectures, Debug and Release: build.
- 53 NewtonScript cases on all eight builds (arm64 emulated): same output everywhere. 52 complete; `soup`
  crashes everywhere, see below. 48 of them are in `Testing/FrameworkCheck`.
- The ROM data of arm64 and x86_64: same bytes, same relocations (about 187,000 per framework).
- The dispatch tables of all protocol classes (31 in Newton, 30 in NTK): same entries, none unresolved.
- MessagePad for x86_64, Debug and Release: still builds. It was not run.
- Address Sanitizer on the x86_64 NTK framework: two reports left, both listed below.

`expected.txt` is what the x86_64 build gives, not what a MessagePad gives. A few cases expect an exception
only because the framework lacks that function.

## Known problems

- **Adding many entries to an indexed soup crashes**, on Intel too: `Testing/FrameworkCheck/known-crashes/soup.ns`
  (60 entries). When an index node is split, `CSoupIndex::deleteKeyFromNode` (`Stores/Indexes.cc`) calls `memmove`
  with a negative size; its sizes don't agree with those in `putKeyIntoNode`. Not fixed, because this is the
  stored format of soups and a wrong guess would damage data.
- `Stores/FlashRange.cc:513` reads up to 3 bytes past the end of its source. Harmless so far.
- `OS/Marshaling.cc:345` has another one-character buffer (only used by MessagePad).
- The linker warns about the unaligned pointers in the ROM data. That is expected.

## Where to look if it fails on the M4

- **Only Release fails**: suspect `newton_try`. It is `setjmp`/`longjmp`, so a local variable changed inside the
  block and read in the handler must be `volatile`. arm64 keeps more variables in registers than x86_64 does.
- **Crash in `New`, `Delete` or a protocol call**: `Protocols/ProtoMacro.s`, the `__aarch64__` half.
- **Crash or garbage in a native function called from NewtonScript**: `callCFuncPtr` in `Frames/Interpreter.cc`.
  Also look for other variadic function pointers.
- **Fails before `main`**: `InitObjectSystem` runs as a constructor. Set a breakpoint on it.
- **The app won't launch**: every arm64 binary must be signed. The linker signs the framework ad hoc; copying and
  changing it afterwards (`install_name_tool`, `strip`) can break that. `codesign -f -s -` repairs it.

## MessagePad

This target needs the task switching in `OS/asm-LP64` (about 2,350 lines of x86_64 assembly) and has not been
ported. NCX and NTX don't use it. It is set to `ARCHS = x86_64`, and runs in Rosetta for as long as macOS has that.
