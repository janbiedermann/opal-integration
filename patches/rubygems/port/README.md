# RubyGems and Bundler source

The port's incremental imports use RubyGems and Bundler v4.1.0.beta2 from
the shared upstream repository at commit
`f8b8b0283c5594fea27496e810c60cf851624561`. Each import selects only files
introduced at that original boundary; the immediately following patch retains
the original Opal adaptations, integration and tests. Opal-specific files
without an upstream counterpart remain in their original patches.

The source archive is checksum-verified and cached once for both libraries.
`LICENSE.txt` and `MIT.txt` are the upstream license choices;
`PUB_GRUB_LICENSE.txt` is the license of the included PubGrub solver.
They are retained here without changing the reconstructed Opal tree.
