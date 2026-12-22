import {preflight} from './moves.js'

const hash = /^[a-f0-9]{40}$/
const text = (s, n) => typeof s === 'string' && s.trim() && s.length <= n

// Keep exactly the documented fields in the public index.
export function validate({revision, created, author, body, target}) {
  if (!text(author, 100) || /[\r\n]/.test(author)) throw Error('Enter a public author name.')
  if (!text(body, 8000)) throw Error('Enter a comment (up to 8,000 characters).')
  if (!text(revision, 40) || !hash.test(revision) || !text(created, 24) ||
      !Number.isFinite(Date.parse(created)) || new Date(created).toISOString() !== created) {
    throw Error('Invalid revision or timestamp.')
  }
  const {kind, path, id, subject, blob} = target
  if (!text(path, 1024) || !/^patches(?:\/[\w][\w.-]*)*$/.test(path)) throw Error('Invalid target path.')
  const record = {revision, created, author, body, target:{kind, path}}
  if (kind === 'directory') return record
  if (kind !== 'patch' || !text(id, 64) || !/^\d{4,}$/.test(id) || !text(subject, 1024) ||
      !text(blob, 40) || !hash.test(blob) || !path.split('/').pop().startsWith(id + '-') ||
      !/\.patch(?:\.sh)?$/.test(path)) throw Error('Invalid patch identity.')
  Object.assign(record.target, {id, subject, blob})
  return record
}

export function discussions(entries, comments) {
  const patches = new Map(), directories = new Map()
  for (const p of entries) {
    patches.set(p.id, {...p, comments:[]})
    let path = p.path
    while (path.includes('/')) {
      path = path.slice(0, path.lastIndexOf('/'))
      if (directories.has(path)) break
      directories.set(path, [])
    }
  }
  const active = [], outdated = []
  for (const c of [...comments].sort((a,b) => b.created.localeCompare(a.created))) {
    const {id, blob, kind, path} = c.target
    const match = patches.get(id)
    if (kind === 'directory') {
      if (!directories.has(path)) {
        outdated.push({...c, reason:'Directory moved or missing'})
        continue
      }
      directories.get(path).push(c)
    } else if (match?.blob === blob) {
      match.comments.push(c)
    } else {
      const candidates = entries.filter(p => p.blob === blob)
      const reason = match ? 'ID reused or patch changed' : candidates.length ? 'Patch renumbered' : 'Patch missing'
      outdated.push({...c, reason, candidates})
      continue
    }
    active.push(c)
  }
  return {patches, directories, active, outdated}
}

export function commentCommand(input, key) {
  const record = validate(input)
  if (!text(key, 36) || !/^[0-9a-f-]{36}$/.test(key)) throw Error('Invalid comment key.')
  // User text occurs only in JSON string literals inside two quoted here-docs.
  // Escape terminal controls and Unicode line/bidi controls for safe pasting.
  const json = JSON.stringify(record, null, 2).replace(/[\u007f-\u009f\u2028-\u202e\u2066-\u2069]/g,
    c => '\\u' + c.charCodeAt(0).toString(16).padStart(4, '0'))
  return `bash <<'OPAL_COMMENT'
${preflight(record.revision)}
dir=metadata/comments
file=$dir/${key}.json
check_dirs "$dir"
[[ ! -e $file && ! -L $file ]] || die 'Comment already exists'
if git ls-files --error-unmatch -- "$file" &>/dev/null; then die 'Already tracked'; fi
mkdir -p -- "$dir"
set -C
cat > "$file" <<'OPAL_RECORD'
${json}
OPAL_RECORD
git add -- "$file"
git commit --only -m 'Comment on ${record.target.kind === 'patch' ? 'patch ' + record.target.id : record.target.path}' -- "$file"
OPAL_COMMENT`
}
