import test from 'node:test'
import assert from 'node:assert/strict'
import {execFileSync, spawnSync} from 'node:child_process'
import {tmpdir} from 'node:os'
import {join} from 'node:path'
import {mkdirSync, mkdtempSync, rmSync, writeFileSync, symlinkSync, existsSync} from 'node:fs'
import {parse} from './parse.js'
import {rows, tokens, language} from './diff.js'
import {plan} from './moves.js'
import {commentCommand, discussions, matchesLine, validate} from './comments.js'
import {reconstruct} from './context.js'

test('a replaced line retains original text and numbers across an insertion', () => {
  const [file] = parse(`Subject: [PATCH] folded
 subject

diff --git a/x.rb b/x.rb
--- a/x.rb
+++ b/x.rb
@@ -23,2 +23,3 @@ def example
 # context
-puts "one"
+# added
+puts "two"
\\ No newline at end of file
--\x20
2.50`, '0001-x.patch').files
  const hunk = file.hunks[0]
  assert.deepEqual([file.added, file.removed], [2, 1])
  const pairs = rows(hunk, true)
  assert.equal(pairs[1][0], null)
  assert.deepEqual(pairs[2].map(line => [line.old, line.next, line.marks]),
    [[24, undefined, [[6, 9]]], [undefined, 25, [[6, 9]]]])
  assert.equal(pairs[3][0].sign, '\\')
  assert.deepEqual(rows(hunk, false).map(([line]) => line.sign + line.text), hunk.lines)
  for (const ext of ['rb','mjs','sh','md','ts','yml','json']) {
    const text = 'if (true) { "</script><svg onload=alert(1)>" } # hello'
    assert.equal(tokens(text, language(`test.${ext}`)).map(t => t[0]).join(''), text)
  }
})

test('special changes and Bash source have explicit representations', () => {
  const {files} = parse(`diff --git a/before b/after
similarity index 100%
rename from before
rename to after
diff --git a/pic b/pic
new file mode 100644
GIT binary patch
literal 2
00
`, '1234-test.patch')
  assert.equal(files[0].before, 'before')
  assert.equal(files[0].status, 'Renamed')
  assert.match(files[1].meta.join(), /Binary/)
  const script = parse('exit 1\n', '1234-run.patch.sh')
  assert.equal(script.files[0].hunks[0].lines[0], ' exit 1')
})

test('historical gaps preserve both coordinates through insertions, offsets and missing newlines', () => {
  const file = {path:'x', hunks:[
    {start:1, end:2, range:'@@ -1,0 +2 @@', lines:['+added']},
    {start:5, end:6, range:'@@ -5 +6 @@', lines:['-change','+replacement']}
  ]}
  const result = reconstruct('first\nbetween\nchange\nlast', file)
  assert.equal(result.after, 'first\nadded\nbetween\nreplacement\nlast')
  assert.deepEqual(result.gaps, [
    {start:1, end:1, lines:[' first']}, {start:2, end:3, lines:[' between']},
    {start:4, end:5, lines:[' last']}
  ])
  assert.equal(file.hunks[1].range, '@@ -3 +4 @@')
  assert.equal(file.hunks[1].originalRange, '@@ -5 +6 @@')
  file.gaps = result.gaps
  for (const [side, number, context] of [['old',3,'change'], ['new',4,'replacement'], ['new',3,'between'], ['old',4,'last']]) {
    const target = {index:0, file:'x', side, number, context}
    assert.ok(matchesLine([file], target))
    for (const change of [{context:'wrong'}, {index:1}, {file:'y'}, {number:8}]) {
      assert.equal(matchesLine([file], {...target, ...change}), false)
    }
  }
})

test('unknown, mismatched and ambiguous preimages do not yield guessed context', () => {
  const file = {hunks:[{start:1, end:1, range:'@@ -1 +1 @@', lines:['-old','+new']}]}
  for (const source of [undefined, 'different\n', 'other\nold\nold\n', 'old']) {
    assert.equal(reconstruct(source, file), undefined)
  }
  file.hunks[0].lines.splice(1,0,'\\ No newline at end of file')
  assert.equal(reconstruct('old',file).after, 'new\n')
})

const paths = ['patches/old/0001-a.patch', 'patches/old/00015-b.patch.sh']
const target = 'new/sub'
const tip = 'a'.repeat(40)
test('reject untrusted input before interpolation', () => {
  const select = paths => paths.map(path => ({path, blob:tip}))
  for (const bad of ['', '/tmp', '../foo', 'new//dir', 'followup', 'FOLLOWUP/x', 'foo/..',
    '-x', 'one;date', "'x'", '$(date)', '`date`', 'foo\nbar', 'x/.git', '0001-patch', 'x.patch']) {
    assert.throws(() => plan(select(paths), bad))
  }
  for (const bad of ['patches/../0002-x.patch', 'patches/a/0002-$(date).patch', 'patches/a/README',
    'patches/FOLLOWUP/0002-x.patch', 'other/0002-x.patch', paths[0]]) {
    assert.throws(() => plan(select([paths[0], bad]), target))
  }
  assert.throws(() => plan([{path:paths[0], blob:'$(date)'}], target))
  assert.throws(() => plan(select(paths), 'old'))
  assert.deepEqual(plan(select(['patches/FOLLOWUP/0123-x.patch']), 'fixes').moves[0].dest,
    'patches/FOLLOWUP/fixes/0123-x.patch')
})

function fixture(t) {
  const cwd = mkdtempSync(join(tmpdir(), 'opal-move-'))
  t.after(() => rmSync(cwd, {force:true, recursive:true}))
  const git = (...args) => execFileSync('git', args, {cwd, encoding:'utf8'}).trim()
  const write = (name, value) => writeFileSync(join(cwd, name), value)
  git('init', '-q')
  git('config', 'user.name', 'Move test')
  git('config', 'user.email', 'move@example.org')
  mkdirSync(join(cwd, 'patches/old'), {recursive:true})
  paths.forEach(path => write(path, path))
  write('.gitignore', '/patches/new/\n')
  write('README', 'unrelated')
  write('README.md', '# opal-integration\n')
  mkdirSync(join(cwd, 'scripts'))
  write('scripts/apply.sh', '#!/bin/bash\n')
  git('add', '.')
  git('commit', '-qm', 'fixture')
  const revision = git('rev-parse', 'HEAD')
  const run = (selected = paths) => spawnSync('bash', {
    cwd, input:plan(selected.map(path => ({path, blob:git('rev-parse', `${revision}:${path}`)})), target).command, encoding:'utf8'
  })
  return {git, write, cwd, run, revision}
}

const key = 'ed3db151-13a5-4901-aad8-d362dc608994'
const file = `metadata/comments/${key}.json`
const patch = {kind:'patch', path:paths[0], id:'0001', subject:'A patch', blob:tip}
const directory = {kind:'directory', path:'patches/old'}
const line = {...patch, kind:'line', index:0, file:'file.rb', side:'old', number:1, context:'puts "hello"'}
const note = {
  created:'2026-12-22T00:00:00.000Z', revision:tip, author:"O'Reilly <agent>", target:patch,
  body:"日本語 ${HOME} ' `touch oops` $(touch oops) \\\nOPAL_RECORD\nOPAL_COMMENT\n<img onerror='bad'>\r\n\u2028\u001b"
}

test('comments follow exact patch content through moves; stale targets stay separate', () => {
  const records = [note, {...note, target:directory}]
  const moved = {...patch, path:'patches/new/nested/0001-a.patch'}
  const index = discussions([moved], records)
  assert.deepEqual(index.active, [note])
  assert.deepEqual(index.patches.get(patch.id).comments, [note])
  assert.deepEqual([...index.directories.keys()].sort(), ['patches','patches/new','patches/new/nested'])
  assert.equal(index.outdated[0].reason, 'Directory moved or missing')
  const renumbered = {...patch, id:'0123', path:'patches/old/0123-a.patch'}
  const reuse = {...patch, blob:'b'.repeat(40)}
  const changed = discussions([renumbered, reuse], records)
  assert.equal(changed.outdated[0].reason, 'ID reused or patch changed')
  assert.deepEqual(changed.outdated[0].candidates, [renumbered])
  assert.deepEqual(changed.patches.get('0123').comments, [])
  assert.deepEqual(changed.patches.get('0001').comments, [])
  assert.deepEqual(changed.directories.get(directory.path), [records[1]])
  assert.equal(discussions([renumbered], records).outdated[0].reason, 'Patch renumbered')
  assert.equal(discussions([], records).outdated[0].reason, 'Patch missing')
})

test('line comments require an exact anchored side, path, text and positive line number', () => {
  for (const changes of [{file:''}, {index:-1}, {side:'before'}, {number:0}, {number:1.2}, {context:'a\nb'}]) {
    assert.throws(() => validate({...note,target:{...line,...changes}}))
  }
  const comment = {...note, target:line}
  assert.deepEqual(discussions([patch], [comment]).active, [comment])
  assert.equal(discussions([patch], [{...comment,unmatched:true}]).outdated.length, 1)
  assert.equal(discussions([], [comment]).outdated[0].target.context, line.context)
})

test('reject malformed fields, paths and filenames before building commands', () => {
  for (const changes of [{author:''}, {body:' '}, {body:'x'.repeat(8001)}, {created:'today'},
    {revision:'$(date)'}, {target:{...patch, id:1}}, {target:{...patch, blob:'bad'}},
    {target:{...directory, path:'patches/../other'}}, {target:{...directory, path:"patches/x'$(date)"}}]) {
    assert.throws(() => commentCommand({...note, ...changes}, key))
  }
  assert.throws(() => commentCommand(note, '../oops'))
  assert.deepEqual(validate({...note, extra:'ignored'}), note)
})

for (const target of [patch, directory]) test(`Bash commits only a ${target.kind} comment and preserves literal text`, t => {
  const {cwd, git, revision} = fixture(t)
  const record = {...note, revision, target:target === patch ?
    {...patch, blob:git('rev-parse', `HEAD:${patch.path}`), subject:note.body} : target}
  const input = commentCommand(record, key)
  const result = spawnSync('bash', {cwd, input, encoding:'utf8'})
  assert.equal(result.status, 0, result.stderr)
  assert.equal(git('diff', '--name-only', 'HEAD^', 'HEAD'), file)
  assert.deepEqual(validate(JSON.parse(git('show', `HEAD:${file}`))), record)
  assert.equal(git('status','--porcelain'), '')
  assert.equal(existsSync(join(cwd, 'oops')), false)
  assert.notEqual(spawnSync('bash', {cwd, input}).status, 0)
})

for (const target of [line,patch,directory]) test(`divergent ${target.kind} comment preserves unrelated index and worktree`, t => {
  const {cwd, git, write} = fixture(t)
  git('rm','-qr','patches')
  git('commit','-qm','retire patches')
  write('README','staged')
  git('add','README')
  write('README','unstaged')
  write('loose','untracked')
  const state = () => [git('status','--porcelain'),git('diff'),git('diff','--cached')]
  const before = state()
  const record = {...note,target}
  const result = spawnSync('bash',{cwd,input:commentCommand(record,key),encoding:'utf8'})
  assert.equal(result.status,0,result.stderr)
  assert.deepEqual(state(),before)
  assert.equal(git('diff','--name-only','HEAD^','HEAD'),file)
  assert.deepEqual(JSON.parse(git('show',`HEAD:${file}`)),record)
})

for (const reason of ['wrong repository','symlink','collision']) test(`Bash refuses ${reason} before writing metadata`, t => {
  const {cwd, git, write} = fixture(t)
  write('.gitignore', '/metadata\n')
  if (reason === 'wrong repository') write('README.md', '# elsewhere')
  git('commit','-qam','ignore temporary files')
  const revision = git('rev-parse','HEAD')
  if (reason === 'symlink') symlinkSync('patches', join(cwd,'metadata'))
  if (reason === 'collision') {
    mkdirSync(join(cwd,'metadata/comments'), {recursive:true})
    write(file, 'original')
  }
  const result = spawnSync('bash', {cwd, input:commentCommand({...note, revision}, key)})
  assert.notEqual(result.status, 0)
  assert.equal(git('rev-parse','HEAD'), revision)
  assert.equal(existsSync(join(cwd,file)), reason === 'collision')
  assert.equal(git('diff','--cached','--name-only'), '')
})

for (const n of [1, 2]) test(`Bash commits exactly ${n} tracked move(s)`, t => {
  const {run, git} = fixture(t)
  git('commit', '--allow-empty', '-qm', 'advanced')
  const result = run(paths.slice(0,n))
  assert.equal(result.status, 0, result.stderr)
  assert.equal(git('status', '--porcelain'), '')
  assert.deepEqual(git('diff', '--name-status', 'HEAD^', 'HEAD').split('\n').sort(),
    paths.slice(0,n).map(path => `R100\t${path}\t${path.replace('/old/', '/new/sub/')}`).sort())
  assert.notEqual(run().status, 0)
})
for (const reason of ['stale','unstaged','staged','untracked','collision','symlink','missing']) {
  test(`Bash refuses ${reason} before the first move`, t => {
    const {cwd, write, git, run} = fixture(t)
    if (reason === 'stale') {
      write(paths[1], 'changed patch')
      git('commit', '-qam', 'change second source')
    }
    if (reason === 'unstaged' || reason === 'staged') write('README', 'changed')
    if (reason === 'staged') git('add', 'README')
    if (reason === 'untracked') write('stray', 'untracked')
    if (reason === 'missing') rmSync(join(cwd, paths[1]))
    if (reason === 'collision') {
      mkdirSync(join(cwd, 'patches/new/sub'), {recursive:true})
      write('patches/new/sub/00015-b.patch.sh', 'ignored')
    }
    if (reason === 'symlink') {
      mkdirSync(join(cwd, 'patches/new'))
      symlinkSync('../old', join(cwd, 'patches/new/sub'))
    }
    const before = [git('rev-parse', 'HEAD'), git('status', '--porcelain')]
    assert.notEqual(run().status, 0)
    assert.deepEqual([git('rev-parse', 'HEAD'), git('status', '--porcelain')], before)
    assert.ok(existsSync(join(cwd, paths[0])))
  })
}
