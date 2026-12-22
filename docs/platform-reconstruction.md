# Platform merge split

Patches 0057 through 00570965 divide the adapted first-parent diff of original
merge `cf05a10588bfbc654c2e27e92819d67e00452f6b` into topical changes.
Each patch is part of that merge's diff, not a separately recovered historical
commit. Original attribution refers to the merge. The merge brought in
platform foundation changes from its second parent; its actual graph and
individual source commits remain available in the original repository.

The patches partition the merge diff by path, with adaptations that avoid
restoring files later: the consolidated guide is placed in patch 0014, and
the platform drivers and `spec/ruby_specs` remain in place rather than being
deleted and restored by original commits `83f5485cf641e314dbb8b53ac19886fad1cf9b17`
and `b16cf5ed53e61bbf79858b3ed3a3b3ee329eaec1`. The platform YAML and
spec-selection files are introduced as copies where the merge used renames.
The runtime and builder corrections from `b16cf5ed53e61bbf79858b3ed3a3b3ee329eaec1`
are folded into 005702; the duplicate exception cleanup is folded into 005705.
The temporary merge notes that were later removed are omitted at both ends.
Node.js tests and fixtures that original commit
`36830e692ea155402e2abc358a57f47071befc46` restored unchanged remain present
through the merge; the Opal tests and fixtures are introduced as copies.
The later retirement of the Node.js tests remains in its original patch.
Binary decoding and EUC-JP fixes, File.extname, StopIteration#result, and
the Process::Tms require from original commit
`3a29a9b29c727f0463d4f00df9b7a06b3c95fb38` are folded into their owning
platform patches. Its unrelated Node startup snapshot adjustment remains at 0061.
Kernel JSON convenience methods from the platform merge are separated in 0057095.
Regexp transpiler Unicode escape handling and the related character-class
lookbehind correction from the merge are grouped in 00570955.
The former mixed supporting patch is divided into lint configuration (005709),
entrypoint loading (00570915), JavaScript directives in tests and benchmarks
(00570925), ERB fixtures (00570935), parser and thread coercion (00570945),
the Bun object-ID skip (00570947), and filter and optimization updates
(00570949). REPL changes are in 00570965; runtime loading and exit changes
are grouped with their implementation patches. Platform-specific string,
encoding, filesystem, Pathname, StringIO, kernel, exception and process
filters are grouped with their corresponding implementation patches.
The Chrome remote interface 0.33.3 package update is vendored in 0057,
driver changes follow in 0057015, and dependency lockfiles in 0057017.
Process implementation and its filters are separated in 0057055.
Runtime coercion helper definitions and their runtime call sites are in
0057019, ahead of the other patches that use them.
Kernel formatting and its associated String#% and Kernel formatting filter
changes are separated in 00570515; exception and errno changes and
their path-specific tests and filters are separated in 00570525.
The singleton-method enumeration change and its related filter updates
are grouped in 0057050498.
Core collection, numeric, regexp and object changes are separated in
00570215 through 005702195; builder processor adjustments are in 00570225.
Numeric coercion call-site changes are in 0057021775; unrelated
filter formatting remains at 005702177.
Runtime boot and helper wiring remain in 005702; the separate core
compatibility filter changes follow in 00570200005.
String rope-style concatenation changes are separated into 0057029;
005703 retains boxed-string, encoding, and other compatibility changes.
Encoding implementation, documentation and path-specific filters are in
0057035; primitive String freeze and clone behavior and its regression test
are separated in 005703005; other String changes remain in 005703.
StringScanner changes are in 00570325, while StringIO filters are grouped with
the StringIO implementation in 00570445.
The Opal test and fixture changes for runtime, string and encoding,
filesystem, and exception behavior are grouped with those implementations.
The mixed unsupported-test filters are grouped with their corresponding
runtime, filesystem, FileUtils, Pathname, open-uri, and exception changes.
Platform filter removals for Bun and Deno from the merge are grouped with
the retirement of their drivers and runners in 0066; browser date and time
filters with Time changes in 0057025; float and
regexp filters with runtime changes, and
container-root filters with filesystem changes. Browser language filters
remain in 005706.
The filesystem group keeps shared File/IO foundations together and separates
FileUtils (00570425), Pathname (00570435), StringIO (00570445),
open-uri (00570455) and YAML loading (00570465–005704657); tests and filters follow
their corresponding library where they can be separated by path.
YAML's pristine js-yaml 3.6.1 distribution is imported in 00570465, its
local bundle adaptation in 005704655, and the adapter and test in 005704657.
Environment variables (00570405), ARGF (005704075) and system account
lookup (005704085) are separated with their path-specific tests and filters.
Directory and temporary-directory support is separated in 005704015, and IO
extensions in 005704025, with their path-specific tests and filters.
Path-level grouping may combine distinct changes within a file and leave
dependencies between patches. Intermediate commits have not been independently
verified to build or pass tests and should not be assumed bisectable.

The earlier reconstruction replayed divergent historical iterations and
snapshot adaptations as if they were a linear ancestor of the merge. This
introduced intermediate changes that the real merge did not contain. The
current split instead uses the original merge's adapted first-parent diff.
