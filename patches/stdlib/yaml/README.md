# js-yaml provenance and generated distribution

Patch 0408 imports nodeca/js-yaml 5.5.0 at
`cb62b2dbbaa0b3e7379d83a5d69d8d52d21b6efb`. Patch 0409 contains the
Opal-specific source changes from Opal commit
`c8280cac3198c40d68d586e9afa78607aaea309c`.

Patch 04095 imports the **locally modified generated distribution** from
that Opal commit, not an upstream release. Its checksum-pinned archive is
cached by the normal download helper. It checks the complete tracked source
tree against that commit before extraction, including the lockfile, build
script and all source files. Patch 040955 switches the adapter only after
the distribution is present; 040957 removes the old bundle afterwards.
This keeps both sides of the migration usable at intermediate boundaries.

The original distribution can be checked independently by building the
modified source with the committed lockfile:

```sh
cd stdlib/dependencies/js-yaml
npm ci --ignore-scripts
npm run build
```

In a clean extraction of the original Opal commit, Node v24.22.3 and npm
11.19.1 reproduced all nine historical distribution files byte-for-byte.
The source build uses Vite, Rollup and TypeScript from the lockfile; it needs
those tools and npm package access (or an already populated npm cache).
Other environments have not been established as reproducible. The replay
uses the verified artifact instead, so it does not depend on the local Node
toolchain or add npm package downloads to replay. To recheck the artifact,
save its `dist/` first and compare every file after the build.

The official npm js-yaml 5.5.0 package contains an upstream distribution,
but it does not include Opal's Ruby value and error adaptations. All nine
of its generated files differ from the Opal build. A full generated diff
would be roughly 2.6 MB, mostly single-line sourcemaps and minified output;
the source patch is the reviewable behavioral change.
