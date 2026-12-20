# Review findings

These are reproducible findings, not claims that a patch is ready to merge.
The base is `abf15821c36dbc0fbc04ad53226deeb156c669d8`; patch IDs refer to
the current staging series. Recheck findings when either changes.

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
