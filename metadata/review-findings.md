# Review findings

These are reproducible findings, not claims that a patch is ready to merge.
The base is `abf15821c36dbc0fbc04ad53226deeb156c669d8`; patch IDs refer to
the archived topical series in `archive/consolidated/patches/`. Recheck findings
when the base or the reviewed changes change.

## `00492`: Comparable#clamp open bounds

**Issue:** The base's `Comparable#clamp` treats a `nil` second argument as
the one-argument Range form. For example, `5.clamp(1, nil)` raises `TypeError`
instead of returning `5`.

**Evidence:** With the base Ruby compiler and Node.js, the following raises
`TypeError: wrong argument type Number (expected Range)`. CRuby returns `5`.

```sh
bundle exec ruby exe/opal -R nodejs -e 'p 5.clamp(1, nil)'
```

Applying `patches/corelib/00492-comparable-clamp-arity.patch` to that base
makes the example return `5`. A separate seven-case check also covered
`nil` lower and upper bounds, both bounds `nil`, clamping to each bound,
the Range form, and an invalid single argument: three failed on the base,
all passed with the patch, and all passed on CRuby 4.0.10. Node.js was
v24.22.3.

**Coverage gap:** The patch changes only `opal/corelib/comparable.rb`; it
does not add a regression spec. The base's
`spec/ruby/core/comparable/clamp_spec.rb` ran eight examples successfully
both before and after the patch, but contains no two-argument `nil`-bound
examples. Add project-owned regression coverage before proposing the fix.

## `00497` and `00498`: Array method coverage at the base

**Coverage gap:** Neither patch adds specs. The base pins ruby/spec at
`ee83ee683bf15bb2bdd98498069f298abefbdbcc`, which has neither
`spec/ruby/core/array/fetch_values_spec.rb` nor
`spec/ruby/core/array/rfind_spec.rb`. Running either path through
`mspec_ruby_nodejs` selects **zero examples**; a green result from that
command does not test the method. The base's `spec/opal` also contains no
matches for either method.

With the patches applied to the base Ruby toolchain, simple checks of
`fetch_values` including a block `break`, and `rfind` in reverse order,
returned the same results as CRuby 4.0.10. These checks are not a complete
compatibility test. Add or select substantive regression specs before
proposing either feature against this base. The original `00497` message's
claim about eight ruby/spec examples cannot be verified with this pinned
version of the submodule.

## `00493`: Class#descendants no longer flattens nested results

**Issue:** The base implementation recursively flattens the results of
calling each subclass's `descendants`. Patch `00493` appends only one level.
On the base Ruby compiler with Node.js, run after applying that patch:

```ruby
parent = Class.new
child = Class.new(parent)
def child.descendants
  [:marker, [:nested]]
end
p parent.descendants
```

The base returns an array ending in `:marker, :nested`; with the patch it
ends in `:marker, [:nested]`. This is a demonstrated change for an overridden
method, not proof of what upstream's intended contract should be. Decide
whether that override behavior must be retained and add a regression spec
before accepting this optimization. The patch itself adds no spec.

## `00558`: Complex with a floating zero imaginary component

**Issue:** The patch tests `other.imaginary.zero?` when choosing the
`Rational#coerce` result for Complex arguments. That loses a distinction
CRuby 4.0.10 makes for floating-point zero.

On the base Ruby compiler with patch
`patches/corelib/00558-rational-coerce.patch` applied:

```ruby
p Rational(1, 2).coerce(Complex(5, 0.0))
```

Opal prints `[(5/1), (1/2)]`; CRuby 4.0.10 prints
`[(5+0.0i), ((1/2)+0i)]`. Opal's base also reports the imaginary
component as `Number` and prints `Complex(5, 0.0)` as `(5+0i)`, so its
number representation may make a complete fix dependent on broader work.
This result was tested with the Ruby compiler, not the full downstream
compiler. The patch adds no regression specs; cover the types and values of
the results for integer zero, floating zero and nonzero imaginary parts.

## `00494`: Class#subclasses without WeakRef

**Issue:** Applying `patches/corelib/00494-class-weakref-guard.patch` alone
to the base Ruby toolchain breaks `Class#subclasses` when `WeakRef` is
unavailable. The base's `opal/runtime/boot.js` stores classes directly in
that case, but the patch unconditionally calls `.deref()` on each entry.

With Node.js v24.22.3, the following prints `true` on the unpatched base and
raises `self.$$subclasses[i].deref is not a function` after applying `00494`:

```sh
bundle exec ruby exe/opal -R nodejs -e '`globalThis.WeakRef = undefined`; parent = Class.new; child = Class.new(parent); p parent.subclasses.include?(child)'
```

The test simulates a runtime without WeakRef after Opal boot, before creating
the classes. The patch message assumes an ES2024 target; evaluate the supported
runtime policy before removing the fallback. This does not establish a failure
on the full downstream tree or in environments that provide WeakRef.

## `00532`: Parameter metadata fallback is not CRuby's actual result

**Issue:** The patch returns `[]` for methods compiled without `-A` when
`$$parameters` is absent. This prevents callers from receiving `undefined`,
but `[]` does not describe the parameters of a method that takes arguments.

On the base Ruby compiler with
`patches/corelib/00532-method-parameters-without-metadata.patch` applied:

```sh
bundle exec ruby exe/opal -R nodejs -e 'def foo(a, b=1, *rest); end; p method(:foo).parameters'
```

The result is `[]`. With `-A`, Opal reports `req`, `opt` and `rest` entries;
CRuby 4.0.10 also reports those entries without such a flag. The patch's
description of this as “CRuby's empty list” is therefore accurate only as
an array-shaped fallback, not as the general CRuby result. Document the
loss of metadata and add coverage for both compilation modes before treating
this as a compatibility fix.

## `00614`: to_set arity depends on compiler options

**Issue:** `patches/corelib/00614-ruby-41-api-additions.patch` changes
`Enumerable#to_set` to accept a block only, describing a Ruby 4.1 arity
error for positional arguments. With the full staged tree, a parser and
`exe/ruby` built from that tree, this command prints `accepted`:

```sh
node exe/ruby -r set -e 'begin; [1].to_set(123); puts "accepted"; rescue ArgumentError => error; puts error.class; end'
```

Compiling the same body using `node exe/opal -A` instead prints
`ArgumentError`. Thus the documented arity behavior is not enforced by the
default `exe/ruby` configuration. This check compares two modes of the staged
tree; it does not assert which Ruby version policy upstream should adopt.

## `006145`: Integer#bit_count counts zero bits

**Issue:** In the full staged tree, `Integer#bit_count` subtracts the
length after removing `0` digits from the original binary-string length.
That counts zero digits, not set bits, contrary to the patch's stated
popcount behavior.

After building the parser and `exe/ruby` from the staged tree:

```sh
node exe/ruby -e 'p [0.bit_count, 1.bit_count, 2.bit_count, 7.bit_count, 10.bit_count]'
```

The result is `[1, 0, 1, 0, 2]`; the set-bit counts are
`[0, 1, 1, 3, 2]`. `patches/corelib/006145-integer-bit-count.patch`
filters the ruby/spec example for this method with a comment attributing its
failure to large integers and claiming small values work. The results above
show that explanation is incomplete. Add focused small-value coverage and
reassess the filter when fixing the implementation. CRuby 4.0.10 does not
provide this Ruby 4.1 method, so this finding compares against the stated
popcount definition, not an execution of that CRuby version.

## Set#divide loses identity-distinct elements in its two-argument form

**Issue:** On the full staged tree, a `compare_by_identity` Set containing
two distinct but equal arrays loses an element during `divide` with a
two-argument predicate. The graph used by that form does not retain both
identity-distinct keys.

After building the parser and `exe/ruby` from the staged tree:

```sh
node exe/ruby -r set -e 's=Set.new.compare_by_identity; a=[1]; b=[1]; s << a << b; r=s.divide {|x,y| x.equal?(y)}; p [s.size, r.size, r.to_a.map(&:size)]'
```

Opal prints `[2, 1, [1]]`; CRuby 4.0.10 prints `[2, 2, [1, 1]]`.
The one-argument form with `x.object_id` as classifier returned two
one-element groups in the same Opal build. The `006143` patch modifies
`opal/set.rb` to preserve identity flags in `divide`. The preceding
`patches/corelib/0061--13-of-14--core-classes.patch` introduces `Set::Graph`
with `@edges = {}` and uses it for the two-argument form; that ordinary
Hash is the relevant staging-series implementation. The check does not
establish which historical commit introduced the defect. Add a regression
spec covering identity-distinct but equal elements.

## Kernel#Integer rounds negative floats down instead of toward zero

**Issue:** Both the base Ruby toolchain and the full staged tree use
`Math.floor` for finite numeric input to `Integer`. Negative non-integral
values therefore differ from CRuby 4.0.10.

On the full staged tree, after building the parser and `exe/ruby`:

```sh
node exe/ruby -e 'p [-1.9, -0.5, 1.9].map { |x| Integer(x) }'
```

Opal returns `[-2, -1, 1]`; CRuby returns `[-1, 0, 1]`. The same Opal
result occurs on the unpatched base using its Ruby compiler. This is a
pre-existing compatibility issue, not a regression established for the
staging patches. Cover negative and positive fractions when reviewing
changes to the `Kernel#Integer` conversion path.

## Frozen Set iteration depends on prior iteration

**Issue:** In the full staged tree, iterating a Set for the first time after
freezing it fails while attempting to add an iteration counter to the frozen
object. This also affects methods such as `flatten!` that call `each`.

After building the parser and `exe/ruby` from the staged tree:

```sh
node exe/ruby -r set -e 's=Set[1].freeze; s.each { |x| p x }'
```

Opal terminates with `TypeError: Cannot add property $$iterating, object is
not extensible`; CRuby 4.0.10 prints `1`. In the same staged build, iterating
once before freezing, then iterating again after freezing, prints `1` twice.
`patches/corelib/0061--13-of-14--core-classes.patch` adds the counter to
`Set#each`; the observation does not establish when the behavior originated
in the historical source. Add regression coverage for frozen Sets both with
and without prior iteration.
