# Newton Framework

Newton OS as a developer framework for macOS.

_(Well, enough of it to enable the Newton Connection and Newton Toolkit apps.)_

## Notes on the Newton OS Source
Let’s make no bones about it, the source is derived from close inspection of the symbols included in the Newton ROM v2.2, the header files distributed with the Newton C++ Tools and Lantern DDKs, and the Newton Programmer’s Guide, etc. It’s mostly faithful to the original, even down to things that really have no place on another platform. The most obvious change is in renaming classes having a T prefix (Apple’s Pascal heritage) to a C prefix (because we are now in a C world). Comments are (I hope) sprinkled adequately, but there is no overall design document, hence these notes.


## Building
Open the Newton Xcode project. The frameworks build for Intel and Apple Silicon (see [APPLE-SILICON.md](APPLE-SILICON.md)), the MessagePad app for Intel only.
There are three targets within the project:

* **Framework** builds the Newton.framework used by NCX (Newton Connection).
* **NTKFramework** builds the NTK.framework used by NTX (Newton Toolkit).
* **MessagePad** builds a standalone application that mimics a MP2000. This is very much a work still in progress.

The source is mostly C++, but there are also some NewtonScript Ref objects built with assembler.


## Points of Interest

### ROM Data
NewtonScript ROM data is extracted from a ROM image file and turned into assembler source by the ResourceMaker/ResMaker.xcodeproj Xcode project. This means we have access to all NewtonScript symbols, frames, functions, magic pointers, etc. from the ROM (good) but they can not be changed (bad). The goal is to recreate the NewtonScript sources to those assets so they can be built into a package by NTK and extracted by ResMaker into assembler source for linkage into the C world.

### Native functions
The Newton.exp file (Toolkit.exp for the NTK framework) defines native functions in the same way as the Newton C++ Tools for MPW.

### Virtual Memory
Some MMU functions have been implemented as an aid to understanding Newton memory management, but there is of course no actual page faulting which leads to some memory management issues (stacks don’t grow, VBOs aren’t loaded when needed, etc).

### Memory Allocation
The original OS mixes NewPtr, malloc and free (and sometimes calls the wrong function to free that memory). Here, all allocation (well, there are some exceptions) is done with a call to NewPtr/FreePtr (which replaces DisposPtr). Memory is actually allocated by malloc/free (see FakePointers.cc) or new/delete.

### Stores
A flash store has been implemented. This is used for VBOs as well as soup storage. It uses a mmap’d file so is persistent. It would be interesting to know whether the implementation is faithful enough to read a real Newton store image.

### Recognizers
Most high-level recognizer classes have been implemented, and there is a tap recognizer, but it needs more of the view system to be working to do anything useful.

### View System
Transitioning away from QuickDraw to Quartz is still in a state of flux. Some bold design decisions need to be made here.

### NewtonScript Compiler & Interpreter
Upgrading these components is a very interesting project in its own right. The original NewtonScript compiler was built using yacc and flex, defined in NewtonScript.y and NewtonScript.l. The source here is transitioning to LLVM so that both bytecode and native code can be produced.

### Multitasking
Task switching is performed without using host platform tasks. Each Newton task has its own registers, stack and data area which are switched by pseudo-SWI using assembler. Only the MessagePad target uses task switching.

### Protocols
Protocol classes are built using inline assembler and hand-mangled function names. Back in the day this process was automated, of course, but I never had the time or inclination to write the tools to do it.

### Communications
Some classes have been implemented but there is no integration with the host platform.

### MPW Tools
The REx tool builds a valid ROM extension. Other MPW tools are work in progress.

## Roadmap 2026

Matt: Newton Framework currently compiles for Intel CPUs only. Apple will stop support for Intel application in fall 2027, but already macOS Tahoe warns users that Intel support will run out. My plan for 2026 is porting Newton Framework to pure C++, making it compile on any 32 or 64 bit CPU.

Newton Framework build using multiple assembler files, some of them automatically generated from binary code. In order to make this library platform agnostic, every assembler file must be ported to pure C or C++. The MPW Tools need to be ported and adapted to generate C++ code instead of assembler code.

The build system is currently limited to Xcode. Newton Framework would run on Linux and Windows easily. The Xcode targets will be ported to CMake, so they can compile on other platforms, too. If desired, CMake can generate Xcode build files.

Note that much of that work was previously done in branches of Matthias Melcher’s [fork](https://github.com/MatthiasWM/newton-framework). The strategy is to consolidate everything here in the canonical Newton Framework repository while staying compatible with NCX.
