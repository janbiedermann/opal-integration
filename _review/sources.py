"""Read regular files from fixed public inputs. Never extract or run patch code."""
import hashlib
import json
import pathlib
import subprocess
import tarfile
import tempfile


def archive(url, digest):
    cache = pathlib.Path('../tmp/downloads') / digest
    if not cache.is_file():
        cache.parent.mkdir(parents=True, exist_ok=True)
        with tempfile.NamedTemporaryFile(dir=cache.parent, delete=False) as tmp:
            subprocess.run(['curl', '-fsSL', '--retry', '3', url], stdout=tmp, check=True)
        pathlib.Path(tmp.name).replace(cache)
    if hashlib.sha256(cache.read_bytes()).hexdigest() != digest:
        cache.unlink()
        raise ValueError(f'Checksum mismatch: {url}')
    return cache


def github(repo, commit, digest):
    with tarfile.open(archive(f'https://codeload.github.com/{repo}/tar.gz/{commit}', digest)) as tar:
        for member in tar:
            if member.isfile():
                yield member.name.split('/', 1)[1], tar.extractfile(member).read()


def emit(key, data):
    if b'\0' not in data:
        try:
            print(json.dumps([key, data.decode()]))
        except UnicodeDecodeError:
            pass


for path, data in github('opal/opal', 'abf15821c36dbc0fbc04ad53226deeb156c669d8',
                         '9220af49e4abe09c2fd7c1d2c0852eb77ee5c7e58e2c060e569515a6fcecaee8'):
    emit(path, data)

# Vendor inputs are looked up by the old Git blob in the diff, never by
# guessing whether a script changed an earlier version of the same path.
for repo, commit, digest in [
    ('rubygems/rubygems', 'f8b8b0283c5594fea27496e810c60cf851624561',
     '0b12a0cd46aeaf0115d49f92edac944bed80b4d663fd808e81df89c9ef0ef6ea'),
    ('ruby/irb', '09ba7202c49b81dc7ebe774a7b7e50bf3950a162',
     '9f47622ad4eaa29762b1fd6db4c243f20f4d7ec04569de108cdca6f72fc8fe55'),
    ('nodeca/js-yaml', 'cb62b2dbbaa0b3e7379d83a5d69d8d52d21b6efb',
     '2ec01ab2c0ad1ab42f77e5be0b437e05f6aef8a278b1c5b6aeb8f560bb006d88')
]:
    for path, data in github(repo, commit, digest):
        if path.startswith('lib/') or repo == 'nodeca/js-yaml':
            if repo == 'ruby/irb':
                emit('irb:stdlib/' + path[4:], data)
            elif path.startswith(('lib/rubygems/vendor/uri/lib/', 'lib/rubygems/vendor/tsort/lib/')):
                emit('gem:stdlib/' + path.split('/lib/', 1)[1], data)
            else:
                emit(None, data)

with tarfile.open(archive('https://registry.npmjs.org/seedrandom/-/seedrandom-3.0.5.tgz',
                          'f217e14961edb2a61f23b3eaee7477578021f0db15f69941a866e9f55e518544')) as tar:
    emit('seedrandom', tar.extractfile('package/seedrandom.js').read())

with tarfile.open(archive('https://registry.npmjs.org/ws/-/ws-8.22.1.tgz',
                          'a5cdb19c7090b816ffc109b6d928d352aa2bce73e38f73bd9678d484a62d2f75')) as tar:
    emit(None, tar.extractfile('package/index.js').read())

# These two vendor adaptations have no index header. Match the declared
# checksum of the preceding import and verify every line of the old hunk.
emit('19f4e0df27775fbac8dde8c6dca8e05b5f1aa2183b6973f8b07f51f0c8918fb6',
     archive('https://raw.githubusercontent.com/nodeca/js-yaml/c76b837cacc69de6b86a0781db31a9bb7a193875/dist/js-yaml.js',
             '19f4e0df27775fbac8dde8c6dca8e05b5f1aa2183b6973f8b07f51f0c8918fb6').read_bytes())
for path, data in github('ruby/prism', 'ca15cb3d8b30144b8589e053db24c9be5a204fcf',
                         '57e7d649edc275baa846f749b31001ba11ac644b6ce70a44845972196409fd9c'):
    if path == 'LICENSE.md':
        emit('57e7d649edc275baa846f749b31001ba11ac644b6ce70a44845972196409fd9c', data)
