#!/bin/bash
# Statische Prüfung aller Skripte. Aufruf: pruefen.sh <Ordner mit luau-lsp und globalTypes.d.luau>
T="$1"; cd "$(dirname "$0")/.."
python3 - <<'P'
import json,os
def mod(d,f):
    n=f[:-5]
    c='ModuleScript'
    if n.endswith('.server'): n,c=n[:-7],'Script'
    if n.endswith('.client'): n,c=n[:-7],'LocalScript'
    return dict(name=n,className=c,filePaths=[f'src/{d}/{f}'])
def kids(d): return [mod(d,f) for f in sorted(os.listdir('src/'+d)) if f.endswith('.luau')]
fold=lambda n,k,c='Folder':dict(name=n,className=c,children=k)
rem=fold('Remotes',[dict(name=n,className='UnreliableRemoteEvent' if n in ('Snap','FX') else 'RemoteEvent') for n in ('Act','Event','Snap','FX')])
t=fold('Game',[fold('ReplicatedStorage',[fold('Shared',kids('shared')),rem,fold('Models',[]),fold('State',[],'Configuration')],'ReplicatedStorage'),
 fold('ServerScriptService',[fold('Server',kids('server'))],'ServerScriptService'),
 fold('StarterPlayer',[fold('StarterPlayerScripts',[fold('Client',kids('client'))],'StarterPlayerScripts')],'StarterPlayer'),
 fold('ReplicatedFirst',kids('first'),'ReplicatedFirst')],'DataModel')
json.dump(t,open('werkzeuge/sourcemap.json','w'))
P
"$T/lsp/luau-lsp" analyze --definitions=@roblox="$T/globalTypes.d.luau" --sourcemap=werkzeuge/sourcemap.json --no-strict-dm-types src
