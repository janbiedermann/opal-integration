# Original history

The original `janbiedermann/opal` `handle_rack` history examined here runs
from base `abf15821c36dbc0fbc04ad53226deeb156c669d8` through tip
`952f69c29400186350dd3c50e158847833603982`. The original tip's tree is
`207ee96d087d8516c97c256830563d9e55c91fd0`, not the consolidated staging
tree described in the repository README.

The active series under `patches/` generally follows the original first-parent
changes in order, including changes later reverted or overwritten. The
platform merge at patch 0057 is an exception: its adapted first-parent diff
is split into topical patches rather than reproduced as one commit; see
[platform reconstruction](platform-reconstruction.md). Together with three
added vendoring scripts, the series produces the previously documented
consolidated tree:

- The 12 branch working-note files absent from the consolidated tree and
  their historical edits are excluded from the series. Their omission is
  not an original deletion commit.
- The root `GEMS.md` and `LSP.md` plans and their in-series edits are also
  omitted, including their removal in original commit
  `2df68e5123bc17679e562f09860f83a44bbc9a5b` (formerly 0341). Unrelated
  changes remain at their original positions. References in historical source
  comments refer to the original plans, available before that commit in the
  original history. The distinct as-built `docs/LSP.md` remains in patch 0800.
- Historical `AGENTS.md` edits are excluded. Patch 0014 incorporates the
  consolidated guide from `f229426cc04bff5fe88ab9a4907f47ebebfe3f5e`
  alongside the Node-only toolchain change. This placement is an adaptation,
  not the original commit's guide change.
- The parser is introduced at its final paths in 0001 and referenced there
  throughout subsequent patches, incorporating the relocation from original
  `6b22c1080bfaf4fd8f3c8cac33eebad27303bb15`. Patch 0188 retains that
  commit's historical-layout benchmark compatibility and documentation.
- Patch 0009 moves the base CLI support assets to their final dependency paths
  during the JavaScript CLI migration, incorporating the relocation from
  `263fd2a0eebeb267e881f2990500935a8adfaa74` (formerly 0182). Ruby runners use the
  new paths until their original removal; later patches use the new paths too.
  Patch 0069 incorporates that commit's headless-browser documentation
  correction alongside the runner documentation update.
  It also incorporates the Firefox 140 ESR runner correction from original
  `327aae9565a91b0dcc46e3f1677fc04d02ac6099` (formerly 0091).
  It incorporates the Firefox JavaScript log correction from original
  `0c3c79b03d5ac84b5ec491ceaffd5094dd8d696b` (formerly 0428).
  Since runner paths are also introduced early, 0009 preserves the working CDP
  dependency lookup at its new location. Patch 0368 reproduces the change in
  lookup resolution caused by the original runner move, which left the relative
  URL unchanged and made Chrome dependency resolution fail at that point.
- Patches 00282 and 00284 move the parser build task (formerly 0323,
  original `25e499f82cad98137105141deb8859b4ab4313c8`) and Prism config
  vendoring (formerly 0324, original `1bcc54365458576accf3e59e4871fa8bdb7b3dee`)
  immediately after converter introduction 0028. They remain separate and
  ordered by dependency; intervening package script contexts are adapted.
- Patch 0802 adapts the VS Code manifest test to the absent changelog.
  Original commits with no remaining changes are omitted; numbering retains
  gaps to identify their original positions.
- Patch 0100 incorporates the Integer#chr filter restoration from original
  commit `11473a1aac2058e2affe4a76068cb1c5d8c65e77` (formerly 0116).
- Patch 0094 incorporates the valid_encoding? filter removals from original
  commit `d1fb16b623e9aee6e667c8eb595ad262d09e4cef` (formerly 0095).
- Patch 0066 removes the Bun and Deno CI jobs and setup steps alongside their
  drivers, moving those workflow changes from original benchmark repair
  `ff3495223fe7c4003ccb36f6249b665cdb6b1151` (0389).
- Patch 0333 incorporates the performance driver's deferred minification from
  original `6655ad318670e9207e4d22733345bf9cb4901559` (formerly 0346), so
  comparisons work when the older checkout lacks vendored Terser.
- Patch 0573 incorporates the backtrace filter removals from original commit
  `3de530183ca58cc72e687570422d58b2948ffcd9` (formerly 0574).
- Patch 0585 incorporates the Process.ppid filter removal from original
  stale-filter sweep `5371c62cb950eeb02127ab0f21d8ac77b2efca4d` (0687),
  alongside its pre-split process argument handling.
- Patch 0621 incorporates the Proc keyword-autosplat filter removal from the
  same sweep, alongside the compiler change that makes the example pass.
- Patches 0537 and 0577 incorporate Date and DateTime filter explanations and
  changes respectively from original commit
  `95d63b0e36612e323f9166d49560c87a44fa1786` (formerly 0579).
- Patch 0643 incorporates the visibility filter updates from original commit
  `be4e2e5bffd3670db1f061e717d57a0159bb1bf6` (formerly 0644).
- Patches 0659 and 0660 incorporate keyword forwarding and main visibility
  filter updates respectively from original commit
  `1b8b7b5d02256e2abc6de548d6b9764b6bdf91ba` (formerly 0661).
- Patch 0677 incorporates const_source_location specs and filter updates from
  original commit `15b6767b16e78c14bd56c62080b78209d3195c76` (formerly 0678).
- Patch 0694 incorporates Float filter changes from original commit
  `cd3b3e6b0059d1628156bbd6445a043d11de615e` (0695); unrelated Complex
  filter explanation updates remain in 0695.
- Patch 0697 incorporates Integer and Numeric filter changes from original
  commit `f55a7bfac466c0fcad8bad0ed12d1af7de8fb5cd` (formerly 0698).
  Patch 0499 incorporates the same commit's String#to_r filter removals;
  patch 0530 incorporates its Complex marshal privacy filter.
- Patches 0718 and 0719 incorporate core BigDecimal and Float#to_d filter
  changes respectively from original commit
  `b4d263894bbce4d624eec5ffa3301f76f1e8629f` (formerly 0720).
- Patch 0715 incorporates encoding filter updates from original commit
  `0e334f6721cc4d5fe43be59a8e31c92c34cc7425` (formerly 0716).
- Patch 0482 incorporates Warning filter updates from original commit
  `bcccca8acee2631efcd8ff03cf2bafe75e8fab92` (formerly 0758), and the
  regular-form pattern-matching warning filter removal from original
  `177cc1442eb5b204c2b8691b59a6f0d2bf44f0ec` (0707).
- Patch 0753 incorporates byte-fidelity regression specs and the related
  Kernel filter removal from original commit
  `23dd3844114c5d99d350593bd8930abfacb633c4` (formerly 0754). The
  compile-side regression also exercises the preceding xstring patch 0752.
- Patch 00570525 incorporates the browser TestOpalError test-class fix from
  original `6c80da93f911b11ee75432e4432085f5be76ed60` (formerly 0117),
  alongside the exclusions that require it.
- Patch 0003 incorporates the interpolated-symbol intern correction from
  original `4aed9eb6d3fabcc73a2509f5a1eaec91a1a95749` (0100), which retains
  its unrelated String and Encoding changes.
- Patches 0006 and 0541 incorporate the respective for-loop scope and eval
  caller-local corrections from original
  `c4b7c1e8bdd2bee149cfc546b35d2d424e877f13`; its regression tests remain
  in 0618.
- Patch 0106 incorporates removal of debug logging from original commit
  `fcd68bc398f8fea57a6867adfeb27e9218bac0e9` (formerly 0145).
- Patches 0106 and 0107 incorporate their respective exception-state fixes
  from original commit `46fc22449d2e1650e9d4da9c50b54975a51393e8`
  (formerly 0109).
- Patch 0108 incorporates the File mode-coercion exception-state fix from
  original commit `bc0c6578ec58d421a5f2167bc517a1e1c7a79ae1` (formerly 0121).
- Patch 0118 incorporates removal of the unused `snapshotEntry` import from
  original commit `c6ce4af4efedf8ebd7fc4c1e32802478d55af289` (formerly 0120).
- Patch 0285 incorporates the VS Code language-client configuration fix from
  original commit `e1a16c6c188f02efa34cbabbd70532ae06ec9674` (formerly 0292).
- Patch 0335 includes the setup build step from original commit
  `fe9ce32b01e0f4b9deee426213f5aece4472f7f9` (formerly 0337).
- Patch 0014 introduces the fixture-generation script under the final name
  from original commit `86f94bd5f28bd0017310256657f65c54e0d2377d` (formerly
  0325); intervening patch context uses the same name.
- Patches 0298–0304 and the rebuilt bundle in 0316 use the final JavaScript
  language-server layout and associated paths from original commits
  `79615932b7ba29809291514156640c62b71d85ee` (formerly 0321) and
  `468798e1001b256ec05b8fd82b14bdd4a728619e` (formerly 0322). Their
  intermediate relocation and generated-bundle path changes are omitted.
- The gem port is introduced at its final `stdlib/` paths in patches 0202
  onward, incorporating the relocation from original commit
  `a4fb8fe83eefe1ad331bd9056a0afa48e96f5f71`. Patch 0339 retains that
  commit's unrelated dependency, test and explanatory changes.
- Executable specs use their final paths from introductions 0181, 0274,
  0278 and 0356, incorporating moves from original commit
  `f080f2361edc0ebf34544f37a4c6ef6080f733d7`. Patch 0379 retains its
  separate suite registration and lint configuration changes.
- The BiDi and Chrome runner specs use their final paths from 0069 and
  0179, incorporating moves from original
  `ad460e906eb71cefb3b7c75e9236cc94b26b8f89`. Patch 0377 retains its
  independent CLI and server test extraction.
- String, hash and array benchmarks use their final `benchmark/corelib/`
  paths from introductions 0072, 0387 and 0388, incorporating the moves
  from original `816fa27904b399ec1eb1ea1f37ad6b72d4db0087`. Patch 0395
  retains benchmark expansions, comparison behavior and documentation.
- Patch 0357 incorporates removal of the obsolete `--irb` CLI option from
  original commit `ef8eb027ce98a830c2cf4ec94e0a520a7bbb23d1` (formerly 0366).
- Patches 0354–03547 split original IRB import
  `d93d3c84d8c4c8beaf3a46e7cfa4891d337c644f` into pristine upstream
  `ruby/irb` commit `09ba7202c49b81dc7ebe774a7b7e50bf3950a162`,
  omitted upstream facilities and Opal adaptations, including lint integration.
  Patch 03547 incorporates the IRB help-line concatenation fix from original
  commit `a1900a66caf33d181d80c40bbf851a8863a4031e` (formerly 0828).
- Patch 0403 incorporates the removal of the obsolete `/o` language-server
  quickfix from original `e390f62a2924415f0c12be9ed26057114514cd37` (formerly 0405).
- Patch 0406 incorporates the anchor assertion correction from original
  commit `ad27dacd3af12620fea06f393dae54e81a377ac2` (formerly 0407).
- Patch 0471 incorporates coverage comparison fixes from original commits
  `5fcf29db50b6b212f3adac631fa51d6ccf53e523` (formerly 0473) and
  `b5d39e3c06e5da989c79c3813c49b149f2469ecf` (formerly 0474).
- Patches 0489 and 0492 incorporate the corresponding LSP line assertion
  updates from `3deca54cc79a607fda1f92f4a0b0ad0b502b4446` (formerly 0490)
  and `4591757f76d3bfb97b603ea31005fb971012b247` (formerly 0493).
- Patch 0522 incorporates the StringIO character byte-advance correction from
  original commit `88dac946067fef0fbf485fd47d8816eccf52f0b4` (formerly 0524).
- Patch 0538 incorporates the raise/cause correction from original commit
  `e5918b870456fb4a139a9e94aea96f2415bea153` (formerly 0539).
- Patch 0558 incorporates the lint directive cleanup from original commit
  `022d87773909c86690ff17ec2fc2248fec0c18df` (formerly 0576).
- Patch 0652 incorporates the associated deprecation spec-filter updates from
  original commit `eb716ed85b739973ed02b9766c9bd12bb2bf6b20` (formerly 0653).
- Patch 0663 incorporates the associated re-prepend spec-filter removal from
  original commit `da56d21734f64f3710dc7ecfc8950559c11e9301` (formerly 0665).
- Patch 0667 incorporates socket fixture filter removals from original commit
  `2f6fbb52e9b51860593f50b01069398a2e4cd5bb` (formerly 0668).
- Patch 0710 incorporates the browser realpath fallback from original commit
  `07dee7565488e37bab187e3518c40cdb1b157eae` (formerly 0832).
- Patches 0689, 0697 and 0710 incorporate their respective singleton-class
  display, BigDecimal#remainder and Module#extend_object filter removals from
  original commit `46d4ac39705655595f787608c66ac38a4c720512` (formerly 0713).
  Its remaining line-ending cleanup is folded into the filter changes that
  introduced the affected lines, with dependent patch context adjusted.
- Patches 0731 and 0733 incorporate the process lint corrections from original
  commit `c80cfe95dfa133389bcbc3c2d4132f523f1f20e8` (formerly 0739).
- Patch 0198 incorporates the unused catch-binding cleanup from original
  commit `3e5d6a8ebd1ee9fa723b8ab454663e32962660ae` (formerly 0201).
- Patch 0097 incorporates the ASCII-8BIT byte-count correction from original
  commit `6bb924255f085667390914c3b2833d29b0ad089a` (formerly 0122).
- Patch 0167 incorporates the benchmark measurement correction from original
  commit `237068b8913bd7e6253c7bccfe194ac9d1bc073d` (formerly 0168).
- Patch 00143 incorporates benchmark YAML loop-count normalization from
  original commit `ff3495223fe7c4003ccb36f6249b665cdb6b1151` (patch 0389).
- Patch 0190 incorporates the test semicolon correction and regenerated
  compiler key from original commit `50d7bc75030d3188eb5e9d0545479586f349d01e`
  (formerly 0194).
- Patch 0395 incorporates the regexp benchmark correction from original commit
  `298a645e9cd19166b70ce8f76f047dfaa1532021` (formerly 0514).
- Patch 0782 incorporates the browser test guard fix from original commit
  `64c73f909e5b3c6efe4e352b921c3325db156757` (formerly 0833).
- Patch 0801 incorporates the absolute-entry source-map correction from
  original commit `434c00566654e82589a262f6d6639a400cc7489a` (formerly 0808).
- Patch 0831 incorporates the corresponding builder comment correction from
  original commit `fecb1298b727ba34d090e0ee9c89bd698b163698` (formerly 0836).
- Patch 0715 incorporates the Marshal depth-limit filter removal from original
  commit `0e334f6721cc4d5fe43be59a8e31c92c34cc7425` (patch 0716).
- Scripts 01825, 0408 and 04355 import pinned upstream dependencies immediately
  before their historical introduction; the following historical patches
  retain the corresponding local adaptations and other changes.

Original commit IDs in patch headers and this document record provenance;
adapted patches and replayed commits need not be identical to the originals.

To regenerate the original first-parent changes, obtain the commits in an
Opal Git repository and run:

```sh
git -C /path/to/opal fetch https://github.com/janbiedermann/opal.git refs/heads/handle_rack
bash scripts/export-original-series.sh /path/to/opal /path/to/new-output-directory
```

The new directory contains `commits.txt` in chronological order and one
numbered, binary-capable mail patch per first-parent commit. Each filename
contains the full original commit ID. Apply the numbered patches in order
with `git am --keep-cr --whitespace=nowarn` to a clean checkout of the base.
This exported, unmodified series reproduces the original tip tree, not the
consolidated staging tree. The first-parent series contains
871 commits, including two merges represented by their complete first-parent
diffs. Their second-parent histories are not reconstructed as independent
commits in the linear replay; use the original Git history for the complete
merge graph, original commit IDs and committer metadata.

The recovered commits are not necessarily independently reviewable or
approved upstream. In particular, the original tip includes files and changes
not in the consolidated staging tree.

The original tip's reachable graph has 915 commits after the base. First-parent
replay alone is not a full graph reconstruction: 44 commits are reachable
through the two second parents rather than the first-parent chain. The active
series splits one adapted merge diff by topic; consult the original graph for
full merge ancestry.
