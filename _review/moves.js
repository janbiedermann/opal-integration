export function root(path) {
  return path.startsWith('patches/FOLLOWUP/') ? 'patches/FOLLOWUP/' : 'patches/'
}

export function preflight() {
  return `set -euo pipefail
die() { echo "$*" >&2; exit 1; }
cd "$(git rev-parse --show-toplevel)"
git grep -q '^# opal-integration$' HEAD -- README.md && git cat-file -e HEAD:scripts/apply.sh ||
  die 'Run in an opal-integration checkout'
[[ -z $(git ls-files -u) ]] || die 'Resolve conflicts first'
for state in MERGE_HEAD CHERRY_PICK_HEAD REVERT_HEAD rebase-merge rebase-apply; do
  [[ ! -e $(git rev-parse --git-path "$state") ]] || die 'Finish the pending Git operation first'
done
check_dirs() {
  local dir=$1
  while [[ $dir != . ]]; do
    [[ ! -L $dir && ( ! -e $dir || -d $dir ) && ! -e $dir/.git && ! -L $dir/.git ]] || die "Unsafe directory: $dir"
    dir=$(dirname "$dir")
  done
}`
}

export function plan(selected, topic) {
  if (!selected.length) throw Error('Select at least one patch.')
  const base = root(selected[0].path)
  const parts = topic.split('/')
  const valid = part => /^[A-Za-z0-9_][A-Za-z0-9_.-]{0,99}$/.test(part) &&
    !part.endsWith('.') && part.toUpperCase() !== 'FOLLOWUP' && !/^\d{4,}-|\.patch(?:\.sh)?$/.test(part)
  if (!parts.every(valid) || topic.length > 500) {
    throw Error('Use topic names like corelib/string. No spaces, dot paths, patch IDs or FOLLOWUP.')
  }
  const target = base + topic
  const seen = new Set()
  const moves = selected.map(({path, blob}) => {
    const folders = path.slice(base.length).split('/')
    const name = folders.pop()
    const id = name.match(/^(\d{4,})-[a-zA-Z0-9._-]+\.patch(?:\.sh)?$/)?.[1]
    if (!/^[a-f0-9]{40}$/.test(blob) || !path.startsWith(base) || !folders.every(valid) || !id || seen.has(id)) {
      throw Error('Invalid source, duplicate ID or mixed series.')
    }
    seen.add(id)
    const dest = `${target}/${name}`
    if (path === dest) throw Error(`${id} is already in this topic.`)
    return {path, dest}
  })
  const sources = moves.map(m => `  '${m.path}'`).join('\n')
  // Strict grammar above covers every interpolated value. A quoted here-doc
  // lets the command be pasted into another shell without invoking eval.
  const command = `bash <<'OPAL_MOVES'
${preflight()}
state=$(git status --porcelain --untracked-files=all --ignore-submodules=none)
[[ -z $state ]] || die 'Clean the checkout first'
target='${target}'
check_dirs "$target"
sources=(
${sources}
)
paths=()
expected=(${selected.map(p => p.blob).join(' ')})
for ((i=0; i<\${#sources[@]}; i++)); do
  src=\${sources[i]}
  check_dirs "\${src%/*}"
  git ls-files --error-unmatch -- "$src" >/dev/null
  [[ -f $src && ! -L $src ]] || die "Missing file: $src"
  [[ $(git hash-object --no-filters -- "$src") == "\${expected[i]}" &&
     $(git rev-parse "HEAD:$src") == "\${expected[i]}" ]] || die "Changed: $src"
  dest=$target/\${src##*/}
  [[ ! -e $dest && ! -L $dest ]] || die "Already exists: $dest"
  if git ls-files --error-unmatch -- "$dest" &>/dev/null; then die "Already tracked: $dest"; fi
  paths+=("$src" "$dest")
done
mkdir -p -- "$target"
for src in "\${sources[@]}"; do
  git mv -- "$src" "$target/"
done
git commit --only -m "Group patches in $target" -- "\${paths[@]}"
OPAL_MOVES`
  return {moves, command}
}
