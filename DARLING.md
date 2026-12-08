# Chess for Darling

This is Apple's Chess (apple-oss-distributions/Chess, tag Chess-570.1, version 3.18) with the build files that
Darling uses. The sources under `Sources/`, `sjeng/` and the resources are Apple's, unchanged; the history of the
upstream repository is the history of this one (branch `main` is the upstream branch, `master` has Darling's commits
on top).

Licences: Apple's front end is under the Apple Sample Code License (see the header of each source file and
`Resources/Chess.txt`); the sjeng chess engine is under the GPL (`sjeng/COPYING`). Both are installed with the
application.

Darling's additions:

- `CMakeLists.txt` builds the application, the engine and the bundle.
- `darling/` replaces the Swift SharePlay classes (`MBCSharePlay*.swift`), which need GroupActivities. SharePlay is
  off by default in `Resources/Defaults.plist`, and the stand-in never joins a session.
- `prebuilt-nibs/` has the interface files compiled from `Base.lproj/*.xib` (`tools/compile-nibs.sh`, needs ibtool
  on a Mac).
- `prebuilt/books/` has the opening books (`tools/make-books.sh`, run in Darling with the built engine).

The application takes the Metal path when its user default for Metal is on and a Metal device exists (build define DARLING_METAL_ANY_GPU; Apple requires an Apple GPU family there). Otherwise it uses OpenGL.
